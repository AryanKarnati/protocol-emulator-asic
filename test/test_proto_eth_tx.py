# SPDX-License-Identifier: Apache-2.0
#
# programs/eth_udp_tx on the chip's TD pair (protocols block 6, tests lane B, phase 2 Ethernet).
#
# The program (one SM, TD+ on pin 6 = uio[6], TD- on pin 7 = uio[7] through TX_DIFF) sends
# Ethernet II frames at 10 Mbit/s, Manchester per IEEE 802.3 (1 low then high), with the FCS
# added by the LCU, and normal link pulses while idle. The host builds each frame with
# sw/host/ethernet.py and streams it through the TX FIFO over the SPI link at 15 MHz (clk/4)
# with the 8-word FIFO joined and burst top-ups.
#
# Units under test: programs/eth_udp_tx and sw/host/ethernet.py. Expectations come from
# IEEE 802.3 (only as far as known, see eth10.py), RFC 791, RFC 768, zlib's crc32 and eth10.py.
# The frame bytes are also built here, without the library, and compared with the library's.
#
# Standards values used. The clause text is not available offline, so these are UNVERIFIED:
# bit time 100 ns (6 cycles at 60 MHz), 9.6 us interframe gap (576 cycles), normal link pulse
# 100 ns wide, about 16 ms apart. The interval test needs about 1 M cycles and runs with
# ETH_LONG=1.
#
# Feed. Each frame's LCU_CRC preset (ethernet.PREAMBLE_CRC_PRESET) is written before its header.
# Two frames back to back cannot be fed this way over the link: the next preset must land
# between the first frame's FCS and the next preamble (at least 576 cycles, 9.6 us; the measured
# gap is 582 cycles), while the next frame's header is already queued behind the first frame's
# last words, and the 8-word FIFO cannot hold both. That test is therefore not here; see the report.

import os
import struct
import sys
from pathlib import Path

import cocotb
from cocotb.utils import get_sim_time
from cocotb.triggers import ClockCycles, ReadOnly, RisingEdge

import eth10 as e
from proto_common import configure_sm, enable, load_program, start
from test import A_FDEBUG, A_FLEVEL, GATES, O_EXT, sm, txf
import json

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"
SW_HOST = Path(__file__).resolve().parent.parent / "sw" / "host"
sys.path.insert(0, str(SW_HOST))
import ethernet as lib  # noqa: E402  (the library under test)

CELL = 6  # cycles per 100 ns bit cell at 60 MHz
IFG_MIN = 576  # 9.6 us interframe gap in cycles (UNVERIFIED value, see module comment)
NLP_WIDTH = 6  # 100 ns in cycles (UNVERIFIED value)
DEPTH = 8  # joined TX FIFO
WORD_CYC = 32 * CELL  # cycles per 32-bit word on the wire (192)
LONG = os.environ.get("ETH_LONG") == "1"

O_LCU_CFG, O_LCU_POLY, O_LCU_RXCFG, O_LCU_CRC = 0x1C, 0x20, 0x24, 0x28
MAC_SRC = bytes([0x02, 0x00, 0x00, 0x00, 0x00, 0x01])


def lcu_test(fn):
    return cocotb.test(skip=GATES, timeout_time=400_000_000, timeout_unit="ns")(fn)


def expected_frame(payload, sport, dport):
    """The frame from the destination MAC to the padding, built here from RFC 791 and RFC 768,
    without the library. Zero padding to 60 bytes (the minimum less the FCS)."""
    udp_len = 8 + len(payload)
    head = struct.pack(">HHHH", sport, dport, udp_len, 0)
    pseudo = bytes([255, 255, 255, 255, 255, 255, 255, 255, 0, 17]) + struct.pack(">H", udp_len)
    csum = e.ipv4_checksum(pseudo + head + payload) or 0xFFFF  # RFC 768: a zero sum is sent as ffff
    udp = head[:6] + struct.pack(">H", csum) + payload
    ip = bytearray(20)
    ip[0] = 0x45
    ip[2:4] = struct.pack(">H", 20 + len(udp))
    ip[8] = 64
    ip[9] = 17
    ip[12:16] = bytes(4)  # source 0.0.0.0 (the library's default)
    ip[16:20] = bytes([255, 255, 255, 255])
    ip[10:12] = struct.pack(">H", e.ipv4_checksum(bytes(ip)))
    eth = b"\xff" * 6 + MAC_SRC + b"\x08\x00" + bytes(ip) + udp
    if len(eth) < 60:
        eth += bytes(60 - len(eth))
    return eth


async def load_eth(link, *, joined):
    """The program and its SM config. programs/eth_udp_tx/NOTES.md gives the pins and the
    shape: clkdiv 1.0, wrap 31, OUT_BASE 6 with OUT_COUNT 1, SET_BASE 6 with SET_COUNT 2,
    autopull at 32 bits, shift right. The JSON has no SM config, so the register values here are
    the RP2040 layout of docs/chip.md. LCU_CFG (TX_CODE Manchester, TX_DIFF) and the LCU
    registers come from the program's JSON."""
    j = json.loads((PROGRAMS / "eth_udp_tx" / "eth_udp_tx.json").read_text())["programs"][0]
    prog = {"words": [int(i["hex"], 16) for i in j["instructions"]], "lcu": j["lcu"]}
    await load_program(link, prog["words"], origin=0)
    shift = 0x0008_0000 | 0x0002_0000 | (0x4000_0000 if joined else 0)  # OUT right, autopull, join
    pinctrl = 6 | (6 << 5) | (2 << 26) | (1 << 20)  # OUT_BASE, SET_BASE, SET_COUNT, OUT_COUNT
    await configure_sm(link, 0, clkdiv=0x0001_0000, execctrl=31 << 12, shiftctrl=shift,
                       pinctrl=pinctrl)
    await link.write(sm(0, O_EXT), 0)
    lcu = prog["lcu"]
    await link.write(sm(0, O_LCU_CFG), lcu["LCU_CFG"] & 0x00FF_FFFF)
    await link.write(sm(0, O_LCU_POLY), lcu["LCU_POLY"])
    await link.write(sm(0, O_LCU_RXCFG), lcu["LCU_RXCFG"])


class PairLog:
    """The TD pair at every rising edge, after the edge: TD+ is uio_in[6], TD- is uio_in[7]."""

    def __init__(self, dut):
        self.dut = dut
        self.p = []
        self.m = []
        self._task = None

    def start(self):
        self._task = cocotb.start_soon(self._run())
        return self

    async def _run(self):
        while True:
            await RisingEdge(self.dut.clk)
            await ReadOnly()
            v = str(self.dut.uio_in.value)
            if "x" in v.lower() or "z" in v.lower():
                continue
            n = int(v, 2)
            self.p.append((n >> 6) & 1)
            self.m.append((n >> 7) & 1)

    def stop(self):
        if self._task is not None:
            self._task.cancel()


def classify(log):
    """One state per cycle: 'D' driving differentially (TD+ != TD-), 'I' both low (TP_IDL), 'X'
    both high (not a valid state)."""
    out = []
    for p, m in zip(log.p, log.m):
        out.append("D" if p != m else ("I" if p == 0 else "X"))
    return "".join(out)


def runs_of(states):
    """Run-length encoding: list of (start, length, state)."""
    out = []
    i = 0
    while i < len(states):
        j = i
        while j < len(states) and states[j] == states[i]:
            j += 1
        out.append((i, j - i, states[i]))
        i = j
    return out


FRAME_RUN_MIN = 100  # samples: a frame's differential run is long, an NLP pulse is 6 cycles


def _first_wire_sample(wire):
    """Index of the start of the frame on the pair: the first differential run that lasts at least
    FRAME_RUN_MIN samples (the preamble). A link pulse is a 6-cycle differential run, so it is not
    taken. A run that has not ended yet and is still short gives None, and is looked at again."""
    i = getattr(wire, "scan", 0)
    n = len(wire.p)
    while i < n:
        if wire.p[i] == wire.m[i]:
            i += 1
            continue
        j = i
        while j < n and wire.p[j] != wire.m[j]:
            j += 1
        if j - i >= FRAME_RUN_MIN:
            wire.scan = i
            return i
        if j >= n:  # the run is still going and not long enough yet
            wire.scan = i
            return None
        i = j
    wire.scan = i
    return None


async def feed_frame(dut, link, words, wire, depth=DEPTH, max_wait=80_000):
    """Timed feed of one frame, with no FIFO level read, synchronised to the wire. The drain clock
    starts at the first differential sample on the pair (the preamble's start, which is after the
    program's poll: a fixed start offset drifts with the poll phase). From there the SM drains one
    word per 192 cycles (32 bits at one bit cell of 6 cycles). The host pushes `depth` words before
    the enable, and then writes only words that fit: after `now - start` cycles the FIFO has
    drained at most (now - start) // 192 words, so the host keeps one word of margin. A word-aligned
    frame's dummy is one of `words` (tx_words), so it is drained at its own 192 cycles. Nothing is
    written before the start (the FIFO stays full). Returns the number of bursts."""
    pushed = depth
    rest = list(words[depth:])
    bursts = 0
    origin = None
    waited = 0
    while rest:
        if origin is None:
            origin = _first_wire_sample(wire)
            if origin is None:
                if waited > max_wait:
                    raise AssertionError("feed: no frame on the pair")
                await ClockCycles(dut.clk, WORD_CYC // 2)
                waited += WORD_CYC // 2
                continue
        now = len(wire.p)  # the sample index of this cycle
        drained = max(0, (now - origin) // WORD_CYC - 1)
        allowed = depth + drained - pushed
        if allowed <= 0:
            await ClockCycles(dut.clk, WORD_CYC // 2)
            continue
        take = min(allowed, len(rest))
        await link.write(txf(0), *rest[:take], fixed=True)
        rest = rest[take:]
        pushed += take
        bursts += 1
    return bursts


async def send_frame(dut, frame, *, watch_cycles=3000):
    """Program up, preset, push the head, enable, stream the rest, and wait for the wire.
    Returns the PairLog (stopped) and the top-up count."""
    link = await start(dut, sck_half=2, cs_high=4)
    await load_eth(link, joined=True)
    log = PairLog(dut).start()
    words = lib.tx_words(frame)
    await link.write(sm(0, O_LCU_CRC), lib.PREAMBLE_CRC_PRESET)
    await link.write(A_FDEBUG, 1 << 24)  # clear TXSTALL (sticky, written as 1)
    await link.write(txf(0), *words[:DEPTH], fixed=True)
    await enable(link, 1)
    tops = await feed_frame(dut, link, words, log)
    st = await link.reg(A_FDEBUG)
    assert not (st >> 24) & 1, "TXSTALL: the TX FIFO ran dry mid-frame"
    await ClockCycles(dut.clk, len(words) * 32 * CELL + watch_cycles)
    log.stop()
    return log, tops


def check_frame(name, log, frame):
    """Decode the first frame on the pair and check it against the frame the library built."""
    states = classify(log)
    frames = [r for r in runs_of(states) if r[2] == "D" and r[1] > 200]
    assert frames, f"{name}: no frame on the pair"
    start, length, _ = frames[0]
    p = log.p[start:start + length]
    m = log.m[start:start + length]
    assert all(a != b for a, b in zip(p, m)), f"{name}: TD+ and TD- equal inside the frame"
    d = e.decode_frame(list(p), CELL)
    assert d["decode_errors"] == 0, f"{name}: undecodable cells inside the frame"
    assert d["fcs_ok"], f"{name}: FCS (zlib.crc32) failed"
    bits, _ = e.manchester_decode(list(p), CELL)
    s = e.find_frame_start(bits)
    assert s is not None and s >= 64, f"{name}: no preamble and SFD"
    assert bits[s - 64:s] == e.bytes_to_bits_lsb(bytes([0x55] * 7 + [0xD5])), \
        f"{name}: preamble and SFD are not 7 x 0x55 then 0xD5"
    assert d["body"] == frame, f"{name}: decoded bytes differ from the library's frame"
    eth = e.parse_ethernet_ii(d["body"])
    assert eth["dst"] == b"\xff" * 6 and eth["ethertype"] == 0x0800, name
    ip = e.parse_ipv4_udp(eth["payload"])
    assert ip["header_checksum_ok"], f"{name}: IPv4 header checksum"
    assert ip["dst"] == b"\xff" * 4 and ip["proto"] == 17, name
    assert ip.get("udp_checksum_ok", True), f"{name}: UDP checksum"
    tot = 14 + ip["total_len"]
    assert not any(d["body"][tot:]), f"{name}: padding after the IP datagram is not zero"
    return start, length, d, ip


@lcu_test
async def test_eth_tx_library_frame_matches_rfc_layout(dut):
    """The library's frame() equals the frame built here from RFC 791 and 768, for the three
    payload lengths the chip tests send (0, 33, 1472)."""
    for n in (0, 33, 1472):
        payload = bytes((i * 37 + 11) & 0xFF for i in range(n))
        theirs = bytes(lib.frame(payload, MAC_SRC, src_port=5000, dst_port=6000))
        assert theirs == expected_frame(payload, 5000, 6000), f"payload {n}: frames differ"
    print("eth_tx: library frame() equals the RFC-built frame for 0, 33 and 1472 payload bytes")


@lcu_test
async def test_eth_tx_min_frame_udp_broadcast(dut):
    """The minimum frame: an empty UDP payload, padded to 60 bytes (the 64-byte minimum less FCS)."""
    payload = b""
    frame = bytes(lib.frame(payload, MAC_SRC, src_port=5000, dst_port=6000))
    log, tops = await send_frame(dut, frame)
    start, length, d, ip = check_frame("min", log, frame)
    assert len(d["body"]) == 60 and ip["udp_len"] == 8 and ip["data"] == b"", (len(d["body"]), ip)
    print(f"eth_tx min: 60-byte frame, FCS, IPv4, UDP and padding ok; {tops} top-ups")


@lcu_test
async def test_eth_tx_odd_length_udp_broadcast(dut):
    """An odd length frame: a 33-byte payload, 75 bytes, no padding."""
    payload = bytes(range(33))
    frame = bytes(lib.frame(payload, MAC_SRC, src_port=5000, dst_port=6000))
    assert len(frame) % 2 == 1
    log, tops = await send_frame(dut, frame)
    start, length, d, ip = check_frame("odd", log, frame)
    assert len(d["body"]) == 75 and ip["data"] == payload, len(d["body"])
    print(f"eth_tx odd: 75-byte frame ok; {tops} top-ups")


@lcu_test
async def test_eth_tx_large_frame_udp_broadcast(dut):
    """A large frame: a 1472-byte payload, 1514 bytes (1518 with FCS). About 1.2 ms of wire time."""
    payload = bytes((i * 37 + 11) & 0xFF for i in range(1472))
    frame = bytes(lib.frame(payload, MAC_SRC, src_port=5000, dst_port=6000))
    log, tops = await send_frame(dut, frame)
    start, length, d, ip = check_frame("large", log, frame)
    assert len(d["body"]) == 1514 and ip["data"] == payload, len(d["body"])
    print(f"eth_tx large: 1514-byte frame ok; {tops} top-ups")


@lcu_test
async def test_eth_tx_gap_and_link_pulse_after_frame(dut):
    """After a frame: TP_IDL (both pins low) for at least the 9.6 us gap, then a normal link pulse
    with TD+ high and TD- low for one 100 ns width. Measured on the pair."""
    payload = bytes(range(33))
    frame = bytes(lib.frame(payload, MAC_SRC, src_port=5000, dst_port=6000))
    log, tops = await send_frame(dut, frame)
    start, length, d, ip = check_frame("gap", log, frame)
    rs = runs_of(classify(log))
    idle = [r for r in rs if r[0] >= start + length and r[2] == "I"]
    assert idle, "no TP_IDL after the frame"
    gap = idle[0][1]
    assert gap >= IFG_MIN, f"TP_IDL after the frame {gap} cycles, need at least {IFG_MIN}"
    pulses = [r for r in rs if r[2] == "D" and r[1] <= 20 and r[0] > start + length]
    assert pulses, "no link pulse after the frame"
    width = pulses[0][1]
    assert width == NLP_WIDTH, f"link pulse {width} cycles, expected {NLP_WIDTH}"
    assert all(log.p[i] == 1 and log.m[i] == 0 for i in range(pulses[0][0], pulses[0][0] + width)), \
        "link pulse is not TD+ high, TD- low"
    print(f"eth_tx gap: TP_IDL {gap} cycles ({gap / 60:.2f} us); link pulse {width} cycles")


@lcu_test
async def test_eth_tx_link_pulse_interval_long(dut):
    """The link pulse interval, 16 ms +- 8 ms (UNVERIFIED value). The program's countdown is
    about 16.9 ms, about 1 M cycles. Runs only with ETH_LONG=1."""
    if not LONG:
        print("eth_tx interval: skipped (set ETH_LONG=1 for the 16.9 ms interval)")
        return
    link = await start(dut, sck_half=2, cs_high=4)
    await load_eth(link, joined=True)
    log = PairLog(dut).start()
    await enable(link, 1)
    await ClockCycles(dut.clk, 1_100_000)
    log.stop()
    starts = [r[0] for r in runs_of(classify(log)) if r[2] == "D" and r[1] == NLP_WIDTH]
    assert len(starts) >= 2, f"{len(starts)} link pulses in 16.9 ms"
    ns = (starts[1] - starts[0]) * 1e9 / 60e6
    assert 8e6 <= ns <= 24e6, f"link pulse interval {ns / 1e6:.2f} ms outside 16 +- 8 ms"
    print(f"eth_tx interval: link pulse interval {ns / 1e6:.2f} ms")
