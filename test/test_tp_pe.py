# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: pico-extras sdk-2.3.1 .pio programs. The program words come from the
# vendored .pio assembled by the official pioasm 2.3.1 (programs/third_party/generated/*.pioasm.json; pgasm gives
# the same JSON, checked by `dune build @programs/third_party/runtest`). The host side (what the C code in the same
# tree configures) is written here from that C code: the same shift settings, pins, divider formula and entry
# point. Expected values come from the program text, the C code and the protocol, never from the chip.
import json
from pathlib import Path

import cocotb

import tp_common as tp
from tp_common import PadLog, run_thread, runs, start, HZ, tp_test, Wave
from proto_common import ExtBit, ext_reset

GEN = Path(__file__).resolve().parent.parent / "programs" / "third_party" / "generated"


def pe_words(jname, pname):
    d = json.load(open(GEN / f"{jname}.pioasm.json"))
    p = next(p for p in d["programs"] if p["name"] == pname)
    return p, [int(i["hex"], 16) for i in p["instructions"]]


def pe_program(jname, pname, *, out_right=True, autopull=False, pull_thresh=32, fjoin_tx=False, autopush=False,
               push_thresh=32, in_right=True, clkdiv=None):
    import polyglot as pg
    p, words = pe_words(jname, pname)
    ss = p["sideset"]
    sc = (((pull_thresh & 31) << 25) | ((push_thresh & 31) << 20) | ((1 if out_right else 0) << 19)
          | ((1 if in_right else 0) << 18) | ((1 if autopull else 0) << 17) | ((1 if autopush else 0) << 16)
          | ((1 if fjoin_tx else 0) << 30))
    return pg.Program(words, name=pname, wrap_target=p["wrapTarget"], wrap=p["wrap"],
                      side_count=ss["size"] if ss else 0, side_opt=bool(ss and ss["optional"]),
                      side_pindir=bool(ss and ss["pindirs"]), shiftctrl=sc, clkdiv=clkdiv), p


def start_pe(be, prog, p, *, sm_id=0, entry=None, out_base=None, out_count=None, sideset_base=None, pins_dir=(),
             in_base=None, set_base=None, set_count=None, jmp_pin=None):
    """pio_sm_init + pindirs + clear pins + jmp to the entry, as the C init code does; the SM is then enabled by
    the caller after the first words are queued."""
    chip = be.chip
    h = chip.load(prog)
    kw = {}
    if out_base is not None:
        kw.update(out_base=out_base, out_count=out_count)
    if sideset_base is not None:
        kw["sideset_base"] = sideset_base
    if in_base is not None:
        kw["in_base"] = in_base
    if set_base is not None:
        kw.update(set_base=set_base, set_count=set_count)
    if jmp_pin is not None:
        kw["jmp_pin"] = jmp_pin
    sm = chip.sm(sm_id)
    if entry is not None:
        kw["entry"] = entry
    sm.init(h, **kw)
    mask = 0
    for pin in pins_dir:
        mask |= 1 << pin
    sm.set_pindirs_with_mask(mask, mask)
    sm.set_pins_with_mask(0, mask)
    return sm


def div_fixed(d):
    """pio_sm_set_clkdiv_int_frac(div >> 8, div & 0xff) with div an integer in 1/256 units -> (int, frac)."""
    return (d >> 8, d & 0xFF)


def rising(hist):
    return [c for (c, v), (c0, v0) in zip(hist[1:], hist) if v == 1 and v0 == 0]


def i2s_words(log, end, bclk, ws, sd):
    """Philips I2S decoder written from the spec: data and WS change on the falling BCLK edge; SD is sampled at
    the rising edge; the MSB of a word comes one BCLK after WS changes. Returns [(ws, 16-bit word)] for every
    complete 16-bit segment."""
    w, d = Wave(log.pin(ws), end), Wave(log.pin(sd), end)
    out, cur, last, started = [], [], None, False
    for c in rising(log.pin(bclk)):
        wv = w.at(c - 0.5)
        if last is not None and wv != last:  # WS changed: this edge still carries the old word's last bit
            if started:
                cur.append(d.at(c - 0.5))
            if len(cur) == 16:
                out.append((last, int("".join(map(str, cur)), 2)))
            cur = []
            started = True
        elif started:
            cur.append(d.at(c - 0.5))
        last = wv
    return out


async def _i2s(dut, pname, jname, clk_pins, name):  # pname: program, jname: JSON file
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    fs = 44100
    div = 60_000_000 * 4 // fs  # audio_i2s.c: system_clock_frequency * 4 / sample_freq (integer, 24.8 fixed)
    frames = [0x8001_7FFE, 0x1234_ABCD, 0xFFFF_0000, 0x5555_AAAA, 0x0F0F_F0F0, 0xDEAD_BEEF]

    def fn(be, sim):
        prog, p = pe_program(jname, pname, out_right=False, autopull=True, pull_thresh=0, fjoin_tx=True,
                             clkdiv=div_fixed(div))
        sm = start_pe(be, prog, p, out_base=8, out_count=1, sideset_base=9, pins_dir=(8, 9, 10),
                      entry=p["publicLabels"]["entry_point"])
        be._push_words(0, frames)
        sm.active(1)
        be.idle(1.0 * len(frames) * HZ / fs)
        return div

    div_, be, sim = await run_thread(dut, link, fn, max_cycles=18000)
    return log, be, sim, frames, div


def _check_i2s(log, be, sim, frames, div, bclk, ws):
    assert be.chip._shadow[0x200] == (21 << 16) | (66 << 8), hex(be.chip._shadow[0x200])
    end = sim.cycle()
    want = 2 * div / 256  # BCLK period: 2 PIO ticks
    edges = rising(log.pin(bclk))
    per = [b - a for a, b in zip(edges, edges[1:])]
    assert all(abs(p - want) <= 1.01 for p in per[:60]), (per[:6], want)
    lr = [c for (c, v), (c0, v0) in zip(log.pin(ws)[1:], log.pin(ws)) if v != v0]
    halves = [b - a for a, b in zip(lr, lr[1:])]
    assert all(abs(h - 16 * want) <= 2 for h in halves[1:8]), (halves[:6], 16 * want)
    words = i2s_words(log, end, bclk, ws, 8)
    got = [(ws_, hex(v)) for ws_, v in words]
    print("I2S words (ws, word):", got[:12])
    # expected from the program: the first 16 bits of each pushed word go out while LRCLK is 1 (right), the last
    # 16 while LRCLK is 0 (left)
    exp = []
    for f in frames:
        exp += [(1, f >> 16), (0, f & 0xFFFF)]
    exp = exp[1:]  # the first right-channel segment (0x8001) starts at the SM start, before WS has an edge to decode
    k = next((i for i in range(len(words)) if words[i:i + 2] == exp[:2]), None)
    assert k is not None, (got[:8], exp[:4])
    n = min(len(words) - k, len(exp))
    assert n >= 8 and words[k:k + n] == exp[:n], (got, exp)
    ch = {"sck": log.pin(bclk), "ws": log.pin(ws), "sd": log.pin(8)}
    sg_l = tp.sigrok_decode(ch, end, "i2s", "sck=sck:ws=ws:sd=sd", "left")
    sg_r = tp.sigrok_decode(ch, end, "i2s", "sck=sck:ws=ws:sd=sd", "right")
    if sg_l is not None:
        lv = [int(x.split(":")[1], 16) for x in sg_l]
        rv = [int(x.split(":")[1], 16) for x in sg_r]
        wl = [f & 0xFFFF for f in frames]
        wr = [f >> 16 for f in frames]
        assert len(lv) >= 4 and lv[:4] == wl[:4], (lv, wl)
        assert rv[:3] == wr[1:4], (rv, wr)
    log.stop()


@tp_test(ms=40)
async def test_tp_pe_audio_i2s(dut):
    """pico-extras audio_i2s.pio: out pins data (pin 8), side-set base pin 9 (bit0 = BCLK, pin 9; bit1 = LRCLK,
    pin 10), autopull 32 shift left, TX FIFO joined, divider = sysclk*4/fs as 24.8 fixed (audio_i2s.c) at 44.1 kHz
    = 21 + 66/256. Six frames queued. Checks: the divider written; BCLK period 2 ticks; LRCLK half period 16
    BCLK; data bits of each word, decoded by the test's own I2S decoder (written from the Philips spec) and sigrok
    i2s: the high half of each pushed word is the right channel (LRCLK 1), the low half the left."""
    log, be, sim, frames, div = await _i2s(dut, "audio_i2s", "audio_i2s", (9, 10), "i2s")
    _check_i2s(log, be, sim, frames, div, 9, 10)


@tp_test(ms=40)
async def test_tp_pe_audio_i2s_swapped(dut):
    """pico-extras audio_i2s_swapped (side-set bit0 = LRCLK on pin 9, bit1 = BCLK on pin 10); same configuration and
    checks as audio_i2s with the two clock pins exchanged."""
    log, be, sim, frames, div = await _i2s(dut, "audio_i2s_swapped", "audio_i2s", (9, 10), "i2s")
    _check_i2s(log, be, sim, frames, div, 10, 9)


# ---------------------------------------------------------------------------------------------
# audio_pwm.pio: waveform model written from the program text.
# ---------------------------------------------------------------------------------------------
def pwm_model(words, bits_per_iter, iters):
    """Per-cycle pin level of pwm_one_bit_dither (bits_per_iter 1, 16 iterations per word) or pwm_two_bit_dither
    (3 bits, 5 iterations), clock divider 1. A word is q | (127 - q) << 7 | dither << 14.
    pull, out isr 7, out y 7 : 3 cycles, pin unchanged (low here: it was low at the end of the last word)
    per iteration: `out pins, 1` x bits (pin = the bit), `mov x, isr side 1` (1), `jmp x--` q+1 cycles (1),
    `mov x, y side 0` (0), `jmp x--` y+1 = 128 - q cycles (0), `jmp !osre delay` (0) and, if more bits follow,
    `nop [2]` 3 cycles (0). The sideset is optional: instructions without one leave the pin."""
    lv = []
    for w in words:
        q = w & 0x7F
        lv += [0, 0, 0]
        d = w >> 14
        for it in range(iters):
            for _ in range(bits_per_iter):
                lv.append(d & 1)
                d >>= 1
            lv += [1] * (1 + q + 1)
            lv += [0] * (1 + (128 - q) + 1)
            if it != iters - 1:
                lv += [0, 0, 0]
    return lv


def mkword(q, dither):
    return q | ((127 - q) << 7) | (dither << 14)


async def _pwm(dut, pname, bits, iters, thresh, words):
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)

    def fn(be, sim):
        prog, p = pe_program("audio_pwm", pname, out_right=True, autopull=False, pull_thresh=thresh,
                             clkdiv=(1, 0))
        sm = start_pe(be, prog, p, out_base=8, out_count=1, sideset_base=8, pins_dir=(8,),
                      entry=p["publicLabels"]["entry_point"] if pname == "pwm_one_bit_dither" else 9)
        be._push_words(0, words[:4])
        sm.active(1)
        be._push_words(0, words[4:])
        be.idle(len(words) * (3 + iters * (136 if bits == 1 else 138)) + 200)
        return None

    _, be, sim = await run_thread(dut, link, fn, max_cycles=len(words) * 2300 + 4000)
    end = sim.cycle()
    wv = Wave(log.pin(8), end)
    model = pwm_model(words, bits, iters)
    rises = rising(log.pin(8))
    first_m = next(i for i in range(1, len(model)) if model[i] and not model[i - 1])
    shift = rises[0] - first_m
    n = len(model) - 40
    bad = [i for i in range(n) if wv.at(shift + i + 0.5) != model[i]]
    assert not bad, (len(bad), bad[:10], shift)
    log.stop()
    return n


@tp_test(ms=40)
async def test_tp_pe_audio_pwm_1bit(dut):
    """pico-extras audio_pwm.pio, pwm_one_bit_dither: out pins and side-set on the same pin (8), shift right, no
    autopull, threshold CMD_BITS + CYCLES_PER_SAMPLE = 14 + 16 = 30 (audio_pwm.c, sample_encoding.h), divider left at
    1 (audio_pwm.c sets none), entry point as the C code jumps to. Six command words (MAKE_CMD(q) | 16 dither bits << 14)
    with different q and dither patterns. The pin waveform for the whole run equals the cycle model written from
    the program text (136 cycles per dither bit, high q + 2 cycles plus the dither bit)."""
    words = [mkword(10, 0xA5C3), mkword(100, 0x0F0F), mkword(64, 0xFFFF), mkword(3, 0x0000), mkword(127, 0x1234),
             mkword(0, 0x8001)]
    n = await _pwm(dut, "pwm_one_bit_dither", 1, 16, 30, words)
    assert n > 12000


@tp_test(ms=40)
async def test_tp_pe_audio_pwm_2bit(dut):
    """pico-extras audio_pwm.pio, pwm_two_bit_dither (noise shaping build): three dither bits per loop, 15 dither
    bits per word, threshold 14 + 15 = 29, same divider. The pin waveform equals the cycle model from the program text."""
    words = [mkword(10, 0x5A5A), mkword(100, 0x7FFF), mkword(64, 0x0001), mkword(3, 0x2AAA), mkword(127, 0x1234),
             mkword(0, 0x4001)]
    n = await _pwm(dut, "pwm_two_bit_dither", 3, 5, 29, words)
    assert n > 3000


# ---------------------------------------------------------------------------------------------
# audio_spdif.pio: the program is an NRZI emitter (level changes after a 1 bit, 2 PIO ticks per bit). The host
# (audio_spdif.c) feeds it a biphase-mark stream; here the stream is built from IEC 60958-1 (preambles B/M/W,
# 24-bit samples LSB first, V U C P bits, even parity over slots 4..31).
# ---------------------------------------------------------------------------------------------
PRE = {  # preamble half-cells for previous level 0 (IEC 60958-1 Table); inverted when the previous level is 1
    "Z": [1, 1, 1, 0, 1, 0, 0, 0],  # B, block start, channel 1
    "X": [1, 1, 1, 0, 0, 0, 1, 0],  # M, channel 1
    "Y": [1, 1, 1, 0, 0, 1, 0, 0],  # W, channel 2
}


def spdif_levels(frames, prev=1):
    """Half-cell levels of the frames [(left24, right24)]; first frame starts a block (Z)."""
    lv = []
    cur = prev

    def put(x):
        nonlocal cur
        lv.append(x)
        cur = x

    for fi, (l, r) in enumerate(frames):
        for ch, s in enumerate((l, r)):
            pre = ("Z" if fi == 0 else "X") if ch == 0 else "Y"
            cells = PRE[pre] if cur == 0 else [1 - c for c in PRE[pre]]
            for c in cells:
                put(c)
            bits = [(s >> i) & 1 for i in range(24)] + [0, 0, 0]  # audio (slots 4..27), V, U, C
            bits.append(sum(bits) & 1)  # parity: even over slots 4..31
            for b in bits:
                put(1 - cur)  # a transition at every cell boundary
                put(cur ^ b)  # and one mid-cell for a 1
    return lv


def spdif_words(lv, prev0=0):
    """NRZI bits for the program: level L_{k+1} = L_k xor b_k, L_0 = 0 (the state the C code jumps into)."""
    assert lv[0] == 0 and len(lv) % 32 == 0
    b = [lv[k] ^ lv[k + 1] for k in range(len(lv) - 1)] + [lv[-1] ^ 0]
    return [sum(b[32 * i + j] << j for j in range(32)) for i in range(len(b) // 32)]


@tp_test(ms=60)
async def test_tp_pe_audio_spdif(dut):
    """pico-extras audio_spdif.pio: side-set pin 8, shift right, autopull 32 (spdif_program_init); divider
    sysclk/fs as 24.8 fixed at 48 kHz = 4 + 226/256 (audio_spdif.c update_pio_frequency). A biphase-mark stream of 12
    frames built from IEC 60958 is the data. Checks: divider; the frame is 1250 +-2 cycles; sigrok's spdif decoder
    reads the 24-bit sample values back (left 0x123456 + i, right 0xABCDEF - i)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    frames = [(0x123456 + i, 0xABCDEF - i) for i in range(12)]
    lv = spdif_levels(frames)
    words = spdif_words(lv)
    assert len(words) == 4 * len(frames)
    div = 60_000_000 // 48000

    def fn(be, sim):
        prog, p = pe_program("audio_spdif", "audio_spdif", out_right=True, autopull=True, pull_thresh=0,
                             fjoin_tx=True, clkdiv=div_fixed(div))
        sm = start_pe(be, prog, p, sideset_base=8, pins_dir=(8,), entry=p["publicLabels"]["output_low"])
        be._push_words(0, words[:8])
        sm.active(1)
        be._push_words(0, words[8:])
        be.idle(len(frames) * 1250 + 400)

    _, be, sim = await run_thread(dut, link, fn, max_cycles=len(frames) * 1250 + 9000)
    assert be.chip._shadow[0x200] == (4 << 16) | (226 << 8), hex(be.chip._shadow[0x200])
    end = sim.cycle()
    h = log.pin(8)
    # the pin follows the level sequence at 2 ticks per half-cell: compare cell by cell against the model
    cell = 2 * div / 256
    t0 = next(c for c, v in h if c > 0 and v == 1) if lv[0] == 0 and 1 in lv else 0
    first_hi = lv.index(1)
    wv = Wave(h, end)
    bad = [k for k in range(len(lv) - 4) if wv.at(t0 - first_hi * cell + (k + 0.5) * cell) != lv[k]]
    assert not bad, (len(bad), bad[:10])
    # sigrok's S/PDIF decoder learns the three pulse widths from the first three pulses it sees, so the capture it
    # gets starts at the first W preamble (3, 2, 1 cells): the right channel of frame 0. What comes before is not data
    # it can use; every subframe after that is decoded and compared.
    ts = t0 - first_hi * cell + 64 * cell
    h2 = [(0, lv[63])] + [(c - ts + 1, v) for c, v in h if c >= ts - 2]
    sg = tp.sigrok_decode({"data": h2}, end - ts, "spdif", "data=data", "samples")
    print("SPDIF sigrok:", sg[:8] if sg else sg)
    if sg is not None:
        got = [int(x.split()[-1], 16) for x in sg]
        flat = [s_ for f in frames for s_ in f]  # L0, R0, L1, R1, ...
        assert len(got) >= 18, got
        k = flat.index(got[0])  # the decoder spends the first subframe learning; it must then follow the stream
        assert got == flat[k:k + len(got)] and k <= 3, (got[:8], flat[:8])
    log.stop()
