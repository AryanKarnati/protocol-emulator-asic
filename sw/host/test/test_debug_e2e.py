"""HALT, STEP, step_instruction, resume and PAD_INV on the whole-chip model (pgsim chip-serve).

These need HWCFG version 2 (DBG_CTRL and PAD_INV in chip-serve). Until the Model lane adds them, each
test skips with the reason "waiting for the Model lane". The expected values come from engine.md 10
and chip.md 8.1 and 9.2.

The program is `set pins, 1 [2]; set pins, 0` on pad 8: one instruction with delay 2 (three ticks)
and one with no delay (one tick). The SM is halted before it is enabled, so every tick is a STEP.
"""

import pytest

import polyglot as pg
from progtest import make_chip, needs_pgsim, needs_v2

pytestmark = needs_pgsim

SET_PIN_HIGH_DELAY2 = 0xE001 | (2 << 8)  # set pins, 1 [2]
SET_PIN_LOW = 0xE000  # set pins, 0
PIN = 8  # uo_out[0]


@pytest.fixture
def chip_v2():
    t, chip = make_chip()
    try:
        needs_v2(chip)
        yield t, chip
    finally:
        t.close()


def halted_sm(chip):
    """The SM with the pin program, halted, then enabled: it takes no ticks until it is stepped.

    Returns (sm, offset). The program goes at the highest free offset (pico-sdk find_offset_for_program),
    so the SM's PC is the program's relative PC plus that offset.
    """
    prog = pg.Program([SET_PIN_HIGH_DELAY2, SET_PIN_LOW], name="pin_toggle", wrap=1, wrap_target=0)
    loaded = chip.load(prog)
    sm = chip.sm(0)
    sm.init(loaded, freq=60000000, set_base=PIN, set_count=1)  # divider 1: one tick per sysclk
    sm.halt()
    sm.active(1)
    return sm, loaded.offset


def pad8(t):
    uo, _, _ = t.pads()
    return uo & 1


def pc(sm, off):
    """The PC relative to the program's first instruction."""
    return (sm.regs()["addr"] - off) & 0x1F


def test_halt_freezes_the_sm(chip_v2):
    t, chip = chip_v2
    sm, off = halted_sm(chip)
    t.run(50)
    assert pc(sm, off) == 0 and pad8(t) == 0  # no tick has happened
    t.run(500)
    assert pc(sm, off) == 0 and pad8(t) == 0  # the divider runs on, but a halted SM takes no ticks


def test_step_is_one_tick(chip_v2):
    t, chip = chip_v2
    sm, off = halted_sm(chip)
    t.run(3)
    sm.step(1)  # tick 1: the attempt at set pins, 1 [2] executes; the delay of 2 starts
    assert pad8(t) == 1 and pc(sm, off) == 1
    sm.step(1)  # delay tick 1 of 2: nothing executes
    assert pc(sm, off) == 1
    sm.step(1)  # delay tick 2 of 2
    assert pc(sm, off) == 1 and pad8(t) == 1
    sm.step(1)  # tick 4: set pins, 0 executes, and the program wraps to 0
    assert pc(sm, off) == 0 and pad8(t) == 0


def test_step_instruction_takes_one_plus_delay_ticks(chip_v2):
    t, chip = chip_v2
    sm, off = halted_sm(chip)
    t.run(3)
    assert sm.step_instruction() == 3  # set pins, 1 [2]: one attempt and two delay ticks
    assert pad8(t) == 1
    assert pc(sm, off) == 1
    assert sm.step_instruction() == 1  # set pins, 0 has no delay
    assert pad8(t) == 0


def test_resume_lets_the_sm_run_again(chip_v2):
    t, chip = chip_v2
    sm, off = halted_sm(chip)
    t.run(20)
    sm.resume()
    seen = set()
    for _ in range(30):
        t.run(3)
        seen.add(pad8(t))
    assert seen == {0, 1}  # the pin toggles again


def test_pad_inv_inverts_the_output_of_a_pad(chip_v2):
    t, chip = chip_v2
    sm, off = halted_sm(chip)
    sm.step_instruction()  # set pins, 1: the pad is 1
    assert pad8(t) == 1
    chip.set_pad_inv(1 << PIN)  # OUT_INV on pin 8 (uo_out[0])
    t.run(1)
    assert pad8(t) == 0


def test_pad_inv_oe_inverts_the_direction_of_a_uio_pad(chip_v2):
    t, chip = chip_v2
    _, _, oe_before = t.pads()
    assert oe_before & 1 == 0  # uio[0] has no output enable
    chip.set_pad_inv(0, 1 << 0)  # OE_INV on uio[0]
    _, _, oe = t.pads()
    assert oe & 1 == 1  # the inverted output enable drives uio[0] while its direction is 0
    chip.set_pad_inv(0, 0)
