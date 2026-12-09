# SPDX-License-Identifier: Apache-2.0
#
# ws2812 (protocols.md section 3 and 5): the program drives DATA on pin 13 (uo_out[5]) at
# 800 kHz, 24-bit GRB. Two far ends check it:
#
#   1. Ws2812Far, a decoder written here from the WS2812B datasheet timing table
#      (T0H 0.40 us, T1H 0.80 us, T0L 0.85 us, T1L 0.45 us, each +/- 150 ns; reset 50 us or
#      more; GRB, MSB first). Every high and low time is checked against the tolerance.
#   2. sigrok-cli's rgb_led_ws281x decoder, on the VCD (sigrok_check.py). Its "rgb" annotation
#      is '#RRGGBB'. The expected values here are the GRB bytes of the pixels, rearranged.
#
# Caveat: the low time after the last bit of a frame is not on the pin, because the program
# then stalls with DATA low. Its high time and the reset gap are checked, and the low time
# is checked for every other bit.
#
# Program: programs/ws2812/ws2812.json (pico-examples ws2812, first program, unmodified).
# Host configuration: programs/ws2812/ws2812.config.json (SHIFTCTRL 0x70060000: FJOIN_TX,
# autopull at 24, OUT shifts left). The pixel goes in bits 31:8 of its TX word.

import cocotb
from cocotb.utils import get_sim_time

from proto_common import (
    CLK_HZ_NOMINAL,
    SET_PINDIRS_1,
    clkdiv_word,
    configure_sm,
    enable,
    force,
    load_program,
    pinctrl_with_bases,
    proto_test,
    push_tx,
    record_sigrok,
    start,
    wait_cycles,
)

# programs/ws2812/ws2812.json, words 0 to 3
WS2812_PROG = [0x6321, 0x1223, 0x1200, 0xA242]
WS_PIN = 13  # uo_out[5]
WS_PINCTRL = 0x24000000  # SIDESET_COUNT 1, SET_COUNT 1 (ws2812 NOTES)
WS_EXECCTRL = 3 << 12  # wrap top 3, bottom 0
WS_SHIFTCTRL = 0x7006_0000  # FJOIN_TX, autopull, threshold 24, OUT shifts left

# WS2812B datasheet timing, in ns, each with a tolerance of +/- 150 ns
TOL = 150.0
T_0H, T_0L = 400.0, 850.0
T_1H, T_1L = 800.0, 450.0
RESET_MIN = 50_000.0  # ns


class Ws2812Far:
    """Records every edge of the DATA pin with its simulation time (ns)."""

    def __init__(self, dut):
        self.sig = dut.probe_ws2812
        self.edges = [(get_sim_time("ns"), int(self.sig.value))]
        cocotb.start_soon(self._run())

    async def _run(self):
        while True:
            await self.sig.value_change
            self.edges.append((get_sim_time("ns"), int(self.sig.value)))


def ws_decode(edges, end_ns):
    """Decode the DATA edges from the datasheet timing (see the header). Returns (frames,
    errors), where a frame is a list of 24-bit GRB pixels and errors lists every bit whose
    high or low time is outside the datasheet tolerance."""
    segs = []
    pts = edges + [(end_ns, None)]
    for (t0, lvl), (t1, _) in zip(pts, pts[1:]):
        segs.append((lvl, t0, t1 - t0))

    frames, cur, errors = [], [], []
    i = 0
    while i < len(segs):
        lvl, _, dur = segs[i]
        if lvl == 0:
            # A low that is not after a high: only a reset can end a frame here.
            if dur >= RESET_MIN and cur:
                frames.append(cur)
                cur = []
            i += 1
            continue
        high = dur
        if i + 1 >= len(segs):
            errors.append(("high with no following low", round(high)))
            break
        low = segs[i + 1][2]
        # The low after a bit is the bit's own low time, unless it ends a frame: a reset
        # gap (>= 50 us), or the pin's stall after the last bit (no later edge).
        reset_after = low >= RESET_MIN or i + 2 >= len(segs)
        if abs(high - T_1H) <= TOL and (reset_after or abs(low - T_1L) <= TOL):
            bit = 1
        elif abs(high - T_0H) <= TOL and (reset_after or abs(low - T_0L) <= TOL):
            bit = 0
        else:
            bit = None
            errors.append(("bit timing", round(high), round(low)))
        cur.append(bit) if bit is not None else None
        if reset_after and low >= RESET_MIN and cur:
            frames.append(cur)
            cur = []
        i += 2
    if cur:
        frames.append(cur)

    pixels = []
    for f in frames:
        if len(f) % 24:
            errors.append(("frame length", len(f)))
        for k in range(0, len(f) - len(f) % 24, 24):
            v = 0
            for b in f[k : k + 24]:
                v = (v << 1) | b
            pixels.append(v)
    return pixels, errors


def grb_to_sigrok(grb):
    """The rgb_led_ws281x decoder's text: '#RRGGBB' for a GRB pixel (datasheet byte order)."""
    g = (grb >> 16) & 0xFF
    r = (grb >> 8) & 0xFF
    b = grb & 0xFF
    return f"#{r:02x}{g:02x}{b:02x}"


async def configure_ws2812(dut, link):
    await load_program(link, WS2812_PROG)
    cd = clkdiv_word(CLK_HZ_NOMINAL / (800_000 * 10))  # 7 + 128/256
    await configure_sm(
        link,
        0,
        clkdiv=cd,
        execctrl=WS_EXECCTRL,
        shiftctrl=WS_SHIFTCTRL,
        pinctrl=pinctrl_with_bases(WS_PINCTRL, WS_PIN),
    )
    # ws2812_program_init: pio_sm_set_consecutive_pindirs(pin, 1, output)
    await force(link, 0, SET_PINDIRS_1)


async def send_pixels(link, pixels):
    for p in pixels:
        await push_tx(link, 0, (p & 0xFFFFFF) << 8)  # pixel in bits 31:8


@proto_test
async def test_ws2812_800k(dut):
    """Two GRB pixels at 800 kHz, then a reset gap. The far end checks each bit's timing
    against the datasheet and the colours against the bytes sent."""
    link = await start(dut)
    far = Ws2812Far(dut)
    await configure_ws2812(dut, link)
    pixels = [0xA55A0F, 0x000081]  # GRB, as in ws2812/NOTES.md
    await enable(link, 1)
    await send_pixels(link, pixels)
    await wait_cycles(dut, 6000)  # 100 us: the frame (60 us) and the reset gap after it
    got, errors = ws_decode(far.edges, get_sim_time("ns"))
    if errors:
        raise AssertionError(f"test_ws2812_800k: timing errors {errors}")
    if got != pixels:
        raise AssertionError(
            f"test_ws2812_800k: far end decoded {[hex(p) for p in got]}, "
            f"expected {[hex(p) for p in pixels]}"
        )
    record_sigrok(
        "test_ws2812_800k",
        [
            {
                "decoder": "rgb_led_ws281x",
                "options": f"din=probe_ws2812",
                "annotation": "rgb",
                "expect": [grb_to_sigrok(p) for p in pixels],
            }
        ],
    )


@proto_test
async def test_ws2812_reset(dut):
    """Two frames, separated by a 60 us low (the reset). Each frame must decode alone, and
    the colours of both must match."""
    link = await start(dut)
    far = Ws2812Far(dut)
    await configure_ws2812(dut, link)
    frame_a = [0xA55A0F, 0x000081]
    frame_b = [0x123456, 0x800000]
    await enable(link, 1)
    await send_pixels(link, frame_a)
    await wait_cycles(dut, 6000)
    await send_pixels(link, frame_b)
    await wait_cycles(dut, 6000)
    got, errors = ws_decode(far.edges, get_sim_time("ns"))
    if errors:
        raise AssertionError(f"test_ws2812_reset: timing errors {errors}")
    if got != frame_a + frame_b:
        raise AssertionError(
            f"test_ws2812_reset: far end decoded {[hex(p) for p in got]}, "
            f"expected {[hex(p) for p in frame_a + frame_b]}"
        )
    record_sigrok(
        "test_ws2812_reset",
        [
            {
                "decoder": "rgb_led_ws281x",
                "options": "din=probe_ws2812",
                "annotation": "rgb",
                "expect": [grb_to_sigrok(p) for p in frame_a + frame_b],
            }
        ],
    )
