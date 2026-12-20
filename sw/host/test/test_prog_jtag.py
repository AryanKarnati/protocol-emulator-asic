"""programs/jtag: IEEE 1149.1 controller against an independent TAP model (tap_model.py).

The chip is stepped one sysclk cycle at a time (run 1, pads, ext): the TAP model samples the pads on
each rising TCK edge and drives TDO on each falling edge. The checks are: IDCODE, the BYPASS echo
(TDO is TDI delayed by one clock, with a 0 first), a shift longer than one transfer, the TCK period
at two clock dividers, and the TAP state after the sequences.
"""

import pytest

from progtest import host_module, make_chip, needs_pgsim
from tap_model import TapModel

JT = host_module("jtag")


def _stepper(t, tap):
    """Returns run_clocks(cycles): step the chip cycle by cycle with the TAP model on its pins."""
    def run_clocks(cycles):
        for _ in range(int(cycles)):
            t.run(1)
            _uo, uio_out, _oe = t.pads()
            tck = (uio_out >> 1) & 1
            tms = (uio_out >> 2) & 1
            tdi = (uio_out >> 3) & 1
            tdo = tap.step(tck, tms, tdi)
            t.ext(tdo & 1, 0)  # ui_in[0] is pin 16, TDO
    return run_clocks


@needs_pgsim
@pytest.mark.parametrize("clkdiv", [2.0, 12.0])
def test_read_idcode(clkdiv):
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel()
    try:
        j = JT.Jtag(chip, clkdiv=clkdiv, run_clocks=_stepper(t, tap))
        assert j.read_idcode() == tap.idcode
        assert tap.state == "RTI"
    finally:
        t.close()


@needs_pgsim
def test_bypass_echo_is_tdi_delayed_one_clock():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel()
    try:
        j = JT.Jtag(chip, clkdiv=2.0, run_clocks=_stepper(t, tap))
        j.tap_reset()
        captured = j.shift_ir(0xF, 4)
        assert captured & 0x3 == 0b01  # 1149.1: Capture-IR loads 01 into the two LSBs
        assert tap.ir == 0xF  # BYPASS
        pattern = 0b10110010
        bits = [(pattern >> k) & 1 for k in range(8)]
        got = j.shift_dr(pattern, 8)
        expect = [0] + bits[:7]  # the bypass register captures 0, then TDI one clock later
        assert got == sum(b << k for k, b in enumerate(expect))
    finally:
        t.close()


@needs_pgsim
def test_long_bypass_shift_across_transfers():
    """40 bits: one 32-clock transfer and one 8-clock transfer, no bit lost at the join."""
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel()
    try:
        j = JT.Jtag(chip, clkdiv=2.0, run_clocks=_stepper(t, tap))
        j.tap_reset()
        j.shift_ir(0xF, 4)
        value = 0x123456789
        got = j.shift_dr(value, 40)
        bits = [(value >> k) & 1 for k in range(40)]
        expect = [0] + bits[:39]
        assert got == sum(b << k for k, b in enumerate(expect))
    finally:
        t.close()


@needs_pgsim
@pytest.mark.parametrize("clkdiv", [2.0, 12.0])
def test_tck_period_is_six_ticks_times_clkdiv(clkdiv):
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel()
    try:
        j = JT.Jtag(chip, clkdiv=clkdiv, run_clocks=_stepper(t, tap))
        j.tap_reset()
        edges = tap.edges
        periods = [b - a for a, b in zip(edges, edges[1:])]
        # 6 ticks per clock, each tick is clkdiv sysclk cycles: 6 x clkdiv cycles (TCK = 60 MHz / (6 x clkdiv))
        assert periods and all(p == 6 * clkdiv for p in periods), set(periods)
    finally:
        t.close()


@needs_pgsim
def test_ir_and_dr_states_match_1149_1():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel()
    try:
        j = JT.Jtag(chip, clkdiv=2.0, run_clocks=_stepper(t, tap))
        j.tap_reset()
        assert tap.state == "RTI"
        j.shift_ir(0x1, 4)  # IDCODE
        assert tap.ir == 0x1 and tap.state == "RTI"
        assert j.shift_dr(0, 32) == tap.idcode
        assert tap.state == "RTI"
    finally:
        t.close()


def _idcode_with_tco(tco, clkdiv=2.0):
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel(tco_cycles=tco)
    try:
        j = JT.Jtag(chip, clkdiv=clkdiv, run_clocks=_stepper(t, tap))
        return j.read_idcode() == tap.idcode
    finally:
        t.close()


def margin_cycles(clkdiv):
    """The TDO margin of NOTES.md: sysclk cycles from the TCK falling edge at the pad to the instant the program's `in`
    sees the pad. The longest TDO delay the program tolerates, in the model, is this minus one (the stepper's own
    pad-to-chip cycle)."""
    return 5 * clkdiv - 4


@needs_pgsim
def test_default_rate_tolerates_real_tap_clock_to_out_and_fails_just_beyond_the_margin():
    """S2: a TAP's TDO is valid 5 to 25 ns after TCK falls, plus about 10 ns through the pads: 35 ns, 2 cycles at worst.
    At the default clkdiv 2 the margin is 5 x 2 - 4 = 6 cycles (100 ns): 65 ns of slack over the worst real TAP,
    and a TDO delay of 6 cycles passes while 7 cycles fails."""
    c = JT.DEFAULT_CLKDIV
    assert c == 2.0
    worst_real = 2  # 35 ns at 16.7 ns per cycle, rounded up
    assert margin_cycles(c) * 1e3 / 60.0 - 35.0 >= 50.0  # at least 50 ns of slack over the worst real TAP
    assert _idcode_with_tco(worst_real, c)
    inside = margin_cycles(c)  # the model's delay that just still passes
    assert _idcode_with_tco(inside, c)
    assert not _idcode_with_tco(inside + 1, c)


@needs_pgsim
def test_margin_formula_at_clkdiv_3():
    c = 3.0
    assert _idcode_with_tco(margin_cycles(c), c)
    assert not _idcode_with_tco(margin_cycles(c) + 1, c)
