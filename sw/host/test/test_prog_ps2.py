"""programs/ps2: the device side of the PS/2 keyboard protocol against the independent host model.

The chip is stepped one cycle at a time. The pad_oe bits give the open-drain CLK and DATA lines (a set bit
drives the line low). The host model (ps2_host_model.py) pulls CLK low for the inhibit and the request to
send, drives DATA for the device's clocks, and samples the device's DATA on each CLK falling edge.
Checks: the device stays idle without a request; a command is received with its ACK on the 12th clock and
answered with 0xFA; the device waits about 100 us of CLK high before a frame; a host inhibit during a
transmission aborts it and the whole frame is sent again; the CLK period.
Documented limits (not tested as features): no 0xAA after 0xFF, no 0xFE for a bad parity.
"""

import pytest

from progtest import host_module, make_chip, needs_pgsim
from ps2_host_model import CLK_BIT, DATA_BIT, Ps2Host, frame_of

PS2 = host_module("ps2")
US = 60


def _stepper(t, model):
    """Steps the chip one cycle at a time between the pads and the host model."""
    clk_low, dlvl = model.host_outputs()
    state = {"ext": None}

    def set_ext(clk_low, dlvl):
        value = (dlvl << DATA_BIT) | ((0 if clk_low else 1) << CLK_BIT) | 0x3F
        if value != state["ext"]:
            t.ext(0, value)
            state["ext"] = value

    set_ext(clk_low, dlvl)

    def run_clocks(cycles):
        for _ in range(int(cycles)):
            t.run(1)
            _uo, _uio_out, uio_oe = t.pads()
            dev_clk_low = (uio_oe >> CLK_BIT) & 1
            dev_data_low = (uio_oe >> DATA_BIT) & 1
            clk_low, dlvl = model.host_outputs()
            clk_line = 0 if (dev_clk_low or clk_low) else 1
            data_line = 0 if (dev_data_low or dlvl == 0) else 1
            model.observe(clk_line, data_line, dev_clk_low)
            clk_low, dlvl = model.host_outputs()
            set_ext(clk_low, dlvl)
    return run_clocks


def _session(model, cycles):
    t, chip = make_chip(num_sms=3, imem_depth=64)
    try:
        dev = PS2.Ps2Device(chip, run_clocks=_stepper(t, model))
        dev.run_clocks(cycles)
    finally:
        t.close()


@needs_pgsim
def test_idle_device_does_not_clock_without_request():
    model = Ps2Host(bits=None, idle_inhibit_us=100)  # CLK low for 100 us, DATA stays high
    _session(model, 30000)
    assert model.falls == []


@needs_pgsim
def test_request_to_send_command_is_acked_and_answered_0xfa():
    model = Ps2Host(bits=frame_of(0xED), rts=True)
    _session(model, 140000)
    # the device's 11 samples of the host's frame, and the 12th clock (ACK): DATA low
    assert [v for _, v in model.rises[:11]] == frame_of(0xED)
    # the ACK: DATA is driven low while CLK is low in the 12th clock (between its falling and rising edge)
    fall12, rise12 = model.falls[11][0], model.rises[11][0]
    assert any(c == 0 and fall12 <= n <= rise12 for n, c in model.data_changes)
    assert model.rises[11][1] == 1  # released at the rising edge
    # the answer: 11 falls after the ACK clock, with the 0xFA frame
    answer = [v for _, v in model.falls[12:23]]
    assert answer == frame_of(0xFA)


@needs_pgsim
def test_device_clock_is_about_12_khz():
    model = Ps2Host(bits=frame_of(0xED), rts=True)
    _session(model, 140000)
    periods = [b - a for a, b in zip(model.clk_fall_cycles[1:11], model.clk_fall_cycles[2:12])]
    assert periods and all(4950 <= p <= 5050 for p in periods), periods


@needs_pgsim
def test_inhibit_during_transmit_aborts_and_retransmits():
    model = Ps2Host(bits=frame_of(0xED), rts=True, inhibit_at=14, inhibit_us=100)
    _session(model, 200000)
    # the aborted attempt starts with the first three bits of 0xFA, then the whole frame is sent again
    assert [v for _, v in model.falls[12:15]] == frame_of(0xFA)[:3]
    assert [v for _, v in model.falls[-11:]] == frame_of(0xFA)


@needs_pgsim
def test_device_waits_50us_of_clk_high_before_a_frame():
    model = Ps2Host(bits=frame_of(0xED), rts=True)
    _session(model, 140000)
    # the ACK clock's release (the rise after the 12th falling edge) to the first answer falling edge
    gap = model.falls[12][0] - model.clk_rise_cycles[11]
    assert gap >= 50 * US, gap / float(US)


@needs_pgsim
def test_ff_command_gets_0xfa_only_documented_limit():
    model = Ps2Host(bits=frame_of(0xFF), rts=True)
    _session(model, 140000)
    assert len(model.falls) == 23  # 12 clocks of the command and 11 of one answer; no 0xAA frame
    assert [v for _, v in model.falls[12:23]] == frame_of(0xFA)


@needs_pgsim
def test_bad_parity_command_gets_0xfa_only_documented_limit():
    bad = frame_of(0xED)
    bad[9] ^= 1  # wrong parity: the device has no parity check, so it answers 0xFA (not 0xFE)
    model = Ps2Host(bits=bad, rts=True)
    _session(model, 140000)
    assert [v for _, v in model.falls[12:23]] == frame_of(0xFA)
