"""HALT, STEP, resume, PAD_INV, INPUT_SYNC_BYPASS, HWCFG versions 1 and 2, and the pin helpers.

Against the register-file fake (fakechip.py). The fake models DBG_CTRL and PAD_INV as chip.md 8.1
and 9.2 give them, and DBG_CNT through a script: each STEP pulse for an SM sets that SM's
(delay, stall reason) to the next entry of its script. The scripts stand for what engine.md 10
says an instruction does, one tick at a time. The chip model itself is checked by the end-to-end
tests (test_end_to_end.py), which wait for the Model lane's DBG_CTRL and PAD_INV in chip-serve.
"""

import pytest

import polyglot as pg
from fakechip import FakeChip

DBG_CTRL = 0x060
PAD_INV = 0x03C
SM_BASE = 0x200


def make(version=2, num_sms=3):
    fake = FakeChip(num_sms=num_sms, imem_depth=32, version=version)
    chip = pg.Chip(fake)
    return fake, chip


# -- HWCFG versions ------------------------------------------------------------


def test_hwcfg_version_2_is_accepted():
    fake, chip = make(version=2)
    assert chip.hwcfg()["version"] == 2
    chip.halt(0)  # reads the config first, which must accept version 2
    assert fake.regs[DBG_CTRL] == 1


def test_hwcfg_version_1_is_still_accepted_for_the_block_3_features():
    fake, chip = make(version=1)
    assert chip.hwcfg()["version"] == 1
    chip.sm(0).active(1)  # the block 3 features still work on a version 1 chip
    assert fake.regs[0x008] & 1 == 1


def test_hwcfg_version_4_is_refused():
    # version 3 is block 5 (LCU, docs/lcu.md 1) and is accepted; see test_lcu.py
    fake, chip = make(version=4)
    with pytest.raises(pg.ChipError, match="unexpected HWCFG"):
        chip.halt(0)  # the config is validated on first use


@pytest.mark.parametrize("call", [
    lambda c: c.halt(0),
    lambda c: c.resume(0),
    lambda c: c.step(0),
    lambda c: c.step_instruction(0),
    lambda c: c.set_pad_inv(0x100, 0x1),
])
def test_version_1_refuses_the_block_4_features(call):
    fake, chip = make(version=1)
    with pytest.raises(pg.ChipError, match="HWCFG version 2"):
        call(chip)
    assert DBG_CTRL not in fake.regs and PAD_INV not in fake.regs


# -- HALT, resume, STEP ---------------------------------------------------------


def test_halt_and_resume_write_the_level_bits():
    fake, chip = make()
    chip.halt(0)
    assert fake.regs[DBG_CTRL] == 0x1
    chip.halt(2)
    assert fake.regs[DBG_CTRL] == 0x5
    chip.resume(0)
    assert fake.regs[DBG_CTRL] == 0x4
    chip.resume(2)
    assert fake.regs[DBG_CTRL] == 0x0
    assert chip.is_halted(0) is False


def test_halt_checks_the_sm_index():
    _, chip = make(num_sms=3)
    with pytest.raises(ValueError):
        chip.halt(3)
    with pytest.raises(ValueError):
        chip.step(-1)


def test_step_needs_the_sm_halted():
    _, chip = make()
    with pytest.raises(pg.ChipError, match="not halted"):
        chip.step(1)


def test_step_is_one_pulse_per_tick_and_halt_stays_set():
    fake, chip = make()
    chip.halt(1)
    chip.step(1)
    assert fake.steps == [1]
    chip.step(1, ticks=3)
    assert fake.steps == [1, 1, 1, 1]
    # Each pulse word also keeps HALT: the level is still 1 after every STEP write.
    assert fake.dbg_writes[-1] == 0x22  # HALT bit 1 and STEP bit 5 (4 + SM 1)
    assert fake.regs[DBG_CTRL] == 0x2


def test_step_zero_ticks_writes_nothing():
    fake, chip = make()
    chip.halt(0)
    n = len(fake.dbg_writes)
    chip.step(0, ticks=0)
    assert len(fake.dbg_writes) == n


def test_step_sends_one_pulse_per_tick_even_if_the_sm_is_disabled():
    # The chip ignores a STEP for an SM that is not enabled (engine.md 10); the library still sends it.
    fake, chip = make()
    chip.halt(0)
    chip.step(0, ticks=2)
    assert fake.steps == [0, 0]


# -- step_instruction -----------------------------------------------------------


def test_step_instruction_takes_one_plus_delay_ticks():
    fake, chip = make()
    fake.step_script[0] = [(2, 0), (1, 0), (0, 0)]  # attempt executes with delay 2
    chip.halt(0)
    chip.sm(0).active(1)
    assert chip.sm(0).step_instruction() == 3


def test_step_instruction_keeps_stepping_a_stalled_attempt():
    fake, chip = make()
    fake.step_script[0] = [(0, 1), (0, 1), (0, 0)]  # TX empty twice, then the attempt succeeds
    chip.halt(0)
    chip.sm(0).active(1)
    assert chip.step_instruction(0) == 3


def test_step_instruction_finishes_the_previous_delay_first():
    fake, chip = make()
    fake.dbg_cnt[0] = (2, 0)  # the previous instruction still has 2 ticks of delay
    fake.step_script[0] = [(1, 0), (0, 0), (0, 0)]
    chip.halt(0)
    chip.sm(0).active(1)
    # Two ticks drain the old delay, then one tick is the new instruction with no delay.
    assert chip.step_instruction(0) == 3


def test_step_instruction_gives_up_after_max_ticks():
    fake, chip = make()
    fake.step_script[0] = [(0, 4)] * 10  # stalled forever (IRQ wait, say)
    chip.halt(0)
    chip.sm(0).active(1)
    with pytest.raises(pg.ChipError, match="did not complete"):
        chip.step_instruction(0, max_ticks=5)



def test_step_instruction_refuses_a_disabled_sm_without_stepping():
    fake, chip = make()
    chip.halt(0)  # halted but not enabled: no ticks, so the loop must not start
    before = len(fake.steps)
    with pytest.raises(pg.ChipError, match="not enabled"):
        chip.sm(0).step_instruction()
    assert len(fake.steps) == before

# -- PAD_INV --------------------------------------------------------------------


def test_set_pad_inv_writes_out_bits_and_oe_bits():
    fake, chip = make()
    chip.set_pad_inv(1 << 8, (1 << 0) | (1 << 1))
    assert fake.regs[PAD_INV] == (0x3 << 16) | (1 << 8)
    chip.set_pad_inv(0)
    assert fake.regs[PAD_INV] == 0


def test_set_pad_inv_checks_the_masks():
    _, chip = make()
    with pytest.raises(ValueError):
        chip.set_pad_inv(0x8000)  # pin 15 has no output inversion
    with pytest.raises(ValueError):
        chip.set_pad_inv(0, 0x100)  # uio 8 does not exist


def test_set_pad_inv_is_the_spi_and_i2c_settings():
    # spi.pio: CPOL = 1 inverts SCK, pin 8. i2c.pio: the OE is inverted on SDA (uio 0), SCL (uio 1).
    fake, chip = make()
    chip.set_pad_inv(1 << 8)
    assert fake.regs[PAD_INV] == 0x100
    chip.set_pad_inv(0, 0b11)
    assert fake.regs[PAD_INV] == 0x30000


# -- replay on reload ----------------------------------------------------------


def test_reload_replays_halt_and_pad_inv_but_not_the_step_pulse():
    fake, chip = make()
    chip.halt(1)
    chip.set_pad_inv(0x100, 0x2)
    chip.step(1, ticks=2)
    fake.regs[0x038] = 0  # the deselection that reload() repairs: SCRATCH is wrong
    fake.dbg_writes.clear()
    assert chip.check() is False
    # The replay wrote HALT (bit 1) as a level, with no STEP bits.
    assert fake.dbg_writes[-1] == 0x2
    assert fake.regs[PAD_INV] == (0x2 << 16) | 0x100


# -- pin helpers (pio_sm_set_pins_with_mask, pio_sm_set_pindirs_with_mask) -----


def test_set_pins_and_pindirs_with_mask_force_one_set_per_pin():
    fake, chip = make()
    sm = chip.sm(0)
    sm.set_pins_with_mask(0b101, 0b111)
    # Three forced SETs: pins 0 and 2 high, pin 1 low (SET pins, value).
    sets = [v for (sm_n, v) in fake.instr if sm_n == 0]
    assert sets[-3:] == [0xE001, 0xE000, 0xE001]
    sm.set_pindirs_with_mask(0b10, 0b11)
    dirs = [v for (sm_n, v) in fake.instr if sm_n == 0][-2:]
    assert dirs == [0xE080, 0xE081]


def test_input_sync_bypass_is_a_read_modify_write():
    fake, chip = make()
    chip.input_sync_bypass(1 << 16, 1 << 16)
    chip.input_sync_bypass(1 << 17, 1 << 17)
    assert fake.regs[0x028] == (1 << 16) | (1 << 17)
    chip.input_sync_bypass(0, 1 << 16)
    assert fake.regs[0x028] == 1 << 17


def test_is_halted_follows_a_direct_dbg_ctrl_write():
    fake, chip = make()
    chip.write(pg.REG_DBG_CTRL, [0x1])  # HALT for SM0 written through the raw register
    assert chip.is_halted(0)
    chip.write(pg.REG_DBG_CTRL, [0x0])
    assert not chip.is_halted(0)
