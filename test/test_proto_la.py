# SPDX-License-Identifier: Apache-2.0
#
# logic_analyser (protocols.md sections 3 and 5): programs/logic_analyser, the one-instruction
# program `in pins, 4`, on capture pins 16 to 19 (ui_in[3:0] = ext_ui[3:0]), armed by a forced
# `wait 1 gpio 16` (trigger on pin 16). The testbench drives a known pattern after the trigger,
# one value per divider tick, and the captured words must equal the pattern.
#
# The capture word (programs/logic_analyser/NOTES.md): sample s of pin p is bit 4s + p, eight
# samples per word, the first word first. The RX FIFO is joined (8 deep), so 8 words hold the
# first 64 samples. The first sample is taken after the trigger, so it is the pattern from its
# second step or a later one (the input path has a latency of a few clocks).

from cocotb.triggers import FallingEdge

from proto_common import (
    clkdiv_word,
    configure_sm,
    enable,
    ext_reset,
    force,
    load_program,
    proto_test,
    pull_rx,
    start,
)

LA_PROG = [0x4004]  # in pins, 4 (wrap to itself)
LA_PINCTRL = 0x0008_0000  # IN_BASE 16
LA_SHIFTCTRL = 0x800D_0000  # FJOIN_RX, IN shifts right, autopush at 32
WAIT_1_GPIO_16 = 0x2090  # forced: wait 1 gpio 16 (pio_encode_wait_gpio(1, 16))
SAMPLES = 64  # 8 words of 8 samples
PATTERN_LEN = 100


def pattern():
    """Pin 16 to 19 values, one per step: (k x 5) & 0xF. Pin 16 is high on odd steps, so the
    trigger releases at step 1."""
    return [(k * 5) & 0xF for k in range(PATTERN_LEN)]


async def run_la(dut, div, name):
    link = await start(dut)
    ext_reset(dut, ui=0, uio=0xFF)
    await load_program(link, LA_PROG)
    await configure_sm(
        link,
        0,
        clkdiv=clkdiv_word(div),
        execctrl=0,  # wrap to itself (wrap top 0, bottom 0)
        shiftctrl=LA_SHIFTCTRL,
        pinctrl=LA_PINCTRL,
    )
    await force(link, 0, WAIT_1_GPIO_16)  # armed: stalls until pin 16 is high on a tick
    await enable(link, 1)

    pat = pattern()

    async def drive():
        # One pattern value per divider tick (div clocks); the first value is on the pins from
        # the first falling edge after the enable.
        for v in pat:
            for _ in range(div):
                await FallingEdge(dut.clk)
                ext_reset(dut, ui=v, uio=0xFF)

    await drive()

    words = []
    while len(words) < SAMPLES // 8:
        w = await pull_rx(link, 0)
        if w is None:
            break
        words.append(w)
    if len(words) != SAMPLES // 8:
        raise AssertionError(f"{name}: {len(words)} capture words, expected {SAMPLES // 8}")

    samples = []
    for w in words:
        for s in range(8):
            samples.append((w >> (4 * s)) & 0xF)

    pat_list = pat
    starts = [j for j in range(len(pat_list) - SAMPLES + 1) if pat_list[j : j + SAMPLES] == samples]
    if not starts:
        raise AssertionError(
            f"{name}: capture {[hex(s) for s in samples[:16]]}... does not equal the pattern "
            f"{[hex(p) for p in pat_list[:16]]}... from any step"
        )
    j = starts[0]
    if j < 1 or j > 8:
        raise AssertionError(
            f"{name}: the capture starts at pattern step {j}; expected a step from 1 (after the "
            f"trigger) with at most a few clocks of input latency"
        )


@proto_test
async def test_logic_analyser_capture_div1(dut):
    """Capture pins 16 to 19 at one sample per clock, trigger on pin 16. The 64 captured
    samples equal the driven pattern from the trigger on."""
    await run_la(dut, 1, "test_logic_analyser_capture_div1")


@proto_test
async def test_logic_analyser_capture_div4(dut):
    """The same with clock divider 4: one sample per four clocks, the pattern held for four
    clocks per step."""
    await run_la(dut, 4, "test_logic_analyser_capture_div4")
