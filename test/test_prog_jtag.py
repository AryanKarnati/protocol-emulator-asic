# SPDX-License-Identifier: Apache-2.0
#
# End-to-end JTAG tests: the jtag program (programs/jtag) on TCK = pin 1, TMS = pin 2, TDI = pin 3
# (uio[1..3]) and TDO = pin 16 (ui_in[0]) of src/polyglot.v, against a TAP model (bus_models.JtagTap,
# IEEE 1149.1 TAP with a 4-bit IR, IDCODE and BYPASS). The model samples TMS and TDI at each TCK
# rising edge and changes TDO at each TCK falling edge. The model changes ext_ui[0] (TDO) only at
# falling clk edges (ruling 14).
#
# The shifts are the program's TX words (16 clocks per word, TMS in bit 2j and TDI in bit 2j+1, a
# header of clocks - 1), as the program's NOTES.md describes. The sequences are the TAP's: the
# TMS path for each state change, from the state table. Expected values come from the TAP model,
# not from the program or its host.py.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

import bus_models as bm
from prog_load import install
from proto_common import ExtBit, enable, force, pull_rx, push_tx, start
from test import GATES, GL_SUBSET  # noqa: F401

MAX_CLOCKS = 32


def jtag_test(fn):
    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=60_000_000,
        timeout_unit="ns",
    )(fn)


def _bit(sig, i):
    try:
        return (int(sig.value) >> i) & 1
    except ValueError:  # X before reset
        return 0


class JtagBus:
    """The TAP on the pins. Samples TCK, TMS and TDI from the chip's pads (uio_out, the chip drives
    them), steps the TAP at each TCK rising edge, and drives TDO after each TCK falling edge. TDO
    changes tdo_delay clk cycles after the TAP's new value (the clock-to-out delay plus pad delay);
    the change is applied at a falling clk edge (ruling 14)."""

    def __init__(self, dut, tap, tdo_delay=0):
        self.dut = dut
        self.tap = tap
        self.tdo_delay = tdo_delay
        self.pending = []  # (clk count when applied, value)
        self.n = 0
        self.prev_tck = 0
        self.rises = []  # clk cycle of each TCK rising edge
        self.stop = False

    async def run(self):
        d = self.dut
        while not self.stop:
            await FallingEdge(d.clk)
            self.n += 1
            tck = _bit(d.uio_out, 1)
            if not self.prev_tck and tck:
                self.rises.append(self.n)
                self.tap.tck_rise(_bit(d.uio_out, 2), _bit(d.uio_out, 3))
            if self.prev_tck and not tck:
                self.pending.append((self.n + self.tdo_delay, self.tap.tdo()))
            self.prev_tck = tck
            while self.pending and self.pending[0][0] <= self.n:
                _, v = self.pending.pop(0)
                pad = ExtBit(d, "ext_ui", 0)
                if pad.value != v:
                    pad.value = v


def tap_words(tms, tdi):
    """The TX words for a transfer of up to 32 clocks: a 16-clock word has TMS in bit 2j and TDI in
    bit 2j+1 for clock j."""
    words = []
    for base in range(0, len(tms), 16):
        w = 0
        for j in range(16):
            k = base + j
            if k >= len(tms):
                break
            w |= (tms[k] & 1) << (2 * j)
            w |= (tdi[k] & 1) << (2 * j + 1)
        words.append(w)
    return words


async def rx_word(dut, link):
    for _ in range(400):
        v = await pull_rx(link, 0)
        if v is not None:
            return v
        await ClockCycles(dut.clk, 8)
    raise AssertionError("no TDO word from the program")


async def xfer(dut, link, tms, tdi):
    """One transfer (at most 32 clocks) with the state machine disabled while its words are pushed,
    as the host does. Returns the TDO bit of each clock."""
    n = len(tms)
    assert n <= MAX_CLOCKS
    await enable(link, 0)
    await push_tx(link, 0, n - 1)
    for w in tap_words(tms, tdi):
        await push_tx(link, 0, w)
    await enable(link, 1)
    v = await rx_word(dut, link)
    return [(v >> (32 - n + k)) & 1 for k in range(n)]


async def clocks(dut, link, tms, tdi):
    out = []
    for i in range(0, len(tms), MAX_CLOCKS):
        out += await xfer(dut, link, tms[i:i + MAX_CLOCKS], tdi[i:i + MAX_CLOCKS])
    return out


async def tap_reset(dut, link):
    await clocks(dut, link, [1, 1, 1, 1, 1, 0], [0] * 6)


async def shift_ir(dut, link, value, n):
    """From Run-Test/Idle: TMS 1,1,0,0 (to Shift-IR), n clocks (TMS 1 on the last), then 1,0 (to
    Run-Test/Idle). Returns the n bits captured out of the IR, as an integer."""
    bits = [(value >> k) & 1 for k in range(n)]
    tms = [1, 1, 0, 0] + [0] * (n - 1) + [1] + [1, 0]
    tdi = [0, 0, 0, 0] + bits + [0, 0]
    tdo = await clocks(dut, link, tms, tdi)
    return sum(b << k for k, b in enumerate(tdo[4:4 + n]))


async def shift_dr(dut, link, value, n):
    """From Run-Test/Idle: TMS 1,0,0 (to Shift-DR), n clocks, then 1,0. Returns the captured bits."""
    bits = [(value >> k) & 1 for k in range(n)]
    tms = [1, 0, 0] + [0] * (n - 1) + [1] + [1, 0]
    tdi = [0, 0, 0] + bits + [0, 0]
    tdo = await clocks(dut, link, tms, tdi)
    return sum(b << k for k, b in enumerate(tdo[3:3 + n]))


async def jtag_up(dut, clkdiv=None, tdo_delay=0):
    link = await start(dut)
    await install(link, 0, "jtag", clkdiv=clkdiv)
    # The host sets TCK, TMS and TDI (pins 1 to 3) as outputs at init (programs/jtag/host.py): SET
    # pindirs 7 with SET base 1, the forced instruction 0xE087 (the trace's --init-instr).
    await enable(link, 1)
    await force(link, 0, 0xE087)
    tap = bm.JtagTap()
    bus = JtagBus(dut, tap, tdo_delay=tdo_delay)
    cocotb.start_soon(bus.run())
    await ClockCycles(dut.clk, 200)
    return link, bus


@jtag_test
async def test_jtag_idcode_read(dut):
    """Test-Logic-Reset, then the default DR (IDCODE): 0x11234157 (version 1, part 0x1234, manufacturer
    0x0AB, LSB 1)."""
    link, bus = await jtag_up(dut)
    try:
        await tap_reset(dut, link)
        got = await shift_dr(dut, link, 0, 32)
        assert got == bm.JtagTap.IDCODE, f"IDCODE {got:08x}, want {bm.JtagTap.IDCODE:08x}"
    finally:
        bus.stop = True


@jtag_test
async def test_jtag_tap_reset_restores_idcode(dut):
    """BYPASS is selected by IR (4 ones); five TMS-high clocks then reach Test-Logic-Reset, which
    selects IDCODE again. A 32-bit DR shift after the reset returns IDCODE, not a 1-bit BYPASS."""
    link, bus = await jtag_up(dut)
    try:
        await tap_reset(dut, link)
        cap = await shift_ir(dut, link, bm.JtagTap.IR_BYPASS, 4)
        assert cap == 0b0001, f"IR capture {cap:04b}, want 0001 (LSBs 01)"
        await shift_dr(dut, link, 0, 8)  # the register is the 1-bit BYPASS here
        await tap_reset(dut, link)
        got = await shift_dr(dut, link, 0, 32)
        assert got == bm.JtagTap.IDCODE, f"after TLR: {got:08x}"
    finally:
        bus.stop = True


@jtag_test
async def test_jtag_ir_scan(dut):
    """IR scan: the capture is 0001 (LSBs 01) each time. The shifted IR takes effect at Update-IR:
    after BYPASS, a DR shift is one bit long (the DR tests below check the length)."""
    link, bus = await jtag_up(dut)
    try:
        await tap_reset(dut, link)
        assert await shift_ir(dut, link, bm.JtagTap.IR_BYPASS, 4) == 0b0001
        assert await shift_ir(dut, link, bm.JtagTap.IR_IDCODE, 4) == 0b0001
        assert bus.tap.ir == bm.JtagTap.IR_IDCODE, f"IR {bus.tap.ir:04b} after IDCODE scan"
        assert await shift_ir(dut, link, bm.JtagTap.IR_BYPASS, 4) == 0b0001
        assert bus.tap.ir == bm.JtagTap.IR_BYPASS, f"IR {bus.tap.ir:04b} after BYPASS scan"
    finally:
        bus.stop = True


@jtag_test
async def test_jtag_bypass_delays_by_one_clock(dut):
    """BYPASS: TDO is TDI delayed one clock, with a 0 first. An 8-bit and a 40-bit shift (the 40
    crosses a transfer boundary) both come back delayed."""
    link, bus = await jtag_up(dut)
    try:
        await tap_reset(dut, link)
        await shift_ir(dut, link, bm.JtagTap.IR_BYPASS, 4)
        pat8 = 0b10110010
        got = await shift_dr(dut, link, pat8, 8)
        assert got == (pat8 << 1) & 0xFF, f"BYPASS 8 bits: {got:08b}"
        pat40 = 0xA55AC33C96
        got = await shift_dr(dut, link, pat40, 40)
        assert got == (pat40 << 1) & ((1 << 40) - 1), f"BYPASS 40 bits: {got:010x}"
    finally:
        bus.stop = True


@jtag_test
async def test_jtag_tck_period_at_clkdiv_2_and_12(dut):
    """TCK is 60 MHz / (6 x clkdiv) (programs/jtag b7-nd2): a period of 6 x clkdiv clk cycles. At clkdiv
    2 the period is 12 cycles (5 MHz); at clkdiv 12, 72 cycles (0.83 MHz). IDCODE is read exactly at
    both."""
    link, bus = await jtag_up(dut, clkdiv=2)
    try:
        await tap_reset(dut, link)
        assert await shift_dr(dut, link, 0, 32) == bm.JtagTap.IDCODE
        # the gaps between transfers (the state machine is off while the host pushes) are longer;
        # the period is the shortest gap, and it must be the most common one
        diffs = [b - a for a, b in zip(bus.rises, bus.rises[1:])]
        assert min(diffs) == 12 and diffs.count(12) >= 30, f"clkdiv 2 TCK spacing {sorted(set(diffs))}"
        await enable(link, 0)
        await install(link, 0, "jtag", clkdiv=12)
        bus.rises.clear()
        await enable(link, 1)
        await tap_reset(dut, link)
        assert await shift_dr(dut, link, 0, 32) == bm.JtagTap.IDCODE, "IDCODE at clkdiv 12"
        diffs = [b - a for a, b in zip(bus.rises, bus.rises[1:])]
        assert min(diffs) == 72 and diffs.count(72) >= 30, f"clkdiv 12 TCK spacing {sorted(set(diffs))}"
    finally:
        bus.stop = True


@jtag_test
async def test_jtag_tdo_clock_to_out_delay_at_default_clock(dut):
    """The program default clock (clkdiv 2, TCK 5 MHz, half period 6 clk cycles; TDO margin 5 x clkdiv - 4 = 6). A TAP whose TDO
    changes 5 to 25 ns after TCK falls, plus about 10 ns of pad delay (15 to 35 ns), must still be
    read correctly: 1 clk cycle (17 ns) and 2 cycles (33 ns). IDCODE and a BYPASS shift are exact."""
    for delay in (1, 2):
        link, bus = await jtag_up(dut, tdo_delay=delay)
        try:
            await tap_reset(dut, link)
            got = await shift_dr(dut, link, 0, 32)
            assert got == bm.JtagTap.IDCODE, f"delay {delay}: IDCODE {got:08x}"
            await shift_ir(dut, link, bm.JtagTap.IR_BYPASS, 4)
            pat = 0b10110010
            got = await shift_dr(dut, link, pat, 8)
            assert got == (pat << 1) & 0xFF, f"delay {delay}: BYPASS {got:08b}"
        finally:
            bus.stop = True


@jtag_test
async def test_jtag_dr_pause_and_exit2_keep_the_shift(dut):
    """Chip-level: the DR shift goes through Exit1-DR, Pause-DR and Exit2-DR and continues. From
    Run-Test/Idle (IDCODE selected): Select-DR, Capture-DR, Shift-DR (10 shifting clocks, the last with
    TMS 1 to Exit1-DR), Pause-DR (TMS 0, then 5 clocks of TMS 0 that do not shift), Exit2-DR (TMS 1),
    back to Shift-DR (TMS 0), 22 shifting clocks (the last with TMS 1), Update-DR (TMS 1), Run-Test/Idle
    (TMS 0). The 32 TDO bits of the shifting clocks are IDCODE bit 0 to bit 31, with no gap across the
    pause. The TAP model's state is checked at the end (the model is IEEE 1149.1's table)."""
    link, bus = await jtag_up(dut)
    try:
        await tap_reset(dut, link)
        tms = [1, 0, 0]                 # RTI -> Select-DR -> Capture-DR -> Shift-DR
        tms += [0] * 9 + [1]            # 10 shifting clocks; last TMS 1 -> Exit1-DR
        tms += [0]                      # Exit1-DR -> Pause-DR (no shift)
        tms += [0] * 5                  # Pause-DR, no shift
        tms += [1]                      # Pause-DR -> Exit2-DR (no shift)
        tms += [0]                      # Exit2-DR -> Shift-DR (no shift)
        tms += [0] * 21 + [1]           # 22 shifting clocks; last TMS 1 -> Exit1-DR
        tms += [1, 0]                   # Exit1-DR -> Update-DR -> Run-Test/Idle
        tdi = [0] * len(tms)
        tdo = await clocks(dut, link, tms, tdi)
        shift_bits = tdo[3:13] + tdo[21:43]
        got = sum(b << k for k, b in enumerate(shift_bits))
        assert got == bm.JtagTap.IDCODE, f"DR across Pause-DR/Exit2-DR {got:08x}, want {bm.JtagTap.IDCODE:08x}"
        assert bus.tap.state == "RTI", f"TAP model state {bus.tap.state} after the sequence"
    finally:
        bus.stop = True


@jtag_test
async def test_jtag_exit2_dr_tms0_returns_to_shift_and_tms1_updates(dut):
    """Exit2-DR with TMS 1 goes to Update-DR, and the next TMS 0 goes to Run-Test/Idle (the TAP model's state
    is checked). A fresh DR shift from there captures IDCODE again."""
    link, bus = await jtag_up(dut)
    try:
        await tap_reset(dut, link)
        tms = [1, 0, 0] + [0] * 3 + [1]   # into Shift-DR, 4 shifting clocks, to Exit1-DR
        tms += [0, 1]                     # Exit1 -> Pause-DR -> Exit2-DR (Pause-DR, then TMS 1)
        tms += [1, 0]                     # Exit2-DR -> Update-DR -> Run-Test/Idle
        await clocks(dut, link, tms, [0] * len(tms))
        assert bus.tap.state == "RTI", f"TAP model state {bus.tap.state} after Exit2-DR TMS 1 and TMS 0"
        again = await shift_dr(dut, link, 0, 32)
        assert again == bm.JtagTap.IDCODE, f"fresh DR shift {again:08x} after Update-DR"
    finally:
        bus.stop = True
