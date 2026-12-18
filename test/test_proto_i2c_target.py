# SPDX-License-Identifier: Apache-2.0
#
# i2c_target (protocols.md section 3 and 5, and the 54ded4f ruling): programs/i2c_target, a 7-bit
# register-file target at 0x28 on SDA pin 2 (uio[2]) and SCL pin 3 (uio[3]). The far end is a
# controller, UmI2cMaster below, on the testbench's open-drain pads (ext_uio, wired AND into uio_in).
# The host side (TargetHost) is the program's host model, ported from programs/i2c_target/host.py:
# every RX word is answered with one TX word, the start marker 0xFFFFFFFF needs none.
#
# The controller is a subclass of cocotbext-i2c's I2cMaster, with two fixes (the 54ded4f ruling):
#   (1) it samples SDA after SCL is seen high (UM10204 3.1.3: data is valid while SCL is high), so a
#       target's stretched ACK is read after the stretch has ended (3.1.9);
#   (2) the bit time is the nominal one: SCL high and low phases sum to 1/speed (upstream waits a full
#       bit and a half bit per phase and so runs at half the rate). Low is at least tLOW of Table 10
#       (4.7 us at 100 kHz, 1.3 us at 400 kHz), high is the rest, and STOP is followed by a bus-free gap.
# Each write and each read ends with STOP. Upstream write/read do not send STOP.
# Also, SDA changes at least half a low phase after SCL falls, so the target's hold requirement
# (programs/i2c_target/NOTES.md, Hold requirement) is met with margin.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge
from cocotb.utils import get_sim_time
from cocotbext.i2c import I2cMaster

from proto_common import (
    CLK_PERIOD_PS,
    EdgeLog,
    ExtBit,
    configure_sm,
    enable,
    ext_reset,
    force,
    load_program,
    proto_test,
    record_sigrok,
    push_tx,
    rxf,
    start,
    txf,
)

# programs/i2c_target/i2c_target.pioasm.json (32 words at 0; public labels: idle = 2, byte = 9,
# txchk = 1). Divider 2 at 60 MHz for both rates (NOTES.md, timing).
I2C_TARGET_PROG = [
    0x0025, 0x0029, 0x2082, 0x2002, 0x00C5, 0x2003, 0xA0E3, 0xA0CB,
    0x9820, 0x6781, 0x3083, 0xA0C3, 0x4001, 0xA046, 0xA0C3, 0x4001,
    0xA026, 0x00A0, 0x00CE, 0xE726, 0x6081, 0x2083, 0x4001, 0x2703,
    0x0054, 0x98A0, 0x6781, 0x3083, 0x4001, 0x2703, 0xA026, 0x60A5,
]
ENTRY_IDLE = 2
PC_TXCHK = 1
PC_BYTE = 9
CLKDIV = 0x0002_0000
EXECCTRL = 0x6300_4100  # JMP pin 3 (SCL), side-set base 3, wrap 4 to 2
SHIFTCTRL = 0x1081_0000  # PULL 8, PUSH 8, autopush, no autopull, left shifts
PINCTRL = 0x4811_0C42  # OUT and SET base 2 (SDA), side-set base 3 (SCL)
SET_PINS_0 = 0xE000
SET_PINDIRS_0 = 0xE080

MARKER = 0xFFFFFFFF  # RX word the SM pushes at START and repeated START
ADDR7 = 0x28
SDA_PIN = 2
SCL_PIN = 3

UM10204_TLOW_NS = {100_000: 4700, 400_000: 1300}  # Table 10, Standard and Fast mode


def word(ack, pc, drive=0):
    """One host word: bit 31 = ACK drive (1 drives SDA low), bits 30:26 = next PC, bits 25:18 =
    drive bits for the next byte (1 drives low)."""
    return ((ack & 1) << 31) | ((pc & 31) << 26) | ((drive & 0xFF) << 18)


class TargetHost:
    """The register file and dispatch of programs/i2c_target/host.py (_rx)."""

    def __init__(self, addr7=ADDR7):
        self.addr7 = addr7 & 0x7F
        self.regs = [0] * 256
        self.ptr = 0
        self.mode = "addr"
        self.written = []

    def _drive(self, p):
        return (~self.regs[p]) & 0xFF

    def handle(self, w):
        """Returns the TX words to push for one RX word (none for a marker)."""
        if w == MARKER:
            self.mode = "addr"
            return []
        b = w & 0xFF
        if self.mode == "addr":
            a, rw = b >> 1, b & 1
            if a != self.addr7:
                self.mode = "ignore"
                return [word(0, ENTRY_IDLE)]  # NACK, the SM goes idle
            if rw == 0:
                self.mode = "wfirst"
                return [word(1, PC_BYTE)]
            self.mode = "read"
            return [word(1, PC_TXCHK, self._drive(self.ptr))]
        if self.mode == "wfirst":
            self.ptr = b
            self.mode = "wdata"
            return [word(1, PC_BYTE)]
        if self.mode == "wdata":
            self.regs[self.ptr] = b
            self.written.append((self.ptr, b))
            self.ptr = (self.ptr + 1) & 0xFF
            return [word(1, PC_BYTE)]
        if self.mode == "read":
            self.ptr = (self.ptr + 1) & 0xFF
            return [word(0, PC_TXCHK, self._drive(self.ptr))]
        return []  # "ignore": nothing until the next marker


class UmI2cMaster(I2cMaster):
    """UM10204-conforming controller on the given pads (see the module docstring).

    Every phase is a whole number of clk cycles, and every pad write happens right after a falling
    clk edge (_cy ends on one). So no SCL or SDA change lands on a rising edge: a change at a
    rising edge is seen differently by a flop-level model and by the RTL (the 54ded4f ruling and
    the Flow replay of test_i2c_target recordings). The bit time is the nominal one, to within a
    clock cycle; the low phase is rounded up so tLOW is met."""

    def __init__(self, sda, sda_o, scl, scl_o, speed, clk):
        super().__init__(sda=sda, sda_o=sda_o, scl=scl, scl_o=scl_o, speed=speed)
        self.clk = clk
        total = round(1e12 / speed / CLK_PERIOD_PS)  # bit period in clk cycles
        tlow_ps = UM10204_TLOW_NS[speed] * 1000
        low = max(total // 2, -(-tlow_ps // CLK_PERIOD_PS))  # ceil(tLOW)
        self._high = total - low
        self._low = low
        self._low_a = low // 2  # SDA set-up before SCL rises
        self._low_b = low - self._low_a  # SDA hold after SCL falls
        self.bit_cycles = total

    async def _cy(self, n):
        """n clk cycles from a falling edge to the next falling edge."""
        await ClockCycles(self.clk, n)
        await FallingEdge(self.clk)

    async def _wait_scl_high(self):
        for _ in range(100_000):  # 10 ms: the target's stretch ends long before this
            if int(self.scl.value):
                return
            await self._cy(6)  # about 100 ns
        raise AssertionError("SCL stayed low: the target never released it")

    async def _raise_scl(self):
        self._set_scl(1)
        await self._cy(1)  # let the pad settle before reading the bus
        await self._wait_scl_high()

    async def send_start(self):
        await FallingEdge(self.clk)  # every transaction starts on a falling edge
        self._set_sda(1)
        await self._cy(self._low_a)
        await self._raise_scl()
        await self._cy(self._high)
        self._set_sda(0)
        await self._cy(self._high)
        self._set_scl(0)
        await self._cy(self._low_b)

    async def send_stop(self):
        self._set_sda(0)
        await self._cy(self._low_a)
        await self._raise_scl()
        await self._cy(self._high)
        self._set_sda(1)
        await self._cy(self._low)  # bus free before the next START

    async def send_bit(self, b):
        self._set_sda(bool(b))
        await self._cy(self._low_a)
        await self._raise_scl()
        await self._cy(self._high)
        self._set_scl(0)
        await self._cy(self._low_b)

    async def recv_bit(self):
        self._set_sda(1)  # release SDA for the target
        await self._cy(self._low_a)
        await self._raise_scl()
        await self._cy(self._high // 2)
        b = int(self.sda.value)  # sampled while SCL is high, after the stretch
        await self._cy(self._high - self._high // 2)
        self._set_scl(0)
        await self._cy(self._low_b)
        return b

    async def write(self, addr, data):
        """START, address W, data bytes (stopped at a NACK), STOP. Returns the ACK bits."""
        acks = []
        await self.send_start()
        acks.append(await self.send_byte((addr << 1) | 0))
        if not acks[-1]:
            for b in data:
                acks.append(await self.send_byte(b))
                if acks[-1]:
                    break
        await self.send_stop()
        return acks

    async def write_read(self, addr, wdata, count):
        """Write wdata (the pointer), repeated START, read count bytes (NACK on the last), STOP."""
        acks = []
        await self.send_start()
        acks.append(await self.send_byte((addr << 1) | 0))
        for b in wdata:
            acks.append(await self.send_byte(b))
        await self.send_start()
        acks.append(await self.send_byte((addr << 1) | 1))
        data = []
        for k in range(count):
            data.append(await self.recv_byte(k == count - 1))
        await self.send_stop()
        return acks, data


def _controller(dut, speed):
    return UmI2cMaster(
        sda=dut.probe_i2t_sda,
        sda_o=ExtBit(dut, "ext_uio", SDA_PIN),
        scl=dut.probe_i2t_scl,
        scl_o=ExtBit(dut, "ext_uio", SCL_PIN),
        speed=speed,
        clk=dut.clk,
    )


async def _host_loop(dut, link, tgt, state):
    """Answer each RX word with its TX words. Polls RX, since the SM stretches SCL until the word
    is there (NOTES.md, latency budget). state["push_delay"] cycles pass before each TX push."""
    while not state["stop"]:
        st = await link.status()
        if st & 1:  # RXNEMPTY[0]
            _, (w,) = await link.read(rxf(0))
            state["rx"].append(w)
            for tw in tgt.handle(w):
                if state["push_delay"]:
                    await ClockCycles(dut.clk, state["push_delay"])
                await push_tx(link, 0, tw)
        else:
            await ClockCycles(dut.clk, 4)


async def _setup(dut, push_delay=0):
    link = await start(dut)
    ext_reset(dut)  # uio = 0xFF: both pads released
    await load_program(link, I2C_TARGET_PROG)
    await configure_sm(link, 0, clkdiv=CLKDIV, execctrl=EXECCTRL, shiftctrl=SHIFTCTRL, pinctrl=PINCTRL)
    await force(link, 0, SET_PINS_0)
    await force(link, 0, SET_PINDIRS_0)
    await force(link, 0, ENTRY_IDLE)  # jmp to idle (entry)
    await enable(link, 1)
    tgt = TargetHost()
    state = {"stop": False, "rx": [], "push_delay": push_delay}
    # The host loop is the only user of the link from here on (the link is not shared between
    # coroutines), so it starts after the setup has finished.
    cocotb.start_soon(_host_loop(dut, link, tgt, state))
    await ClockCycles(dut.clk, 200)
    return tgt, state


async def run_write(dut, freq, name, sigrok=False):
    tgt, state = await _setup(dut)
    ctl = _controller(dut, freq)
    scl = EdgeLog(dut.probe_i2t_scl).start()
    acks = await ctl.write(ADDR7, [0x02, 0xAB, 0xCD])
    await ClockCycles(dut.clk, 2000)  # let the host answer the last byte and drain
    scl.stop()
    state["stop"] = True
    if any(acks):
        raise AssertionError(f"{name}: target NACKed a byte: acks {acks}")
    if tgt.regs[2] != 0xAB or tgt.regs[3] != 0xCD:
        raise AssertionError(
            f"{name}: registers 2 and 3 hold {tgt.regs[2]:#04x} and {tgt.regs[3]:#04x}, "
            f"expected 0xab and 0xcd"
        )
    if sigrok:
        # sigrok's i2c annotations on the bus: START, the address (7 bits, the decoder's default),
        # four ACKs (the address and three bytes), no NACK, STOP, and the data.
        opts = "scl=probe_i2t_scl:sda=probe_i2t_sda"
        record_sigrok(
            name,
            [
                {"decoder": "i2c", "options": opts, "annotation": "start", "expect": ["Start"]},
                {"decoder": "i2c", "options": opts, "annotation": "address-write", "expect": ["Write", "Address write: 28"]},
                {"decoder": "i2c", "options": opts, "annotation": "ack", "expect": ["ACK"] * 4},
                {"decoder": "i2c", "options": opts, "annotation": "nack", "expect": []},
                {"decoder": "i2c", "options": opts, "annotation": "stop", "expect": ["Stop"]},
                {
                    "decoder": "i2c",
                    "options": opts,
                    "annotation": "data-write",
                    "expect": [f"Data write: {b:02X}" for b in [0x02, 0xAB, 0xCD]],
                },
            ],
        )


async def run_write_read(dut, freq, name):
    tgt, state = await _setup(dut)
    ctl = _controller(dut, freq)
    acks = await ctl.write(ADDR7, [0x02, 0x5A, 0xC3])
    if any(acks):
        raise AssertionError(f"{name}: write NACKed: acks {acks}")
    await ClockCycles(dut.clk, 2000)
    wacks, got = await ctl.write_read(ADDR7, [0x02], 2)
    await ClockCycles(dut.clk, 2000)
    state["stop"] = True
    if any(wacks[:2]):
        raise AssertionError(f"{name}: address W or pointer NACKed: acks {wacks}")
    if wacks[2] != 0:
        raise AssertionError(f"{name}: address R NACKed after the repeated START: acks {wacks}")
    if list(got) != [0x5A, 0xC3]:
        raise AssertionError(f"{name}: read {[hex(x) for x in got]}, expected [0x5a, 0xc3]")


@proto_test
async def test_i2c_target_write_100k(dut):
    """i2c_target at 100 kHz: a write to 0x28 (pointer 2, two data bytes) stores the bytes in the
    register file. Decoded by sigrok-cli's i2c decoder (START, address, ACK, data, STOP)."""
    await run_write(dut, 100_000, "test_i2c_target_write_100k", sigrok=True)


@proto_test
async def test_i2c_target_write_400k(dut):
    """i2c_target at 400 kHz: the same write."""
    await run_write(dut, 400_000, "test_i2c_target_write_400k")


@proto_test
async def test_i2c_target_write_read_100k(dut):
    """i2c_target at 100 kHz: write the pointer and two bytes, then a write-pointer, repeated START,
    two-byte read (ACK, then NACK on the last byte). The read returns the stored bytes."""
    await run_write_read(dut, 100_000, "test_i2c_target_write_read_100k")


@proto_test
async def test_i2c_target_write_read_400k(dut):
    """i2c_target at 400 kHz: the same write and register-read pattern."""
    await run_write_read(dut, 400_000, "test_i2c_target_write_read_400k")


@proto_test
async def test_i2c_target_stretch_while_tx_empty(dut):
    """i2c_target at 100 kHz: while the TX FIFO is empty the target holds SCL low (stretch). The host
    pushes each TX word only after STRETCH cycles, so SCL must stay low at least that long."""
    name = "test_i2c_target_stretch_while_tx_empty"
    tgt, state = await _setup(dut, push_delay=STRETCH_CYCLES)
    ctl = _controller(dut, 100_000)
    tgt.regs[2] = 0x3E
    scl = EdgeLog(dut.probe_i2t_scl).start()
    acks = await ctl.write(ADDR7, [0x02])  # pointer 2
    wacks, got = await ctl.write_read(ADDR7, [0x02], 1)
    scl.stop()
    state["stop"] = True
    if any(acks) or any(wacks[:2]) or wacks[2] != 0:
        raise AssertionError(f"{name}: unexpected NACK: write {acks}, write_read {wacks}")
    if list(got) != [0x3E]:
        raise AssertionError(f"{name}: read {[hex(x) for x in got]}, expected [0x3e]")
    lows = [w for _, w in scl.low_pulses()]
    need = STRETCH_CYCLES * CLK_PERIOD_PS
    if not lows or max(lows) < need:
        longest = max(lows) / CLK_PERIOD_PS if lows else 0
        raise AssertionError(
            f"{name}: longest low run on SCL is {longest:.0f} cycles, expected at least {STRETCH_CYCLES}"
        )


STRETCH_CYCLES = 2000  # about 33 us at 60 MHz; a controller's own low phase at 100 kHz is 5 us


async def run_foreign(dut, freq, name):
    tgt, state = await _setup(dut)
    ctl = _controller(dut, freq)
    drive = EdgeLog(dut.probe_i2t_sda_drv).start()
    await ctl.send_start()
    t_start = get_sim_time("ps")
    ack = await ctl.send_byte(0x29 << 1)  # 0x29 is not our address
    if ack != 1:
        state["stop"] = True
        raise AssertionError(f"{name}: foreign address was ACKed")
    for b in (0x12, 0xAB, 0x55):  # the controller keeps clocking bytes (it does not stop)
        await ctl.send_byte(b)
    await ctl.send_stop()
    t_stop = get_sim_time("ps")
    await ClockCycles(dut.clk, 200)
    drive.stop()
    state["stop"] = True
    pulled = [t for t, v in drive.changes if v == 1 and t_start <= t <= t_stop]
    if pulled:
        raise AssertionError(
            f"{name}: the chip pulled SDA low {len(pulled)} time(s) after a foreign address, "
            f"first at {(pulled[0] - t_start) / CLK_PERIOD_PS:.0f} cycles after START"
        )
    if any(tgt.regs[:8]) or tgt.written:
        raise AssertionError(f"{name}: a byte was stored after a foreign address")


@proto_test
async def test_i2c_target_foreign_address_silent_100k(dut):
    """i2c_target at 100 kHz: an address that is not ours gets no ACK, and the chip then makes no SDA
    activity until START or STOP. The controller clocks three bytes after the NACKed address; the
    chip's own SDA pull-down (the drive probe, not the bus) must never go high before the STOP."""
    await run_foreign(dut, 100_000, "test_i2c_target_foreign_address_silent_100k")


@proto_test
async def test_i2c_target_foreign_address_silent_400k(dut):
    """i2c_target at 400 kHz: the same silence after a foreign address."""
    await run_foreign(dut, 400_000, "test_i2c_target_foreign_address_silent_400k")


@proto_test
async def test_i2c_target_addr_nack_100k(dut):
    """i2c_target at 100 kHz: an address that is not 0x28 gets a NACK, and no byte is stored."""
    name = "test_i2c_target_addr_nack_100k"
    tgt, state = await _setup(dut)
    ctl = _controller(dut, 100_000)
    before = list(tgt.regs[:8])
    n_written = len(tgt.written)
    acks = await ctl.write(0x29, [0x02, 0x77])  # 0x29 is not our address
    await ClockCycles(dut.clk, 2000)
    state["stop"] = True
    if acks != [1]:
        raise AssertionError(f"{name}: wrong address ACK bits {acks}, expected [1] (NACK)")
    if tgt.regs[:8] != before or len(tgt.written) != n_written:
        raise AssertionError(f"{name}: a byte was stored after a NACKed address")
