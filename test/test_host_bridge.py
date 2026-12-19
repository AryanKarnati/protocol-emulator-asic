# SPDX-License-Identifier: Apache-2.0
#
# Self-test of the host bridge (host_bridge.py). The real host library, sw/host/polyglot.py,
# runs unmodified in a bridge thread against the chip's SPI link. It loads the pico-examples
# ws2812 program (programs/ws2812/ws2812.json, the pgasm output of ws2812.pio, unmodified), configures SM0 as the program's
# config does (FJOIN_TX, autopull at 24, OUT shifts left, DATA on pin 13), pushes one pixel,
# and runs status reads while the program shifts it out.
#
# The check is on the pin, not on the library: the testbench samples uo_out[5] every cycle, and
# each bit of the pixel is a high pulse whose width decides the bit (ws2812.pio at clkdiv 7.5:
# a 1 is 6 ticks high, a 0 is 3 ticks high, with a tick per 60 MHz cycle). The 24 bits, MSB
# first, must equal the pixel.

from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, ReadOnly, RisingEdge

from host_bridge import LinkTransport, run_on_host
from test import GATES, start

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"
WS2812_JSON = PROGRAMS / "ws2812" / "ws2812.json"  # pgasm JSON of ws2812.pio, the form Chip.load takes
PIN = 13  # DATA on uo_out[5] (pin 13)
PIXEL = 0x5A3C96  # the 24 bits that come out, MSB first
CLKDIV = 7.5  # 60 MHz / (800 kHz * 10 ticks per bit)
ONE_MIN_CYC = 34  # a high pulse longer than this is a 1 (6 ticks = 45 cycles; 0 = 3 ticks = 22.5)


def _host_run_ws2812(transport, pixel):
    """Runs in the bridge thread: the library, unmodified."""
    import polyglot as pg

    c = pg.Chip(transport)
    prog = c.load(open(str(WS2812_JSON)).read(), page=0, offset=0, name="ws2812")  # the first of its two programs
    s = c.sm(0)
    s.init(
        prog=prog,
        clkdiv=CLKDIV,
        sideset_base=PIN,
        fifo_join=pg.PIO_JOIN_TX,
        out_shiftdir=0,
        autopull=True,
        pull_thresh=24,
    )
    s.active(1)
    s.put(pixel << 8)  # the pixel is in bits 31:8 of its TX word
    for _ in range(100):  # the program shifts the pixel out while these run
        c.status()
    return transport.frames


async def _sample_pin(dut, levels):
    while True:
        await RisingEdge(dut.clk)
        await ReadOnly()
        levels.append((int(dut.uo_out.value) >> (PIN - 8)) & 1)


def _high_runs(levels):
    """Lengths in cycles of the high runs that end (a falling edge), in order."""
    runs = []
    n = 0
    for v in levels:
        if v:
            n += 1
        elif n:
            runs.append(n)
            n = 0
    return runs


@cocotb.test(skip=GATES, timeout_time=20_000_000, timeout_unit="ns")
async def test_host_bridge_ws2812_runs_through_library(dut):
    """polyglot.py and ws2812.pio, through the bridge: 24 pulses decode to the pixel."""
    link = await start(dut, sck_half=2, cs_high=2)
    levels = []
    sampler = cocotb.start_soon(_sample_pin(dut, levels))
    frames = await run_on_host(_host_run_ws2812, LinkTransport(link), PIXEL)
    await ClockCycles(dut.clk, 2000)  # the last bit and the stall after it
    sampler.cancel()
    assert frames > 100, f"only {frames} frames went through the bridge"
    runs = _high_runs(levels)
    assert len(runs) >= 24, f"{len(runs)} high pulses on pin {PIN}, need 24"
    bits = [1 if r > ONE_MIN_CYC else 0 for r in runs[-24:]]
    want = [(PIXEL >> (23 - k)) & 1 for k in range(24)]
    got = int("".join(map(str, bits)), 2)
    assert bits == want, f"pixel bits {got:06x} != {PIXEL:06x}; pulse widths {runs[-24:]}"
    print(f"host_bridge: {frames} frames through the bridge; pixel {PIXEL:06x} out on pin {PIN} "
          f"(24 pulses, widths {min(runs[-24:])}..{max(runs[-24:])} cycles)")
