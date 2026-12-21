# SPDX-License-Identifier: Apache-2.0
#
# End-to-end CAN 2.0A bus node tests: the can_node programs (programs/can_node: SM0 TX on pin 11,
# SM1 RX on pin 20 with the LCU, SM2 ACK on pin 11, TXING on pin 9) on src/polyglot.v, against the
# independent cocotb node (can_node.py) on a wired-AND bus (tb.v can_loop = 1: pin 20 is the AND of
# the chip's TX pad and the model's drive).
#
# The chip's frames are the program's TX stream (the count word, then the frame bits, LSB first, as
# the program's NOTES.md describes); the chip's receive stream and report word are read back the
# same way. Expected values come from the independent node and the Bosch spec, not from the programs
# or sw/host/can.py. Each model bit changes the bus at a falling clk edge (ruling 14).
#
# Setup mirrors what the host library does in CanNode.start(): the three SMs' CLKDIV, EXECCTRL (wrap,
# JMP pin), SHIFTCTRL (FIFO join, autopull/autopush), PINCTRL (bases and counts), each program at its
# page and origin with its JMP targets relocated, and the LCU registers of SM0 and SM1.

import json
import os
import tempfile
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

import can_node as cn
import bus_models as bm
import sigrok_check as sc
import sys as _sys
_sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "sw" / "host"))
import can as hc  # the host decoder: flags only (ST_CRC, ST_STUFF, ST_FORM), see NOTES
from host_bridge import LinkTransport, run_on_host
from proto_common import CLK_PERIOD_PS, ExtBit, enable, force, pull_rx, push_tx, start, load_program, configure_sm  # noqa: F401,E501
from test import GATES, GL_SUBSET, O_CLKDIV, O_EXECCTRL, O_EXT, O_PINCTRL, O_SHIFTCTRL, sm  # noqa: F401

PROGRAMS = Path(__file__).resolve().parent.parent / "programs" / "can_node"
PIN_TX, PIN_RX, PIN_TXING = 11, 20, 9
A_IRQ_FORCE = 0x01C
IRQ_GO = 4
O_LCU_CFG, O_LCU_POLY, O_LCU_RXCFG = 0x1C, 0x20, 0x24
CLOCK = 60_000_000
ST_CRC, ST_STUFF, ST_FORM = 1, 2, 4
ST_OVERRUN = 32
CANBIT_CYC = {500_000: 120, 125_000: 480}  # cycles per bit at the two rates (60 MHz clock)
_SETUP_SETTLE = 200


def can_test(fn):
    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=600_000_000,
        timeout_unit="ns",
    )(fn)


def _bit(sig, i):
    try:
        return (int(sig.value) >> i) & 1
    except ValueError:
        return 1


def _int(sig, default=-1):
    try:
        return int(sig.value)
    except ValueError:
        return default


def load_prog(name):
    j = json.loads((PROGRAMS / f"{name}.json").read_text())["programs"][0]
    return {
        "words": [int(i["hex"], 16) for i in j["instructions"]],
        "wrap": j["wrap"],
        "wrap_target": j["wrapTarget"],
        "origin": j.get("origin", 0),  # the program's own origin (can_ack sits at 26 of 32)
        "page": j.get("page", 0),
        "lcu": j.get("lcu"),
    }


def relocate(words, offset):
    """pio_add_program's rule: every JMP (opcode 000) target gets the offset added."""
    return [((w + offset) & 0xFFFF) if (w >> 13) == 0 else w for w in words]


def put(value, spec, v):
    pos, width = spec
    mask = ((1 << width) - 1) << pos
    return (value & ~mask) | ((v << pos) & mask)


PINCTRL = {"OUT_BASE": (0, 5), "SET_BASE": (5, 5), "IN_BASE": (15, 5), "OUT_COUNT": (20, 6), "SET_COUNT": (26, 3)}
SHIFT = {"FJOIN_RX": (31, 1), "AUTOPULL": (17, 1), "AUTOPUSH": (16, 1), "IN_SHIFTDIR": (18, 1)}
EXEC_JMP = (24, 5)
EXEC_WRAP_TOP = (12, 5)
EXEC_WRAP_BOTTOM = (7, 5)


async def setup_sm(link, n, prog, offset, clkdiv_int, *, jmp_pin, pinctrl, shift):
    """One SM as the host library's init sets it: the program at its page and offset, then the four
    registers, the EXT page, and the forced jump to the entry."""
    page = prog["page"]
    words = relocate(prog["words"], offset)
    await load_program(link, words, origin=32 * page + offset)
    ex = (0 | ((prog["wrap"] + offset) << EXEC_WRAP_TOP[0])
          | ((prog["wrap_target"] + offset) << EXEC_WRAP_BOTTOM[0]))
    ex = put(ex, EXEC_JMP, jmp_pin)
    await configure_sm(link, n, clkdiv=clkdiv_int << 16, execctrl=ex, shiftctrl=shift, pinctrl=pinctrl)
    await link.write(sm(n, O_EXT), page)
    await force(link, n, offset + prog.get("entry", 0))  # JMP ALWAYS to the entry (opcode 0)


CAN_PIO = {n: PROGRAMS / f"{n}.json" for n in ("can_tx", "can_rx", "can_ack")}  # the pgasm JSON, as sw/host/test uses


def _host_can_start(transport, bitrate):
    """Runs in the bridge thread: the product's CanNode (sw/host/can.py) on the chip, its start() does
    the three SM setups, the LCU writes and the activation. Returns the node's divider."""
    import polyglot as pg

    chip = pg.Chip(transport)
    node = hc.CanNode(chip, str(CAN_PIO["can_tx"]), str(CAN_PIO["can_rx"]), str(CAN_PIO["can_ack"]),
                      bitrate=bitrate)
    node.start()
    return node.div


async def can_up(dut, bitrate=500_000):
    """Start the chip's three SMs with the product's CanNode.start() over the host bridge (the setup
    of sw/host/can.py, not a copy of it). Returns (link, div, chip, sc0), sc0 being SM0's SHIFTCTRL."""
    link = await start(dut)
    dut.can_loop.value = 1
    ExtBit(dut, "ext_ui", 4).value = 1  # the model's node is recessive (through the shadow)
    div = await run_on_host(_host_can_start, LinkTransport(link), bitrate)
    _, (sc0,) = await link.read(sm(0, 0x08))
    chip = {"v": False}
    await ClockCycles(dut.clk, _SETUP_SETTLE)
    return link, div, chip, sc0


def tx_stream(frame):
    """The TX FIFO words of one frame: the count word (stuffed slots from SOF to the CRC delimiter,
    minus 1, 8 bits), then the unstuffed frame bits, LSB first in each word, 32 to a word."""
    body = cn.body_bits(frame.ident, frame.data, frame.crc_flip, frame.flip, frame.rtr, frame.dlc)
    # the stuffed slots from SOF through the CRC delimiter: wire() is the stuffed body then the tail
    # (CRC delimiter first, ten bits in all), so that is len(wire) - (len(TAIL) - 1)
    slots = len(cn.wire(frame)) - (len(cn.TAIL) - 1)
    stream = [((slots - 1) >> i) & 1 for i in range(8)] + body + [1]
    words = []
    for s in range(0, len(stream), 32):
        w = 0
        for j, bit in enumerate(stream[s:s + 32]):
            w |= bit << j
        words.append(w)
    return words


async def chip_send_words(dut, link, words):
    for w in words:
        await push_tx(link, 0, w)
    await link.write(A_IRQ_FORCE, 1 << IRQ_GO)


async def flush_tx(link, sc0):
    """Flush SM0's TX FIFO by toggling FJOIN_TX (the host library's _flush_tx)."""
    await link.write(sm(0, 0x08), sc0 | (1 << 30))
    await link.write(sm(0, 0x08), sc0)


def stream_frame(words):
    """One RX stream (SM1, joined FIFO): the header word says how long it is; the status word
    follows the frame bits. Returns (frame dict, status word) or None if words are missing."""
    first = words[0]
    rtr = (first >> (31 - 12)) & 1
    dlc = (first >> (31 - 18)) & 15
    n = 0 if rtr else dlc
    bf = 19 + 8 * n + 15
    q = bf // 32 + 2
    if len(words) < q:
        return None
    full = bf // 32
    bits = []
    for w in words[:full]:
        bits += [(w >> (31 - i)) & 1 for i in range(32)]
    if bf - 32 * full:
        last = words[full]
        bits += [(last >> (bf - 32 * full - 1 - i)) & 1 for i in range(bf - 32 * full)]
    status = words[full + 1]
    ident = int("".join(map(str, bits[1:12])), 2)
    data = bytes(int("".join(map(str, bits[19 + 8 * i: 27 + 8 * i])), 2) for i in range(n))
    f = {"status": status, "ident": ident, "rtr": bool(rtr), "dlc": dlc, "data": data, "bits": bits, "err": status & 1,
         "tail": [((status >> 1) >> (9 - i)) & 1 for i in range(10)], "q": q}
    f["crc_ok"] = cn.crc15(bits[:-15]) == int("".join(map(str, bits[-15:])), 2) if bits else False
    return f


async def rx_words(dut, link, n, timeout_cycles=200_000):
    """Read n words from SM1's RX FIFO (the joined stream), waiting for them."""
    out = []
    waited = 0
    while len(out) < n:
        v = await pull_rx(link, 1)
        if v is None:
            await ClockCycles(dut.clk, 100)
            waited += 100
            if waited > timeout_cycles:
                raise AssertionError(f"no RX words from SM1 (got {len(out)} of {n})")
            continue
        out.append(v)
    return out


STASH = []  # streams read while waiting for another frame (in arrival order)


async def rx_frame(dut, link, timeout_cycles=200_000):
    """The next stream from SM1 (a stashed one first): its words are read one at a time until the
    stream parses."""
    if STASH:
        return STASH.pop(0)
    return await read_stream(dut, link, timeout_cycles)


async def read_stream(dut, link, timeout_cycles=200_000):
    """One stream from SM1's FIFO (not the stash)."""
    words = []
    waited = 0
    while True:
        v = await pull_rx(link, 1)
        if v is None:
            await ClockCycles(dut.clk, 100)
            waited += 100
            if waited > timeout_cycles:
                raise AssertionError(f"no complete frame from SM1 (have {len(words)} words)")
            continue
        words.append(v)
        if len(words) >= 1:
            q = stream_frame_len(words[0])
            if len(words) >= q:
                f = stream_frame(words[:q])
                f["words"] = words[:q]  # the raw stream, for the host decoder (can.parse_stream)
                return f


def stream_frame_len(first):
    rtr = (first >> (31 - 12)) & 1
    dlc = (first >> (31 - 18)) & 15
    n = 0 if rtr else dlc
    return (19 + 8 * n + 15) // 32 + 2


async def report_word(dut, link, timeout_cycles=200_000):
    """SM0's report word (slots left, or 0xFFFFFFFF for a whole frame)."""
    waited = 0
    while True:
        v = await pull_rx(link, 0)
        if v is not None:
            return v
        await ClockCycles(dut.clk, 100)
        waited += 100
        if waited > timeout_cycles:
            raise AssertionError("no report word from SM0")


class CanBus:
    """The bus clock for the model nodes (the same wired-AND bus as test_can_node). The chip's TX
    pad joins the bus once chip['v'] is set; a node starts its frame on the next bit grid."""

    def __init__(self, dut, nodes, chip, bit_cyc):
        self.dut = dut
        self.nodes = nodes
        self.chip = chip
        self.bit_cyc = bit_cyc
        self.stop = False
        self.ack_windows = []  # clk cycle where a bit that a receiver acknowledges starts
        self.trace = []  # per bit: (clk, node drives, pin 11 at the sample, bus at the sample)
        self.n = 0
        self.dom = []  # clk cycles where pin 11 was dominant (chip-driven)
        self.tx_prev = 1

    def bus(self):
        drive = (_int(self.dut.ext_ui, 16) >> 4) & 1
        if self.chip["v"]:
            drive &= (_int(self.dut.uo_out, 0) >> 3) & 1
        return drive

    async def run(self):
        d = self.dut
        prev = 1
        rec = 0  # recessive bus clocks in a row
        while not self.stop:
            await FallingEdge(d.clk)
            self.n += 1
            tx = _bit(d.uo_out, 3)
            if not tx:
                self.dom.append(self.n)
            bus = self.bus()
            rec = rec + 1 if bus == 1 else 0
            idle_bus = rec >= 11 * self.bit_cyc
            if all(x.idle for x in self.nodes) and ((any(x.queue and not getattr(x, "hold", False)
                                                         for x in self.nodes) and idle_bus)
                                                    or (prev == 1 and bus == 0)):
                await self._bits()
                prev = 1
                rec = 0
                continue
            prev = bus

    async def _bits(self):
        d = self.dut
        while True:
            drives = [x.drive() for x in self.nodes]
            pad = ExtBit(d, "ext_ui", 4)
            # always write: can_up sets ext_ui directly, so the shadow may not match the pin
            pad.value = 0 if min(drives) == 0 else 1
            sample = None
            if any(x.phase == cn.FRAME and x.part == "tail" and x.tail_i == 1 for x in self.nodes):
                self.ack_windows.append(self.n)
            for i in range(self.bit_cyc):
                if i == self.bit_cyc // 2:
                    bus = self.bus()
                    sample = (self.n, tuple(drives), _bit(d.uo_out, 3), bus)
                    if len(self.trace) < 4000:
                        self.trace.append(sample)
                    for x in self.nodes:
                        x.sample(bus)
                await FallingEdge(d.clk)
                self.n += 1
                if not _bit(d.uo_out, 3):
                    self.dom.append(self.n)
            if all(x.idle for x in self.nodes) and not any(x.queue for x in self.nodes):
                ExtBit(d, "ext_ui", 4).value = 1
                return


async def chip_wait_on(dut, chip):
    """After the chip's SM0 is running, its pad leaves reset level 0 (recessive): join it to the bus."""
    await ClockCycles(dut.clk, 50)
    if (_int(dut.uo_out, 0) >> 3) & 1 != 1:
        raise AssertionError("pin 11 is not recessive after the TX program starts")
    chip["v"] = True


async def chip_frame(dut, link, sc0, chip, bus, frame, budget=400_000, go_marks=None):
    """The chip sends one frame: flush, push, go. Returns (report word, own stream or None).
    A report that is not whole (0xFFFFFFFF) means the chip lost arbitration or the frame failed, so
    no own stream is sent: None is returned at once and the winner is read with rx_frame."""
    await flush_tx(link, sc0)
    await chip_send_words(dut, link, tx_stream(frame))
    if go_marks is not None:
        go_marks.append(bus.n)  # the cycle the chip's go was written (its SOF follows at a fixed latency)
    rep = await report_word(dut, link, timeout_cycles=budget)
    if rep != 0xFFFFFFFF:
        return rep, None
    # the chip's own stream is the one with its identifier; the others are stashed for rx_frame
    while True:
        f = await read_stream(dut, link, timeout_cycles=budget)
        if f["ident"] == frame.ident and f["rtr"] == bool(frame.rtr):
            return rep, f
        STASH.append(f)


def check_tail(own):
    """The own-frame stream's tail: CRC delimiter 1, ACK delimiter 1, EOF 1 to 7 recessive."""
    t = own["tail"]
    return t[0] == 1 and t[2] == 1 and all(x == 1 for x in t[3:10])


@can_test
async def test_can_chip_sends_dlc0_to_8_and_remote_acked(dut):
    """The chip sends a data frame for each DLC 0 to 8 and a remote frame. The independent node
    receives each frame exactly and acknowledges it: the chip's report is 'whole' (0xFFFFFFFF), its
    own stream shows the ACK slot dominant and a clean tail, and the node's received list is exact."""
    link, div, chip, sc0 = await can_up(dut)
    node = cn.CanNode("rx", ack=True)
    stop = {"v": False}
    bus = CanBus(dut, [node], chip, CANBIT_CYC[500_000])
    cocotb.start_soon(bus.run())
    await chip_wait_on(dut, chip)
    frames = [(0x123, bytes(range(1, n + 1))) for n in range(0, 9)]
    want = [(i, list(d)) for i, d in frames]
    for ident, data in frames:
        rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(ident, list(data)))
        assert rep == 0xFFFFFFFF, f"DLC {len(data)}: report {rep:08x} (not whole)"
        assert own is not None and own["ident"] == ident and own["bits"] is not None, own
        assert own["crc_ok"] and own["err"] == 0, f"DLC {len(data)}: own stream {own}"
        assert own["tail"][1] == 0, f"DLC {len(data)}: no ACK from the node (ACK slot recessive)"
        assert check_tail(own), f"DLC {len(data)}: tail {own['tail']}"
    rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x2A5, [], rtr=True, dlc=3))
    assert rep == 0xFFFFFFFF and own["rtr"] and own["dlc"] == 3 and own["tail"][1] == 0, f"remote: {own}"
    bus.stop = True
    assert node.events == [], node.events
    got = [(r[0], list(r[1])) for r in node.received if len(r) == 2]
    assert got == want, f"node received {got}"
    assert (0x2A5, "rtr", 3) in node.received, node.received


def check_ack_slots(bus, bit, n_frames, until=None):
    """The chip's ACK window check, shared by every test where the chip acknowledges a node's frame
    (the tolerance is derived in test_can_pin11_dominant_only_in_ack_slots): the chip's TX pad (pin 11)
    is dominant only inside the ACK slots of the node's frames, each of the first n_frames ACK slots
    holds one dominant run that starts within 0.1 bit of the slot start and lasts one bit within
    +/- 0.2 bit. until: only the pad cycles before this cycle count (the chip then sends its own frame)."""
    tol = bit // 10  # 0.1 bit (12 cycles at 500 kbit/s)
    windows = bus.ack_windows
    if until is not None:
        windows = [w for w in windows if w < until]
    assert len(windows) >= n_frames, f"only {len(windows)} ACK slots seen, want {n_frames}"
    runs = []
    for d in bus.dom:
        if until is not None and d >= until:
            break
        if runs and d == runs[-1][1] + 1:
            runs[-1][1] = d
        else:
            runs.append([d, d])
    outside = [r for r in runs if not any(w - bit // 2 <= r[0] < w + bit + bit // 2 for w in windows)]
    assert outside == [], f"pin 11 dominant outside the ACK slots (start, end): {outside[:10]}"
    bad = []
    for w in windows[:n_frames]:
        in_slot = [r for r in runs if w - bit // 2 <= r[0] < w + bit + bit // 2]
        if len(in_slot) != 1:
            bad.append((w, "no single dominant run", in_slot))
            continue
        start, end = in_slot[0]
        length = end - start + 1
        if not (w - tol <= start <= w + tol):
            bad.append((w, f"ACK starts {start - w:+d} cycles from the slot start (tolerance +/-{tol})"))
        if abs(length - bit) > 2 * tol:
            bad.append((w, f"ACK lasts {length} cycles (bit is {bit}, tolerance +/-{2 * tol})"))
    assert bad == [], f"ACK timing: {bad}"


def dump_trace(dut, bus, k, start=None):
    """Log k bits of the bus trace from index start (default: the last k bits): clk, the node drives,
    pin 11 and the bus at the sample point."""
    if start is None:
        start = max(0, len(bus.trace) - k)
    part = bus.trace[start:start + k]
    lines = [f"{n} drives={list(dr)} pin11={p11} bus={b}" for n, dr, p11, b in part]
    dut._log.info("BUS TRACE (%d bits from trace index %d of %d):\n%s"
                  % (len(part), start, len(bus.trace), "\n".join(lines)))


async def open_bus(dut, bitrate, nodes):
    """Start the chip's three SMs at this bit rate and the model's bus clock. Returns (link, sc0,
    chip, bus); the caller sets bus.stop when done."""
    STASH.clear()
    link, div, chip, sc0 = await can_up(dut, bitrate)
    bus = CanBus(dut, nodes, chip, CANBIT_CYC[bitrate])
    cocotb.start_soon(bus.run())
    await chip_wait_on(dut, chip)
    # the chip's receiver re-integrates after 11 recessive bits (NOTES: bus idle); let it see idle
    await ClockCycles(dut.clk, 15 * CANBIT_CYC[bitrate])
    return link, sc0, chip, bus


def node_result(node, ident, status="ok"):
    return (ident, status) in node.done


async def _chip_sends(dut, bitrate, frames):
    link, sc0, chip, bus = await open_bus(dut, bitrate, [cn.CanNode("rx", ack=True)])
    node = bus.nodes[0]
    try:
        for f in frames:
            rep, own = await chip_frame(dut, link, sc0, chip, bus, f)
            assert rep == 0xFFFFFFFF, f"{f.ident:03x} dlc {len(f.data)}: report {rep:08x} (not whole)"
            assert own is not None and own["ident"] == f.ident and own["crc_ok"] and own["err"] == 0, own
            assert own["tail"][1] == 0, f"{f.ident:03x}: no ACK from the node"
            assert check_tail(own), f"{f.ident:03x}: tail {own['tail']}"
    finally:
        bus.stop = True
    assert node.events == [], node.events
    assert [r for r in node.received] == [
        (f.ident, list(f.data)) if not f.rtr else (f.ident, "rtr", f.dlc) for f in frames
    ], node.received


@can_test
async def test_can_chip_sends_at_125kbit(dut):
    """Chip sends at 125 kbit/s (clkdiv 4, 480 clk per bit): DLC 0, 3, 8 and a remote frame, each
    acknowledged by the node and received exactly."""
    frames = [cn.Frame(0x0A5, []),
              cn.Frame(0x3C3, [0xDE, 0xAD, 0xBE]),
              cn.Frame(0x7EE, list(range(8))),
              cn.Frame(0x2A5, [], rtr=True, dlc=3)]
    await _chip_sends(dut, 125_000, frames)


@can_test
async def test_can_node_sends_to_chip_at_500kbit(dut):
    """The node sends DLC 0 to 8 and a remote frame back to back; the chip acknowledges each. The
    chip's stream must match each frame exactly, with the CRC good and a clean tail."""
    frames = [cn.Frame(0x123, bytes(range(1, n + 1))) for n in range(9)] + [cn.Frame(0x2A5, [], rtr=True, dlc=3)]
    await _node_sends(dut, 500_000, frames)


@can_test
async def test_can_node_sends_to_chip_at_125kbit(dut):
    """The same back-to-back check at 125 kbit/s with DLC 0, 4, 8 and a remote frame."""
    frames = [cn.Frame(0x123, []), cn.Frame(0x055, [9, 8, 7, 6]), cn.Frame(0x7EE, list(range(8))),
              cn.Frame(0x2A5, [], rtr=True, dlc=3)]
    await _node_sends(dut, 125_000, frames)


async def _node_sends(dut, bitrate, frames):
    node = cn.CanNode("tx", ack=False)
    link, sc0, chip, bus = await open_bus(dut, bitrate, [node])
    try:
        for f in frames:
            node.send(f)
        for f in frames:
            own = await rx_frame(dut, link, timeout_cycles=2_000_000)
            assert own["ident"] == f.ident and own["rtr"] == bool(f.rtr), (f, own)
            if not f.rtr:
                assert list(own["data"]) == list(f.data), (f, own["data"])
            assert own["crc_ok"] and own["err"] == 0, (f, own)
            assert own["tail"][1] == 0, f"{f.ident:03x}: ACK slot recessive, the chip did not acknowledge"
            assert check_tail(own), f"{f.ident:03x}: tail {own['tail']}"
        for _ in range(200):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
    finally:
        bus.stop = True
    assert [d for d in node.done if d[1] != "ok"] == [], node.done
    assert node.events == [], node.events
    check_ack_slots(bus, CANBIT_CYC[bitrate], len(frames))


@can_test
async def test_can_chip_flags_bad_crc_without_ack(dut):
    """A frame with a wrong CRC is not acknowledged by the chip: the node reports an ACK error,
    the chip's stream carries crc_ok False and its ACK slot recessive."""
    node = cn.CanNode("tx", ack=False)
    link, sc0, chip, bus = await open_bus(dut, 500_000, [node])
    try:
        node.send(cn.Frame(0x321, [0x55, 0xAA], crc_flip=1))
        own = await rx_frame(dut, link, timeout_cycles=400_000)
        # who drove the ACK slot: this node does not acknowledge (ack=False), so a dominant level
        # in an ACK window is the chip's pin 11 (uo_out[3]) alone
        acks = [w for w in bus.ack_windows]
        dom_in_ack = [d for d in bus.dom if any(w <= d < w + CANBIT_CYC[500_000] for w in acks)]
        dut._log.info(f"BADCRC status {own['status']:#x} tail {own['tail']} ack windows {len(acks)} "
                      f"pin11 dominant clk in ack windows {len(dom_in_ack)}")
        assert not own["crc_ok"], "the chip accepted a frame with a bad CRC"
        # NOTES: a bad frame's status is ERR alone (tail bits 10:1 are zero by design), so the tail
        # is not read for it; the ACK slot is judged from the bus: no dominant clock in the window
        assert own["status"] >> 1 == 0, f"bad-CRC status tail bits not zero: {own['status']:#x}"
        decoded = hc.parse_stream(own["words"])  # the decoded Frame: CRC error flag, no ACK
        assert decoded.status & hc.ST_CRC, f"decoded status {decoded.status:#x}: CRC error not flagged"
        assert not decoded.ack_seen, "decoded frame reports an ACK for a bad CRC"
        assert dom_in_ack == [], f"chip drove the ACK slot of a bad CRC: {len(dom_in_ack)} clk"
        for _ in range(400):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
    finally:
        bus.stop = True
    assert node.done == [(0x321, "fail:ack-error")], node.done


@can_test
async def test_can_chip_flags_stuff_and_form_errors(dut):
    """Injected stuff error (a sixth equal bit) and form error (a dominant CRC delimiter): the
    chip's stream carries the stuff error in the status and the form error in the tail."""
    node = cn.CanNode("tx", ack=False)
    link, sc0, chip, bus = await open_bus(dut, 500_000, [node])
    try:
        node.send(cn.Frame(0x0F0, [0xFF], inject="stuff", attempts=1))
        s = await rx_frame(dut, link, timeout_cycles=400_000)
        assert s["err"] == 1, f"stuff error not flagged: status err {s['err']}"
        for _ in range(400):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
        node.send(cn.Frame(0x0F1, [0x01], inject="form", attempts=1))
        f = await rx_frame(dut, link, timeout_cycles=400_000)
        assert f["tail"][0] == 0, f"form error (dominant CRC delimiter) not flagged: tail {f['tail']}"
        for _ in range(400):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
    finally:
        bus.stop = True


@can_test
async def test_can_arbitration_won_and_lost_same_sof(dut):
    """Chip and node start a frame on the same bit. The lower identifier wins: (a) the chip's 0x100
    beats the node's 0x200 and goes out whole, the node retransmits; (b) the chip's 0x200 loses to
    the node's 0x100, the chip reports the loss, receives the winner, and sends its frame again."""
    node = cn.CanNode("tx", ack=True)
    link, sc0, chip, bus = await open_bus(dut, 500_000, [node])
    mark_b = None  # trace index where part (b) starts
    try:
        node.hold = True  # joins the chip's SOF (same bit)
        node.send(cn.Frame(0x200, [0x22]))
        rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x100, [0x11]))
        assert rep == 0xFFFFFFFF, f"(a) chip lost to a higher identifier: report {rep:08x}"
        assert own["ident"] == 0x100 and own["crc_ok"], own
        s2 = await rx_frame(dut, link, timeout_cycles=400_000)
        assert s2["ident"] == 0x200 and list(s2["data"]) == [0x22], f"(a) node frame after win: {s2}"
        for _ in range(400):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
        assert node.done == [(0x200, "ok")], f"(a) node frame not sent after the chip's win: {node.done}"
        assert node.events and node.events[0][1] == "arb-lost", f"(a) node events {node.events}"
        node.done.clear()
        node.events.clear()
        # (b) the chip loses: the node's 0x100 is the winner
        mark_b = len(bus.trace)
        node.hold = True
        node.send(cn.Frame(0x100, [0x33]))
        rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x200, [0x44]))
        assert rep != 0xFFFFFFFF, f"(b) chip did not lose to a lower identifier: report {rep:08x}"
        w = await rx_frame(dut, link, timeout_cycles=400_000)
        assert w["ident"] == 0x100 and list(w["data"]) == [0x33] and w["crc_ok"], f"(b) winner {w}"
        rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x200, [0x44]))
        assert rep == 0xFFFFFFFF and own["ident"] == 0x200, f"(b) chip resend: report {rep:08x} {own}"
    finally:
        bus.stop = True
        if mark_b is not None:
            dump_trace(dut, bus, 60, start=mark_b)  # the bits of part (b), from its start
        else:
            dump_trace(dut, bus, 60)  # failure in part (a): the bits before the failure


@can_test
async def test_can_rtr_loss_then_resend(dut):
    """Chip sends a remote frame for 0x123 while the node sends a data frame for 0x123: the chip
    loses at the RTR bit (recessive against dominant). The chip reports the loss and receives the
    node's frame; the chip's own remote frame goes out whole after it is sent again."""
    node = cn.CanNode("tx", ack=True)
    link, sc0, chip, bus = await open_bus(dut, 500_000, [node])
    try:
        node.hold = True  # joins the chip's SOF: the RTR bit decides
        node.send(cn.Frame(0x123, [0x99, 0x98]))
        rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x123, [], rtr=True, dlc=2))
        assert rep != 0xFFFFFFFF, f"chip did not lose at RTR: report {rep:08x}"
        w = await rx_frame(dut, link, timeout_cycles=400_000)
        assert w["ident"] == 0x123 and not w["rtr"] and list(w["data"]) == [0x99, 0x98] and w["crc_ok"], w
        rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x123, [], rtr=True, dlc=2))
        assert rep == 0xFFFFFFFF and own["rtr"] and own["dlc"] == 2, f"resend: report {rep:08x} {own}"
    finally:
        bus.stop = True


@can_test
async def test_can_pin11_dominant_only_in_ack_slots(dut):
    """With the chip receiving only (no own frame), the chip's TX pad (pin 11, uo_out[3]) is
    dominant only inside the ACK slots of the node's frames, and each ACK is one dominant run.
    Tolerance (derived from the resync rule, not measured): a receiver's phase is set by the last
    edge of the frame, and the longest edge-free run before an ACK slot is six bit times (five equal
    bits and a stuff bit, ISO 11898-1 bit stuffing), so with the oscillator tolerance of 1.58 percent
    (the NOTES' figure, spec section 9) the ACK slot's edges are within 6 x 1.58 percent = 0.095 bit
    of the nominal slot. The window is therefore 0.1 bit (12 cycles at 500 kbit/s) on each side of
    the slot start, and the run must last one bit within the same 0.1 bit (+/- 2 x 12 cycles). A
    0.2-bit-early ACK fails."""
    frames = [cn.Frame(0x100 + i, bytes([i, 255 - i])) for i in range(5)]
    node = cn.CanNode("tx", ack=False)
    link, sc0, chip, bus = await open_bus(dut, 500_000, [node])
    try:
        for f in frames:
            node.send(f)
        for f in frames:
            await rx_frame(dut, link, timeout_cycles=400_000)
        for _ in range(400):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
        for _ in range(4 * CANBIT_CYC[500_000]):
            await FallingEdge(dut.clk)
    finally:
        bus.stop = True
    check_ack_slots(bus, CANBIT_CYC[500_000], len(frames))


@can_test
async def test_can_node_start_offsets_never_corrupt_chip_frame(dut):
    """The node queues a frame at many offsets after the chip's send is triggered (before the chip's
    SOF, around it, and during the frame). A frame that goes out whole must be clean: the chip's own
    stream has a good CRC, no error, and a clean tail. A frame that is cancelled or loses arbitration
    must not leave a corrupted frame on the bus (no error flag, no stuff or form error in the node's
    own record)."""
    bit = CANBIT_CYC[500_000]
    offsets = [0, 1, 7, 30, 61, 90, 119, 120, 121, 240, 500, 1000, 2000, 3000]
    results = []
    for off in offsets:
        node = cn.CanNode("tx", ack=True)
        link, sc0, chip, bus = await open_bus(dut, 500_000, [node])
        try:
            async def late(off=off, node=node):
                await ClockCycles(dut.clk, off)
                node.send(cn.Frame(0x010, [0xA5]))
            cocotb.start_soon(late())
            rep, own = await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x300, [0x5A, off & 0xFF]))
            if rep == 0xFFFFFFFF:
                assert own is not None and own["ident"] == 0x300 and own["crc_ok"] and own["err"] == 0, \
                    f"offset {off}: whole frame corrupted: {own}"
                assert check_tail(own), f"offset {off}: tail {own['tail']}"
            for _ in range(3 * 1000):
                await FallingEdge(dut.clk)
                if node.idle and not node.queue:
                    break
        finally:
            bus.stop = True
        bad = [e for e in node.events if e[1] not in ("arb-lost",)]
        assert bad == [], f"offset {off}: node saw {bad}"
        results.append((off, rep, [d[1] for d in node.done]))
    dut._log.info(f"offset results (offset, report, node outcomes): {results}")


def first_difference(a, b):
    """Index of the first slot where two wire lists differ (their bits, stuff bits included)."""
    for k, (x, y) in enumerate(zip(a, b)):
        if x[0] != y[0]:
            return k
    return None


async def arbitration_in_window(dut, bitrate, chip_frame_, node_frame, delta_cyc, sof_lat):
    """One arbitration case: the node starts delta_cyc cycles before the chip's SOF (the chip's SOF is
    at its go plus sof_lat, measured in the baseline). Returns the checks' inputs."""
    bit = CANBIT_CYC[bitrate]
    node = cn.CanNode("tx", ack=True)
    node.hold = True  # the bus model starts the node when the test releases it
    dut._log.info(f"arb: open bus at {bitrate}")
    link, sc0, chip, bus = await open_bus(dut, bitrate, [node])
    dut._log.info(f"arb: bus open, bus.n={bus.n}")
    go_marks, trace0 = [], {}

    async def arm():
        while not go_marks:
            await FallingEdge(dut.clk)
        target = go_marks[0] + sof_lat - delta_cyc
        while bus.n < target:
            await FallingEdge(dut.clk)
        trace0["at"] = len(bus.trace)
        dut._log.info(f"arb: node released at cycle {bus.n}, go {go_marks[0]}")
        node.hold = False  # the node's SOF starts on this cycle's bit grid

    cocotb.start_soon(arm())
    try:
        node.send(node_frame)
        dut._log.info(f"arb case: chip {chip_frame_.ident:#x} node {node_frame.ident:#x} delta {delta_cyc} cycles")
        rep, own = await chip_frame(dut, link, sc0, chip, bus, chip_frame_, go_marks=go_marks)
        dut._log.info(f"arb case: report {rep:#010x}")
        win = None
        if rep == 0xFFFFFFFF:
            win = True
        for _ in range(3 * CANBIT_CYC[bitrate] * 40):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
        rx = await rx_frame(dut, link, timeout_cycles=400_000) if win is not True else None
    finally:
        bus.stop = True
    return {"rep": rep, "own": own, "win": win, "rx": rx, "node": node, "bus": bus, "go": go_marks[0],
            "trace0": trace0.get("at"), "bit": bit}


def sigrok_winner(bus, t0, n_bits, bitrate, frame):
    """sigrok-cli's can decoder on the bus levels of the winner's slots (the trace's wired-AND bus, one
    level per bit): identifier, DLC, data bytes and the ACK slot (the chip's ACK) must decode."""
    cli = sc.find_cli()
    assert cli is not None, "sigrok-cli not found (the sigrok check of the winner's frame needs it)"
    bit_ps = CANBIT_CYC[bitrate] * CLK_PERIOD_PS
    levels = [e[3] for e in bus.trace[t0:t0 + n_bits]]
    wave = bm.Wave({"probe_can_bus": 1})
    for t, v in cn.bus_changes(levels, bit_ps):
        wave.at(t)
        wave.set("probe_can_bus", v)
    wave.end(len(levels) * bit_ps)
    tmp = Path(tempfile.mkdtemp(prefix="can_arb_"))
    try:
        vcd, red = tmp / "w.vcd", tmp / "r.vcd"
        bm.write_vcd(vcd, wave, wave.t, rename={"probe_can_bus": "probe_can_bus"})
        opts = f"can_rx=probe_can_bus:nominal_bitrate={bitrate}"
        assert sc.reduce_vcd(vcd, sc.probe_names(opts), red), "no probe in the VCD"
        data = list(frame.data)
        checks = [
            ("id", [f"Identifier: {frame.ident} (0x{frame.ident:x})"]),
            ("dlc", [f"Data length code: {len(data)}"]),
            ("data", [f"Data byte {k}: 0x{v:02x}" for k, v in enumerate(data)]),
            ("ack-slot", ["ACK slot: ACK"]),
            ("warnings", []),
        ]
        for ann, want in checks:
            got = sc.decode(cli, red, {"decoder": "can", "options": opts, "annotation": ann,
                                       "expect": want})
            assert got == [sc.want_text(v) for v in want], f"sigrok can {ann}: {got} want {want}"
    finally:
        import shutil
        shutil.rmtree(tmp, ignore_errors=True)


def _arb_checks(dut, case, chip_frame_, node_frame, bitrate, sof_lat, delta_cyc, log):
    bit = case["bit"]
    bus, node = case["bus"], case["node"]
    go, t0 = case["go"], case["trace0"]
    chip_w = cn.wire(chip_frame_)
    node_w = cn.wire(node_frame)
    L = first_difference(chip_w, node_w)
    assert L is not None, "the two frames do not differ on the wire"
    chip_slots = len(chip_w) - (len(cn.TAIL) - 1)  # SOF to the CRC delimiter, stuff bits included
    # (1) the chip really drove SOF dominant on pin 11, at its latency after the go
    sof = next((d for d in bus.dom if d >= go), None)
    assert sof is not None and abs((sof - go) - sof_lat) <= 2, f"chip SOF at {sof} (go {go}, latency {sof_lat})"
    # the node's SOF is delta_cyc before the chip's SOF on the bus grid
    assert t0 is not None, "the node did not start"
    lost = case["rep"] != 0xFFFFFFFF
    if lost:
        # (5) the report word: the slots left after the loss slot
        want_word = chip_slots - 1 - L
        assert case["rep"] == want_word, f"report {case['rep']} want {want_word} (loss slot {L} of {chip_slots})"
        # (2) identifier bits matched up to the loss bit: the chip's pad is the chip's bit, for j < L
        for j in range(L):
            pad = bus.trace[t0 + j][2]
            assert pad == chip_w[j][0], f"chip pin 11 at slot {j} is {pad}, its bit is {chip_w[j][0]}"
        # (3) from the loss slot to the end of the winner's frame: recessive on pin 11, except the chip's
        # own ACK in the winner's ACK slot (the chip is the receiver)
        ack_j = len(node_w) - 9
        for j in range(L, len(node_w) - 1):
            pad = bus.trace[t0 + j][2]
            want = 0 if j == ack_j else 1
            assert pad == want, f"pin 11 at slot {j} after the loss is {pad}, want {want}"
        # (4) the winner's frame decodes clean: the chip's RX stream, the node's own record, and sigrok's
        # can decoder on the bus levels of the same slots
        rx = case["rx"]
        assert rx["ident"] == node_frame.ident and rx["crc_ok"] and rx["err"] == 0, f"winner {rx}"
        assert case["node"].done == [(node_frame.ident, "ok")], f"node done {case['node'].done}"
        sigrok_winner(bus, t0, len(node_w) + 10, bitrate, node_frame)
        # (6) the release: the loser drives no dominant in any bit after the bit it lost. In cycles on pin
        # 11 (the chip's drive): the dominant run from the loss bit's sample point, and no dominant cycle
        # from the start of bit L+1 to the winner's last bit, except the chip's own ACK bit.
        half = bit // 2
        dset = set(bus.dom)
        c_loss = bus.trace[t0 + L][0]
        run = 0
        while (c_loss + 1 + run) in dset:
            run += 1
        start_next = c_loss - half + bit
        ack_lo = bus.trace[t0 + ack_j][0] - half
        end = bus.trace[t0 + len(node_w) - 1][0] + half
        after = [c - c_loss for c in bus.dom if c_loss < c < end]
        dut._log.info(f"release: lost bit {L} sampled at cycle {c_loss}; dominant run after the sample {run} cycles; "
                      f"dominant cycles after the sample (relative): {after[:8]} ({len(after)} in all); "
                      f"winner ends at +{end - c_loss}")
        # the chip's ACK slot may start up to the ACK tolerance (bit // 10) early and last up to 6 cycles
        # more than a bit (the ACK window test, NOTES: 120 +/- 6 cycles, plus the grid skew of the two nodes)
        tol = bit // 10
        bad = [c for c in bus.dom if start_next <= c < end and not (ack_lo - tol <= c < ack_lo + bit + tol)]
        assert not bad, (f"chip drove dominant after its lost bit {L}: {len(bad)} cycles, first at "
                         f"{bad[0]} (bit L+1 starts at {start_next}, the winner ends at {end})")
        case["release_run"] = run
        log.append(("loss", L, chip_slots, case["rep"], delta_cyc, case["release_run"]))
    else:
        log.append(("win", None, chip_slots, 0xFFFFFFFF, delta_cyc))
    return log


SLOW = os.environ.get("POLYGLOT_SLOW") == "1"
# The in-window arbitration cases. The main gate runs one case per kind at 500 kbit/s and one at
# 125 kbit/s; the full delta sweep (18 cases, about 1640 s) is registered only with POLYGLOT_SLOW=1
# (the nightly block7-slow job), as the DMX slow tests are (test_prog_dmx512.py, dmx_slow_test).
ARB_GATE = ((500_000, (10,), ("middle", "rtr", "win")), (125_000, (32,), ("middle",)))
ARB_FULL = ((500_000, (1, 10, 19), ("middle", "rtr", "win")), (125_000, (4, 32, 60), ("middle", "rtr", "win")))


async def _arb_cases(dut, plan):
    """The arbitration cases of a plan (bitrate, deltas, kinds): the node starts delta cycles before the
    chip's SOF, which is inside the window (500 kbit/s: up to 19 cycles, 125 kbit/s: up to 64)."""
    log = []
    for bitrate, deltas, kinds in plan:
        window = {500_000: 19, 125_000: 64}[bitrate]
        # the baseline: the chip's go to its SOF, measured with the node idle
        node0 = cn.CanNode("base", ack=True)
        node0.hold = True
        link, sc0, chip, bus = await open_bus(dut, bitrate, [node0])
        gom = []
        try:
            await chip_frame(dut, link, sc0, chip, bus, cn.Frame(0x3A5, [0x3C]), go_marks=gom)
        finally:
            bus.stop = True
        sof_lat = next(d for d in bus.dom if d >= gom[0]) - gom[0]
        dut._log.info(f"{bitrate}: chip SOF latency {sof_lat} cycles after the go")
        for delta in deltas:
            assert delta <= window, "delta outside the window"
            if "middle" in kinds:
                # middle-bit loss: chip 0x3A5 (wins nothing), node 0x380: differ at identifier bit 5 of 11
                case = await arbitration_in_window(dut, bitrate, cn.Frame(0x3A5, [0x3C]),
                                                   cn.Frame(0x380, [0x7E]), delta, sof_lat)
                _arb_checks(dut, case, cn.Frame(0x3A5, [0x3C]), cn.Frame(0x380, [0x7E]), bitrate, sof_lat, delta, log)
            if "rtr" in kinds:
                # RTR loss: same identifier, the chip sends a remote frame, the node a data frame
                case = await arbitration_in_window(dut, bitrate, cn.Frame(0x2B1, [], rtr=True, dlc=2),
                                                   cn.Frame(0x2B1, [0x21, 0x43]), delta, sof_lat)
                _arb_checks(dut, case, cn.Frame(0x2B1, [], rtr=True, dlc=2), cn.Frame(0x2B1, [0x21, 0x43]),
                            bitrate, sof_lat, delta, log)
            if "win" in kinds:
                # win: the node's identifier is higher, so the chip's frame goes out whole
                case = await arbitration_in_window(dut, bitrate, cn.Frame(0x100, [0x11]),
                                                   cn.Frame(0x200, [0x22]), delta, sof_lat)
                assert case["rep"] == 0xFFFFFFFF, f"chip lost to a higher identifier: {case['rep']:08x}"
                log.append(("win", None, None, 0xFFFFFFFF, delta))
    dut._log.info(f"arbitration in window (kind, loss slot, chip slots, report, delta cycles): {log}")


@can_test
async def test_can_arbitration_loss_inside_the_sof_window(dut):
    """Arbitration with the two SOFs inside the window (NOTES, the start rule): the node starts up to
    19 cycles (500 kbit/s) or 64 cycles (125 kbit/s, 16 ticks of 4 cycles) before the chip's SOF, so
    the chip's last idle check does not see it, and both nodes go on from the SOF. Cases: the chip
    loses on a middle identifier bit, the chip loses on the RTR bit (same identifier, the chip sends
    a remote frame and the node a data frame), and the chip wins. Asserted from the pins and the
    chip's report: the SOF, the identifier bits up to the loss, pin 11 recessive from the loss to the
    winner's end (except the chip's ACK), the winner's frame clean (chip RX and the node's record),
    and the report word = the slots left after the loss slot, computed from the two frames with
    stuffing. The sigrok can decode of the winner's frame is checked in test_bus_models.
    The main gate runs the middle-bit loss, the RTR loss and the win at 500 kbit/s (delta 10 cycles)
    and the middle-bit loss at 125 kbit/s (delta 32); the full delta sweep is the slow test below."""
    await _arb_cases(dut, ARB_GATE)


if SLOW:
    @cocotb.test(skip=GATES, timeout_time=100_000_000, timeout_unit="ns")
    async def test_can_arbitration_loss_inside_the_sof_window_full_sweep(dut):
        """The full delta sweep of the test above (500 kbit/s: 1, 10, 19 cycles; 125 kbit/s: 4, 32, 60
        cycles; each with the middle-bit loss, the RTR loss and the win). Registered only with
        POLYGLOT_SLOW=1."""
        await _arb_cases(dut, ARB_FULL)


# The idle rule (CAN 2.0 / ISO 11898-1 and NOTES, "Start rule"): the chip starts a frame only after the
# bus has been recessive for the rest of EOF 7 and the 3-bit intermission, a wait of 420 ticks (3.5 bits:
# 420 cycles at 500 kbit/s, 1680 at 125 kbit/s), and every pass of that wait reads the bus. A dominant
# level from another node cancels the start, and the chip's SOF then follows the other node's frame
# (EOF 7 sample + 3.5 bits). The chip's last check may miss a start up to 0.17 bit before its SOF (the
# 19 tick window, the arbitration test), so the lower bound of the wait is 3.5 bits minus 0.17 bit.
IDLE_WAIT_BITS = 3.5
IDLE_MISS_BITS = 0.17
IDLE_NODE = cn.Frame(0x155, [0xC3])
IDLE_CHIP = cn.Frame(0x3A5, [0x3C])


def idle_bounds(bit):
    return int((IDLE_WAIT_BITS - IDLE_MISS_BITS) * bit), int(4 * bit)


async def idle_baseline(dut, bitrate):
    """The chip alone on an idle bus: returns (cycles from the go write to the chip's SOF, cycles from
    the start of the push to the go). The SOF must be at least the idle wait after the go."""
    node = cn.CanNode("base", ack=True)
    node.hold = True
    link, sc0, chip, bus = await open_bus(dut, bitrate, [node])
    gom = []
    try:
        n0 = bus.n
        await chip_frame(dut, link, sc0, chip, bus, IDLE_CHIP, go_marks=gom)
    finally:
        bus.stop = True
    lat = next(d for d in bus.dom if d >= gom[0]) - gom[0]
    return lat, gom[0] - n0


async def idle_case(dut, bitrate, rel, push_cyc):
    """Another node starts a frame rel cycles after the chip's go (negative: before it; the chip's
    start wait is 3.5 bits from the go on an idle bus). The chip must not start: pin 11 stays recessive
    except in the ACK slot of the node's frame, the node's SOF really goes out at its time (nothing of
    the chip's on the bus), and the chip's SOF follows the node's EOF 7 by the idle wait."""
    bit = CANBIT_CYC[bitrate]
    node = cn.CanNode("tx", ack=True)
    node.hold = True
    link, sc0, chip, bus = await open_bus(dut, bitrate, [node])
    mark = {}
    gom = []

    async def arm():
        target = mark["n0"] + push_cyc + rel
        while bus.n < target:
            await FallingEdge(dut.clk)
        mark["at"] = len(bus.trace)
        mark["rel_cycle"] = bus.n
        node.hold = False

    try:
        node.send(IDLE_NODE)
        mark["n0"] = bus.n
        cocotb.start_soon(arm())
        rep, own = await chip_frame(dut, link, sc0, chip, bus, IDLE_CHIP, go_marks=gom)
        rx = await rx_frame(dut, link, timeout_cycles=400_000)
        for _ in range(3 * bit * 40):
            await FallingEdge(dut.clk)
            if node.idle and not node.queue:
                break
    finally:
        bus.stop = True
    assert abs(gom[0] - mark["n0"] - push_cyc) <= 4, f"go at {gom[0] - mark['n0']}, expected {push_cyc}"
    t0 = mark["at"]
    node_w = cn.wire(IDLE_NODE)
    sof = next((k for k in range(t0, len(bus.trace)) if min(bus.trace[k][1]) == 0), None)
    assert sof is not None, "the node never started"
    node_sof = bus.trace[sof][0] - bit // 2
    assert 0 <= node_sof - mark["rel_cycle"] <= 6, (
        f"rel {rel}: the node's SOF came {node_sof - mark['rel_cycle']} cycles after its start time: the bus was "
        f"not idle, the chip started inside the idle window (chip's go {gom[0]}, node released {mark['rel_cycle']})")
    e7 = bus.trace[sof + len(node_w) - 1][0]  # the sample of the node's EOF 7
    chip_sof = next((d for d in bus.dom if d > e7), None)
    assert chip_sof is not None, "the chip never sent its frame after the node's"
    lo, hi = idle_bounds(bit)
    gap = chip_sof - e7
    assert lo <= gap <= hi, f"rel {rel}: chip SOF {gap} cycles after the node's EOF 7 (want {lo} to {hi})"
    check_ack_slots(bus, bit, 1, until=e7 + bit)  # recessive on pin 11 until the node's frame ends, ACK in its slot
    assert rep == 0xFFFFFFFF and own is not None and own["ident"] == IDLE_CHIP.ident and own["crc_ok"], (rep, own)
    assert rx["ident"] == IDLE_NODE.ident and rx["crc_ok"] and rx["err"] == 0, f"node's frame at the chip: {rx}"
    assert (IDLE_NODE.ident, "ok") in node.done, node.done
    return gap


@can_test
async def test_can_start_waits_for_a_recessive_window(dut):
    """The chip does not start while the bus is not idle (the rule above). Alone on an idle bus its SOF is
    at least 3.5 bits (less 0.17 bit) after the go. With another node's SOF 3, 2 and 1 bits before the
    chip's SOF would be (rel 60, 180, 300 cycles after the go at 500 kbit/s; the wait ends about 420 after
    it), and just outside the window (40 cycles before the go), the node's frame goes out first (its SOF
    on the bus at its time, pin 11 recessive until the node's ACK slot) and the chip's SOF follows its EOF 7
    by 3.5 bits (less 0.17, at most 4). At 125 kbit/s the same with the node 1 bit before."""
    log = []
    for bitrate, rels in ((500_000, (60, 180, 300, -40)), (125_000, (1200,))):
        bit = CANBIT_CYC[bitrate]
        lat, push = await idle_baseline(dut, bitrate)
        lo, hi = idle_bounds(bit)
        assert lo <= lat <= hi, f"{bitrate}: chip alone: SOF {lat} cycles after the go (want {lo} to {hi})"
        for rel in rels:
            gap = await idle_case(dut, bitrate, rel, push)
            log.append((bitrate, rel, gap))
    dut._log.info(f"idle window (bitrate, node start rel. to the go, chip SOF after node EOF 7): {log}")


# The register fields the test reads back (RP2040 PIO layout, as proto_common and test.py use them).
EXEC_SIDE_EN, EXEC_SIDE_PINDIR = (30, 1), (29, 1)
SHIFT_OUT_SHIFTDIR, SHIFT_PULL_THRESH, SHIFT_PUSH_THRESH = (19, 1), (25, 5), (20, 5)
SHIFT_FJOIN_RX_BIT = (31, 1)


def _field(value, spec):
    pos, width = spec
    return (value >> pos) & ((1 << width) - 1)


async def _read_sm(link, n):
    """(CLKDIV, EXECCTRL, SHIFTCTRL, PINCTRL) of SM n, read back over the link."""
    out = []
    for off in (O_CLKDIV, O_EXECCTRL, O_SHIFTCTRL, O_PINCTRL):
        _, (w,) = await link.read(sm(n, off))
        out.append(w)
    return out


@can_test
async def test_can_host_setup_registers_match_can_py(dut):
    """After the product's CanNode.start() the SM registers hold what sw/host/can.py's init calls ask
    for (lines 228 to 233 of that file), field by field:
      SM0 (TX): CLKDIV the divider; EXECCTRL JMP_PIN 20 (the bus, PIN_RX), side-set off, wrap top and
        bottom from can_tx; SHIFTCTRL out right (1), in left (0), autopull, pull threshold 32, no autopush;
        PINCTRL OUT_BASE 11 (count 1), SET_BASE 9 (count 1), IN_BASE 11 (its own TX level).
      SM1 (RX): CLKDIV the divider; EXECCTRL JMP_PIN 9 (TXING); SHIFTCTRL in right (0), autopush, push
        threshold 32, FJOIN_RX; PINCTRL IN_BASE 26.
      SM2 (ACK): CLKDIV the divider; PINCTRL OUT_BASE 11 (count 1).
    The expected values are written here from the init arguments, not read from the program."""
    link, div, chip, sc0 = await can_up(dut)
    want_clkdiv = (div << 16)  # INT field; FRAC 0
    tx = load_prog("can_tx")
    sm0 = await _read_sm(link, 0)
    assert sm0[0] == want_clkdiv, f"SM0 CLKDIV {sm0[0]:08x} want {want_clkdiv:08x}"
    ex = sm0[1]
    assert _field(ex, EXEC_JMP) == PIN_RX, f"SM0 JMP_PIN {_field(ex, EXEC_JMP)}, want {PIN_RX} (the bus)"
    assert _field(ex, EXEC_SIDE_EN) == 0 and _field(ex, EXEC_SIDE_PINDIR) == 0, "SM0 side-set"
    assert _field(ex, EXEC_WRAP_TOP) == tx["wrap"], f"SM0 wrap top {_field(ex, EXEC_WRAP_TOP)} want {tx['wrap']}"
    assert _field(ex, EXEC_WRAP_BOTTOM) == tx["wrap_target"], "SM0 wrap bottom"
    sc = sm0[2]
    assert _field(sc, SHIFT_OUT_SHIFTDIR) == 1, "SM0 OUT shift right"
    # can.py gives no in_shiftdir for SM0 (the library default is None: not written), so the reset
    # value stands: IN shift right (1). SM0 IN is only pin reads into ISR.
    assert _field(sc, SHIFT["IN_SHIFTDIR"]) == 1, "SM0 IN shift direction is the reset value (right)"
    assert _field(sc, SHIFT["AUTOPULL"]) == 1 and _field(sc, SHIFT["AUTOPUSH"]) == 0, "SM0 autopull/push"
    assert _field(sc, SHIFT_PULL_THRESH) in (0, 32), f"SM0 pull threshold {_field(sc, SHIFT_PULL_THRESH)}"
    pc = sm0[3]
    assert _field(pc, PINCTRL["OUT_BASE"]) == PIN_TX and _field(pc, PINCTRL["OUT_COUNT"]) == 1, "SM0 OUT"
    assert _field(pc, PINCTRL["SET_BASE"]) == PIN_TXING and _field(pc, PINCTRL["SET_COUNT"]) == 1, "SM0 SET"
    assert _field(pc, PINCTRL["IN_BASE"]) == PIN_TX, f"SM0 IN_BASE {_field(pc, PINCTRL['IN_BASE'])}, want 11"
    sm1 = await _read_sm(link, 1)
    assert sm1[0] == want_clkdiv, "SM1 CLKDIV"
    assert _field(sm1[1], EXEC_JMP) == PIN_TXING, f"SM1 JMP_PIN {_field(sm1[1], EXEC_JMP)}, want 9"
    sc1 = sm1[2]
    assert _field(sc1, SHIFT["IN_SHIFTDIR"]) == 0 and _field(sc1, SHIFT["AUTOPUSH"]) == 1, "SM1 in/autopush"
    assert _field(sc1, SHIFT_PUSH_THRESH) in (0, 32), "SM1 push threshold"
    assert _field(sc1, SHIFT_FJOIN_RX_BIT) == 1, "SM1 FJOIN_RX"
    assert _field(sm1[3], PINCTRL["IN_BASE"]) == 26, f"SM1 IN_BASE {_field(sm1[3], PINCTRL['IN_BASE'])}, want 26"
    sm2 = await _read_sm(link, 2)
    assert sm2[0] == want_clkdiv, "SM2 CLKDIV"
    assert _field(sm2[3], PINCTRL["OUT_BASE"]) == PIN_TX and _field(sm2[3], PINCTRL["OUT_COUNT"]) == 1, "SM2 OUT"
    dut._log.info(f"SM0 EXECCTRL {sm0[1]:08x} SHIFTCTRL {sm0[2]:08x} PINCTRL {sm0[3]:08x}; "
                  f"SM1 EXECCTRL {sm1[1]:08x} SHIFTCTRL {sm1[2]:08x} PINCTRL {sm1[3]:08x}; "
                  f"SM2 PINCTRL {sm2[3]:08x}")

