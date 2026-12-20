# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: the three Adafruit examples that need libraries outside the three pinned
# trees (7seg_fader: ulab and asyncio-driven; neopixel_bg: adafruit_pixelbuf; pulsegroup: ulab, adafruit_ticks,
# adafruit_motor). The script is NOT run. The assembly text is cut out of the vendored file, byte for byte, and
# assembled by the vendored adafruit_pioasm; the StateMachine arguments and data are written by hand from the
# script's own constructor and arithmetic. Rows are labelled "program unchanged; script not run".
import array
import re
import struct

import cocotb

import tp_common as tp
from tp_common import PadLog, run_thread, runs, start, tp_test, Wave, HZ, ws2812_frames
from proto_common import ext_reset

EX = tp.TP / "Adafruit_CircuitPython_PIOASM" / "examples"


def program_text(fname, start_pat):
    """The triple-quoted assembly string that follows start_pat in the vendored script (byte for byte)."""
    src = open(EX / fname).read()
    i = src.index(start_pat)
    j = src.index('"""', i) + 3
    k = src.index('"""', j)
    return src[j:k]


def run_window(be, cycles):
    """Keep servicing background writes for `cycles`; the run's cycle budget ends it."""
    from chip_backend import Stop
    try:
        be.sleep(cycles / HZ)
    except Stop:
        pass


def feed_window(be, sm, buf, cycles):
    """sm.background_write(loop=buf), then service it until the run's cycle budget ends (the feed itself may be what hits the
    budget when the SM drains the buffer as fast as the host link refills it)."""
    from chip_backend import Stop
    try:
        sm.background_write(loop=buf)
        be.sleep(cycles / HZ)
    except Stop:
        pass


def sm_for(be, text, **kw):
    import cp_shim
    cp_shim.install(be)
    import adafruit_pioasm
    import rp2pio
    prog = adafruit_pioasm.Program(text)
    return rp2pio.StateMachine(prog.assembled, **prog.pio_kwargs, **kw), prog


@tp_test(ms=40)
async def test_tp_cp_neopixel_bg(dut):
    """pioasm_neopixel_bg.py (program unchanged; script not run: needs adafruit_pixelbuf). Hand config from the script's
    constructor: no autopull, shift left, pull threshold 32, side-set pin 8, 12.8 MHz. Data as its _transmit() sends
    it: header (bit_count - 1, packed '>L' and byte-swapped by background_write(swap=True)), the pixel bytes (GRB order),
    padding, trailer 3840. Three pixels. The pin carries 72 bits with the script's timing comment (0: 4 of 16 ticks high,
    1: 9 of 16), decoded as GRB: 0a0000, 000a00, 00000a; then the long low (trailer)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    text = program_text("pioasm_neopixel_bg.py", "_program = Program(")

    def fn(be, sim):
        sm, prog = sm_for(be, text, auto_pull=False, first_sideset_pin=8, out_shift_right=False,
                          pull_threshold=32, frequency=12_800_000)
        n, bpp = 3, 3
        byte_count = bpp * n
        bit_count = byte_count * 8
        padding = -byte_count % 4
        header = struct.pack(">L", bit_count - 1)
        trailer = b"\0" * padding + struct.pack(">L", 3840)
        pixels = bytes([0x0A, 0, 0, 0, 0x0A, 0, 0, 0, 0x0A])  # G R B per pixel
        buf = header + pixels + trailer
        sm.background_write(memoryview(bytearray(buf)).cast("I"), swap=True)
        run_window(be, 26000)
        return None

    _, be, sim = await run_thread(dut, link, fn, max_cycles=30000, pinmap={8: 8})
    assert be.chip._shadow[0x200] == (4 << 16) | (0xB0 << 8), hex(be.chip._shadow[0x200])
    end = sim.cycle()
    h = log.pin(8)
    tick = HZ / 12.8e6
    r = [x for x in runs(h, end) if x[0] == 1]
    hi = [n for _, _, n in r][:72]
    assert len(hi) == 72, len(hi)
    assert all(abs(n - (9 * tick if n > 30 else 4 * tick)) <= 1.2 for n in hi), hi[:8]
    fr = ws2812_frames(h, end, thr_cycles=30, reset_cycles=3000)
    assert fr and len(fr[0]) >= 72, [len(f) for f in fr]
    bits = fr[0][:72]
    got = [int("".join(map(str, bits[24 * k:24 * k + 24])), 2) for k in range(3)]
    assert got == [0x0A0000, 0x000A00, 0x00000A], [hex(g) for g in got]
    sg = tp.sigrok_decode({"din": h}, end + 4000, "rgb_led_ws281x", "din=din", "rgb")
    if sg is not None:
        # sigrok's WS281x decoder reads the stream as G R B
        assert sg[:3] == ["#000a00", "#0a0000", "#00000a"], sg[:3]
    log.stop()


async def _pulsegroup(dut, cycles):
    """pioasm_pulsegroup.py (program unchanged; script not run: needs ulab, adafruit_ticks, adafruit_motor), with the script's
    own defaults: maxval 65535, period 0.02 s, so frequency round((1 + maxval) * 3 / period) = 9 830 400 and CLKDIV 6.1035
    (6 + 26.7/256), one count unit = 3 PIO ticks = 18.31 cycles, a period of 65536 units = 1 200 000 cycles. Hand config from
    PulseGroup.__init__: autopull 32, 2 output pins from pin 0. The stream is what PulseGroup.update() builds for two items
    (value 64 phase 0; value 128 phase 64: values and phases are the test's choice, small so that both pulses fall in the
    first 4000 cycles; the script's own stagger would put item 1 at phase 32768)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    text = program_text("pioasm_pulsegroup.py", "_program = adafruit_pioasm.Program(")
    maxval = 65535
    items = [(64, 0), (128, 64)]  # (value, phase)
    changes = {0: [0, 0]}
    for idx, (value, phase) in enumerate(items):
        mask = 1 << idx
        turn_on = phase % maxval
        turn_off = (value + phase) % maxval
        changes.setdefault(turn_on, [0, 0])[0] |= mask
        if turn_off < turn_on:
            changes[0][0] |= mask
        changes.setdefault(turn_off, [0, 0])[1] |= mask
    seq, old, value = [], 0, 0
    for time, (on, off) in sorted(changes.items()):
        if time != 0:
            seq.append(time - old - 1)
        old = time
        value = (value | on) & ~off
        seq.append(value)
    seq.append(maxval - old)
    buf = array.array("I", seq)

    def fn(be, sim):
        sm, prog = sm_for(be, text, frequency=round((1 + maxval) * 3 / 0.02), first_out_pin=0,
                          out_pin_count=2, auto_pull=True, pull_threshold=32)
        feed_window(be, sm, buf, cycles)

    _, be, sim = await run_thread(dut, link, fn, max_cycles=cycles + 10000, pinmap={0: 0, 1: 1})  # 10000 cycles of setup first
    sh = be.chip._shadow[0x200]
    assert sh >> 16 == 6 and (sh >> 8) & 0xFF in (26, 27), hex(sh)
    return log, sim.cycle()


@tp_test(ms=20)
async def test_tp_cp_pulsegroup(dut):
    """Bounded window of the first 6000 cycles of pioasm_pulsegroup.py with its default maxval and period (see _pulsegroup):
    divider read back; pin 1 high for 128 units. Pin 0's first pulse starts when the SM has its first word and ends when it has
    the next; the host link delivers a word per about 230 cycles, so that first pulse is 64 units plus up to two word times
    (the later periods, in the real-rate test, are exact)."""
    log, end = await _pulsegroup(dut, 6000)
    unit = 3 * (60e6 / 9830400)
    r0 = [(c, n) for lv, c, n in runs(log.pin(0), end) if lv == 1 and c > 0]
    r1 = [(c, n) for lv, c, n in runs(log.pin(1), end) if lv == 1 and c > 0]
    assert r0 and r1, (r0, r1)
    assert 64 * unit - 8 <= r0[0][1] <= 64 * unit + 500, r0
    assert abs(r1[0][1] - 128 * unit) <= 8, r1
    log.stop()


@tp_test(ms=700, slow=True)
async def test_tp_cp_pulsegroup_real(dut):
    """Three periods of pioasm_pulsegroup.py at the script's defaults: rise to rise of pin 0 is 65536 units = 1 199 616 cycles
    (the script's 20 ms = 1 200 000 cycles, to the 8-bit divider fraction), the pulse widths stay 64 and 128 units from the second period on."""
    log, end = await _pulsegroup(dut, 2_700_000)
    unit = 3 * (60e6 / 9830400)
    r0 = [(c, n) for lv, c, n in runs(log.pin(0), end) if lv == 1 and c > 0]
    assert len(r0) >= 3, r0
    # the first period carries the host's word latency (see the fast test); the later ones are the program's own
    # 60 MHz / 9 830 400 = 6.103515625 is not an 8-bit fraction: the neighbours are 6 + 26/256 and 6 + 27/256, so a period of
    # 65536 units is 3 x 65536 x 6.1015625 = 1 199 616 or 3 x 65536 x 6.10546875 = 1 200 384 cycles (the script's 1 200 000 +- 0.03%)
    assert (r0[2][0] - r0[1][0]) in (1_199_616, 1_200_384), r0
    assert all(abs(n - 64 * unit) <= 8 for _, n in r0[1:3]), r0
    r1 = [(c, n) for lv, c, n in runs(log.pin(1), end) if lv == 1 and c > 0]
    assert all(abs(n - 128 * unit) <= 8 for _, n in r1[:3]), r1
    log.stop()


@tp_test(ms=60)
async def test_tp_cp_7seg_fader(dut):
    """pioasm_7seg_fader.py (program unchanged; script not run: needs ulab and asyncio-driven LedFader). The program is
    _pio_source.format(n=14); hand config from LedFader.__init__: autopull 32 is overridden by pull_threshold 14 with
    auto_pull, 14 output pins from pin 0 (the script's pins 9..22 do not fit the chip's 15 outputs), frequency 125 MHz as written
    (the chip clamps to 60 MHz, CLKDIV 1). Stream: LedFader's [cathode|anode, cathode, level] triples for two LEDs
    plus the closing triple [0, 0, max_count - total], the delay words exactly as the script builds them (no scaling). The host link
    (about 230 cycles a word) cannot refill the FIFO at the SM's rate, so the SM stalls on `pull` between states; the check
    is that the program's states appear in stream order. Expected from the program: each triple writes pindirs = word0, then
    pins = word1; checked on the 8 bidirectional pads: output enable == word0 bits and the driven levels == word1."""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0, uio=0xFF)
    log = PadLog(dut)
    src = program_text("pioasm_7seg_fader.py", "_pio_source = ")
    text = src.format(n=14)
    COM1, COM2 = 1 << 7, 1 << 10
    SEGA, SEGB = 1 << 8, 1 << 12
    # LedFader with cathode_weights (SEGA, SEGB) and anode_weights (COM1,): the script's own index arithmetic
    cath, anod = [SEGA, SEGB], [COM1]
    levels = [40, 24]
    stream = []
    total = len(cath) * len(anod)
    for i, v in enumerate(levels):
        c, r = i % len(cath), i // len(cath)
        stream += [cath[c] | anod[r], cath[c], v]
        total = total - 1 + v if i == 0 else total - 1 + v
    max_count = 64 * len(levels)
    stream += [0, 0, max_count - (sum(levels))]
    buf = array.array("I", stream)

    def fn(be, sim):
        sm, prog = sm_for(be, text, frequency=125_000_000, first_out_pin=0, out_pin_count=14,
                          auto_pull=True, pull_threshold=14)
        feed_window(be, sm, buf, 100000)

    _, be, sim = await run_thread(dut, link, fn, max_cycles=110000, pinmap={k: k for k in range(14)})
    assert be.chip._shadow[0x200] == (1 << 16), hex(be.chip._shadow[0x200])
    rows = [(t, uo, uio, oe) for (t, uo, uio, oe) in log.rows]
    # stable states: a row held for >= 30 cycles
    stable = []
    for a, b in zip(rows, rows[1:]):
        if (b[0] - a[0]) / tp.CLK_PERIOD_PS >= 30:
            stable.append((a[3] & 0xFF, a[2] & 0xFF, a[1] & 0x3F))
    want = []
    for k in range(0, len(stream), 3):
        w0, w1 = stream[k], stream[k + 1]
        want.append((w0 & 0xFF, ((w1 & w0) | (~w0)) & 0xFF, (w1 >> 8) & 0x3F))
    # the settled states of the three triples (the intermediate states, after `mov pins, null` or the pindirs write,
    # last while the SM waits for the host to refill the FIFO and are not part of the stream)
    dd = [x for i, x in enumerate(stable) if i == 0 or x != stable[i - 1]]
    keep = [x for x in dd if x in want]
    i0 = next((i for i in range(len(keep)) if keep[i] == want[0]), None)
    assert i0 is not None, (dd[:14], want)
    seq = keep[i0:i0 + 6]
    cyc = [want[j % len(want)] for j in range(len(seq))]
    assert len(seq) >= 6 and seq == cyc, (seq, cyc)
    # the output enables follow word0 on the 8 bidirectional pads: pindirs 0xFF..0 ramp seen once at start (mov pins
    # null / the first pindirs write of 14 bits) is the program's own: pindirs = word0 for each triple
    log.stop()
