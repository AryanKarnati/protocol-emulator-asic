# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: CircuitPython examples of Adafruit_CircuitPython_PIOASM 1.3.8 that
# implement a protocol (WS2812/NeoPixel, I2S, PDM, quadrature, 7-segment drive, extended I2S codec).
# Each script is the vendored file, byte for byte, run through cp_shim and the chip binding.
import math

import cocotb
from cocotb.triggers import ClockCycles, Edge, FallingEdge, RisingEdge

import tp_common as tp
from tp_common import (PadLog, run_script, run_thread, load_cp, runs, start, ws2812_frames, bits_to_bytes,
                       pad_word, Wave, HZ, CLK_PERIOD_PS)
from proto_common import ExtBit, ext_reset
from tp_common import tp_test

EX = "Adafruit_CircuitPython_PIOASM/examples/"


@tp_test(ms=40)
async def test_tp_cp_neopixel(dut):
    """pioasm_neopixel.py: 12.8 MHz PIO clock (CLKDIV 4.6875), side-set pin, shift left, autopull 8. Three writes
    (0a 00 00, 00 0a 00, 00 00 0a) come out as three 24-bit frames. Bit timing from the script's comment:
    a 0 is 4 of 16 ticks high (312 ns), a 1 is 9 ticks (703 ns), 16 ticks = 1.25 us. Decoded by the test and by
    sigrok's rgb_led_ws281x. Host sleeps (0.1 s) scaled by 1/1000."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_neopixel.py", {"NEOPIXEL": 8},
                                          max_cycles=70000, sleep_scale=1000, max_sleeps=3)
    assert be.chip._shadow[0x200] == (4 << 16) | (0xB0 << 8), hex(be.chip._shadow[0x200])  # 4 + 176/256
    h = log.pin(8)
    end = sim.cycle()
    tick = HZ / 12.8e6
    r = [x for x in runs(h, end) if x[0] == 1]
    hi1 = [n for lv, c, n in r if n > 30]
    hi0 = [n for lv, c, n in r if n <= 30]
    assert hi1 and all(abs(n - 9 * tick) < 3 for n in hi1), hi1[:5]
    assert hi0 and all(abs(n - 4 * tick) < 3 for n in hi0), hi0[:5]
    bit_periods = [b[1] - a[1] for a, b in zip(r, r[1:]) if b[1] - a[1] < 100]
    assert all(abs(p - 16 * tick) < 3 for p in bit_periods), bit_periods[:6]
    fr = ws2812_frames(h, end, thr_cycles=30, reset_cycles=3000)
    got = [bits_to_bytes(f) for f in fr]
    assert got == [[0x0A, 0, 0], [0, 0x0A, 0], [0, 0, 0x0A]], got
    sg = tp.sigrok_decode({"din": h}, end + 4000, "rgb_led_ws281x", "din=din", "rgb")
    print("SIGROK rgb:", sg)
    if sg is not None:
        assert len(sg) == 3 and any("0A" in s.upper() for s in sg), sg
    log.stop()


@tp_test(ms=40)
async def test_tp_cp_i2sout(dut):
    """pioasm_i2sout.py: 440 Hz sine, 18 samples at 'sample rate' 8 kHz, 16-bit, written as an 'h' array; PIO
    clock 800 kHz x 6 = 4.8 MHz (CLKDIV 12.5). Pins: data 8, BCLK 9, LRCLK 10 (side-set bit0 = BCLK, bit1 = LRCLK as
    the script's comment draws it). Decoded by sigrok's i2s decoder and by the test. Host sleep (1 s) scaled."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_i2sout.py",
                                          {"D12": 8, "D10": 9, "D4": 0}, max_cycles=140000,
                                          sleep_scale=2000, max_sleeps=1)
    assert be.chip._shadow[0x200] == (12 << 16) | (0x80 << 8)
    s16 = list(ns["s16"])
    end = sim.cycle()
    chans = {"sck": log.pin(9), "ws": log.pin(10), "sd": log.pin(8)}
    words = lj_words(log, 9, 10, 8, end)
    want = [v & 0xFFFF for v in s16]
    # each FIFO word carries the sample in both halves (a 16-bit element is replicated), so every sample
    # is sent twice (WS high half, WS low half); after the last write the last sample repeats (pull noblock)
    pairs = [(words[i], words[i + 1]) for i in range(0, len(words) - 1, 2)]
    k = pairs.index((want[0], want[0])) if (want[0], want[0]) in pairs and want[0] else None
    first = next(i for i, p in enumerate(pairs) if p[0] == want[1])  # sample 1 (sample 0 is also the idle value)
    got = [p[0] for p in pairs[first - 1:first - 1 + len(want)]]
    assert got == want, (got, want)
    assert all(a == b for a, b in pairs[first - 1:first - 1 + len(want)])
    # sigrok's i2s decoder expects the I2S 1-bit delay; this program is left-justified (MSB on the WS edge), so
    # sigrok reads each word one bit early: (sample << 1 | next MSB) & 0xFFFF. Recorded, not asserted as I2S.
    sg = tp.sigrok_decode(chans, end, "i2s", "sck=sck:ws=ws:sd=sd", "right")
    if sg is not None:
        vals = [int(x.split(":")[1], 16) for x in sg]
        assert [(w << 1) & 0xFFFF for w in want[1:4]] == [v & 0xFFFE for v in vals[vals.index((want[1] << 1) & 0xFFFF):][:3]], vals[:8]
    log.stop()


def lj_words(log, bclk, ws, sd, end):
    """Left-justified words from pins: sample SD at each BCLK rising edge, group by WS segment. Returns the
    16-bit words (MSB first) of every complete 16-bit WS segment."""
    b, w, d = Wave(log.pin(bclk), end), Wave(log.pin(ws), end), Wave(log.pin(sd), end)
    rises = [c for (c, v), (c0, v0) in zip(log.pin(bclk)[1:], log.pin(bclk)) if v == 1 and v0 == 0]
    words, cur, last = [], [], None
    for c in rises:
        wv = w.at(c - 0.5)
        if last is not None and wv != last:
            if len(cur) == 16:
                words.append(int("".join(map(str, cur)), 2))
            cur = []
        cur.append(d.at(c - 0.5))
        last = wv
    return words


def prbs7(n, seed=0x5A):
    """PRBS-7 (x^7 + x^6 + 1) bit stream of n bits: the far-end microphone's data."""
    x, out = seed, []
    for _ in range(n):
        out.append(x & 1)
        fb = ((x >> 6) ^ (x >> 5)) & 1
        x = ((x << 1) | fb) & 0x7F
    return out


async def pdm_mic(dut, bits):
    """A PDM microphone on ui_in[0] (pin 16): bit k is stable at the k-th rising edge of the clock the chip
    drives on pin 8 (uo_out[0]), and changes after each falling edge."""
    ext = ExtBit(dut, "ext_ui", 0)
    ext.value = bits[0]
    k = 0
    last = int(dut.uo_out.value) & 1
    while True:
        await Edge(dut.uo_out)
        v = int(dut.uo_out.value) & 1
        if last == 1 and v == 0:
            k += 1
            ext.value = bits[k] if k < len(bits) else 0
        last = v


@tp_test(ms=40)
async def test_tp_cp_pdm(dut):
    """pioasm_pdm.py: `in pins 1 side 1; push iffull noblock side 0` at 1.536 MHz (CLKDIV 39.0625), data on pin 16,
    clock on pin 8. A PRBS-7 microphone (bit k valid at rising clock edge k) feeds the chip. readinto() fills an 'H'
    array with the low 16 bits of each captured 32-bit word; bit 0 of a word is its oldest sample (shift right).
    Expected: consecutive 32-sample windows of the stream. Bounded to the first words (the script reads 10000)."""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0, uio=0xFF)
    bits = prbs7(3000)
    cocotb.start_soon(pdm_mic(dut, bits))
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_pdm.py", {"D12": 16, "D11": 8, "D4": 0},
                                          max_cycles=130000, sleep_scale=1000)
    assert be.chip._shadow[0x200] == (39 << 16) | (0x10 << 8), hex(be.chip._shadow[0x200])
    s16 = list(ns["s16"])
    n = next((i for i, v in enumerate(s16) if v == 0), len(s16))
    assert n >= 20, n
    W = [sum(bits[32 * m + i] << i for i in range(16)) for m in range(80)]
    m0 = next((m for m in range(0, 60) if W[m:m + n] == s16[:n]), None)
    assert m0 is not None, (s16[:6], W[:6])
    # the 10 ms clock check: PIO clock tick = 2 ticks per sample = 78.125 cycles per clock period
    r = [x[2] for x in runs(log.pin(8)) if x[2] < 200][:20]
    assert all(abs(a - 39.0625) < 1.5 for a in r), r[:6]
    log.stop()


def _quad_states():
    return [1, 0, 2, 3, 1, 0, 2, 3, 2, 0, 1, 3]  # forward 8 steps from idle 3, then back 4


async def quad_drive(dut, start_cycle, step_cycles):
    A, B = ExtBit(dut, "ext_ui", 0), ExtBit(dut, "ext_ui", 1)
    A.value = B.value = 1  # idle 11 (pull-ups)
    await ClockCycles(dut.clk, start_cycle)
    for s in _quad_states():
        A.value = s & 1
        B.value = (s >> 1) & 1
        await ClockCycles(dut.clk, step_cycles)


def lut_model(lut, states):
    """The script's own update rule (pioasm_rotaryencoder.IncrementalEncoder._update_state_machine)."""
    counter, direction, idx = 0, 0, 0
    for st in states:
        i = idx | (st & 3)
        v = lut[i]
        counter += v
        if v:
            direction = 1 if v > 0 else 0
        idx = ((i << 2) & 0b1100) | (direction << 4)
    return counter


@tp_test(ms=40)
async def test_tp_cp_rotaryencoder(dut):
    """pioasm_rotaryencoder.py: A on pin 16, B on pin 17, 160 kHz PIO clock (CLKDIV 375). The far end walks the Gray
    code 3 -> 1 -> 0 -> 2 -> 3 ... eight steps one way and four back, 6000 cycles per state. The script's own
    lookup table, run over the states driven (including the idle state 3 it reads first), gives the expected counter;
    its printed `Encoder:` value must reach it. (The first read of the idle state counts +2 in the script's own rule.)"""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0b11, uio=0xFF)
    cocotb.start_soon(quad_drive(dut, 40000, 6000))
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_rotaryencoder.py", {"GP2": 16, "GP3": 17},
                                          max_cycles=135000)
    assert be.chip._shadow[0x200] == 375 << 16
    lut = ns["IncrementalEncoder"]._state_look_up_table
    want = lut_model(lut, [3] + _quad_states())
    lines = [l for l in be.printed.splitlines() if l.startswith("Encoder:")]
    assert lines, be.printed
    assert int(lines[-1].split()[1]) == want, (lines, want)
    # the counter is monotone to its peak, and ends at the model's value after the 4 reverse steps
    vals = [int(l.split()[1]) for l in lines]
    assert max(vals) == lut_model(lut, [3] + _quad_states()[:8]), (vals, want)


def _digits_expect(ns):
    return [ns["DIGITS_WT"][0] & ~ns["COM_WT"][i] for i in range(4)]


@tp_test(ms=40)
async def test_tp_cp_7seg(dut):
    """pioasm_7seg.py: `out pins, 14` at 4 kHz (CLKDIV 15000), autopull 14, 14 pins from pin 0, fed by background_write
    (loop) from a live 4-word buffer. The pins step through the four multiplexed words, one per 15000 cycles, in
    buffer order. Host sleep (0.05 s) scaled by 1/20 so the window holds several rounds."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_7seg.py", {"GP9": 0},
                                          max_cycles=190000, sleep_scale=20, max_sleeps=1)
    assert be.chip._shadow[0x200] == 15000 << 16
    want = _digits_expect(ns)
    pins = list(range(14))
    # find the cycle of the first change away from reset values and sample mid-tick from there
    hist = sorted({c for p in pins for c, _ in log.pin(p)})
    seq = []
    last = None
    for c in hist:
        v = pad_word(log, pins, c + 100)
        if v != last:
            seq.append(v)
            last = v
    assert want[0] in seq, (want, seq[:8])
    k = seq.index(want[0])
    cyc = seq[k:k + 12]
    assert len(cyc) >= 9 and cyc == [want[i % 4] for i in range(len(cyc))], (cyc, want)
    # tick spacing
    chg = [c for c in hist if c > 20000]
    d = [b - a for a, b in zip(chg, chg[1:])]
    assert all(abs(x - 15000) <= 4 for x in d[:8]), d[:8]
    log.stop()


@tp_test(ms=40)
async def test_tp_cp_i2s_codec(dut):
    """pioasm_i2s_codec.py with its own prompts answered 16 bits, 48000 Hz, 2 channels, 2 sample sets: out pin 8,
    in pin 1 (looped back by the far end), BCLK 9, LRCLK 10; PIO clock 4 x 1.536 MHz (CLKDIV 9.765625).
    write_readinto() must read back what it wrote, as the script's own sample runs show (read == write)."""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0, uio=0xFF)
    loop = ExtBit(dut, "ext_uio", 1)

    async def wire():
        while True:
            await Edge(dut.uo_out)
            loop.value = int(dut.uo_out.value) & 1

    cocotb.start_soon(wire())
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_i2s_codec.py",
                                          {"D9": 8, "D10": 1, "D5": 9, "D6": 10}, max_cycles=300000,
                                          stdin_lines=["16", "48000", "2", "2"])
    # the script's print of the result uses the format spec f"{x:0{width / 4}x}" (a float precision), which
    # CPython rejects and CircuitPython accepts; it comes after write_readinto() has returned
    assert err is None or "Precision not allowed" in str(err), err
    assert be.chip._shadow[0x200] == (9 << 16) | (0xC4 << 8), hex(be.chip._shadow[0x200])  # 9 + 196/256
    assert list(ns["buffer_in"]) == ns["data"], (list(ns["buffer_in"]), ns["data"])
    log.stop()
