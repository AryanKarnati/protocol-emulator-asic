# SPDX-License-Identifier: Apache-2.0
#
# End-to-end DMX512 tests: the dmx512 program (programs/dmx512, DI = pin 8 = uo_out[0], DE = pin 9 =
# uo_out[1]) on src/polyglot.v, transmitting packets the host streams as the program's TX words
# (count word, then four slot bytes per word, as the program's NOTES.md describes). The bus is watched
# on the pads by a receiver: bus_models.dmx_receive, written from ANSI E1.11 (not from the program).
# Expected slot values are the bytes the test sent.
#
# Limits. The transmitter minimums checked are the BREAK and mark-after-break minimums of E1.11's
# transmitter timing: 92 us and 12 us, as the program's NOTES.md cites them from the Wikipedia
# tabulation of E1.11 (the ESTA PDF was not opened, HTTP 403). The slot time (11 bits at 250 kbit/s,
# 44 us) is the standard's frame; the receiver minimums (88 us, 8 us) are checked too.
#
# The receiver samples DI on every change (an Edge trigger on uo_out), so its times are exact in ps.

import os
import random

import cocotb
from cocotb.triggers import ClockCycles, Edge
from cocotb.utils import get_sim_time

import bus_models as bm
from prog_load import install
from proto_common import enable, pull_rx, push_tx, start, txf  # noqa: F401
from test import GATES, GL_SUBSET  # noqa: F401

CYC_PS = 16666  # one clk cycle at 60 MHz, in ps (test.CLK_PERIOD_PS)
US = bm.US
SLOT_US = 44  # 11 bits at 4 us
PAD_AFTER_US = 1282.75  # the program holds DI high after the last slot (break to break >= 1204 us)
BREAK_TX_MIN_US = 92  # E1.11 transmitter minimum for BREAK (from the program's NOTES)
MAB_TX_MIN_US = 12  # E1.11 transmitter minimum for mark-after-break: 12 us. Secondary sources only
# (OpenLighting DMX wiki and Microchip PIC DMX app note; the ESTA text was not reachable).
BREAK_TO_BREAK_MAX_US = 1_000_000  # the upper bound: 1 s between the start of one break and the next
BREAK_PROGRAM_US = 96.5  # the program's break (386 ticks of 250 ns)
# REGRESSION ONLY (not a spec value): the program's MAB as measured on the pins, 12.5 us = 50 ticks, as
# programs/dmx512/NOTES.md gives. The binding assertion is the spec minimum MAB_TX_MIN_US above.
MAB_PROGRAM_US = 12.5


# POLYGLOT_SLOW=1 registers the slow tests (dmx_slow_test): 512-channel and 511/512 back-to-back
# packets, about 24 ms of simulated time each. Without it they are not registered at all (no skip).
SLOW = os.environ.get("POLYGLOT_SLOW") == "1"


def dmx_test(fn=None, *, sim_ms=15):
    """A test of this module, with a simulated-time limit (sim_ms) so a stall fails instead of
    running on. Under GATES=yes only the name in test.GL_SUBSET runs."""
    def wrap(f):
        return cocotb.test(
            skip=GATES and f.__name__ not in GL_SUBSET,
            timeout_time=sim_ms * 1_000_000,
            timeout_unit="ns",
        )(f)
    return wrap(fn) if fn is not None else wrap


def dmx_slow_test(fn):
    """A slow test: registered only with POLYGLOT_SLOW=1 (the nightly job sets it)."""
    return dmx_test(fn, sim_ms=150) if SLOW else fn


def packet_words(channels):
    """The TX words of one packet (E1.11 slots: the start code 0x00 first, then the channels):
    the count word (slots - 1), then four slot bytes per word, byte 0 in bits 7:0."""
    data = bytes([0]) + bytes(channels)
    words = [len(data) - 1]
    for i in range(0, len(data), 4):
        w = 0
        for k, b in enumerate(data[i:i + 4]):
            w |= b << (8 * k)
        words.append(w)
    return words


def packet_us(slots):
    return BREAK_PROGRAM_US + MAB_PROGRAM_US + slots * SLOT_US


BREAK_TO_BREAK_MIN_US = 1204  # E1.11 transmitter: break-to-break at least 1204 us (receivers accept
# 1196). From secondary sources only (OpenLighting DMX wiki; Microchip PIC DMX app note table); the
# ESTA text was not reachable. Cited in test/README.md.


class DmxWatch:
    """Records every change of DI (uo_out[0]) and DE (uo_out[1]) as (time_ps, level)."""

    def __init__(self, dut):
        self.dut = dut
        self.di = []
        self.de = []
        self.stop = False

    def _levels(self):
        v = self.dut.uo_out.value
        try:
            v = int(v)
        except ValueError:
            return None
        return (v >> 0) & 1, (v >> 1) & 1

    async def run(self):
        while not self.stop:
            await Edge(self.dut.uo_out)
            lv = self._levels()
            if lv is None:
                continue
            t = get_sim_time("ps")
            if not self.di or self.di[-1][1] != lv[0]:
                self.di.append((t, lv[0]))
            if not self.de or self.de[-1][1] != lv[1]:
                self.de.append((t, lv[1]))


async def dmx_up(dut):
    link = await start(dut)
    watch = DmxWatch(dut)  # watches from reset release (before the install), for the DE series
    watch.t_reset = get_sim_time("ps")
    cocotb.start_soon(watch.run())
    await install(link, 0, "dmx512")
    watch.t_install = get_sim_time("ps")  # the DI line before this is the reset state, not a packet
    await enable(link, 1)
    await ClockCycles(dut.clk, 200)
    return link, watch


FIFO_WAIT_CYCLES = 400_000  # about 7 ms: a FIFO that does not drain in this time is a stall


async def send(dut, link, channels):
    """Stream one packet's words through the TX FIFO. A full FIFO that does not drain within
    FIFO_WAIT_CYCLES fails the test (proto_common.push_tx would wait forever)."""
    for w in packet_words(channels):
        for _ in range(FIFO_WAIT_CYCLES):
            if (await link.status()) & (1 << 4):
                break
            await ClockCycles(dut.clk, 1)
        else:
            raise AssertionError(f"TX FIFO stayed full for {FIFO_WAIT_CYCLES} cycles (program not draining)")
        await link.write(txf(0), w)


def receive(watch, t_end_ps):
    """The packets the receiver model reads from the DI changes up to t_end_ps."""
    changes = [c for c in watch.di if c[0] >= getattr(watch, "t_install", 0)]
    return bm.dmx_receive(changes, t_end_ps)


def break_starts(watch):
    """Times of the DI falls that start a BREAK: a low of at least 80 us after the fall."""
    out = []
    t_install = getattr(watch, "t_install", 0)
    for k, (t, v) in enumerate(watch.di[:-1]):
        if t >= t_install and v == 0 and (watch.di[k + 1][0] - t) >= 80 * US:
            out.append(t)
    return out


async def wait_packet(dut, slots, extra_us=200):
    await ClockCycles(dut.clk, int((packet_us(slots) + extra_us) * 1000 * 1000 / CYC_PS))


@dmx_test
async def test_dmx_break_and_mab_transmitter_minimums(dut):
    """One short packet: the BREAK is at least 92 us and the MAB at least 12 us (E1.11 transmitter
    minimums), and the program's own break and MAB times are 96.5 us and 12.5 us (regression value, measured on the pins)."""
    link, watch = await dmx_up(dut)
    try:
        await send(dut, link, [0x12, 0x34, 0xFF])
        await wait_packet(dut, 4)
        pk = receive(watch, get_sim_time("ps"))
        assert len(pk) == 1, f"packets {pk}"
        assert pk[0]["break_us"] >= BREAK_TX_MIN_US, f"break {pk[0]['break_us']} us"
        assert pk[0]["mab_us"] >= MAB_TX_MIN_US, f"MAB {pk[0]['mab_us']} us (spec minimum 12 us)"
        dut._log.info(f"measured MAB {pk[0]['mab_us']:.3f} us (regression value {MAB_PROGRAM_US} us)")
        assert abs(pk[0]["break_us"] - BREAK_PROGRAM_US) <= 0.5, pk[0]
        assert abs(pk[0]["mab_us"] - MAB_PROGRAM_US) <= 0.5, pk[0]  # regression vs the measured pin value
    finally:
        watch.stop = True


@dmx_test
async def test_dmx_start_code_and_short_universe(dut):
    """Start code 0x00 and three channels: each part measured on its own. The receiver reads 4 slots
    exactly; a mark between slots would move the start bits off the 44 us grid and give a framing
    error, so every slot decoding exactly means no mark between slots. The break and MAB are
    reported; the whole packet length is not used (the stop bits and the mark before the break are
    both high on the line)."""
    link, watch = await dmx_up(dut)
    try:
        channels = [0x12, 0x34, 0xFF]
        await send(dut, link, channels)
        await wait_packet(dut, 4)
        pk = receive(watch, get_sim_time("ps"))
        assert len(pk) == 1, pk
        assert pk[0]["slots"] == [0x00] + channels, [hex(s) for s in pk[0]["slots"]]
        assert pk[0]["break_us"] >= BREAK_TX_MIN_US, pk[0]
        assert pk[0]["mab_us"] >= MAB_TX_MIN_US, pk[0]
        dut._log.info(f"DMX parts: break {pk[0]['break_us']:.3f} us, MAB {pk[0]['mab_us']:.3f} us, "
                      f"slots {len(pk[0]['slots'])}")
    finally:
        watch.stop = True


CHANNEL_COUNTS = [1, 2, 3, 4]  # slot counts with the start code: 2, 3, 4, 5 (every residue mod 4)


@dmx_test
async def test_dmx_back_to_back_slot_counts_mod4(dut):
    """Back-to-back packets (no host gap) with 1, 2, 3 and 4 channels: slot counts with the start code
    2, 3, 4, 5, covering every residue mod 4. Every packet decodes with its exact slots, and each
    break and MAB meets the transmitter minimums. The 511 and 512 channel cases are in
    test_dmx_back_to_back_511_and_512 (slow)."""
    link, watch = await dmx_up(dut)
    try:
        rng = random.Random(0xB2B)
        payloads = [[rng.randrange(256) for _ in range(n)] for n in CHANNEL_COUNTS]
        for ch in payloads:
            await send(dut, link, ch)
        total = sum(packet_us(len(ch) + 1) + PAD_AFTER_US for ch in payloads)  # each mark is padded
        await ClockCycles(dut.clk, int((total + 200) * 1000 * 1000 / CYC_PS))
        pk = receive(watch, get_sim_time("ps"))
        assert len(pk) == len(payloads), f"packets {len(pk)}, want {len(payloads)}"
        for k, (got, ch) in enumerate(zip(pk, payloads)):
            assert got["slots"] == [0x00] + ch, f"packet {k} ({len(ch)} channels): slots differ"
            assert got["break_us"] >= BREAK_TX_MIN_US and got["mab_us"] >= MAB_TX_MIN_US, (k, got)
    finally:
        watch.stop = True


@dmx_slow_test
async def test_dmx_back_to_back_511_and_512(dut):
    """Back-to-back full packets: 511 and 512 channels (slot counts with the start code 512 and 513,
    residues 0 and 1 mod 4). About 50 ms of simulated time, so this is a slow test."""
    link, watch = await dmx_up(dut)
    try:
        rng = random.Random(0xB2C)
        payloads = [[rng.randrange(256) for _ in range(n)] for n in (511, 512)]
        for ch in payloads:
            await send(dut, link, ch)
        total = sum(packet_us(len(ch) + 1) + PAD_AFTER_US for ch in payloads)  # each mark is padded
        await ClockCycles(dut.clk, int((total + 200) * 1000 * 1000 / CYC_PS))
        pk = receive(watch, get_sim_time("ps"))
        assert len(pk) == len(payloads), f"packets {len(pk)}, want {len(payloads)}"
        for k, (got, ch) in enumerate(zip(pk, payloads)):
            assert got["slots"] == [0x00] + ch, f"packet {k} ({len(ch)} channels): slots differ"
            assert got["break_us"] >= BREAK_TX_MIN_US and got["mab_us"] >= MAB_TX_MIN_US, (k, got)
    finally:
        watch.stop = True


@dmx_test
async def test_dmx_break_to_break_minimum_short_packets(dut):
    """Two 4-slot packets sent back to back: the break-to-break time must be at least 1204 us
    (E1.11 transmitter). The program pads the mark after the last slot (1282.75 us), so a short
    packet is at least 1204 us from the next break. The measured time is logged."""
    link, watch = await dmx_up(dut)
    try:
        await send(dut, link, [0x11, 0x22, 0x33])
        await send(dut, link, [0x44, 0x55, 0x66])
        await ClockCycles(dut.clk, int(2500 * US / CYC_PS))  # both packets and their padded marks
        brk = break_starts(watch)
        assert len(brk) >= 2, brk
        b2b = (brk[1] - brk[0]) / US
        dut._log.info(f"DMX break-to-break {b2b:.1f} us (packets of 4 slots, no host gap)")
        assert b2b >= BREAK_TO_BREAK_MIN_US, f"break-to-break {b2b:.1f} us, minimum {BREAK_TO_BREAK_MIN_US}"
        assert b2b <= BREAK_TO_BREAK_MAX_US, f"break-to-break {b2b:.1f} us, maximum {BREAK_TO_BREAK_MAX_US}"
    finally:
        watch.stop = True


@dmx_test
async def test_dmx_de_series_around_packets(dut):
    """DE (uo_out[1], pin 9) during packets: logged relative to the first DI fall for the first and a
    later packet (cycle numbers, from reset release through the prologue, the first break edge, the
    MAB and the first slots). A transmitter's DE must be high while it sends the BREAK and the
    frame, so DE low at the first break is asserted."""
    link, watch = await dmx_up(dut)
    try:
        await send(dut, link, [0xA5, 0x5A])
        await send(dut, link, [0x3C])
        await ClockCycles(dut.clk, int(2500 * US / CYC_PS))  # the second packet is after the padded mark
        t_end = get_sim_time("ps")
        pk = receive(watch, t_end)
        assert len(pk) == 2, pk
        first_break = break_starts(watch)[0]
        rel = lambda t: round((t - first_break) / CYC_PS, 1)  # noqa: E731
        series = [(rel(t), lv) for t, lv in watch.de]
        brk_levels = [(round((t - first_break) / CYC_PS, 1), [lv for tt, lv in watch.de if tt <= t][-1])
                      for t in break_starts(watch)]
        dut._log.info(f"DE changes (clk cycles from first DI fall, DE level), reset release at "
                      f"{round((first_break - watch.t_reset) / CYC_PS, 1)} cycles before the first fall: {series[:40]}")
        dut._log.info(f"DE level at each break start (cycles from first DI fall, DE): {brk_levels}")
        de_at = lambda t: [lv for tt, lv in watch.de if tt <= t][-1] if any(tt <= t for tt, _ in watch.de) else 0  # noqa: E731
        assert de_at(first_break) == 1, f"DE low at the first break: series {series[:12]}"
        # DE must be high over every interval from the first break to the end of the last slot's last
        # stop bit: the break, the MAB and every slot of every packet (a low during a stop bit fails)
        brk = break_starts(watch)
        t_end_last = brk[len(pk) - 1] + int((pk[-1]["break_us"] + pk[-1]["mab_us"]
                                             + len(pk[-1]["slots"]) * SLOT_US) * US)
        lows = [(rel(t), lv) for t, lv in watch.de if first_break <= t <= t_end_last and lv == 0]
        assert not lows, f"DE low inside a packet (cycles from the first DI fall, DE): {lows[:8]}"
    finally:
        watch.stop = True


@dmx_slow_test
async def test_dmx_full_universe_512_channels(dut):
    """A full universe (512 channels, 513 slots) with a seeded random payload, streamed through the
    TX FIFO. The receiver reads every slot exactly (no framing error on the 44 us grid, so no mark
    between slots), and the BREAK and MAB meet the transmitter minimums."""
    link, watch = await dmx_up(dut)
    try:
        rng = random.Random(0x5EED)
        channels = [rng.randrange(256) for _ in range(512)]
        await send(dut, link, channels)
        await wait_packet(dut, 513, extra_us=100)
        pk = receive(watch, get_sim_time("ps"))
        assert len(pk) == 1, f"packets {len(pk)}"
        assert pk[0]["slots"] == [0x00] + channels, "a slot differs from the payload"
        assert pk[0]["break_us"] >= BREAK_TX_MIN_US and pk[0]["mab_us"] >= MAB_TX_MIN_US, pk[0]
    finally:
        watch.stop = True
