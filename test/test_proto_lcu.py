# SPDX-License-Identifier: Apache-2.0
#
# Block 5 LCU tests on the top-level pins (docs/lcu.md section 7, Model & tests B).
#
# The programs are the Tools programs in programs/lcu_*, loaded from their pgasm JSON (checked
# against a fresh pgasm run by `dune test`) with the config and LCU register values in those
# files. Expected values come from the standards and from the encoders in this file, which
# were written from USB 2.0 section 7.1 (low-speed signalling, NRZI, bit stuffing, CRC16 with
# the USB residual) and ISO 11898-1 (CAN 2.0A frames, stuffing from SOF through the CRC,
# CRC-15/CAN), and from IEEE 802.3 Manchester and zlib's CRC-32. Nothing here imports the
# Tools programs' Python helpers, pgsim, the RTL or the traces.
#
# Decoders. USB and CAN TX tests write a VCD and sigrok-cli decodes it (`make proto-sigrok`):
# usb_signalling stacked with usb_packet, and can. The Manchester TX test is decoded here.
#
# Far ends. USB: the D+ and D- pads are a pad model in this file (a released pad reads D+ low
# and D- high, the pull-up on D-, as USB 2.0 7.1.7 needs for a low-speed device). CAN: the far
# end is a second node that drives the ACK slot dominant; the bus is the wired AND of the chip's
# TX pin and the far end (tb.v can_loop, probe_can_bus).

import json
import zlib
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, Edge, FallingEdge
from cocotb.utils import get_sim_time

from proto_common import (
    EdgeLog,
    configure_sm,
    enable,
    force,
    load_program,
    pull_rx,
    push_tx,
    record_sigrok,
    start,
)
from test import (  # noqa: F401
    A_HWCFG,
    CLK_PERIOD_PS,
    GATES,
    GL_SUBSET,
    O_EXT,
    sm,
)

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"

# LCU registers, SM block offsets (lcu.md section 2)
O_LCU_CFG = 0x1C
O_LCU_POLY = 0x20
O_LCU_RXCFG = 0x24
O_LCU_CRC = 0x28

CYC_PS = CLK_PERIOD_PS  # 60 MHz, from test.py

# Bit times in clock cycles (lcu.md, programs' NOTES): USB low speed 1.5 Mbit/s = 40 cycles,
# CAN 500 kbit/s = 120 cycles, Manchester 1 Mbit/s = 60 cycles (half bit 30).
USB_BIT = 40
CAN_BIT = 120
MANCH_BIT = 60

# ---------------------------------------------------------------------------
# Encoders (written from the standards; no Tools code)
# ---------------------------------------------------------------------------
PID_DATA0 = 0xC3  # USB 2.0 8.3.2: the PID byte, low nibble 0011 and its complement
PID_DATA1 = 0x4B  # low nibble 1011
PID_NAME = {PID_DATA0: "DATA0", PID_DATA1: "DATA1"}
SYNC_BITS = [0, 0, 0, 0, 0, 0, 0, 1]  # SYNC 0x80, LSB first (USB 2.0 8.3.1)
RESIDUE_USB = 0xB001  # the CRC16 register after a good packet with no final XOR (USB 2.0 8.3.5.3)

# Line symbols for low speed as (D+, D-): J is D+ low and D- high, K is D+ high and D- low.
J = (0, 1)
K = (1, 0)
SE0 = (0, 0)
HOLD = "HOLD"  # drive: keep the last symbol until the test releases the hold


def lsb(byte, n=8):
    return [(byte >> i) & 1 for i in range(n)]


def msb(value, n):
    return [(value >> i) & 1 for i in range(n - 1, -1, -1)]


def crc16_usb(data):
    """CRC16 of USB 2.0 8.3.5.2: reflected 0xA001, initial ones, the result inverted."""
    crc = 0xFFFF
    for byte in data:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ 0xA001 if crc & 1 else crc >> 1
    return crc ^ 0xFFFF


def usb_stuff(bits):
    """Bit stuffing (USB 2.0 7.1.9.1): a 0 after every six 1s, counted across the whole packet."""
    out, run = [], 0
    for b in bits:
        out.append(b)
        run = run + 1 if b else 0
        if run == 6:
            out.append(0)
            run = 0
    return out


def usb_packet_symbols(payload, pid, stuff=True):
    """The packet from SYNC through CRC16 as line symbols (NRZI from J; a 0 changes the line)."""
    crc = crc16_usb(payload)
    raw = list(SYNC_BITS) + lsb(pid)
    for b in payload:
        raw += lsb(b)
    raw += lsb(crc & 0xFF) + lsb(crc >> 8)
    bits = usb_stuff(raw) if stuff else raw
    level, syms = 0, []
    for b in bits:
        if b == 0:
            level ^= 1
        syms.append((level, 1 - level))
    return syms, crc


def crc15_can(bits):
    """CRC-15/CAN (ISO 11898-1 6.2.1): polynomial 0x4599, initial 0, MSB first."""
    crc = 0
    for b in bits:
        nxt = b ^ ((crc >> 14) & 1)
        crc = (crc << 1) & 0x7FFF
        if nxt:
            crc ^= 0x4599
    return crc


def can_stuff(bits):
    """Bit stuffing (ISO 11898-1 6.2.1): after five equal bits, one bit of the opposite value.
    The stuff bit starts the next run. A stuff bit after the last bit is included."""
    out, prev, run = [], None, 0
    for b in bits:
        if run == 5:
            s = 1 - prev
            out.append(s)
            prev, run = s, 1
        out.append(b)
        if b == prev:
            run += 1
        else:
            prev, run = b, 1
    if run == 5:
        out.append(1 - prev)
    return out


def can_frame(ident, data, stuff=True):
    """A standard data frame. Returns (wire bits SOF to CRC, unstuffed bits SOF to CRC, CRC)."""
    head = [0] + msb(ident, 11) + [0, 0, 0] + msb(len(data), 4)
    for b in data:
        head += msb(b, 8)
    crc = crc15_can(head)
    full = head + msb(crc, 15)
    return (can_stuff(full) if stuff else full), full, crc


def stuff_in_crc(ident, data):
    """True when the stuffing of the frame has a stuff bit within the CRC field: more stuff bits
    than the data part alone needs."""
    wire, full, _ = can_frame(ident, data)
    n_data = len(full) - 15
    data_stuffs = len(can_stuff(full[:n_data])) - n_data
    return len(wire) - len(full) > data_stuffs


# ---------------------------------------------------------------------------
# Manchester (IEEE 802.3 convention, as lcu_manch_tx/NOTES.md states it: 1 is low then high)
# ---------------------------------------------------------------------------
def manch_halves(bits):
    """Each bit as two halves: a 1 is (low, high), a 0 is (high, low)."""
    out = []
    for b in bits:
        out += [1 - b, b]
    return out


# ---------------------------------------------------------------------------
# Program loading (the Tools programs, through the host link as the block 4 tests do)
# ---------------------------------------------------------------------------
def load_prog(name):
    base = PROGRAMS / name
    j = json.loads((base / f"{name}.json").read_text())["programs"][0]
    cfg = json.loads((base / f"{name}.config.json").read_text())
    return {
        "words": [int(i["hex"], 16) for i in j["instructions"]],
        "lcu": j["lcu"],
        "cfg": cfg,
    }


async def install(link, n, prog, lcu_cfg=None):
    """Load the program at its page, configure SM n, and write its LCU registers. lcu_cfg
    replaces the LCU_CFG value of the program (its enable bits are ignored by the write)."""
    cfg = prog["cfg"]
    page = cfg["page"]
    await load_program(link, prog["words"], origin=32 * page)
    await configure_sm(
        link,
        n,
        clkdiv=int(cfg["clkdiv"], 16),
        execctrl=int(cfg["execctrl"], 16),
        shiftctrl=int(cfg["shiftctrl"], 16),
        pinctrl=int(cfg["pinctrl"], 16),
    )
    await link.write(sm(n, O_EXT), page)
    lcu = prog["lcu"]
    cfg_value = lcu["LCU_CFG"] if lcu_cfg is None else lcu_cfg
    await link.write(sm(n, O_LCU_CFG), cfg_value & 0x00FF_FFFF)
    await link.write(sm(n, O_LCU_POLY), lcu["LCU_POLY"])
    await link.write(sm(n, O_LCU_RXCFG), lcu["LCU_RXCFG"])
    return lcu["LCU_CFG"]


def _int(sig, default=-1):
    try:
        return int(sig.value)
    except ValueError:
        return default


def lcu_test(fn):
    """A test of this module. Under GATES=yes only the one name in test.GL_SUBSET runs (the
    gate-level case of this lane); the rest are skipped, as test.chip_test does."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=40_000_000,
        timeout_unit="ns",
    )(fn)


# ---------------------------------------------------------------------------
# Far-end drivers. Every line change is made at a falling edge of clk (as test.py does).
# ---------------------------------------------------------------------------
def _uio_word(dp, dm):
    # bits 0 to 3 and 6 to 7 are pulled up and undriven; bits 4 and 5 are the USB pair
    return 0xCF | (dp << 4) | (dm << 5)


class Hold:
    """A flag the test clears to end a HOLD symbol."""

    def __init__(self):
        self.on = False


async def drive_usb(dut, symbols, bit_cyc, hold=None):
    """Drive the USB pair from a list of (D+, D-) symbols, bit_cyc cycles each (fractional
    allowed). A HOLD entry keeps the previous symbol while hold.on is set."""
    acc = 0.0
    done = 0
    prev = J
    for sym in symbols:
        if sym == HOLD:
            while hold is not None and hold.on:
                await FallingEdge(dut.clk)
                dut.ext_uio.value = _uio_word(*prev)
            continue
        acc += bit_cyc
        while done < round(acc):
            await FallingEdge(dut.clk)
            dut.ext_uio.value = _uio_word(*sym)
            done += 1
        prev = sym


async def drive_can_rx(dut, bits, bit_cyc=CAN_BIT):
    """Drive pin 20 (ext_ui[4]) with recessive (1) and dominant (0) bits."""
    acc = 0.0
    done = 0
    for b in bits:
        acc += bit_cyc
        while done < round(acc):
            await FallingEdge(dut.clk)
            dut.ext_ui.value = 16 if b else 0
            done += 1


def usb_pad_model(dut):
    """The D+ and D- pads when the chip does not drive them: D+ is pulled low and D- high (J).
    A driven pad is transparent (uio_in = uio_out AND the far end). ext_uio[5] stays 1."""

    async def run():
        while True:
            await FallingEdge(dut.clk)
            oe4 = (_int(dut.uio_oe, 0) >> 4) & 1
            dut.ext_uio.value = 0xFF if oe4 else 0xEF

    return cocotb.start_soon(run())


async def can_ack_model(dut, windows):
    """The second node: pin 20 (through can_loop) is driven dominant inside each window
    (picoseconds, [start, end)) and recessive otherwise."""
    while True:
        await FallingEdge(dut.clk)
        now = get_sim_time("ps")
        dom = any(a <= now < b for a, b in windows)
        dut.ext_ui.value = 0 if dom else 16


def start_can_ack_model(dut, windows):
    return cocotb.start_soon(can_ack_model(dut, windows))


async def wait_for_fall(sig, timeout_cycles=200_000):
    """Wait for sig to be seen high (recessive idle) and then fall; returns the sim time in ps.
    The pin is not driven before the TX starts, so a 0 before any 1 is not a start edge."""
    seen_high = False
    for _ in range(timeout_cycles):
        v = _int(sig, -1)
        if v == 1:
            seen_high = True
        elif v == 0 and seen_high:
            return get_sim_time("ps")
        await Edge(sig)
    raise AssertionError("no falling edge on the probe")


# ---------------------------------------------------------------------------
# FIFO packing (each program's NOTES.md)
# ---------------------------------------------------------------------------
def pack_bytes(stream):
    words = []
    for i in range(0, len(stream), 4):
        w = 0
        for j, b in enumerate(stream[i : i + 4]):
            w |= b << (8 * j)
        words.append(w)
    return words


def usb_tx_words(payload, pid):
    """lcu_usb_tx: header (payload bits - 1, bit 0 idle), then the sync, the PID and the payload."""
    header = (8 * len(payload) - 1) << 1
    return [header] + pack_bytes([0x80, pid] + list(payload))


def can_tx_words(full_bits):
    """lcu_can_tx: header (SOF to the last data bit, minus 1), then the bits packed 32 to a word,
    LSB first. The bits are the unstuffed SOF..data bits (the program stuffs and adds the CRC)."""
    words = [len(full_bits) - 1]
    for start in range(0, len(full_bits), 32):
        w = 0
        for j, b in enumerate(full_bits[start : start + 32]):
            w |= b << j
        words.append(w)
    return words


def manch_tx_words(payload):
    """lcu_manch_tx: header ([15:0] raw bits - 1, [31:16] covered bits - 1), then the raw bytes
    (preamble, SFD), the length and the payload, 4 per word, LSB first."""
    raw = [0x55] * 7 + [0xD5]
    covered = [len(payload)] + list(payload)
    header = (64 - 1) | ((8 * len(covered) - 1) << 16)
    return [header] + pack_bytes(raw + covered)


# ---------------------------------------------------------------------------
# RX word parsers (the FIFO formats of the RX programs' NOTES.md)
# ---------------------------------------------------------------------------
def parse_usb_rx(words, n):
    """lcu_usb_rx: the packed PID, payload and CRC bytes (full words), a flush word of
    k = (n + 3) % 4 bytes at the top, the CRC register, then the EOP pins (bit 24 SE0, bit 26 ERR)."""
    need = (n + 3) // 4 + 3
    if len(words) != need:
        raise AssertionError(f"USB RX: {len(words)} words, expected {need}")
    stream = []
    for w in words[:-3]:
        stream += [(w >> (8 * j)) & 0xFF for j in range(4)]
    k = (n + 3) % 4
    for j in range(k):
        stream.append((words[-3] >> (32 - 8 * k + 8 * j)) & 0xFF)
    pid = stream[0]
    payload = stream[1 : 1 + n]
    crc_reg = words[-2]
    eop = words[-1]
    return {
        "pid": pid,
        "payload": payload,
        "crc_reg": crc_reg & 0xFFFF,
        "se0": (eop >> 24) & 1,
        "err": (eop >> 26) & 1,
        "words": [f"{w:08x}" for w in words],
    }


def parse_can_rx(words, nbits):
    """lcu_can_rx: floor(N/32) full words, a partial word of N mod 32 bits (the last bits at the
    top, so stream bit j is at bit 32 - k + j), the CRC register, then the pins (26 ERR, 27 IDLE)."""
    full = nbits // 32
    k = nbits % 32
    if len(words) != full + 1 + 2:
        raise AssertionError(f"CAN RX: {len(words)} words for {nbits} bits, expected {full + 3}")
    bits = []
    for w in words[:full]:
        bits += [(w >> i) & 1 for i in range(32)]
    partial = words[full]
    bits += [(partial >> (32 - k + j)) & 1 for j in range(k)]
    return {
        "bits": bits,
        "crc_reg": words[-2],
        "err": (words[-1] >> 26) & 1,
        "idle": (words[-1] >> 27) & 1,
    }


async def pop_words(link, n_sm, count, polls=20_000):
    """Read `count` words from RX FIFO n_sm, polling. Raises if they do not come."""
    got = []
    for _ in range(polls):
        if len(got) == count:
            return got
        w = await pull_rx(link, n_sm)
        if w is not None:
            got.append(w)
    raise AssertionError(f"RX FIFO gave {len(got)} of {count} words")


def lcu_flags(link_value):
    """LCU_CFG[31:28] as its virtual pin bits: SE0 (28), BITRDY (29), ERR (30), IDLE (31)."""
    return {
        "SE0": (link_value >> 28) & 1,
        "BITRDY": (link_value >> 29) & 1,
        "ERR": (link_value >> 30) & 1,
        "IDLE": (link_value >> 31) & 1,
    }


# ---------------------------------------------------------------------------
# Common checks
# ---------------------------------------------------------------------------
def expect_levels(name, log, t0, bit_ps, expected, what):
    """Sample each bit time (the centre) on the pin log and compare with the expected level."""
    for k, want in enumerate(expected):
        got = log.level_at(t0 + (k + 0.5) * bit_ps)
        if got != want:
            # the edges of the pin around the bit, in bit times from t0, for the failure message
            near = [
                (round((t - t0) / bit_ps, 2), v)
                for t, v in log.changes
                if t0 + (k - 3) * bit_ps <= t <= t0 + (k + 3) * bit_ps
            ]
            raise AssertionError(f"{name}: {what} bit {k} is {got}, expected {want}; edges {near}")


def check_grid(name, log, t0, bit_ps, tol_cyc, what):
    """Every edge of the log after t0 lies within tol_cyc cycles of the bit grid."""
    worst = 0.0
    for t, _ in log.changes:
        if t < t0:
            continue
        off = ((t - t0) / bit_ps) % 1.0
        dist = min(off, 1.0 - off) * bit_ps / CYC_PS
        worst = max(worst, dist)
    if worst > tol_cyc:
        raise AssertionError(f"{name}: {what} edge {worst:.1f} cycles off the bit grid (limit {tol_cyc})")
    return worst


# ===========================================================================
# a. USB low-speed TX (sigrok usb_signalling + usb_packet)
# ===========================================================================
USB_SIGROK = "usb_signalling:signalling=low-speed:dp=probe_usb_dp:dm=probe_usb_dm"


def usb_checks(payload, pid, crc):
    crc_text = f"CRC16: 0x{crc:04X}"
    return [
        {"decoder": "usb_packet", "options": "signalling=low-speed", "stack": USB_SIGROK,
         "annotation": "sync-ok", "expect": ["SYNC: 00000001"]},
        {"decoder": "usb_packet", "options": "signalling=low-speed", "stack": USB_SIGROK,
         "annotation": "sync-err", "expect": []},
        {"decoder": "usb_packet", "options": "signalling=low-speed", "stack": USB_SIGROK,
         "annotation": "pid", "expect": [f"PID: {PID_NAME[pid]}"]},
        {"decoder": "usb_packet", "options": "signalling=low-speed", "stack": USB_SIGROK,
         "annotation": "data", "expect": [f"Databyte: {b:02X}" for b in payload]},
        {"decoder": "usb_packet", "options": "signalling=low-speed", "stack": USB_SIGROK,
         "annotation": "crc16-ok", "expect": [crc_text]},
        {"decoder": "usb_packet", "options": "signalling=low-speed", "stack": USB_SIGROK,
         "annotation": "crc16-err", "expect": []},
    ]


async def run_usb_tx(dut, name, payload, pid):
    link = await start(dut)
    usb_pad_model(dut)
    prog = load_prog("lcu_usb_tx")
    await install(link, 0, prog)
    dp = EdgeLog(dut.probe_usb_dp).start()
    dm = EdgeLog(dut.probe_usb_dm).start()

    syms, crc = usb_packet_symbols(payload, pid)
    # Header symbol (J), the packet, SE0 for two bit times, one J bit, then released (J).
    expected = [J] + syms + [SE0, SE0, J]

    for w in usb_tx_words(payload, pid):
        await push_tx(link, 0, w)
    await enable(link, 1)
    await ClockCycles(dut.clk, int((len(expected) + 8) * USB_BIT + 400))

    rises = dp.rising_edges()
    if not rises:
        raise AssertionError(f"{name}: D+ never went high (no sync K)")
    t0 = rises[0] - USB_BIT * CYC_PS  # the header symbol is the bit before the first K
    bit_ps = USB_BIT * CYC_PS
    for k, (wd, wm) in enumerate(expected):
        gd = dp.level_at(t0 + (k + 0.5) * bit_ps)
        gm = dm.level_at(t0 + (k + 0.5) * bit_ps)
        if (gd, gm) != (wd, wm):
            raise AssertionError(
                f"{name}: symbol {k} on the bus is D+ {gd} D- {gm}, expected D+ {wd} D- {wm}"
            )
    worst = check_grid(name, dp, t0, bit_ps, 8, "D+")
    check_grid(name, dm, t0, bit_ps, 8, "D-")
    # After the EOP the TX releases the pads: uio_oe[5:4] = 00 (the pull-up holds J).
    oe = (_int(dut.uio_oe, 0) >> 4) & 3
    if oe != 0:
        raise AssertionError(f"{name}: uio_oe[5:4] = {oe:02b} after the EOP, expected 00")
    print(f"{name}: {len(expected)} symbols, worst edge offset from the bit grid {worst:.2f} cycles")
    record_sigrok(name, usb_checks(payload, pid, crc))


@lcu_test
async def test_lcu_usb_tx_data0_1byte(dut):
    """lcu_usb_tx: a DATA0 packet with one payload byte. The bus is checked symbol by symbol and
    sigrok decodes it (sync, PID, data, CRC16)."""
    await run_usb_tx(dut, "test_lcu_usb_tx_data0_1byte", [0xA5], PID_DATA0)


@lcu_test
async def test_lcu_usb_tx_data1_3bytes_stuffing(dut):
    """lcu_usb_tx: a DATA1 packet with 0xFF 0xFF 0x7F, so six 1s occur and stuffing is on the wire."""
    await run_usb_tx(dut, "test_lcu_usb_tx_data1_3bytes_stuffing", [0xFF, 0xFF, 0x7F], PID_DATA1)


@lcu_test
async def test_lcu_usb_tx_data0_8bytes(dut):
    """lcu_usb_tx: a DATA0 packet with the largest payload (8 bytes, four FIFO words)."""
    await run_usb_tx(dut, "test_lcu_usb_tx_data0_8bytes",
                     [0x12, 0x34, 0x56, 0x78, 0x9A, 0xBC, 0xDE, 0xF0], PID_DATA0)


# ===========================================================================
# b. CAN TX (sigrok can) at 500 kbit/s
# ===========================================================================
CAN_SIGROK = "can_rx=probe_can_bus:nominal_bitrate=500000"


def can_checks(frames):
    checks = []

    def add(annotation, expect):
        checks.append({"decoder": "can", "options": CAN_SIGROK, "annotation": annotation, "expect": expect})

    ids, dlcs, datas, crcs, acks = [], [], [], [], []
    for ident, data in frames:
        _, _, crc = can_frame(ident, data)
        ids.append(f"Identifier: {ident} (0x{ident:x})")  # sigrok prints the hex without padding
        dlcs.append(f"Data length code: {len(data)}")
        datas += [f"Data byte {i}: 0x{b:02x}" for i, b in enumerate(data)]
        crcs.append(f"CRC-15 sequence: 0x{crc:04x}")
        acks.append("ACK slot: ACK")
    add("id", ids)
    add("dlc", dlcs)
    add("data", datas)
    add("crc-sequence", crcs)
    add("ack-slot", acks)
    add("warnings", [])
    return checks


async def run_can_tx(dut, name, frames):
    """frames: [(identifier, data bytes)]. Sent back to back with the tail between them."""
    link = await start(dut)
    dut.can_loop.value = 1
    dut.ext_ui.value = 16  # the second node: recessive until the ACK window
    prog = load_prog("lcu_can_tx")
    await install(link, 0, prog)
    tx = EdgeLog(dut.probe_pin11).start()
    bus = EdgeLog(dut.probe_can_bus).start()

    bit_ps = CAN_BIT * CYC_PS
    plans = []
    words = []
    for ident, data in frames:
        wire, full, _ = can_frame(ident, data)
        plans.append((len(wire), wire))
        # The program sends the CRC itself, so the FIFO carries SOF..last data bit only (full[:-15]).
        words += can_tx_words(full[:-15])
    await enable(link, 1)
    # Words in order: each frame's header and bits. The TX takes them as it needs them.
    watch = cocotb.start_soon(_watch_can(dut, plans, bit_ps))
    for w in words:
        await push_tx(link, 0, w)
    t_sof = await watch
    # the bus is recessive after the last frame's tail, then idle for 40 bits
    total_bits = sum(n + 13 for n, _ in plans) + 40
    await ClockCycles(dut.clk, int(total_bits * CAN_BIT))
    tx.stop()
    bus.stop()

    # every frame: the TX pin and the bus, bit by bit, from its own SOF
    s = t_sof
    sof_times = []
    for n, wire in plans:
        tx_bits = wire + [1] * 13
        bus_bits = wire + [1, 0] + [1] * 11
        sof_times.append(s)
        expect_levels(name, tx, s, bit_ps, tx_bits, "TX pin")
        expect_levels(name, bus, s, bit_ps, bus_bits, "bus (ACK dominant)")
        s += (n + 13) * bit_ps
    # the next SOF comes at least 13 bit times after each CRC delimiter (here: exactly the tail)
    for i, (n, wire) in enumerate(plans[:-1]):
        crc_delim = sof_times[i] + n * bit_ps
        falls = [t for (t1, v1), (t, v2) in zip(tx.changes, tx.changes[1:]) if v1 == 1 and v2 == 0 and t > crc_delim]
        if not falls:
            raise AssertionError(f"{name}: no SOF after frame {i}")
        gap = (falls[0] - crc_delim) / bit_ps
        if gap < 13 - 0.05:
            raise AssertionError(f"{name}: frame {i+1} starts {gap:.3f} bit times after its CRC delimiter (need 13)")
        print(f"{name}: next SOF {gap:.3f} bit times after the CRC delimiter of frame {i}")
    record_sigrok(name, can_checks(frames))


async def _watch_can(dut, plans, bit_ps):
    """Find the first SOF on the TX pin, then set the far end's ACK window of every frame. The
    frames follow each other with their 13-bit tails, so the later SOFs are where the bit grid
    puts them; a late SOF moves its window and fails the wire check."""
    t_sof = await wait_for_fall(dut.probe_pin11)
    windows = []
    s = t_sof
    for n, _ in plans:
        ack = s + (n + 1) * bit_ps  # SOF..CRC is n bits; CRC delimiter at n, ACK slot at n + 1
        # dominant across the whole ACK slot: a decoder samples anywhere in the bit (sigrok's
        # sample point is late in it), and a 30 to 70% window read as NACK there
        windows.append((ack + 0.05 * bit_ps, ack + 0.95 * bit_ps))
        s += (n + 13) * bit_ps
    start_can_ack_model(dut, windows)
    return t_sof


@lcu_test
async def test_lcu_can_tx_id123_dlc1(dut):
    """lcu_can_tx: identifier 0x123, one data byte. Decoded by sigrok can."""
    await run_can_tx(dut, "test_lcu_can_tx_id123_dlc1", [(0x123, [0xA5])])


@lcu_test
async def test_lcu_can_tx_crc_stuffing(dut):
    """lcu_can_tx: a frame whose stuffing crosses the CRC (a stuff bit falls in the CRC field).
    The frame is the first such frame with 8 data bytes, by identifier."""
    found = None
    for ident in range(0x800):
        if stuff_in_crc(ident, [0xFF] * 8):
            found = ident
            break
    if found is None:
        raise AssertionError("no frame with stuffing in its CRC field")
    await run_can_tx(dut, "test_lcu_can_tx_crc_stuffing", [(found, [0xFF] * 8)])


@lcu_test
async def test_lcu_can_tx_back_to_back(dut):
    """lcu_can_tx: two frames back to back. The second SOF comes at least 13 bit times after the
    first frame's CRC delimiter (the recessive tail and the intermission)."""
    await run_can_tx(dut, "test_lcu_can_tx_back_to_back", [(0x000, []), (0x555, [0x12, 0x34])])


# ===========================================================================
# c. RX with our own encoders
# ===========================================================================
def usb_rx_drive(payload, pid, stuff=True, hold=False):
    """The far end's line for one packet: idle J, the packet, the EOP (SE0 for two bit times, or
    SE0 held until the test releases it), then J."""
    syms, crc = usb_packet_symbols(payload, pid, stuff)
    head = [J] * 4
    eop = [SE0, HOLD] if hold else [SE0, SE0]
    tail = [J] * 6
    return head + syms + eop + tail, crc


async def run_usb_rx(dut, payload, pid, *, stuff=True, bit_cyc=USB_BIT, hold_se0=False):
    """Receive one packet with lcu_usb_rx. Returns (words parsed, the LCU_CFG reads, the release).
    hold_se0: the far end holds SE0 until the test has read LCU_CFG."""
    link = await start(dut)
    prog = load_prog("lcu_usb_rx")
    await install(link, 1, prog)
    # The bus starts at idle J. A D+ high here would be a K, and the RX's `wait 1 pin 4` would
    # return at once, CLR during the idle and shift the packet by the idle bits.
    dut.ext_uio.value = _uio_word(*J)
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(payload) + 2)
    hold_flag = Hold()
    hold_flag.on = bool(hold_se0)
    symbols, _ = usb_rx_drive(payload, pid, stuff, hold=hold_se0)
    drv = cocotb.start_soon(drive_usb(dut, symbols, bit_cyc, hold_flag))
    n_words = (len(payload) + 3) // 4 + 3
    words = await pop_words(link, 1, n_words)
    se0_read = None
    if hold_se0:
        se0_read = await link.reg(sm(1, O_LCU_CFG))
        hold_flag.on = False
    await drv
    return parse_usb_rx(words, len(payload)), se0_read, link


@lcu_test
async def test_lcu_usb_rx_data0_3bytes_se0(dut):
    """lcu_usb_rx: a DATA0 packet with three payload bytes, from our encoder. The payload, the PID
    and the CRC residue are checked, ERR is 0 at the EOP, and SE0 (virtual pin 24) reads 1 through
    LCU_CFG while the far end holds SE0 at the end of the packet."""
    payload = [0x01, 0x80, 0xFE]
    got, se0_read, link = await run_usb_rx(dut, payload, PID_DATA0, hold_se0=True)
    _check_usb_rx(got, payload, PID_DATA0)
    flags = lcu_flags(se0_read)
    if flags["SE0"] != 1:
        raise AssertionError(f"SE0 not seen through LCU_CFG at the EOP: {flags}, value {se0_read:#010x}")
    print(f"test_lcu_usb_rx_data0_3bytes_se0: LCU_CFG during SE0 {se0_read:#010x} {flags}")


@lcu_test
async def test_lcu_usb_rx_data0_1byte(dut):
    """lcu_usb_rx: a DATA0 packet with one payload byte, the shortest data packet. The payload,
    the PID and the residue match, and ERR is 0 at the EOP."""
    payload = [0x42]
    got, _, _ = await run_usb_rx(dut, payload, PID_DATA0)
    _check_usb_rx(got, payload, PID_DATA0)


@lcu_test
async def test_lcu_usb_rx_data1_8bytes(dut):
    """lcu_usb_rx: a DATA1 packet with eight payload bytes (the RX FIFO fills, so the host pops
    while the packet arrives). The payload, the PID and the residue match; ERR is 0 at the EOP."""
    payload = [0x10, 0x32, 0x54, 0x76, 0x98, 0xBA, 0xDC, 0xFE]
    got, _, _ = await run_usb_rx(dut, payload, PID_DATA1)
    _check_usb_rx(got, payload, PID_DATA1)


@lcu_test
async def test_lcu_usb_rx_stuff_violation(dut):
    """lcu_usb_rx: a packet sent without its stuff bits, so 7 ones arrive in a row. The
    receiver sets ERR (the stuffing error, lcu.md 4.6)."""
    got, _, _ = await run_usb_rx(dut, [0xFF], PID_DATA0, stuff=False)
    if got["err"] != 1:
        raise AssertionError(f"seven 1s on the wire did not set ERR: {got}")


@lcu_test
async def test_lcu_usb_rx_bitrate_minus_1pct(dut):
    """lcu_usb_rx: a DATA0 packet with the bit rate 1% slower than nominal (40.4 cycles per bit).
    The DPLL resynchronises on each edge, so the payload and the CRC still check."""
    payload = [0x5A, 0x3C, 0x99]
    got, _, _ = await run_usb_rx(dut, payload, PID_DATA0, bit_cyc=USB_BIT * 1.01)
    _check_usb_rx(got, payload, PID_DATA0)


# The host link samples LCU_CFG this many cycles after CS_N falls. Calibrated on the RTL with a
# forced SE0 across a read on the RTL: SE0 was seen from 304 cycles after the fall and not from
# 320, so the sample is at about 312 cycles.
READ_SAMPLE_CYC = 312
SET_LCU_OP = 0xE000 | (0b011 << 5)  # SET, destination lcu (011); the low 5 bits are imm5


async def timed_lcu_read(dut, link, cs_log, t_ref, target_bits, bit_ps):
    """Read LCU_CFG so that the chip samples it target_bits after t_ref (a sim time in ps).
    Returns (the register value, the sample time in bit times after t_ref, from the CS_N fall)."""
    want = t_ref + target_bits * bit_ps - READ_SAMPLE_CYC * CYC_PS
    wait = int((want - get_sim_time("ps")) // CYC_PS)
    if wait > 0:
        await ClockCycles(dut.clk, wait)
    n0 = len(cs_log.changes)
    v = await link.reg(sm(1, O_LCU_CFG))
    falls = [t for t, lv in cs_log.changes[n0:] if lv == 0]
    if not falls:
        raise AssertionError("no CS_N fall recorded for the LCU_CFG read")
    sample = falls[0] + READ_SAMPLE_CYC * CYC_PS
    intended = t_ref + target_bits * bit_ps
    # The margin that matters: the read lands within 20 cycles (half a 40-cycle USB bit) of the
    # instant computed from the bit timing. The sample offset is calibrated on the RTL, so this
    # check is on the landing, not on the calibration itself.
    if abs(sample - intended) > 20 * CYC_PS:
        raise AssertionError(
            f"LCU_CFG read sampled {(sample - t_ref) / bit_ps:.2f} bit times after the reference, "
            f"intended {target_bits} (more than 20 cycles off)")
    return v, (sample - t_ref) / bit_ps


async def can_idle_probe(dut, rx_code, target_bits):
    """lcu_can_rx with RX_EN forced on (a forced set lcu, RX and CLR) and the SM disabled. The
    line is recessive, with one falling and then rising edge on pin 20; the rising edge is the
    last edge and t_e. Returns (LCU_CFG value, sample time in bit times after t_e)."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    cfg = prog["lcu"]["LCU_CFG"]
    cfg = (cfg & ~(3 << 9)) | (rx_code << 9)  # RX_CODE, lcu.md 10.1
    cfg = (cfg & ~(7 << 21)) | (7 << 21)  # IDLE_BITS 7: threshold (7 + 1) * 2 = 16 bit times
    await install(link, 1, prog, lcu_cfg=cfg)
    dut.can_loop.value = 0
    cs = EdgeLog(dut.spi_cs_n).start()
    dut.ext_ui.value = 16
    await force(link, 1, SET_LCU_OP | 0b11000)  # imm5 = RX_EN (bit 3) and CLR (bit 4)
    await ClockCycles(dut.clk, 200)
    dut.ext_ui.value = 0
    await ClockCycles(dut.clk, CAN_BIT // 2)
    dut.ext_ui.value = 16
    t_e = get_sim_time("ps")
    return await timed_lcu_read(dut, link, cs, t_e, target_bits, CAN_BIT * CYC_PS)


@lcu_test
async def test_lcu_cut2_idle_rise_matches_count(dut):
    """Cut 2 (lcu.md 10, ruling 19): RX_CODE 2 decodes as NRZ with no Manchester receiver. With
    RX_EN on and a recessive line from the last edge, IDLE must not rise before the idle count
    reaches (IDLE_BITS + 1) * 2 = 16 bit times, and must rise by then (+-1 bit). The same holds
    under RX_CODE 0, at the same time. A Manchester violation would set IDLE within a few bits."""
    rows = {}
    for code in (0, 2):
        for tb in (15, 17):
            v, at = await can_idle_probe(dut, code, tb)
            rows[(code, tb)] = (v, lcu_flags(v), at)
    print(
        "test_lcu_cut2_idle_rise_matches_count: (RX_CODE, target bit times, sample bit times, "
        f"RX_EN, IDLE) {[(c, t, round(a, 2), (v >> 27) & 1, f['IDLE']) for (c, t), (v, f, a) in rows.items()]}"
    )
    for code in (0, 2):
        for tb in (15, 17):
            v, f, at = rows[(code, tb)]
            if (v >> 27) & 1 != 1:
                raise AssertionError(f"RX_EN (LCU_CFG[27]) not set by the forced set lcu: {v:#010x}")
    for code in (0, 2):
        if rows[(code, 15)][1]["IDLE"]:
            raise AssertionError(
                f"RX_CODE {code}: IDLE set 15 bit times after the last edge, before the threshold of 16"
            )
        if not rows[(code, 17)][1]["IDLE"]:
            raise AssertionError(
                f"RX_CODE {code}: IDLE not set 17 bit times after the last edge, past the threshold of 16"
            )
    if rows[(0, 15)][1] != rows[(2, 15)][1] or rows[(0, 17)][1] != rows[(2, 17)][1]:
        raise AssertionError("IDLE differs between RX_CODE 0 and RX_CODE 2 at the same time")


async def usb_eop_probe(dut, payload, pid, target_bits):
    """Receive a good packet with lcu_usb_rx, then read LCU_CFG so that the chip samples it
    target_bits after the EOP ends. The EOP end is the last rising edge of D- (the line goes to J).
    Returns (parsed words, LCU_CFG value, sample time in bit times after the predicted EOP end,
    the pop finish in bit times after it, the measured EOP end minus the prediction in cycles)."""
    link = await start(dut)
    prog = load_prog("lcu_usb_rx")
    await install(link, 1, prog)
    dut.ext_uio.value = _uio_word(*J)
    cs = EdgeLog(dut.spi_cs_n).start()
    dm = EdgeLog(dut.probe_usb_dm).start()
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(payload) + 2)
    symbols, _ = usb_rx_drive(payload, pid, True, hold=False)
    bit_ps = USB_BIT * CYC_PS
    t_drive = get_sim_time("ps")
    drv = cocotb.start_soon(drive_usb(dut, symbols, USB_BIT, Hold()))
    t_eop_pred = t_drive + (len(symbols) - 6) * bit_ps  # the last 6 symbols are the idle tail
    # The read comes before the pops: popping the packet finishes about 70 bit times after the EOP,
    # too late for a read 6 to 8 bit times after it. The packet's words wait in the FIFO.
    v, at = await timed_lcu_read(dut, link, cs, t_eop_pred, target_bits, bit_ps)
    words = await pop_words(link, 1, (len(payload) + 3) // 4 + 3)
    got = parse_usb_rx(words, len(payload))
    pop_done = (get_sim_time("ps") - t_eop_pred) / bit_ps
    await drv
    t_eop = [t for t, lv in dm.changes if lv == 1][-1]
    return got, v, at, pop_done, (t_eop - t_eop_pred) / CYC_PS


@lcu_test
async def test_lcu_usb_eop_err_clear_at_5_bits(dut):
    """lcu_usb_rx: a good DATA0 packet. The EOP word's ERR is 0, and a read sampled 5 bit times
    after the EOP end still sees ERR 0 (the stuffing limit is reached later, see the set test)."""
    payload = [0x42]
    got, v, at, pop_done, eop_err_cyc = await usb_eop_probe(dut, payload, PID_DATA0, 5)
    _check_usb_rx(got, payload, PID_DATA0)
    print(
        f"test_lcu_usb_eop_err_clear_at_5_bits: LCU_CFG {v:#010x} {lcu_flags(v)} sampled {at:.2f} "
        f"bit times after the EOP end; pops done {pop_done:.2f} bit times after it; "
        f"EOP end measured minus predicted {eop_err_cyc:.0f} cycles"
    )
    if lcu_flags(v)["ERR"]:
        raise AssertionError(f"ERR set {at:.2f} bit times after the EOP end, before the stuffing limit")


@lcu_test
async def test_lcu_usb_eop_err_set_by_6_bits(dut):
    """lcu_usb_rx: an idle J line after a good packet is a run of 1s (NRZI, no transitions), and
    with stuffing on it is a stuffing error at the 7th 1 (lcu.md, the unstuff step). The RX sets
    ERR, sticky, and a read sampled 6 bit times after the EOP end must see ERR 1. Measured: ERR is
    0 at 5 bit times and 1 at 6 (the rise is in (5, 6] after the EOP end)."""
    payload = [0x42]
    got, v, at, pop_done, eop_err_cyc = await usb_eop_probe(dut, payload, PID_DATA0, 6)
    _check_usb_rx(got, payload, PID_DATA0)
    print(
        f"test_lcu_usb_eop_err_set_by_6_bits: LCU_CFG {v:#010x} {lcu_flags(v)} sampled {at:.2f} "
        f"bit times after the EOP end; pops done {pop_done:.2f} bit times after it"
    )
    if not lcu_flags(v)["ERR"]:
        raise AssertionError(f"ERR not set {at:.2f} bit times after the EOP end, on an idle J line")


def _check_usb_rx(got, payload, pid):
    if got["pid"] != pid:
        raise AssertionError(f"PID {got['pid']:#04x}, expected {pid:#04x}; RX words {got['words']}")
    if got["payload"] != list(payload):
        raise AssertionError(f"payload {[hex(x) for x in got['payload']]}, expected {[hex(x) for x in payload]}")
    if got["crc_reg"] != RESIDUE_USB:
        raise AssertionError(f"CRC register {got['crc_reg']:#06x}, expected the residue {RESIDUE_USB:#06x}")
    if got["err"] != 0:
        raise AssertionError(f"ERR set at the EOP of a good packet: {got}")
    if got["se0"] != 1:
        raise AssertionError(f"SE0 not seen at the EOP: {got}")


async def run_can_rx(dut, bits, nbits, *, rx_code=0, check_idle=False):
    """Receive the unstuffed SOF..CRC bits (nbits of them) with lcu_can_rx. The far end drives
    the frame wire bits; the tail is recessive."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    cfg = prog["lcu"]["LCU_CFG"]
    cfg = (cfg & ~(3 << 9)) | (rx_code << 9)  # RX_CODE field, lcu.md 10.1
    await install(link, 1, prog, lcu_cfg=cfg)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16
    await enable(link, 1 << 1)
    await push_tx(link, 1, nbits)
    wire = bits
    idle_lead = [1] * 4
    tail = [1] * 13
    drv = cocotb.start_soon(drive_can_rx(dut, idle_lead + wire + tail, CAN_BIT))
    n_words = nbits // 32 + 3
    words = await pop_words(link, 1, n_words)
    await drv
    return parse_can_rx(words, nbits), link


def can_bits_for_rx(ident, data, stuff=True):
    wire, full, crc = can_frame(ident, data, stuff)
    return wire, full, crc


@lcu_test
async def test_lcu_can_rx_id555_2bytes(dut):
    """lcu_can_rx: a frame with identifier 0x555 and two data bytes, from our encoder. The bits
    (SOF to the CRC) are delivered, the CRC register is 0 and ERR is 0."""
    wire, full, crc = can_bits_for_rx(0x555, [0x12, 0x34])
    got, link = await run_can_rx(dut, wire, len(full))
    if got["bits"] != full:
        first = next((i for i, (a, b) in enumerate(zip(got["bits"], full)) if a != b), min(len(full), len(got["bits"])))
        raise AssertionError(f"delivered bits differ from the frame at bit {first} "
                             f"(got {len(got['bits'])} bits, frame has {len(full)})")
    if got["crc_reg"] != 0:
        raise AssertionError(f"CAN CRC register {got['crc_reg']:#x} after a good frame, expected 0")
    if got["err"] != 0:
        raise AssertionError("ERR set on a good CAN frame")
    _check_can_fields(got["bits"], 0x555, [0x12, 0x34])


def _check_can_fields(bits, ident, data):
    b = bits
    got_id = int("".join(str(x) for x in b[1:12]), 2)
    got_dlc = int("".join(str(x) for x in b[15:19]), 2)
    got_data = [int("".join(str(x) for x in b[19 + 8 * i: 27 + 8 * i]), 2) for i in range(got_dlc)]
    if got_id != ident or got_data != list(data) or got_dlc != len(data):
        raise AssertionError(f"CAN fields: id {got_id:#x}, dlc {got_dlc}, data {got_data}")


@lcu_test
async def test_lcu_can_rx_stuff_violation(dut):
    """lcu_can_rx: an identifier 0 frame sent without stuff bits, so six 0s arrive in a row. The
    receiver sets ERR."""
    wire, full, _ = can_bits_for_rx(0x000, [], stuff=False)
    got, _ = await run_can_rx(dut, wire, len(full))
    if got["err"] != 1:
        raise AssertionError("a run of 0s without its stuff bit did not set ERR")


@lcu_test
async def test_lcu_can_rx_rx_code2_as_nrz(dut):
    """Cut 2 (lcu.md 9): RX_CODE = 2 has no Manchester receiver and decodes exactly as RX_CODE = 0.
    The same frame, received with RX_CODE 2 in LCU_CFG, gives the same bits, CRC and ERR."""
    wire, full, _ = can_bits_for_rx(0x555, [0x12, 0x34])
    got, _ = await run_can_rx(dut, wire, len(full), rx_code=2)
    if got["bits"] != full or got["crc_reg"] != 0 or got["err"] != 0:
        raise AssertionError(f"RX_CODE 2 frame: bits equal {got['bits'] == full}, CRC {got['crc_reg']:#x}, ERR {got['err']}")


# ===========================================================================
# d. Manchester TX (own decoder, IEEE 802.3 convention, zlib CRC-32)
# ===========================================================================
async def run_manch_tx(dut, payload):
    link = await start(dut)
    prog = load_prog("lcu_manch_tx")
    await install(link, 0, prog)
    pin = EdgeLog(dut.probe_pin11).start()
    words = manch_tx_words(payload)
    for w in words[:4]:
        await push_tx(link, 0, w)
    await enable(link, 1)
    for w in words[4:]:
        await push_tx(link, 0, w)
    raw_bits = 64 + 8 * (1 + len(payload)) + 32
    await ClockCycles(dut.clk, int((raw_bits + 4) * MANCH_BIT + 500))
    pin.stop()
    return pin


@lcu_test
async def test_lcu_manch_tx_4bytes_crc(dut):
    """lcu_manch_tx: a frame of four payload bytes. Decoded here from the pin (each bit a low and
    high half, 1 = low then high): the preamble, SFD, length, payload and CRC-32 (zlib) match."""
    await check_manch_frame(dut, "test_lcu_manch_tx_4bytes_crc", [0x01, 0x02, 0x03, 0xFE])


@lcu_test
async def test_lcu_manch_tx_bytes_00_ff_55_aa(dut):
    """lcu_manch_tx: a second payload, 00 FF 55 AA, with the byte patterns that stress the bit
    order and the preamble-like 55 in the payload. Decoded as the first test is."""
    await check_manch_frame(dut, "test_lcu_manch_tx_bytes_00_ff_55_aa", [0x00, 0xFF, 0x55, 0xAA])


async def check_manch_frame(dut, name, payload):
    """Send payload with lcu_manch_tx and decode pin 11 as IEEE 802.3 Manchester (the checks as in
    test_lcu_manch_tx_4bytes_crc)."""
    pin = await run_manch_tx(dut, payload)
    bit_ps = MANCH_BIT * CYC_PS
    half_ps = bit_ps / 2
    rises = pin.rising_edges()
    if not rises:
        raise AssertionError("Manchester TX: no transition on pin 11")
    t0 = rises[0] - half_ps  # the first bit is a 1 (LSB of 0x55): low, then a rise at mid-bit
    nbits = (8 + 1 + len(payload) + 4) * 8
    bits = []
    for k in range(nbits):
        first = pin.level_at(t0 + (k + 0.25) * bit_ps)
        second = pin.level_at(t0 + (k + 0.75) * bit_ps)
        if first == second:
            raise AssertionError(f"Manchester bit {k}: no mid-bit transition (halves {first}, {second})")
        bits.append(second)  # a 1 is low then high: the second half is 1
    # the edge grid: every edge is within 6 cycles of a half-bit boundary
    check_grid(name, pin, t0, half_ps, 6, "pin 11")
    stream = [sum(bits[8 * i + j] << j for j in range(8)) for i in range(len(bits) // 8)]
    if stream[:8] != [0x55] * 7 + [0xD5]:
        raise AssertionError(f"preamble and SFD {[hex(x) for x in stream[:8]]}")
    length = stream[8]
    body = stream[9 : 9 + length]
    fcs = stream[9 + length : 13 + length]
    if length != len(payload) or body != list(payload):
        raise AssertionError(f"length {length}, payload {[hex(x) for x in body]}")
    want_fcs = zlib.crc32(bytes([length]) + bytes(body)).to_bytes(4, "little")
    if bytes(fcs) != want_fcs:
        raise AssertionError(f"CRC-32 bytes {bytes(fcs).hex()}, zlib gives {want_fcs.hex()}")
    # the line rests low after the frame
    if pin.level_at(t0 + (nbits + 2) * bit_ps) != 0:
        raise AssertionError("pin 11 is not low after the frame")


# ===========================================================================
# e. The shipped cuts at the top level
# ===========================================================================
@lcu_test
async def test_lcu_hwcfg_shipped(dut):
    """HWCFG reads 0x3D400304: version 3, LCU present, PERIOD 12.4 (cut 1), no Manchester
    receiver (cut 2), 3 SMs, 64-word IMEM, FIFO depth 4 (lcu.md 1 and 9)."""
    link = await start(dut)
    hw = await link.reg(A_HWCFG)
    if hw != 0x3D40_0304:
        raise AssertionError(f"HWCFG {hw:#010x}, expected 0x3d400304")
    fields = {"version": hw >> 28, "lcu": (hw >> 24) & 1, "cut1": (hw >> 26) & 1,
              "cut2": (hw >> 27) & 1, "imem": (hw >> 16) & 0x7F, "sms": (hw >> 8) & 0xF}
    if fields != {"version": 3, "lcu": 1, "cut1": 1, "cut2": 1, "imem": 64, "sms": 3}:
        raise AssertionError(f"HWCFG fields {fields}")


@lcu_test
async def test_lcu_regs_reset_and_masks(dut):
    """LCU registers reset to 0 on every SM. LCU_RXCFG keeps only the cut 1 write mask
    (0x00FFFF1F: RX_PIN and the 12.4 PERIOD; bits 27:24 are 0). LCU_POLY stores all 32 bits.
    LCU_CFG stores [23:0]; its enable bits [27:24] are read-only to the host (only set lcu writes
    them) and [31:28] show virtual pins 24 to 27 (SE0 is 0 here: RX_SE0_EN is set, and pins 0 and 1
    read high through the pad path)."""
    link = await start(dut)
    for n in range(3):
        for off in (O_LCU_CFG, O_LCU_POLY, O_LCU_RXCFG, O_LCU_CRC):
            v = await link.reg(sm(n, off))
            if v != 0:
                raise AssertionError(f"SM{n} LCU register {off:#04x} resets to {v:#010x}")
    await link.write(sm(0, O_LCU_RXCFG), 0xFFFF_FFFF)
    got = await link.reg(sm(0, O_LCU_RXCFG))
    if got != 0x00FF_FF1F:
        raise AssertionError(f"LCU_RXCFG after 0xFFFFFFFF reads {got:#010x}, expected 0x00ffff1f")
    await link.write(sm(0, O_LCU_POLY), 0xFFFF_FFFF)
    got = await link.reg(sm(0, O_LCU_POLY))
    if got != 0xFFFF_FFFF:
        raise AssertionError(f"LCU_POLY after 0xFFFFFFFF reads {got:#010x}")
    await link.write(sm(0, O_LCU_CFG), 0xFFFF_FFFF)
    got = await link.reg(sm(0, O_LCU_CFG))
    if got & 0x0F00_0000 != 0 or got & 0x00FF_FFFF != 0x00FF_FFFF:
        raise AssertionError(f"LCU_CFG after 0xFFFFFFFF reads {got:#010x}")
    # [31:28] are the virtual pins 24 to 27. With RX off, nothing staged and no CLR yet, all four
    # read 0: SE0 (RX_SE0_EN is set, but pins 0 and 1 read high through the pad path), BITRDY, ERR,
    # IDLE (needs RX_EN).
    if got >> 28 != 0:
        raise AssertionError(f"LCU_CFG[31:28] after 0xFFFFFFFF reads {got >> 28:#x}, expected 0")
    await link.write(sm(0, O_LCU_CFG), 0)
    await link.write(sm(0, O_LCU_POLY), 0)
    await link.write(sm(0, O_LCU_RXCFG), 0)
    for off in (O_LCU_CFG, O_LCU_POLY, O_LCU_RXCFG):
        v = await link.reg(sm(0, off))
        if v != 0:
            raise AssertionError(f"SM0 register {off:#04x} did not clear: {v:#010x}")


# ===========================================================================
# f. Staging, BITRDY and ERR, the DPLL sample instant, SE0 mid-packet, pin 11 at reset
# ===========================================================================
# `in lcu, n` is IN (000 + 100 source) with count n: 0x4000 | (0b100 << 5) | n (lcu.md 4.3)
IN_LCU_1 = 0x4081
# set lcu with imm5 = RX_EN (bit 3) and CLR (bit 4), then RX_EN only, CLR without RX_EN, and RX off
SET_LCU_RX_CLR = SET_LCU_OP | 0b11000
SET_LCU_RX_OFF = SET_LCU_OP | 0b00000
SET_LCU_CLR_RX_OFF = SET_LCU_OP | 0b10000


async def lcu_rx_idle_setup(dut):
    """lcu_can_rx on SM1 with the SM left disabled, so nothing consumes the staging. Its RX is
    turned on by a forced set lcu (engine.md F1: a forced instruction runs with the SM disabled)."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    await install(link, 1, prog)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16  # pin 20 recessive
    return link


@lcu_test
async def test_lcu_bitrdy_follows_staging(dut):
    """Virtual pin 25, BITRDY = staging count >= 1 (lcu.md 4.7), read as LCU_CFG[29]. With RX_EN on
    and a recessive line the RX stages one bit per bit time, so BITRDY must read 1. The RX is then
    turned off (set lcu with RX_EN 0, no CLR, so the staging stays) and `in lcu, 1` takes the bits
    one at a time: BITRDY must read 1 while any are staged and 0 once the last is taken, and stay 0
    (no bit arrives with RX off)."""
    link = await lcu_rx_idle_setup(dut)
    await force(link, 1, SET_LCU_RX_CLR)
    await ClockCycles(dut.clk, 10 * CAN_BIT)  # about 10 bits staged, under the 32 limit
    v = await link.reg(sm(1, O_LCU_CFG))
    if not lcu_flags(v)["BITRDY"]:
        raise AssertionError(f"BITRDY 0 with RX_EN on and bits arriving: LCU_CFG {v:#010x}")
    await force(link, 1, SET_LCU_RX_OFF)
    drained = 0
    while True:
        v = await link.reg(sm(1, O_LCU_CFG))
        if not lcu_flags(v)["BITRDY"]:
            break
        if drained == 32:
            raise AssertionError("BITRDY still 1 after 32 bits were taken")
        await force(link, 1, IN_LCU_1)
        drained += 1
    if drained < 1:
        raise AssertionError("no bit was staged to take")
    await ClockCycles(dut.clk, 20 * CAN_BIT)
    v = await link.reg(sm(1, O_LCU_CFG))
    if lcu_flags(v)["BITRDY"] or (v >> 27) & 1:
        raise AssertionError(f"after the staging drained: BITRDY set or RX_EN set, LCU_CFG {v:#010x}")
    print(f"test_lcu_bitrdy_follows_staging: {drained} bits taken, BITRDY 1 before, 0 after")


@lcu_test
async def test_lcu_staging_overrun_sets_err(dut):
    """Staging holds 32 bits. A bit delivered into a full staging register is dropped and sets ERR
    (lcu.md 4.6 step 3, pin 26 in 4.7, sticky until CLR). Nothing runs `in lcu` here, so the
    recessive line fills the staging after 33 bit times: ERR must be 0 at 20 bit times and 1 at 40.
    CLR (set lcu with CLR, RX off) clears ERR and the staging."""
    link = await lcu_rx_idle_setup(dut)
    await force(link, 1, SET_LCU_RX_CLR)
    await ClockCycles(dut.clk, 20 * CAN_BIT)
    v20 = await link.reg(sm(1, O_LCU_CFG))
    await ClockCycles(dut.clk, 20 * CAN_BIT)
    v40 = await link.reg(sm(1, O_LCU_CFG))
    if lcu_flags(v20)["ERR"]:
        raise AssertionError(f"ERR set at 20 bit times, before the 33rd bit: LCU_CFG {v20:#010x}")
    if not lcu_flags(v40)["ERR"]:
        raise AssertionError(f"ERR not set at 40 bit times, after the staging overran: LCU_CFG {v40:#010x}")
    await force(link, 1, SET_LCU_CLR_RX_OFF)
    v = await link.reg(sm(1, O_LCU_CFG))
    if lcu_flags(v)["ERR"] or lcu_flags(v)["BITRDY"]:
        raise AssertionError(f"after CLR: ERR or BITRDY still set, LCU_CFG {v:#010x}")
    print(f"test_lcu_staging_overrun_sets_err: ERR {lcu_flags(v20)['ERR']} at 20, "
          f"{lcu_flags(v40)['ERR']} at 40, {lcu_flags(v)['ERR']} after CLR")


def _first_both_low(dp, dm, after):
    """The first time after `after` (ps) that D+ and D- are both low: the start of SE0."""
    for t in sorted({t for t, _ in dp.changes + dm.changes if t > after}):
        if dp.level_at(t + 1) == 0 and dm.level_at(t + 1) == 0:
            return t
    return None


@lcu_test
async def test_lcu_usb_se0_low_mid_packet_eop_word_after_se0(dut):
    """lcu_usb_rx, a packet held in its EOP. (a) SE0 (LCU_CFG[28], virtual pin 24) reads 0 in the
    middle of the packet: a USB packet never has D+ and D- both low, so a stuck-1 SE0 shows here.
    (b) The EOP word captures the pins after SE0 has begun, so it arrives with SE0 = 1 and ERR = 0."""
    payload = [0x42, 0x17]
    link = await start(dut)
    prog = load_prog("lcu_usb_rx")
    await install(link, 1, prog)
    dut.ext_uio.value = _uio_word(*J)
    cs = EdgeLog(dut.spi_cs_n).start()
    dp = EdgeLog(dut.probe_usb_dp).start()
    dm = EdgeLog(dut.probe_usb_dm).start()
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(payload) + 2)
    symbols, _ = usb_rx_drive(payload, PID_DATA0, True, hold=True)
    hold = Hold()
    hold.on = True
    bit_ps = USB_BIT * CYC_PS
    t_drive = get_sim_time("ps")
    drv = cocotb.start_soon(drive_usb(dut, symbols, USB_BIT, hold))
    # (a) mid-packet: 30 bit times in, inside the PID and the payload
    v_mid, at_mid = await timed_lcu_read(dut, link, cs, t_drive, 30, bit_ps)
    if lcu_flags(v_mid)["SE0"]:
        raise AssertionError(f"SE0 set 30 bit times into the packet: LCU_CFG {v_mid:#010x}")
    n_words = (len(payload) + 3) // 4 + 3
    # (b) The EOP word takes the pins at its push, after `wait 1 pin 24` (SE0 has begun). Its SE0 bit
    # is therefore 1 only if the push came once SE0 had begun: a push before SE0 reads 0. The push
    # time itself is not visible on the host link (a FIFO read takes about 17 bit times, so the words
    # are read with SE0 held), so the SE0 bit is the evidence, and _check_usb_rx requires it.
    words = await pop_words(link, 1, n_words)
    hold.on = False
    await drv
    t_se0 = _first_both_low(dp, dm, t_drive)
    if t_se0 is None:
        raise AssertionError("D+ and D- were never both low (no SE0 at the EOP)")
    got = parse_usb_rx(words, len(payload))
    _check_usb_rx(got, payload, PID_DATA0)
    print(f"test_lcu_usb_se0_low_mid_packet_eop_word_after_se0: mid-packet SE0 "
          f"{lcu_flags(v_mid)['SE0']} at {at_mid:.2f} bit times; SE0 starts "
          f"{(t_se0 - t_drive) / bit_ps:.2f} bit times into the packet; EOP word SE0 {got['se0']}")


# The DPLL test. PERIOD is 40 cycles (16.4 in LCU_RXCFG). Bits of 40 cycles, except the first data
# bit (21 cycles, one cycle past the first sample at edge + 20) and the second (60 cycles).
DPLL_BASE = [1, 0, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 0, 1]
DPLL_DATA = [(DPLL_BASE[0], 21), (DPLL_BASE[1], 60)] + [(b, 40) for b in DPLL_BASE[2:]]


def dpll_levels(data, lead=4):
    """The pin levels: `lead` recessive bits, a SOF (dominant, one bit), then the data bits."""
    lv = [1] * (40 * lead) + [0] * 40
    for bit, dur in data:
        lv += [bit] * dur
    return lv


def contract_samples(levels, start, period_cyc):
    """lcu.md 4.6 steps 1 to 4 for NRZ with RX_RESYNC = 1, from the start cycle (a SOF edge, P = 0).
    Returns the sampled bits. The first sample is at start + ceil(PERIOD/2) = start + 20 for 40."""
    per = period_cyc * 16
    half = per >> 1
    out = []
    P = 0
    se = 0
    for k in range(start, len(levels)):
        if k == start or levels[k] != levels[k - 1]:
            Pe, se = 0, 0  # step 1: an edge restarts the phase
        else:
            Pe = P
        if se == 0 and Pe >= half:  # step 2
            out.append(levels[k])
            se = 1
        Pn = Pe + 16  # step 3
        if Pn >= per:
            Pn -= per
            se = 0
        P = Pn  # step 4
    return out


async def drive_levels(dut, levels):
    """Drive pin 20 (ext_ui[4]) with one level per clock cycle, from the next falling edge."""
    for lv in levels:
        await FallingEdge(dut.clk)
        dut.ext_ui.value = 16 if lv else 0


@lcu_test
async def test_lcu_dpll_sample_instant_within_one_cycle(dut):
    """lcu_can_rx at PERIOD 40 cycles (NRZ, RX_RESYNC = 1). The sample of a bit is at the first
    cycle with phase >= PERIOD/2 after its edge: edge + 20. A data bit that lasts 21 cycles is
    sampled at edge + 20, so a sample one cycle late (PERIOD + 1) would read the next bit instead.
    A data bit that lasts 60 cycles gets one sample at edge + 20 and the wrap at edge + 39 starts a
    second phase whose sample is at edge + 60; that sample is taken only if no edge comes first, and
    a sample one cycle early (PERIOD - 1, wrap at 38, sample at 59) reads the same level and adds a
    bit. The expected bits are the contract model (contract_samples) of the pin levels, which is
    the stimulus bits. The model must differ at PERIOD 39 and 41, so the stimulus can see a
    one-cycle move."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    await install(link, 1, prog)
    await link.write(sm(1, O_LCU_RXCFG), 20 | (40 * 16) << 8)  # RX_PIN 20, PERIOD 40.0 cycles
    levels = dpll_levels(DPLL_DATA)
    sof_at = 4 * 40
    want = contract_samples(levels, sof_at, 40)
    if want != [0] + DPLL_BASE:
        raise AssertionError(f"the contract model gives {want}, not the stimulus bits")
    for per in (39, 41):
        if contract_samples(levels, sof_at, per) == want:
            raise AssertionError(f"the stimulus does not change at PERIOD {per}; it cannot see a one-cycle move")
    n = len(want)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16
    await enable(link, 1 << 1)
    await push_tx(link, 1, n)
    drv = cocotb.start_soon(drive_levels(dut, levels + [1] * 40))
    words = await pop_words(link, 1, n // 32 + 3)
    await drv
    got = parse_can_rx(words, n)
    if got["bits"] != want:
        raise AssertionError(f"decoded {got['bits']}, the contract gives {want}")
    if got["err"]:
        raise AssertionError("ERR set in the DPLL stimulus (no stuffing error is expected)")


# ===========================================================================
# g. CAN pin 11 at reset
# ===========================================================================
@lcu_test
async def test_lcu_can_pin11_recessive_before_sof(dut):
    """The hazard: probe_can_bus (tb.v) masks pin 11 until its first rise, because pin 11 is
    uo_out[3] and resets to 0, which is dominant. A CAN bus read from reset would decode SOFs before
    the program runs. The reset level is 0 by design: the engine's reset sets pins_out 0 (engine.md
    R0). So this test reads pin 11 from reset through enable and requires: 0 at reset and with the SM
    disabled; then the first change after enable is the program's `set pins, 1` (recessive), and only
    after it the SOF (the first dominant level)."""
    link = await start(dut)
    pin = EdgeLog(dut.probe_pin11).start()
    if _int(dut.probe_pin11) != 0:
        raise AssertionError(f"pin 11 at reset is {_int(dut.probe_pin11)}, engine.md R0 gives pins_out 0")
    prog = load_prog("lcu_can_tx")
    await install(link, 0, prog)
    await ClockCycles(dut.clk, 200)
    if len(pin.changes) != 1:
        raise AssertionError(f"pin 11 changed before the program was enabled: {pin.changes}")
    wire, full, _ = can_frame(0x123, [0x01])
    words = can_tx_words(full[:-15])
    t_en = get_sim_time("ps")
    await enable(link, 1)
    for w in words:
        await push_tx(link, 0, w)
    await ClockCycles(dut.clk, int((len(wire) + 30) * CAN_BIT))
    pin.stop()
    after = [(t, v) for t, v in pin.changes if t >= t_en]
    if not after:
        raise AssertionError("pin 11 did not change after enable")
    if after[0][1] != 1:
        raise AssertionError(f"the first change after enable is to {after[0][1]}, expected the recessive set")
    falls = [t for t, v in after if v == 0]
    if not falls:
        raise AssertionError("no SOF on pin 11")
    if falls[0] <= after[0][0]:
        raise AssertionError("SOF before the recessive set")
    print(f"test_lcu_can_pin11_recessive_before_sof: recessive set {(after[0][0] - t_en) / CYC_PS:.0f} "
          f"cycles after enable, SOF {(falls[0] - after[0][0]) / CYC_PS:.0f} cycles after it")
