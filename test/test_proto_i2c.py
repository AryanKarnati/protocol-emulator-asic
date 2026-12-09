# SPDX-License-Identifier: Apache-2.0
#
# i2c controller (protocols.md sections 3 and 5): programs/i2c, program `i2c`, on SDA 0 (uio[0])
# and SCL 1 (uio[1]). The far end is cocotbext-i2c's I2cMemory at 0x50, on the testbench's
# wired-AND open-drain bus (tb.v): its outputs drive ext_uio[1:0], and it reads the bus through
# the probes. The bus sequences follow programs/i2c/host.py (the pio_i2c.c functions), with the
# FIFO words from programs/i2c/NOTES.md.
#
# PAD_INV: the program expects the output enable inverted on both lines (gpio_set_oeover
# INVERT), so the chip needs PAD_INV OE_INV bits 0 and 1 (chip.md 8.1, 9.2). The bits are set
# after the pins are made outputs, as i2c_program_init does.

import logging
import statistics

from cocotb.triggers import ClockCycles
from cocotbext.i2c import I2cMemory

cocotb_log = logging.getLogger("cocotb.i2c_test")

from proto_common import (
    past_budget,
    A_FDEBUG,
    A_FLEVEL,
    A_IRQ,
    A_PAD_INV,
    CLK_HZ_NOMINAL,
    ExtBit,
    O_ADDR,
    O_DBG_CNT,
    O_PINCTRL,
    O_SHIFTCTRL,
    clkdiv_word,
    configure_sm,
    enable,
    ext_reset,
    force,
    load_program,
    proto_test,
    EdgeLog,
    record_sigrok,
    rxf,
    sm,
    start,
    txf,
    SET_PINS_0,
)

# programs/i2c/i2c.pioasm.json, program `i2c` (18 instructions, loaded at 0; entry 12)
I2C_PROG = [
    0x008C, 0xC030, 0xE027, 0x6781, 0xBA42, 0x24A1, 0x4701, 0x1743, 0x6781,
    0xBF42, 0x27A1, 0x12C0, 0x6026, 0x6041, 0x0022, 0x6060, 0x60F0, 0x0050,
]
I2C_ENTRY = 12
# Optional side-set (SIDE_EN), side-set pindirs, wrap 12 to 17 (the pioasm JSON)
I2C_EXECCTRL = (1 << 30) | (1 << 29) | (17 << 12) | (12 << 7)
I2C_PINCTRL = 0x44100400  # SIDESET 2 at base 1, SET 1 and OUT 1 at base 0 (programs/i2c/NOTES.md)
I2C_PINCTRL_SET2 = (I2C_PINCTRL & ~(7 << 26)) | (2 << 26)  # SET_COUNT 2, for the pin init only
I2C_SHIFTCTRL = 0x2083_0000  # OUT left, autopull at 16; IN left, autopush at 8
I2C_SHIFTCTRL_NOPUSH = I2C_SHIFTCTRL & ~(1 << 16)  # autopush off during a write
I2C_PAD_INV = (1 << 16) | (1 << 17)  # OE_INV for uio[0] and uio[1]

SC0_SD0 = 0xF780  # set_scl_sda table, as host.py
SC0_SD1 = 0xF781
SC1_SD0 = 0xFF80
SC1_SD1 = 0xFF81
MOV_ISR_NULL = 0xA0C3
ESCAPE2 = 2 << 10  # three table words follow (START or STOP)
# out null, 32 (0x6060). With AUTOPULL on, a PULL is a no-op while the OSR is full (engine.md R4),
# and the i2c SM always has AUTOPULL, so the drain discards TX words with OUT instead (as
# pio_sm_drain_tx_fifo does when SHIFTCTRL.AUTOPULL is set).
OUT_NULL_32 = 0x6060
JMP_ENTRY = I2C_ENTRY  # JMP to the entry point, as the resume does at the wrap bottom
A_FSTAT = 0x00C
FDEBUG_TXSTALL = 1 << 24  # TXSTALL of SM 0 (FDEBUG bit 24 + n)
TXEMPTY_SM0 = 1 << 24  # FSTAT TXEMPTY[0] (TXEMPTY [27:24], RXEMPTY [11:8]; engine.md 4 fstat)
POLL_LIMIT = 1000  # host polling loops: a guard that turns a stuck handshake into a named failure before the sim timeout
IRQ_SM0 = 1 << 0  # IRQ flag 0: `irq wait 0 rel` from SM 0 (the NACK error)
ADDR_WRITE = 1  # header: (addr << 2) | 1 for a write, | 3 for a read
ADDR_READ = 3
FINAL = 1 << 9
NAK = 1 << 0


class I2cController:
    """pio_i2c.c on the chip (programs/i2c/host.py), one SM. Every FIFO entry is a 16-bit store,
    replicated into both halves of the word (NOTES.md)."""

    def __init__(self, link, n=0):
        self.link = link
        self.n = n

    async def init(self, freq):
        link, n = self.link, self.n
        await configure_sm(
            link,
            n,
            clkdiv=clkdiv_word(CLK_HZ_NOMINAL / (32 * freq)),
            execctrl=I2C_EXECCTRL,
            shiftctrl=I2C_SHIFTCTRL,
            pinctrl=I2C_PINCTRL_SET2,
        )
        await load_program(link, I2C_PROG)
        await force(link, n, JMP_ENTRY)
        # host.py's init order: both lines high and outputs, then the output enable inversion,
        # then both levels low (released on the pulled-up bus).
        await force(link, n, 0xE003)  # SET PINS 3
        await force(link, n, 0xE083)  # SET PINDIRS 3
        await link.write(A_PAD_INV, I2C_PAD_INV)
        await force(link, n, SET_PINS_0)
        await link.write(sm(n, O_PINCTRL), I2C_PINCTRL)
        await link.write(A_IRQ, IRQ_SM0 << n)  # the error flag starts clear
        await enable(link, 1 << n)

    async def _dump(self, what):
        """The registers that show where a handshake is stuck."""
        st = await self.link.status()
        irq = await self.link.reg(A_IRQ)
        fdebug = await self.link.reg(A_FDEBUG)
        fstat = await self.link.reg(A_FSTAT)
        flevel = await self.link.reg(A_FLEVEL)
        addr = await self.link.reg(sm(self.n, O_ADDR))
        return (
            f"{what}: no progress (STATUS={st:#x}, IRQ={irq:#x}, FDEBUG={fdebug:#x}, "
            f"FSTAT={fstat:#x}, FLEVEL={flevel:#x}, SM{self.n} ADDR={addr})"
        )

    async def _room(self):
        bit = 1 << (4 + self.n)
        for _ in range(POLL_LIMIT):
            if (await self.link.status()) & bit:
                return
            if past_budget():
                raise AssertionError(await self._dump("TX room (sim-time budget)"))
        raise AssertionError(await self._dump("TX room"))

    async def _error(self):
        return bool((await self.link.reg(A_IRQ)) & (IRQ_SM0 << self.n))

    async def _put16(self, data):
        """pio_i2c_put16: wait for room, then a replicated 16-bit store."""
        await self._room()
        await self.link.write(txf(self.n), ((data & 0xFFFF) << 16) | (data & 0xFFFF))

    async def _put_or_err(self, data):
        """pio_i2c_put_or_err: push unless the error flag is set, which returns without a push."""
        bit = 1 << (4 + self.n)
        for _ in range(POLL_LIMIT):
            st = await self.link.status()
            if await self._error():
                return
            if st & bit:
                break
            if past_budget():
                raise AssertionError(await self._dump("TX room (put_or_err, sim-time budget)"))
        else:
            raise AssertionError(await self._dump("TX room (put_or_err)"))
        await self.link.write(txf(self.n), ((data & 0xFFFF) << 16) | (data & 0xFFFF))

    async def _start(self):
        await self._put_or_err(ESCAPE2)
        await self._put_or_err(SC1_SD0)
        await self._put_or_err(SC0_SD0)
        await self._put_or_err(MOV_ISR_NULL)

    async def _stop(self):
        await self._put_or_err(ESCAPE2)
        await self._put_or_err(SC0_SD0)
        await self._put_or_err(SC1_SD0)
        await self._put_or_err(SC1_SD1)

    async def _wait_idle(self):
        """pio_i2c_wait_idle: clear TXSTALL (write 1 to clear), then poll it or an error."""
        await self.link.write(A_FDEBUG, FDEBUG_TXSTALL)
        for _ in range(POLL_LIMIT):
            if (await self.link.reg(A_FDEBUG)) & FDEBUG_TXSTALL:
                return
            if await self._error():
                return
            if past_budget():
                raise AssertionError(await self._dump("wait_idle (TXSTALL, sim-time budget)"))
        raise AssertionError(await self._dump("wait_idle (TXSTALL)"))

    async def _resume_after_error(self):
        """pio_i2c_resume_after_error: drain TX (out null, 32 under autopull), jump to the entry,
        clear the flag."""
        for _ in range(64):
            if (await self.link.reg(A_FSTAT)) & (TXEMPTY_SM0 << self.n):
                break
            if past_budget():
                raise AssertionError(await self._dump("resume (TX drain, sim-time budget)"))
            await force(self.link, self.n, OUT_NULL_32)
        else:
            raise AssertionError(await self._dump("resume (TX drain)"))
        # V1 item c observation: DBG_CNT.OSR count (bits [13:8]) right after the drain. In this flow
        # the OSR is always full here: the stalled IRQ wait refills it (engine.md R5, third bullet), so
        # the count is 0. The extra out null, 32 empties it, so the entry's out x, 6 cannot read the
        # last drained word as a command. The OUT is unconditional, as in host.py.
        cnt = await self.link.reg(sm(self.n, O_DBG_CNT))
        osr = (cnt >> 8) & 0x3F
        cocotb_log.info("absent_nack: after the drain DBG_CNT=%#x, OSR count=%d", cnt, osr)
        if osr != 0:
            raise AssertionError(
                f"after the drain the OSR count is {osr} (DBG_CNT={cnt:#x}), expected 0 (OSR full)"
            )
        await force(self.link, self.n, OUT_NULL_32)
        await force(self.link, self.n, JMP_ENTRY)
        await self.link.write(A_IRQ, IRQ_SM0 << self.n)

    async def _finish(self):
        """The stop, the idle wait, and the error path. Returns 0, or -1 after a NACK."""
        await self._stop()
        await self._wait_idle()
        if await self._error():
            await self._resume_after_error()
            await self._stop()
            return -1
        return 0

    async def write(self, addr, data):
        """pio_i2c_write_blocking. Returns 0, or -1 after a NACK."""
        data = list(data)
        await self._start()
        await self.link.write(sm(self.n, O_SHIFTCTRL), I2C_SHIFTCTRL_NOPUSH)
        await self._put16((addr << 2) | ADDR_WRITE)
        for i, b in enumerate(data):
            last = 1 if i == len(data) - 1 else 0
            await self._put_or_err(((b & 0xFF) << 1) | (last << 9) | 1)
        return await self._finish()

    async def read(self, addr, count):
        """pio_i2c_read_blocking. Returns (err, bytes). The first RX byte is the address byte and
        is dropped; each read byte is pushed as 0xFF, the last one FINAL and NAK."""
        await self._start()
        await self.link.write(sm(self.n, O_SHIFTCTRL), I2C_SHIFTCTRL)
        while (await self.link.status()) & (1 << self.n):  # drain RX
            await self.link.read(rxf(self.n))
        await self._put16((addr << 2) | ADDR_READ)
        tx_remain = count
        length = count
        first = True
        rx = []
        for _ in range(POLL_LIMIT * count + POLL_LIMIT):
            if not (tx_remain or length) or await self._error():
                break
            if past_budget():
                raise AssertionError(await self._dump("read (sim-time budget)"))
            st = await self.link.status()
            if tx_remain and (st & (1 << (4 + self.n))):
                tx_remain -= 1
                word = 0xFF << 1
                if tx_remain == 0:
                    word |= FINAL | NAK
                await self.link.write(txf(self.n), (word << 16) | word)
            if st & (1 << self.n):
                _, (w,) = await self.link.read(rxf(self.n))
                if first:
                    first = False
                else:
                    length -= 1
                    rx.append(w & 0xFF)
        err = await self._finish()
        return err, rx


async def bus_setup(dut, freq):
    link = await start(dut)
    ext_reset(dut, ui=0x00, uio=0xFF)  # the far end releases both lines (pulled up)
    ctl = I2cController(link, 0)
    await ctl.init(freq)
    return link, ctl


def far_end(dut):
    """cocotbext-i2c memory at 0x50. Bus levels are read through the probes (the wired AND);
    its outputs drive ext_uio[0] (SDA) and ext_uio[1] (SCL) as open drain."""
    return I2cMemory(
        sda=dut.probe_i2c_sda,
        sda_o=ExtBit(dut, "ext_uio", 0),
        scl=dut.probe_i2c_scl,
        scl_o=ExtBit(dut, "ext_uio", 1),
        addr=0x50,
        size=256,
    )


RATE_TOL = 0.02  # SCL period on the bus within 2% of 1 / f (protocols.md section 5)


def _check_scl_rate(scl, freq, name):
    """Median SCL period on the bus against 1 / f. The chip's clock is what is measured, not the
    divider; the median ignores gaps between bytes."""
    rises = scl.rising_edges()
    periods = [b - a for a, b in zip(rises, rises[1:])]
    if len(periods) < 8:
        raise AssertionError(f"{name}: only {len(periods)} SCL periods on the bus")
    nominal = 1e12 / freq  # ps
    med = statistics.median(periods)
    err = abs(med - nominal) / nominal
    if err > RATE_TOL:
        raise AssertionError(
            f"{name}: SCL period on the bus {med / 1e6:.3f} us, nominal {nominal / 1e6:.3f} us "
            f"({err * 100:.2f}% off, limit {RATE_TOL * 100:.0f}%)"
        )


async def i2c_write_test(dut, freq, name, sigrok=False):
    link, ctl = await bus_setup(dut, freq)
    mem = far_end(dut)
    payload = [0x5A, 0x00, 0xFF, 0xA5]
    scl = EdgeLog(dut.probe_i2c_scl).start()
    err = await ctl.write(0x50, [0x10] + payload)  # pointer 0x10, then four data bytes
    scl.stop()
    if err != 0:
        raise AssertionError(f"{name}: write to 0x50 reported a NACK")
    _check_scl_rate(scl, freq, name)
    await ClockCycles(dut.clk, 200)
    got = mem.read_mem(0x10, len(payload))
    if list(got) != payload:
        raise AssertionError(
            f"{name}: far end memory holds {[hex(x) for x in got]}, "
            f"expected {[hex(x) for x in payload]}"
        )
    if sigrok:
        # sigrok's i2c annotations for this transfer: START, the address (shown as 7 bits, the
        # decoder's default), six ACKs (the address and the five bytes), no NACK, STOP, and the data.
        opts = "scl=probe_i2c_scl:sda=probe_i2c_sda"
        record_sigrok(
            name,
            [
                {"decoder": "i2c", "options": opts, "annotation": "start", "expect": ["Start"]},
                {"decoder": "i2c", "options": opts, "annotation": "address-write", "expect": ["Write", "Address write: 50"]},
                {"decoder": "i2c", "options": opts, "annotation": "ack", "expect": ["ACK"] * 6},
                {"decoder": "i2c", "options": opts, "annotation": "nack", "expect": []},
                {"decoder": "i2c", "options": opts, "annotation": "stop", "expect": ["Stop"]},
                {
                    "decoder": "i2c",
                    "options": opts,
                    "annotation": "data-write",
                    # sigrok's i2c data-write annotation text is "Data write: <hex>"
                    "expect": [f"Data write: {b:02X}" for b in [0x10] + payload],
                },
            ],
        )


async def i2c_read_test(dut, freq, name):
    link, ctl = await bus_setup(dut, freq)
    mem = far_end(dut)
    # Every bit position is 1 in at least one byte, so a fault that holds one SDA bit low is seen.
    want = [0xFF, 0x55, 0xAA, 0x01, 0x80]
    mem.write_mem(0x20, bytes(want))
    err = await ctl.write(0x50, [0x20])  # the memory pointer
    if err != 0:
        raise AssertionError(f"{name}: pointer write reported a NACK")
    scl = EdgeLog(dut.probe_i2c_scl).start()
    err, got = await ctl.read(0x50, len(want))
    scl.stop()
    if err != 0:
        raise AssertionError(f"{name}: read from 0x50 reported a NACK")
    _check_scl_rate(scl, freq, name)
    if got != want:
        raise AssertionError(
            f"{name}: read {[hex(x) for x in got]}, expected {[hex(x) for x in want]}"
        )


async def i2c_absent_test(dut, freq, name):
    link, ctl = await bus_setup(dut, freq)
    mem = far_end(dut)
    err = await ctl.write(0x44, [0x5A])  # no device at 0x44: the header is not ACKed
    if err != -1:
        raise AssertionError(f"{name}: write to absent 0x44 returned {err}, expected -1 (NACK)")
    err = await ctl.write(0x50, [0x30, 0x77])  # the bus is free again
    if err != 0:
        st = await link.status()
        irq = await link.reg(A_IRQ)
        fdebug = await link.reg(A_FDEBUG)
        fstat = await link.reg(A_FSTAT)
        addr = await link.reg(sm(0, O_ADDR))
        raise AssertionError(
            f"{name}: write to 0x50 after the NACK reported a NACK (STATUS={st:#x} IRQ={irq:#x} "
            f"FDEBUG={fdebug:#x} FSTAT={fstat:#x} SM0 ADDR={addr}; far end ptr={mem.ptr:#x})"
        )
    await ClockCycles(dut.clk, 200)
    if mem.read_mem(0x30, 1) != bytes([0x77]):
        raise AssertionError(f"{name}: far end did not take the write after the NACK")


@proto_test
async def test_i2c_controller_write_100k(dut):
    """Write four bytes to the memory at 0x50, 100 kHz (divider 18 + 192/256). Decoded by
    sigrok-cli's i2c decoder."""
    await i2c_write_test(dut, 100_000, "test_i2c_controller_write_100k", sigrok=True)


@proto_test
async def test_i2c_controller_write_400k(dut):
    """Write four bytes to the memory at 0x50, 400 kHz (divider 4 + 176/256)."""
    await i2c_write_test(dut, 400_000, "test_i2c_controller_write_400k")


@proto_test
async def test_i2c_controller_read_100k(dut):
    """Set the memory pointer, then read five bytes back, 100 kHz."""
    await i2c_read_test(dut, 100_000, "test_i2c_controller_read_100k")


@proto_test
async def test_i2c_controller_read_400k(dut):
    """Set the memory pointer, then read five bytes back, 400 kHz."""
    await i2c_read_test(dut, 400_000, "test_i2c_controller_read_400k")


@proto_test
async def test_i2c_controller_absent_nack(dut):
    """A write to 0x44 (no device) is NACKed and returns -1. A write to the device at 0x50
    then works. 100 kHz."""
    await i2c_absent_test(dut, 100_000, "test_i2c_controller_absent_nack")
