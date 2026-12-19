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
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

import can_node as cn
from proto_common import ExtBit, enable, force, pull_rx, push_tx, start, load_program, configure_sm  # noqa: F401
from test import GATES, GL_SUBSET, O_EXT, sm  # noqa: F401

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
        timeout_time=200_000_000,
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
        "origin": j.get("origin", 0),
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


async def can_up(dut, bitrate=500_000):
    """Load and start the three SMs as CanNode.start() does. Returns (link, div, chip, sc0)."""
    link = await start(dut)
    dut.can_loop.value = 1
    dut.ext_ui.value = 16  # the model's node is recessive
    div = (CLOCK // bitrate) // 120
    tx, rx, ack = load_prog("can_tx"), load_prog("can_rx"), load_prog("can_ack")
    # SM0: OUT base 11 (count 1), SET base 9 (count 1), IN base 20; autopull; OUT right; IN right.
    pc0 = put(put(put(put(put(0, PINCTRL["OUT_BASE"], PIN_TX), PINCTRL["SET_BASE"], PIN_TXING),
                  PINCTRL["IN_BASE"], PIN_RX), PINCTRL["OUT_COUNT"], 1), PINCTRL["SET_COUNT"], 1)
    sc0 = put(0x000C0000, SHIFT["AUTOPULL"], 1)
    await setup_sm(link, 0, tx, 0, div, jmp_pin=PIN_TX, pinctrl=pc0, shift=sc0)
    # SM1: IN base 26 (ERR, IDLE); jmp pin TXING; IN left; autopush; RX FIFO joined.
    pc1 = put(0, PINCTRL["IN_BASE"], 26)
    sc1 = put(put(put(0x000C0000, SHIFT["IN_SHIFTDIR"], 0), SHIFT["AUTOPUSH"], 1), SHIFT["FJOIN_RX"], 1)
    await setup_sm(link, 1, rx, 0, div, jmp_pin=PIN_TXING, pinctrl=pc1, shift=sc1)
    # SM2: OUT base 11 (count 1).
    pc2 = put(put(0, PINCTRL["OUT_BASE"], PIN_TX), PINCTRL["OUT_COUNT"], 1)
    await setup_sm(link, 2, ack, 24, div, jmp_pin=0, pinctrl=pc2, shift=0x000C0000)
    # LCU registers: SM0 from the TX program; SM1 from the RX program with the bit period set.
    lcu_tx = tx["lcu"]
    await link.write(sm(0, O_LCU_CFG), lcu_tx["LCU_CFG"] & 0xFFFFFF)
    await link.write(sm(0, O_LCU_POLY), lcu_tx["LCU_POLY"])
    await link.write(sm(0, O_LCU_RXCFG), lcu_tx["LCU_RXCFG"])
    lcu_rx = rx["lcu"]
    rxcfg = (lcu_rx["LCU_RXCFG"] & ~(0xFFFFF << 8)) | ((1920 * div) << 8)
    await link.write(sm(1, O_LCU_CFG), lcu_rx["LCU_CFG"] & 0xFFFFFF)
    await link.write(sm(1, O_LCU_POLY), lcu_rx["LCU_POLY"])
    await link.write(sm(1, O_LCU_RXCFG), rxcfg)
    await enable(link, 0b111)
    await ClockCycles(dut.clk, _SETUP_SETTLE)
    chip = {"v": False}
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
    f = {"ident": ident, "rtr": bool(rtr), "dlc": dlc, "data": data, "bits": bits, "err": status & 1,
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


async def rx_frame(dut, link, timeout_cycles=200_000):
    """The next stream from SM1: its words are read one at a time until the stream parses."""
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
                return stream_frame(words[:q])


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
        self.grid_start = []  # clk cycle of each node bit (for the ACK-window check)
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
        while not self.stop:
            await FallingEdge(d.clk)
            self.n += 1
            tx = _bit(d.uo_out, 3)
            if not tx:
                self.dom.append(self.n)
            bus = self.bus()
            if all(x.idle for x in self.nodes) and (any(x.queue for x in self.nodes) or (prev == 1 and bus == 0)):
                await self._bits()
                prev = 1
                continue
            prev = bus

    async def _bits(self):
        d = self.dut
        while True:
            drives = [x.drive() for x in self.nodes]
            pad = ExtBit(d, "ext_ui", 4)
            want = 0 if min(drives) == 0 else 1
            if pad.value != want:
                pad.value = want
            self.grid_start.append(self.n)
            for i in range(self.bit_cyc):
                if i == self.bit_cyc // 2:
                    bus = self.bus()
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


async def chip_frame(dut, link, sc0, chip, bus, frame, budget=400_000):
    """The chip sends one frame: flush, push, go. Returns (report word, own stream or None)."""
    await flush_tx(link, sc0)
    await chip_send_words(dut, link, tx_stream(frame))
    rep = await report_word(dut, link, timeout_cycles=budget)
    own = await rx_frame(dut, link, timeout_cycles=budget)
    return rep, own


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
