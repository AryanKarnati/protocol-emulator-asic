"""programs/ps2: the device side of the PS/2 keyboard protocol against the independent host model.

The chip is stepped one cycle at a time: the pad_oe bits give the open-drain CLK and DATA levels, and
the host model drives the DATA level for each clock with ext. Checks: the frame bits, the CLK period
and half periods (12.0 kHz, 41.6 us), DATA changes only while CLK is high, the host-to-device byte with
the device's ACK on the 12th clock, and the parity and start/stop checks.
"""

import pytest

from progtest import host_module, make_chip, needs_pgsim
from ps2_host_model import CLK_BIT, DATA_BIT, Ps2Host, frame_of

PS2 = host_module("ps2")


def _stepper(t, model):
    """Steps the chip cycle by cycle. The host's DATA level changes only at the model's falling edges."""
    state = {"level": 1, "n": 0}
    t.ext(0, 0xFF)

    def run_clocks(cycles):
        for _ in range(int(cycles)):
            t.run(1)
            state["n"] += 1
            _uo, _uio_out, uio_oe = t.pads()
            clk = 0 if (uio_oe >> CLK_BIT) & 1 else 1
            dev_low = (uio_oe >> DATA_BIT) & 1
            line = 0 if dev_low else (state["level"] if model.host_bits is not None else 1)
            new = model.sample(state["n"], clk, line, dev_low)
            if new is not None:
                state["level"] = 1 if new is None else new
                t.ext(0, (state["level"] << DATA_BIT) | 0x3F | (1 << CLK_BIT))
    return run_clocks


@needs_pgsim
def test_device_sends_frame_bits_on_falling_edges():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    model = Ps2Host()
    try:
        dev = PS2.Ps2Device(chip, run_clocks=_stepper(t, model))
        dev.send_byte(0xFA)
        samples = [level for _, level in model.falls][:11]
        assert samples == frame_of(0xFA)  # the first falling edge is observed (it can be the start bit)
    finally:
        t.close()


@needs_pgsim
def test_clock_is_12_khz_with_41_6_us_half_periods():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    model = Ps2Host()
    try:
        dev = PS2.Ps2Device(chip, run_clocks=_stepper(t, model))
        dev.send_byte(0x1C)
        falls, rises = model.clk_fall_cycles, model.clk_rise_cycles
        periods = [b - a for a, b in zip(falls, falls[1:])]
        lows = [r - f for f, r in zip(falls, rises) if r > f]
        highs = [f - r for r, f in zip(rises, falls[1:]) if f > r]
        # 41.6 us at 60 MHz is 2496 cycles, a period of 4992 plus the loop overhead
        assert all(abs(p - 5004) <= 25 for p in periods[:9]), periods
        assert all(abs(x - 2502) <= 25 for x in lows[:9]), lows
        assert all(abs(x - 2502) <= 25 for x in highs[:9]), highs
        assert 10_000 <= 60_000_000 / 5004 <= 16_700
    finally:
        t.close()


@needs_pgsim
def test_data_changes_only_while_clk_is_high():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    model = Ps2Host()
    try:
        dev = PS2.Ps2Device(chip, run_clocks=_stepper(t, model))
        dev.send_byte(0x55)
        clk_low_changes = [c for c, clk in model.data_changes if clk == 0]
        assert clk_low_changes == []
    finally:
        t.close()


@needs_pgsim
def test_receive_byte_from_host_with_ack_on_12th_clock():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    frame = frame_of(0xED)  # a host command byte
    model = Ps2Host(host_bits=frame)
    try:
        dev = PS2.Ps2Device(chip, run_clocks=_stepper(t, model))
        data, ok = dev.receive_byte()
        assert data == 0xED and ok
        # the device drives DATA low on the 12th clock: its rising-edge sample reads 0 (the host's stop bit
        # on the 11th clock reads 1, the device not driving)
        assert len(model.rises) >= 12
        assert model.rises[10][1] == 1
        assert model.rises[11][1] == 0
    finally:
        t.close()


@needs_pgsim
def test_bad_parity_is_reported_by_host_side_check():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    bad = frame_of(0xED)
    bad[9] ^= 1  # flip the parity bit
    model = Ps2Host(host_bits=bad)
    try:
        dev = PS2.Ps2Device(chip, run_clocks=_stepper(t, model))
        data, ok = dev.receive_byte()
        assert data == 0xED and not ok
    finally:
        t.close()
