"""programs/dmx512: DMX512-A transmitter, decoded from pgsim's VCD by an independent decoder.

The decoder reads the DI pin (pad 8) and DE (pad 9) level changes, finds the break and the mark after
it, and samples each of the 11 bits of each slot at its centre (ANSI E1.11: 250 kbit/s, 8N2 slots).
The expected bytes are the channels that the test chose; the packet words come from host.py.
"""

import bisect
import importlib.util
import os
import random
import subprocess
import tempfile

import pytest

from owire_model import vcd_signals
from progtest import PGSIM, host_module, make_chip, needs_pgsim, program_path

DMX = host_module("dmx512")

CYC_PER_US = 60
BIT = 240  # cycles per bit: 4 us
SLOT = 11 * BIT  # 44 us


def _run(words, cycles, late_from=None, late_cycles=0):
    """Run dmx512 with the TX words (the first four with --tx, the rest pushed as the FIFO drains) and
    return the pad level changes as lists of (cycle, level) for DI (pad 8) and DE (pad 9)."""
    fd, vcd = tempfile.mkstemp(suffix=".vcd")
    os.close(fd)
    try:
        cmd = [PGSIM, "--program", program_path("dmx512"),
               "--config", os.path.join(os.path.dirname(program_path("dmx512")), "dmx512.config.json"),
               "--cycles", str(cycles), "--vcd", vcd]
        # The TX FIFO holds four words. Word k (k >= 4) is pushed when the PIO has taken word k-4.
        for k, w in enumerate(words):
            if k < 4:
                cmd += ["--tx", hex(w)]
            else:
                shift = late_cycles if (late_from is not None and k >= late_from) else 0
                cmd += ["--at", "%d:tx:0:%s" % ((k - 3) * 10560 - 2000 + shift, hex(w))]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        sig = vcd_signals(vcd, ["pad"])["pad"]
    finally:
        os.unlink(vcd)
    di = []
    prev = None
    for t, v in sig:
        lv = (v >> 8) & 1
        if lv != prev:
            di.append((t, lv))
            prev = lv
    return di


def _level(changes, times, t):
    i = bisect.bisect_right(times, t) - 1
    return changes[i][1] if i >= 0 else None


def _decode(di, end, n=None):
    """Return (break_us, mab_us, slots), where slots is the list of decoded bytes; a framing error
    (start bit not 0, or a stop bit not 1) raises. `end` is the last cycle of the run."""
    times = [t for t, _ in di]
    fall = next(i for i, (t, lv) in enumerate(di) if lv == 0 and i > 0)
    t_break = di[fall][0]
    t_mab = di[fall + 1][0]
    t_slot0 = di[fall + 2][0]
    break_us = (t_mab - t_break) / float(CYC_PER_US)
    mab_us = (t_slot0 - t_mab) / float(CYC_PER_US)
    slots = []
    i = 0
    while True:
        base = t_slot0 + i * SLOT
        if base + SLOT > end or (n is not None and i >= n):
            break
        bits = []
        for k in range(11):
            lv = _level(di, times, base + (k * BIT) + BIT // 2)
            bits.append(lv)
        if bits[0] != 0:
            raise AssertionError("slot %d: start bit is %r" % (i, bits[0]))
        if bits[9] != 1 or bits[10] != 1:
            raise AssertionError("slot %d: stop bits %r" % (i, bits[9:]))
        slots.append(sum(b << k for k, b in enumerate(bits[1:9])))
        i += 1
    return break_us, mab_us, slots


@needs_pgsim
def test_break_mab_and_slots_decode():
    channels = [0x55, 0xAA, 0x01]
    words = DMX.packet_words(channels)
    di = _run(words, 18000)
    break_us, mab_us, slots = _decode(di, 18000, n=4)
    assert 92.0 <= break_us <= 97.0, break_us  # E1.11 transmitter minimum break 92 us
    assert mab_us == 12.5, mab_us  # 50 ticks; E1.11 transmitter minimum mark after break 12 us
    assert slots == [0x00] + channels, slots  # start code 0, then the channels in order


@needs_pgsim
def test_slot_timing_is_measured_exactly():
    """Start bit 15 ticks (the slot's pull shares ticks), 8 data bits of 16 ticks, the two stop bits together 33 ticks:
    the slot pitch is 44.0 us. A start code and one channel of zeros: DI is low for 15 + 8 x 16 = 143 ticks = 2145 cycles
    (a tick is 250 ns = 15 cycles), then high for the 33 ticks = 495 cycles."""
    di = _run(DMX.packet_words([0x00]), 14000)
    fall = next(i for i, (t, lv) in enumerate(di) if lv == 0 and i > 0)
    assert di[fall + 1][0] - di[fall][0] == 5790  # the break: 386 ticks of 15 cycles
    assert di[fall + 2][0] - di[fall + 1][0] == 750  # the MAB: 50 ticks
    assert di[fall + 3][0] - di[fall + 2][0] == 143 * 15  # start bit and the 8 zero data bits
    assert di[fall + 4][0] - di[fall + 3][0] == 33 * 15  # the stop bits, until the next slot's start bit
    assert di[fall + 4][0] - di[fall + 2][0] == 2640  # the slot pitch, 44.0 us
    assert 15 * 15 == 225 and 8 * 16 * 15 == 1920  # start bit 3.75 us, data bits 4 us each


@needs_pgsim
def test_mark_before_break_and_five_channel_packet():
    channels = [0x12, 0x34, 0x56, 0x78, 0x9A]
    di = _run(DMX.packet_words(channels), 24000)
    assert di[1] == (di[1][0], 1)  # the first change is DI high: the mark before the break
    _, _, slots = _decode(di, 24000, n=len(channels) + 1)
    assert slots == [0] + channels


@needs_pgsim
def test_full_universe_512_channels_and_refresh():
    rnd = random.Random(7)
    channels = [rnd.randrange(256) for _ in range(512)]
    words = DMX.packet_words(channels)
    cycles = int((96.5 + 12.5 + 513 * 44.0) * CYC_PER_US) + 6000
    di = _run(words, cycles)
    break_us, mab_us, slots = _decode(di, cycles, n=513)
    assert len(slots) == 513, len(slots)
    assert slots == [0] + channels
    assert break_us >= 92 and mab_us >= 12
    # the host's refresh period for a full universe is at most 44 packets per second
    assert DMX.refresh_interval_us(513) >= 1e6 / 44.0 - 0.5
    assert DMX.packet_us(513) < DMX.refresh_interval_us(513)


def _breaks(di):
    """Indices into di where DI goes low for longer than 80 us (a break)."""
    return [i for i in range(len(di) - 1)
            if di[i][1] == 0 and di[i + 1][0] - di[i][0] > 80 * CYC_PER_US]


def _decode_packet(di, i, n):
    """Decode the packet whose break starts at change index i: n slots after the mark."""
    times = [t for t, _ in di]
    t_mab, t_slot0 = di[i + 1][0], di[i + 2][0]
    slots = []
    for s_i in range(n):
        base = t_slot0 + s_i * SLOT
        bits = [_level(di, times, base + k * BIT + BIT // 2) for k in range(11)]
        if bits[0] != 0 or bits[9] != 1 or bits[10] != 1:
            raise AssertionError("slot %d framing %r" % (s_i, bits))
        slots.append(sum(b << k for k, b in enumerate(bits[1:9])))
    return slots


def _two_packets(a, b, cycles):
    wa = DMX.packet_words(a)
    # the program holds DI high for MARK_US after the last slot, so the second packet's words are pushed that much later
    return _run(wa + DMX.packet_words(b), cycles, late_from=len(wa), late_cycles=int(DMX.MARK_US * CYC_PER_US))


@needs_pgsim
@pytest.mark.parametrize("a,b", [(1, 2), (2, 3), (3, 4), (4, 1), (5, 8)])
def test_back_to_back_packets_for_each_slot_count_mod_4(a, b):
    """Two packets back to back. The slot counts (start code included) are 2, 3, 4 and 5 (mod 4 = 2, 3, 0, 1).
    Before the fix, a packet whose slot count was a multiple of 4 read the next count word as data."""
    rnd = random.Random(a * 100 + b)
    ca = [rnd.randrange(256) for _ in range(a)]
    cb = [rnd.randrange(256) for _ in range(b)]
    cycles = int((DMX.packet_us(a + 1) + DMX.packet_us(b + 1) + DMX.MARK_US + 3000) * CYC_PER_US) + 6000
    di = _two_packets(ca, cb, cycles)
    brk = _breaks(di)
    assert len(brk) == 2, brk
    assert _decode_packet(di, brk[0], a + 1) == [0] + ca
    assert _decode_packet(di, brk[1], b + 1) == [0] + cb


@needs_pgsim
def test_back_to_back_511_then_512_channels():
    """511 channels (512 slots, a multiple of 4) followed by 512 channels (513 slots)."""
    rnd = random.Random(11)
    ca = [rnd.randrange(256) for _ in range(511)]
    cb = [rnd.randrange(256) for _ in range(512)]
    cycles = int((DMX.packet_us(512) + DMX.packet_us(513) + DMX.MARK_US + 3000) * CYC_PER_US) + 6000
    di = _two_packets(ca, cb, cycles)
    brk = _breaks(di)
    assert len(brk) == 2, brk
    assert _decode_packet(di, brk[0], 512) == [0] + ca
    assert _decode_packet(di, brk[1], 513) == [0] + cb


@needs_pgsim
@pytest.mark.parametrize("n", [1, 3, 4, 23, 24, 512])
def test_break_to_break_is_at_least_1204_us_for_back_to_back_packets(n):
    """E1.11 transmitter: break to break at least 1204 us (and at most 1 s). Short packets back to back were 345 to
    367 us apart before the program held the mark after the last slot. Also: the bytes still decode exactly."""
    rnd = random.Random(n)
    ca = [rnd.randrange(256) for _ in range(n)]
    cb = [rnd.randrange(256) for _ in range(n)]
    cycles = int((2 * DMX.packet_us(n + 1) + DMX.MARK_US + 3000) * CYC_PER_US) + 6000
    di = _two_packets(ca, cb, cycles)
    brk = _breaks(di)
    assert len(brk) == 2, brk
    b2b = (di[brk[1]][0] - di[brk[0]][0]) / float(CYC_PER_US)
    assert DMX.BREAK_TO_BREAK_MIN_US <= b2b <= 1e6, b2b
    assert abs(b2b - DMX.break_to_break_us(n + 1)) <= 1.0, b2b
    assert _decode_packet(di, brk[0], n + 1) == [0] + ca
    assert _decode_packet(di, brk[1], n + 1) == [0] + cb


def test_packet_words_packing():
    assert DMX.packet_words([1, 2, 3, 4, 5]) == [5, 0x03020100, 0x00000504]
    with pytest.raises(ValueError):  # at least one channel, at most 512
        DMX.packet_words([])
    with pytest.raises(ValueError):
        DMX.packet_words([0] * 513)


@needs_pgsim
def test_host_send_returns_slot_count():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    try:
        d = DMX.Dmx512(chip, wait=lambda us: None)
        assert d.send([0x10, 0x20]) == 3  # start code + two channels
    finally:
        t.close()
