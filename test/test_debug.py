# SPDX-License-Identifier: Apache-2.0
#
# Block 4 directed tests (protocols.md section 2 and 8, item 4): HALT and STEP (engine.md
# section 10, rule R16; chip.md 8.1 DBG_CTRL), and PAD_INV (chip.md 8.1 and 9.2).
#
# Expected values come from chip.md, engine.md and the RP2040 datasheet layouts. The programs
# are the block 3 test programs in test.py (words from pioasm 2.3.1). Expectations are checked
# on the host link and on the pins.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

from test import (  # the block 3 harness and its program words
    A_CTRL,
    A_DBG_CTRL,
    A_PAD_OE,
    A_PAD_OUT,
    O_ADDR,
    O_CLKDIV,
    O_DBG_CNT,
    O_EXECCTRL,
    O_INSTR,
    O_PINCTRL,
    PINCTRL_SET0_1,
    PINCTRL_SET_BASE8,
    PINSDEMO,
    SET_PINDIRS_0,
    SET_PINDIRS_1,
    SET_PINS_0,
    SET_PINS_1,
    check,
    chip_test,
    imem,
    sm,
    start,
    txf,
    wrap,
)

A_PAD_INV = 0x03C
PAD_INV_MASK = 0x00FF_7FFF  # chip.md 8.1: OUT_INV [14:0], OE_INV [23:16]
SET_PINS_7 = 0xE007  # set pins, 7 (pioasm 2.3.1)
PULL_BLOCK = 0x80A0  # pull block (pioasm 2.3.1)
OUT_PINS_15 = 0x600F  # out pins, 15 (pioasm 2.3.1)
PINCTRL_SET0_5 = 0x1400_0000  # SET count 5, SET base 0 (RP2040 layout)
PINCTRL_OUT0_15 = 15 << 20  # OUT count 15, OUT base 0 (RP2040 layout)


async def pad_now(dut):
    await FallingEdge(dut.clk)
    return int(dut.uo_out.value), int(dut.uio_out.value), int(dut.uio_oe.value)


async def set_pins_pads_out(link, value):
    """SM 0 is disabled: a forced set pins, value (SET base 8, count 5) writes pins 8..12."""
    await link.write(sm(0, O_INSTR), 0xE000 | (value & 0x1F))


def pins_of(pad_out_reg):
    """Pins 8..12 from PAD_OUT (pins_out, before PAD_INV)."""
    return (pad_out_reg >> 8) & 0x1F


# ---------------------------------------------------------------------------
# HALT and STEP
# ---------------------------------------------------------------------------
@chip_test
async def test_dbg_ctrl_mask(dut):
    """DBG_CTRL: HALT [3:0] is a level, STEP [7:4] reads 0. SM 3 is absent, so its HALT bit
    reads 0 (chip.md 8.1). Reset value 0."""
    link = await start(dut)
    check(link, "DBG_CTRL reset", await link.reg(A_DBG_CTRL), 0)
    await link.write(A_DBG_CTRL, 0xFF)
    check(link, "DBG_CTRL after writing 0xFF (HALT 2:0 only, STEP reads 0)",
          await link.reg(A_DBG_CTRL), 0x07)
    await link.write(A_DBG_CTRL, 0x08)
    check(link, "DBG_CTRL bit 3 (absent SM 3) ignored", await link.reg(A_DBG_CTRL), 0)
    await link.write(A_DBG_CTRL, 0x05)
    check(link, "DBG_CTRL HALT 0 and 2", await link.reg(A_DBG_CTRL), 0x05)
    await link.write(A_DBG_CTRL, 0x00)
    check(link, "DBG_CTRL cleared", await link.reg(A_DBG_CTRL), 0)


@chip_test
async def test_halt_holds_and_step_is_one_tick(dut):
    """engine.md 10 (R16). PINSDEMO on SM 0 at clk/1 with HALT set before enabling: no ticks.
    One write of HALT = 1 and STEP = 1 (0x11) gives one tick. Each instruction has delay 1, so
    it takes two steps (1 + d): the first executes it (pins change, PC advances), the second
    ends the delay.
    """
    link = await start(dut)
    await link.write(imem(0), *PINSDEMO)
    await link.write(sm(0, O_CLKDIV), 0x0001_0000)
    await link.write(sm(0, O_EXECCTRL), wrap(2))
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await link.write(A_DBG_CTRL, 0x01)  # HALT on SM 0
    await link.write(A_CTRL, 0x01)  # enable: no tick may happen while halted
    await ClockCycles(dut.clk, 60)
    check(link, "PC is 0 while halted and never ticked", await link.reg(sm(0, O_ADDR)), 0)
    check(link, "pins 8..12 are 0 while halted", pins_of(await link.reg(A_PAD_OUT)), 0)
    cnt0 = await link.reg(sm(0, O_DBG_CNT))
    await ClockCycles(dut.clk, 200)
    check(link, "PC still 0 after 200 more cycles", await link.reg(sm(0, O_ADDR)), 0)
    check(link, "pins still 0 after 200 more cycles", pins_of(await link.reg(A_PAD_OUT)), 0)
    check(link, "DBG_CNT unchanged while halted", await link.reg(sm(0, O_DBG_CNT)), cnt0)

    # engine.md 6 (delay counter): an instruction executes on a tick and the PC moves on that
    # tick, with DBG_CNT.delay = d (DBG_CNT[20:16]). The next d ticks only count the delay down,
    # and the next instruction is attempted on the first tick with delay 0. So with delay 1,
    # each instruction is two steps: the first executes it (PC already at the next one), the
    # second ends the delay. Instruction 0 = set pins,1 [1], instruction 1 = set pins,30 [1],
    # instruction 2 = set pins,21 [1] (wrap to 0).
    # (ADDR, pins, DBG_CNT.delay) after each STEP.
    expected = [
        (1, 1, 1), (1, 1, 0),
        (2, 30, 1), (2, 30, 0),
        (0, 21, 1), (0, 21, 0),
    ]
    for i, (pc, pins, delay) in enumerate(expected):
        await link.write(A_DBG_CTRL, 0x11)  # HALT stays 1, STEP pulse
        await ClockCycles(dut.clk, 4)
        check(link, f"step {i + 1}: PC", await link.reg(sm(0, O_ADDR)), pc)
        check(link, f"step {i + 1}: pins 8..12", pins_of(await link.reg(A_PAD_OUT)), pins)
        check(link, f"step {i + 1}: DBG_CNT.delay", (await link.reg(sm(0, O_DBG_CNT)) >> 16) & 0x1F, delay)
        check(link, f"step {i + 1}: pins hold with no further ticks", pins_of(await link.reg(A_PAD_OUT)), pins)
    await ClockCycles(dut.clk, 100)
    check(link, "no extra ticks after the steps", await link.reg(sm(0, O_ADDR)), 0)

    # Release HALT (level 0): the SM runs on divider ticks again.
    await link.write(A_DBG_CTRL, 0x00)
    seen = set()
    for _ in range(40):
        await ClockCycles(dut.clk, 3)
        seen.add(pins_of(await link.reg(A_PAD_OUT)))
    if len(seen) < 2:  # the program's pin values are 1, 30 and 21 (and 0 before the first)
        raise AssertionError(f"after HALT is released, pins never moved: {sorted(seen)}")
    await link.write(A_CTRL, 0x00)


async def sample_pads(dut, n, out):
    """Records (uo_out, uio_out) on each falling edge for n cycles, starting now."""
    for _ in range(n):
        await FallingEdge(dut.clk)
        # uo_out[7] is the host link's MISO, which moves with the STEP writes: not a program pin
        out.append((int(dut.uo_out.value) & 0x7F, int(dut.uio_out.value)))


async def free_run_trace(dut, step_writes):
    """PINSDEMO on SM 0 at clk/1, enabled with HALT 0, sampled for 300 cycles. step_writes: the
    number of STEP-only writes (0x10) made during the sampling window."""
    link = await start(dut)
    await link.write(imem(0), *PINSDEMO)
    await link.write(sm(0, O_CLKDIV), 0x0001_0000)
    await link.write(sm(0, O_EXECCTRL), wrap(2))
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await link.write(A_CTRL, 0x01)
    trace = []
    task = cocotb.start_soon(sample_pads(dut, 300, trace))
    for _ in range(step_writes):
        await link.write(A_DBG_CTRL, 0x10)  # STEP only: HALT is 0, so the pulse must do nothing
        await ClockCycles(dut.clk, 40)
    await task
    await link.write(A_CTRL, 0x00)
    return trace


@chip_test
async def test_step_without_halt_has_no_effect(dut):
    """engine.md 10: a STEP with HALT 0 has no effect. The SM runs enabled. The pads over 300
    cycles must match a run with no STEP writes, cycle for cycle (the program is deterministic)."""
    base = await free_run_trace(dut, 0)
    stepped = await free_run_trace(dut, 5)
    if len(set(base)) < 2:
        raise AssertionError("the free-running SM never moved the pins: the test shows nothing")
    if base != stepped:
        first = next(i for i, (a, b) in enumerate(zip(base, stepped)) if a != b)
        raise AssertionError(f"STEP with HALT 0 changed the pads at cycle {first}: {base[first]} vs {stepped[first]}")


@chip_test
async def test_step_with_halt_and_sm_disabled_has_no_effect(dut):
    """engine.md 10: a STEP has no effect if sm_enable is 0 in the next cycle. HALT is 1, the SM is
    disabled, and three STEP writes must leave the PC and the pins where they were."""
    link = await start(dut)
    await link.write(imem(0), *PINSDEMO)
    await link.write(sm(0, O_CLKDIV), 0x0001_0000)
    await link.write(sm(0, O_EXECCTRL), wrap(2))
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await link.write(A_DBG_CTRL, 0x01)  # HALT on SM 0, SM 0 disabled
    for _ in range(3):
        await link.write(A_DBG_CTRL, 0x11)
    await ClockCycles(dut.clk, 20)
    check(link, "PC unchanged by STEP with the SM disabled", await link.reg(sm(0, O_ADDR)), 0)
    check(link, "pins unchanged by STEP with the SM disabled", pins_of(await link.reg(A_PAD_OUT)), 0)
    await link.write(A_DBG_CTRL, 0x00)


@chip_test
async def test_halt_is_per_sm(dut):
    """engine.md 10 (R16): HALT is per SM. SM 1 is halted and SM 0 keeps running. A STEP on SM 1
    moves only SM 1."""
    link = await start(dut)
    await link.write(imem(0), *PINSDEMO)
    for n, pinctrl in ((0, PINCTRL_SET_BASE8), (1, PINCTRL_SET0_5)):
        await link.write(sm(n, O_CLKDIV), 0x0001_0000)
        await link.write(sm(n, O_EXECCTRL), wrap(2))
        await link.write(sm(n, O_PINCTRL), pinctrl)
    await link.write(A_DBG_CTRL, 0x02)  # HALT SM 1
    await link.write(A_CTRL, 0x03)  # enable SM 0 and SM 1
    sm0_pcs = set()
    for _ in range(40):
        await ClockCycles(dut.clk, 5)
        sm0_pcs.add(await link.reg(sm(0, O_ADDR)))
    check(link, "SM 1 (halted) PC is still 0", await link.reg(sm(1, O_ADDR)), 0)
    check(link, "SM 1 (halted) pins 0..4 are still 0", (await link.reg(A_PAD_OUT)) & 0x1F, 0)
    if len(sm0_pcs) < 2:
        raise AssertionError(f"SM 0 (not halted) never moved: PCs {sorted(sm0_pcs)}")
    await link.write(A_DBG_CTRL, 0x22)  # STEP SM 1 (STEP bit 5), HALT SM 1 kept
    await ClockCycles(dut.clk, 4)
    check(link, "one STEP on SM 1 executes its first instruction (PC 1)", await link.reg(sm(1, O_ADDR)), 1)
    check(link, "SM 1 pins 0..4 show set pins,1", (await link.reg(A_PAD_OUT)) & 0x1F, 1)
    check(link, "SM 1 delay counter 1 after the first step",
          (await link.reg(sm(1, O_DBG_CNT)) >> 16) & 0x1F, 1)
    await link.write(A_DBG_CTRL, 0x00)
    await link.write(A_CTRL, 0x00)


@chip_test
async def test_halt_set_mid_run(dut):
    """engine.md 10 (R16): HALT set while the SM runs freezes it. The PC and the pins hold while
    HALT is 1, and move again after HALT is released."""
    link = await start(dut)
    await link.write(imem(0), *PINSDEMO)
    await link.write(sm(0, O_CLKDIV), 0x0001_0000)
    await link.write(sm(0, O_EXECCTRL), wrap(2))
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await link.write(A_CTRL, 0x01)
    await ClockCycles(dut.clk, 37)
    await link.write(A_DBG_CTRL, 0x01)  # HALT, mid-run
    await ClockCycles(dut.clk, 10)  # the one divider tick in flight may still land
    frozen = ((await link.reg(sm(0, O_ADDR))), pins_of(await link.reg(A_PAD_OUT)))
    await ClockCycles(dut.clk, 300)
    now = ((await link.reg(sm(0, O_ADDR))), pins_of(await link.reg(A_PAD_OUT)))
    check(link, "PC and pins hold while HALT is 1", now, frozen)
    await link.write(A_DBG_CTRL, 0x00)
    seen = set()
    for _ in range(40):
        await ClockCycles(dut.clk, 3)
        seen.add(pins_of(await link.reg(A_PAD_OUT)))
    if len(seen) < 2:
        raise AssertionError(f"after HALT is released the pins did not move: {sorted(seen)}")
    await link.write(A_CTRL, 0x00)


@chip_test
async def test_step_on_stalled_instruction(dut):
    """engine.md 10 (R16): a stalled instruction is attempted once per step. A WAIT 1 GPIO 16 with
    the pin low stalls: each STEP is one attempt, and the PC stays at the WAIT. Under HALT, the pin
    going high does nothing until a STEP. Then one STEP completes the WAIT and the next runs."""
    link = await start(dut)
    dut.ext_ui.value = 0  # GPIO 16 = ext_ui[0] = pin 16, low
    await link.write(imem(0), 0x2090, SET_PINS_1)  # wait 1 gpio 16; set pins, 1
    await link.write(sm(0, O_CLKDIV), 0x0001_0000)
    await link.write(sm(0, O_EXECCTRL), wrap(1))
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await link.write(A_DBG_CTRL, 0x01)  # HALT
    await link.write(A_CTRL, 0x01)
    await ClockCycles(dut.clk, 20)
    check(link, "halted: PC stays at the WAIT", await link.reg(sm(0, O_ADDR)), 0)
    for i in range(4):
        await link.write(A_DBG_CTRL, 0x11)
        await ClockCycles(dut.clk, 4)
        check(link, f"stalled step {i + 1}: PC is still the WAIT", await link.reg(sm(0, O_ADDR)), 0)
    dut.ext_ui.value = 1  # the WAIT's condition is now true
    await ClockCycles(dut.clk, 20)
    check(link, "pin high under HALT: no tick, PC still 0", await link.reg(sm(0, O_ADDR)), 0)
    await link.write(A_DBG_CTRL, 0x11)
    await ClockCycles(dut.clk, 4)
    check(link, "step completes the WAIT: PC 1", await link.reg(sm(0, O_ADDR)), 1)
    check(link, "pins still low after the WAIT", pins_of(await link.reg(A_PAD_OUT)), 0)
    await link.write(A_DBG_CTRL, 0x11)
    await ClockCycles(dut.clk, 4)
    check(link, "next step runs set pins,1 and wraps to PC 0", await link.reg(sm(0, O_ADDR)), 0)
    check(link, "set pins,1 is on pin 8", pins_of(await link.reg(A_PAD_OUT)), 1)
    await link.write(A_DBG_CTRL, 0x00)
    await link.write(A_CTRL, 0x00)
    dut.ext_ui.value = 0


# ---------------------------------------------------------------------------
# PAD_INV walks (chip.md 9.2): every bit at the pads
# ---------------------------------------------------------------------------
@chip_test
async def test_pad_inv_out_walk(dut):
    """OUT_INV walk (chip.md 9.2): PAD_INV bit i inverts program pin i at its pad, and no other pin.
    Pins 0 to 7 are uio[0..7] (PAD_OD 0), pins 8 to 13 are uo_out[0..5], pin 14 is uo_out[6]
    (HOSTIRQ_EN 0). The pins are set from a TX word: pull block, then out pins, 15."""
    link = await start(dut)
    v = 0x6A6B  # a mix of 0s and 1s, pin 14 included
    await link.write(sm(0, O_PINCTRL), PINCTRL_OUT0_15)
    await link.write(txf(0), v)
    await link.write(sm(0, O_INSTR), PULL_BLOCK)
    await link.write(sm(0, O_INSTR), OUT_PINS_15)
    await ClockCycles(dut.clk, 8)
    check(link, "pins_out holds the value written", (await link.reg(A_PAD_OUT)) & 0x7FFF, v)
    for i in range(15):
        await link.write(A_PAD_INV, 1 << i)
        uo, uio, _ = await pad_now(dut)
        lvl = v ^ (1 << i)
        check(link, f"OUT_INV bit {i}: uio_out[7:0] = lvl[7:0]", uio & 0xFF, lvl & 0xFF)
        check(link, f"OUT_INV bit {i}: uo_out[5:0] = lvl[13:8]", uo & 0x3F, (lvl >> 8) & 0x3F)
        check(link, f"OUT_INV bit {i}: uo_out[6] = lvl[14]", (uo >> 6) & 1, (lvl >> 14) & 1)
    await link.write(A_PAD_INV, 0)
    uo, uio, _ = await pad_now(dut)
    check(link, "PAD_INV cleared: uio_out[7:0] = pins", uio & 0xFF, v & 0xFF)


@chip_test
async def test_pad_inv_oe_walk(dut):
    """OE_INV walk (chip.md 9.2): PAD_INV bit 16 + i inverts the direction of uio[i], and only
    uio[i]. The pins are inputs (pindirs 0), so each inverted bit turns exactly one uio pad on."""
    link = await start(dut)
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET0_5)
    await link.write(sm(0, O_INSTR), SET_PINDIRS_0)
    await ClockCycles(dut.clk, 4)
    uo0, _, oe0 = await pad_now(dut)
    check(link, "uio_oe is 0 with pindirs 0 and no inversion", oe0, 0)
    for i in range(8):
        await link.write(A_PAD_INV, 1 << (16 + i))
        uo, _, oe = await pad_now(dut)
        check(link, f"OE_INV bit {i}: uio_oe = only uio[{i}]", oe, 1 << i)
        check(link, f"OE_INV bit {i}: uo_out unchanged", uo, uo0)
    await link.write(A_PAD_INV, 0)
    _, _, oe = await pad_now(dut)
    check(link, "PAD_INV cleared: uio_oe back to 0", oe, 0)


@chip_test
async def test_forced_runs_while_halted(dut):
    """engine.md 10 and F1: forced instructions run while the SM is halted. A forced set pins
    changes the pins, PC stays where it was, and a step tick then runs from that PC."""
    link = await start(dut)
    await link.write(imem(0), *PINSDEMO)
    await link.write(sm(0, O_CLKDIV), 0x0001_0000)
    await link.write(sm(0, O_EXECCTRL), wrap(2))
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await link.write(A_DBG_CTRL, 0x01)
    await link.write(A_CTRL, 0x01)
    await ClockCycles(dut.clk, 20)
    await link.write(sm(0, O_INSTR), SET_PINS_7)
    await ClockCycles(dut.clk, 6)
    check(link, "forced set pins, 7 while halted", pins_of(await link.reg(A_PAD_OUT)), 7)
    check(link, "PC unchanged by a forced instruction while halted", await link.reg(sm(0, O_ADDR)), 0)
    await link.write(A_DBG_CTRL, 0x11)
    await ClockCycles(dut.clk, 4)
    check(link, "a step after the forced instruction runs PC 0 (set pins,1)",
          pins_of(await link.reg(A_PAD_OUT)), 1)
    await link.write(A_CTRL, 0x00)
    await link.write(A_DBG_CTRL, 0x00)


# ---------------------------------------------------------------------------
# PAD_INV
# ---------------------------------------------------------------------------
@chip_test
async def test_pad_inv_register(dut):
    """PAD_INV (chip.md 8.1): mask 0x00FF7FFF, reset 0."""
    link = await start(dut)
    check(link, "PAD_INV reset", await link.reg(A_PAD_INV), 0)
    await link.write(A_PAD_INV, 0xFFFF_FFFF)
    check(link, "PAD_INV readback with all bits written", await link.reg(A_PAD_INV), PAD_INV_MASK)
    await link.write(A_PAD_INV, 0x0000_0000)
    check(link, "PAD_INV cleared", await link.reg(A_PAD_INV), 0)


@chip_test
async def test_pad_inv_output_level(dut):
    """OUT_INV (chip.md 9.2): uo_out[1] is pin 9. With PAD_INV bit 9 set, the pad shows the
    inverted pins_out level. PAD_OUT still shows pins_out, before inversion."""
    link = await start(dut)
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET_BASE8)
    await set_pins_pads_out(link, 0b00101)  # pins 8 = 1, 9 = 0, 10 = 1
    await ClockCycles(dut.clk, 6)
    uo, _, _ = await pad_now(dut)
    check(link, "uo_out[4:0] with no inversion", uo & 0x1F, 0b00101)
    await link.write(A_PAD_INV, 1 << 9)
    uo, _, _ = await pad_now(dut)
    check(link, "uo_out[4:0] with pin 9 inverted", uo & 0x1F, 0b00111)
    check(link, "PAD_OUT is pins_out, not inverted", pins_of(await link.reg(A_PAD_OUT)), 0b00101)
    await link.write(A_PAD_INV, 0)
    uo, _, _ = await pad_now(dut)
    check(link, "uo_out[4:0] after PAD_INV cleared", uo & 0x1F, 0b00101)


@chip_test
async def test_pad_inv_oe_turns_pad_on(dut):
    """OE_INV (chip.md 9.2): with pin 0 an input, PAD_INV bit 16 (OE_INV for uio[0]) makes uio[0]
    an output at once, driving the pins_out level (0) through the inverted enable."""
    link = await start(dut)
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET0_1)  # SET base 0, count 1
    await link.write(sm(0, O_INSTR), SET_PINDIRS_0)
    await ClockCycles(dut.clk, 4)
    _, _, oe = await pad_now(dut)
    check(link, "uio_oe[0] with pindirs 0 and no inversion", oe & 1, 0)
    await link.write(A_PAD_INV, 1 << 16)
    _, out, oe = await pad_now(dut)
    check(link, "uio_oe[0] at once with OE_INV", oe & 1, 1)
    check(link, "uio_out[0] drives pins_out level 0", out & 1, 0)
    check(link, "PAD_OE still shows pindirs (not inverted)", await link.reg(A_PAD_OE) & 1, 0)
    await link.write(A_PAD_INV, 0)
    _, _, oe = await pad_now(dut)
    check(link, "uio_oe[0] after OE_INV cleared", oe & 1, 0)


@chip_test
async def test_pad_inv_open_drain(dut):
    """Inversion before open-drain (chip.md 9.2): on uio[0] with PAD_OD set and OUT_INV set, a
    program writes 1 to pull low, and 0 releases the pad."""
    link = await start(dut)
    await link.write(sm(0, O_PINCTRL), PINCTRL_SET0_1)
    await link.write(A_PAD_INV, 1 << 0)  # OUT_INV for uio[0]
    await link.write(0x024, 0x01)  # PAD_OD bit 0
    await link.write(sm(0, O_INSTR), SET_PINDIRS_1)
    await link.write(sm(0, O_INSTR), SET_PINS_1)  # level 1 inverted to 0: pull low
    _, out, oe = await pad_now(dut)
    check(link, "PAD_OD + OUT_INV, program 1: uio_oe[0] = 1 (pull low)", oe & 1, 1)
    check(link, "PAD_OD + OUT_INV, program 1: uio_out[0] = 0", out & 1, 0)
    await link.write(sm(0, O_INSTR), SET_PINS_0)  # level 0 inverted to 1: released
    _, out, oe = await pad_now(dut)
    check(link, "PAD_OD + OUT_INV, program 0: uio_oe[0] = 0 (released)", oe & 1, 0)
    await link.write(A_PAD_INV, 0)
    await link.write(0x024, 0x00)
