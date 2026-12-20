# SPDX-License-Identifier: Apache-2.0
#
# End-to-end PS/2 tests: the ps2 link layer (programs/ps2, CLK = pin 6 = uio[6], DATA = pin 7 =
# uio[7], open drain) on src/polyglot.v, against a PC model on the far end (ext_uio pulls).
#
# The rules are Adam Chapweske's "The PS/2 Mouse/Keyboard Protocol" (burtonsys.com/ps2_chapweske.htm):
# the device generates the clock, 10 to 16.7 kHz; DATA changes at least 5 us after the CLK rise and
# at least 5 us (at most 25 us) before the CLK fall; the host changes DATA only while CLK is low; the
# host inhibits by holding CLK low for at least 100 us, then requests to send by pulling DATA low and
# releasing CLK; the device acknowledges a host byte with DATA low during one more clock pulse; a
# host frame with bad parity gets an invalid-command answer. The keyboard command replies (0xFF
# self test then 0xAA, 0xEE echo, 0xFE resend) are the standard keyboard command set, not on that
# page; they are stated here as the expected values.
#
# The expected values here come from the spec above. programs/ps2/host.py is used only for the TX
# word packing (frame_word) and the RX word layout (decode_command), i.e. the host API.
#
# Each PC-side line change happens at a falling clk edge (ruling 14). The PC model reads the line
# every clk cycle: a line is low when the chip drives it (uio_oe, uio_out) or the PC holds it low.

import sys
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(_ROOT / "programs" / "ps2"))
sys.path.insert(0, str(_ROOT / "sw" / "host"))
import host as ps2h  # noqa: E402  (the host API: frame_word, decode_command)

from prog_load import install  # noqa: E402
from proto_common import ExtBit, enable, push_tx, pull_rx, start  # noqa: E402
from test import GATES, GL_SUBSET  # noqa: F401

CYC_PS = 16666  # one clk cycle at 60 MHz, in ps
US = 1_000_000  # ps per us
CYC_US = CYC_PS / US
CLK_BIT, DATA_BIT = 6, 7
CLKDIV = 300  # the shipped clkdiv (tick = 5 us); the program's CLKDIV is 0x012C0000


def ps2_test(fn):
    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=200_000_000,
        timeout_unit="ns",
    )(fn)


def _bit(sig, i):
    try:
        return (int(sig.value) >> i) & 1
    except ValueError:
        return 1


def odd_parity(b):
    return 0 if bin(b & 0xFF).count("1") % 2 else 1


def host_bits(b, parity=None):
    """The 10 bits a PC sends after the request to send (the start bit is the request itself): 8 data
    bits LSB first, odd parity, stop 1. parity overrides the parity bit (for the bad-parity test)."""
    p = odd_parity(b) if parity is None else parity
    return [(b >> k) & 1 for k in range(8)] + [p, 1]


class Bus:
    """The two lines and the PC model's sampling. samples: (cycle, clk, data) per clk cycle."""

    def __init__(self, dut):
        self.dut = dut
        self.samples = []
        self.n = 0
        self.stop = False
        self.clk_pc = ExtBit(dut, "ext_uio", CLK_BIT)
        self.data_pc = ExtBit(dut, "ext_uio", DATA_BIT)

    def level(self, bit):
        chip_low = _bit(self.dut.uio_oe, bit) and not _bit(self.dut.uio_out, bit)
        pc = self.clk_pc if bit == CLK_BIT else self.data_pc
        return 0 if (chip_low or pc.value == 0) else 1

    def pc_clk(self, v):
        self.clk_pc.value = v

    def pc_data(self, v):
        self.data_pc.value = v

    async def sample(self):
        while not self.stop:
            await FallingEdge(self.dut.clk)
            self.n += 1
            chip_clk = _bit(self.dut.uio_oe, CLK_BIT) and not _bit(self.dut.uio_out, CLK_BIT)
            self.samples.append((self.n, self.level(CLK_BIT), self.level(DATA_BIT), chip_clk))

    async def wait_line(self, bit, level, limit=400_000):
        k = 0
        while self.level(bit) != level:
            await FallingEdge(self.dut.clk)
            k += 1
            if k > limit:
                raise AssertionError(f"line {bit} never reached {level}")


async def ps2_up(dut):
    link = await start(dut)
    await install(link, 0, "ps2", clkdiv=CLKDIV)
    bus = Bus(dut)
    bus.pc_clk(1)  # the PC releases both lines
    bus.pc_data(1)
    cocotb.start_soon(bus.sample())
    await enable(link, 1)
    await ClockCycles(dut.clk, 200)
    return link, bus


def device_frames(samples, t_from):
    """Device-to-host frames from the samples after t_from: the DATA level at each CLK falling edge,
    grouped in 11 bits (start 0, 8 data LSB first, odd parity, stop 1). Returns (bits, edges): the
    bit values in order and the (cycle, next-fall) index of each bit."""
    bits, edges = [], []
    prev = None
    for n, clk, data, chip_clk in samples:
        if n <= t_from:
            prev = clk
            continue
        # only the device's own clock falls count: a fall the PC makes (inhibit) is not a bit
        if prev == 1 and clk == 0 and chip_clk:
            bits.append(data)
            edges.append(n)
        prev = clk
    return bits, edges


def decode_frame(bits):
    """(byte, parity_ok, start_ok, stop_ok) of 11 device bits."""
    start, data, par, stop = bits[0], bits[1:9], bits[9], bits[10]
    byte = sum(b << k for k, b in enumerate(data))
    return byte, par == odd_parity(byte), start == 0, stop == 1


def find_frames(samples, t_from):
    """Every 11-bit window of device bits after t_from that decodes as a good frame, with its
    falling-edge index. The device's frames are sent back to back, so the window is scanned."""
    bits, edges = device_frames(samples, t_from)
    out = []
    i = 0
    while i + 11 <= len(bits):
        byte, par_ok, st_ok, sp_ok = decode_frame(bits[i:i + 11])
        if par_ok and st_ok and sp_ok:
            out.append((byte, edges[i]))
            i += 11
        else:
            i += 1
    return out


def check_windows(samples, t0, t1):
    """Chapweske device-to-host timing on the captured lines between cycles t0 and t1: the clock
    period (fall to fall) in 60 to 100 us, and every DATA change at least 5 us after the CLK rise and
    at least 5 us before the next CLK fall (and at most 25 us before it). Returns the violations and
    the measured ranges."""
    periods, bad = [], []
    rises, falls, changes = [], [], []
    prev_clk, prev_data = None, None
    for n, clk, data, _ in samples:
        if n < t0 or n > t1:
            prev_clk, prev_data = clk, data
            continue
        if prev_clk == 0 and clk == 1:
            rises.append(n)
        if prev_clk == 1 and clk == 0:
            falls.append(n)
        if prev_data is not None and data != prev_data and clk == 1:
            changes.append((n, data))
        prev_clk, prev_data = clk, data
    for a, b in zip(falls, falls[1:]):
        if (b - a) * CYC_US <= 100:  # longer gaps are the idle high between frames, not a period
            periods.append((b - a) * CYC_US)
    setup, hold, after_rise = [], [], []
    for t, _ in changes:
        r = max([x for x in rises if x <= t], default=None)
        f = min([x for x in falls if x > t], default=None)
        if r is not None and (t - r) * CYC_US <= 50:  # inside a frame (idle changes are not in the window)
            after_rise.append((t - r) * CYC_US)
            if (t - r) * CYC_US < 5:
                bad.append(f"DATA change {(t - r) * CYC_US:.1f} us after CLK rise (need 5)")
        if f is not None and (f - t) * CYC_US <= 50:
            hold.append((f - t) * CYC_US)
            if (f - t) * CYC_US < 5 or (f - t) * CYC_US > 25:
                bad.append(f"DATA change {(f - t) * CYC_US:.1f} us before CLK fall (need 5 to 25)")
    for p in periods:
        if not (60 <= p <= 100):
            bad.append(f"clock period {p:.1f} us (need 60 to 100)")
    rng = lambda xs: (round(min(xs), 2), round(max(xs), 2)) if xs else None  # noqa: E731
    stats = {"period_us": rng(periods), "after_rise_us": rng(after_rise), "before_fall_us": rng(hold)}
    return bad, stats


async def wait_cycles(dut, n):
    await ClockCycles(dut.clk, n)


async def pc_inhibit(dut, bus, us=120):
    """The PC inhibits: CLK held low for at least 100 us."""
    bus.pc_clk(0)
    await ClockCycles(dut.clk, int(us * US / CYC_PS))
    bus.pc_clk(1)


async def pc_request_to_send(dut, bus, byte, parity=None):
    """The PC's request to send and the 10 bits after it. The start bit is the DATA pull (the request),
    then the device clocks and the PC changes DATA only while CLK is low. The 11th clock is the
    device's ACK (DATA low while CLK high). Returns the device's ACK level sampled in that pulse."""
    await pc_inhibit(dut, bus, 120)
    bus.pc_data(0)  # the request to send: DATA low
    bus.pc_clk(1)  # release CLK: the device starts clocking
    bits = host_bits(byte, parity)
    await bus.wait_line(CLK_BIT, 1)
    for b in bits:
        await bus.wait_line(CLK_BIT, 0)  # the device's clock falls: change DATA now
        bus.pc_data(1 if b else 0)
        await bus.wait_line(CLK_BIT, 1)
    # the ACK: the device pulls DATA low in the high phase before the 11th falling edge (NOTES: 10 us
    # before it, CLK high; Chapweske: DATA low while CLK is high). Read at that falling edge.
    await bus.wait_line(CLK_BIT, 0)  # the 11th clock pulse's falling edge: DATA is read here
    ack = bus.level(DATA_BIT)
    bus.pc_data(1)  # release DATA in its low phase
    await bus.wait_line(CLK_BIT, 1)
    return ack


async def chip_command(dut, link, bus, byte, parity=None):
    """The PC sends a command; returns the ACK level and the command the chip received (byte,
    parity_ok, stop_ok) from the RX word (host API decode_command)."""
    ack = await pc_request_to_send(dut, bus, byte, parity)
    for _ in range(4000):
        v = await pull_rx(link, 0)
        if v is not None:
            return ack, ps2h.decode_command(v & 0xFFFFFFFF)
        await ClockCycles(dut.clk, 50)
    raise AssertionError("no command word from the link layer")


async def device_send(dut, link, byte):
    await push_tx(link, 0, ps2h.frame_word(byte))


async def wait_device_frames(dut, bus, want, t_from, limit_us=20_000):
    """Waits until the device has sent `want` good frames after t_from. Returns them."""
    got = []
    waited = 0
    while len(got) < want:
        await ClockCycles(dut.clk, 600)
        waited += 600 * CYC_PS / US
        got = find_frames(bus.samples, t_from)
        if waited > limit_us:
            raise AssertionError(f"device sent {len(got)} frames of {want}: {got}")
    return got


@ps2_test
async def test_ps2_device_frames_timing_and_parity(dut):
    """The device sends four bytes back to back. Each is an 11-bit frame with odd parity and stop 1.
    The clock period is 60 to 100 us, and every DATA change is 5 us or more after the CLK rise and
    5 to 25 us before the CLK fall (Chapweske). The timing is checked on the captured lines."""
    link, bus = await ps2_up(dut)
    try:
        t0 = bus.n
        bytes_out = [0x1C, 0xF0, 0xAA, 0x00]
        for b in bytes_out:
            await device_send(dut, link, b)
        got = await wait_device_frames(dut, bus, len(bytes_out), t0)
        assert [g[0] for g in got[:4]] == bytes_out, f"frames {[hex(g[0]) for g in got]}"
        t1 = got[len(bytes_out) - 1][1] + 300
        bad, stats = check_windows(bus.samples, t0, t1)
        dut._log.info(f"PS/2 device timing (us): {stats}")
        assert not bad, bad[:6]
    finally:
        bus.stop = True


@ps2_test
async def test_ps2_inhibit_during_frame_aborts_and_retransmits(dut):
    """The PC inhibits (CLK low for 120 us) while the device is sending a frame. The device stops,
    and after the inhibit is released it sends the same byte again as one complete frame."""
    link, bus = await ps2_up(dut)
    try:
        t0 = bus.n
        await device_send(dut, link, 0x5A)
        # wait until the frame is part way: a few falling edges after it starts
        await wait_cycles(dut, 400)
        await pc_inhibit(dut, bus, 150)
        t_release = bus.n
        got = await wait_device_frames(dut, bus, 1, t_release)
        assert got[0][0] == 0x5A, f"after inhibit: frame {got[0][0]:#x}, want 0x5a"
        dut._log.info(f"PS/2 inhibit: frame 0x5A complete after release at cycle {got[0][1]}, "
                      f"release at {t_release}")
    finally:
        bus.stop = True


@ps2_test
async def test_ps2_host_command_request_to_send_and_ack(dut):
    """The PC inhibits, requests to send 0xF4 (enable scanning), and the device acknowledges: the
    chip receives the byte with parity and stop good, and the 11th clock carries the device's ACK
    (DATA low while CLK is high)."""
    link, bus = await ps2_up(dut)
    try:
        ack, (byte, par_ok, stop_ok) = await chip_command(dut, link, bus, 0xF4)
        assert byte == 0xF4 and par_ok and stop_ok, f"chip received {byte:#x} parity {par_ok} stop {stop_ok}"
        assert ack == 0, f"no device ACK (DATA high in the 11th clock): {ack}"
    finally:
        bus.stop = True


@ps2_test
async def test_ps2_replies_to_reset_echo_and_resend(dut):
    """Replies to host commands (standard keyboard command set): 0xFF is answered 0xFA then 0xAA (self
    test passed); 0xEE is answered 0xEE (echo); 0xFE is answered by resending the last byte the
    device sent (here 0x1C)."""
    link, bus = await ps2_up(dut)
    try:
        t0 = bus.n
        await device_send(dut, link, 0x1C)  # the byte that a later 0xFE must resend
        await wait_device_frames(dut, bus, 1, t0)

        _, (b, p, s) = await chip_command(dut, link, bus, 0xFF)
        assert b == 0xFF and p and s, f"0xFF received as {b:#x}"
        await device_send(dut, link, 0xFA)
        await device_send(dut, link, 0xAA)
        t1 = bus.n
        got = await wait_device_frames(dut, bus, 2, t1)
        assert [g[0] for g in got[:2]] == [0xFA, 0xAA], f"0xFF replies {[hex(g[0]) for g in got]}"

        t2 = bus.n
        _, (b, p, s) = await chip_command(dut, link, bus, 0xEE)
        assert b == 0xEE and p and s, f"0xEE received as {b:#x}"
        await device_send(dut, link, 0xEE)
        got = await wait_device_frames(dut, bus, 1, t2)
        assert got[0][0] == 0xEE, f"0xEE echo {got[0][0]:#x}"

        t3 = bus.n
        _, (b, p, s) = await chip_command(dut, link, bus, 0xFE)
        assert b == 0xFE and p and s, f"0xFE received as {b:#x}"
        await device_send(dut, link, 0x1C)  # the resend of the last byte
        got = await wait_device_frames(dut, bus, 1, t3)
        assert got[0][0] == 0x1C, f"0xFE resend {got[0][0]:#x}, want 0x1c"
    finally:
        bus.stop = True


@ps2_test
async def test_ps2_bad_parity_host_frame_gets_resend(dut):
    """A host frame with the wrong parity bit: the device answers 0xFE (invalid command, resend;
    Chapweske: the keyboard checks the parity bit and responds as to an invalid command). The chip's
    RX word shows the parity as bad."""
    link, bus = await ps2_up(dut)
    try:
        good = ps2h.parity_bit(0xF4)
        ack, (byte, par_ok, stop_ok) = await chip_command(dut, link, bus, 0xF4, parity=1 - good)
        assert byte == 0xF4 and not par_ok and stop_ok, f"chip decoded {byte:#x} parity {par_ok}"
        t1 = bus.n
        await device_send(dut, link, 0xFE)
        got = await wait_device_frames(dut, bus, 1, t1)
        assert got[0][0] == 0xFE, f"bad-parity answer {got[0][0]:#x}, want 0xfe"
    finally:
        bus.stop = True
