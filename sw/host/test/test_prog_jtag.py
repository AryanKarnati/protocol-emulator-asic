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
def test_tck_period_is_four_ticks_times_clkdiv(clkdiv):
    t, chip = make_chip(num_sms=3, imem_depth=64)
    tap = TapModel()
    try:
        j = JT.Jtag(chip, clkdiv=clkdiv, run_clocks=_stepper(t, tap))
        j.tap_reset()
        edges = tap.edges
        periods = [b - a for a, b in zip(edges, edges[1:])]
        # 4 ticks per clock, each tick is clkdiv sysclk cycles: 4 x clkdiv cycles (TCK = 60 MHz / (4 x clkdiv))
        assert periods and all(p == 4 * clkdiv for p in periods), set(periods)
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
