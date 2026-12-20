# SPDX-License-Identifier: Apache-2.0
#
# The independent CAN 2.0A node (can_node.py) on the chip's CAN pins (block 6, Tier 2 checks).
#
# The bus is pin 20 with can_loop = 1: the wired AND of the chip's TX pad (pin 11) and the
# model's drive on ext_ui[4]. The chip's frames come from the block 5 programs lcu_can_tx and
# lcu_can_rx, which the chip runs as they are; the model is the other node on the bus. Expected
# values come from can_node.py, which follows the Bosch CAN 2.0 Part A and the standard's CRC,
# not from the programs. Each bit of the model changes the bus at a falling edge of clk
# (ruling 14).
#
# Decode. The chip's TX frame with the model's ACK is decoded by sigrok's can decoder (make
# proto-sigrok, test_can_node_acks_lcu_can_tx).

import json
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

from can_node import CanNode, Frame, body_bits, crc15
from proto_common import configure_sm, enable, load_program, pull_rx, push_tx, record_sigrok, start
from test import GATES, GL_SUBSET, O_EXT, sm  # noqa: F401

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"

O_LCU_CFG = 0x1C
O_LCU_POLY = 0x20
O_LCU_RXCFG = 0x24
O_LCU_CRC = 0x28
CAN_BIT = 120  # cycles: 500 kbit/s at 60 MHz (docs/lcu.md section 9, PERIOD 12.4 bits)
IDLE_LEAD = 8  # bit times of recessive bus before the model's frame
CAN_SIGROK = "can_rx=probe_can_bus:nominal_bitrate=500000"


def load_prog(name):
    base = PROGRAMS / name
    j = json.loads((base / f"{name}.json").read_text())["programs"][0]
    cfg = json.loads((base / f"{name}.config.json").read_text())
    return {"words": [int(i["hex"], 16) for i in j["instructions"]], "lcu": j["lcu"], "cfg": cfg}


async def install(link, n, prog, lcu_cfg=None):
    cfg = prog["cfg"]
    page = cfg["page"]
    await load_program(link, prog["words"], origin=32 * page)
    await configure_sm(
        link, n,
        clkdiv=int(cfg["clkdiv"], 16),
        execctrl=int(cfg["execctrl"], 16),
        shiftctrl=int(cfg["shiftctrl"], 16),
        pinctrl=int(cfg["pinctrl"], 16),
    )
    await link.write(sm(n, O_EXT), page)
    lcu = prog["lcu"]
    value = lcu["LCU_CFG"] if lcu_cfg is None else lcu_cfg
    await link.write(sm(n, O_LCU_CFG), value & 0x00FF_FFFF)
    await link.write(sm(n, O_LCU_POLY), lcu["LCU_POLY"])
    await link.write(sm(n, O_LCU_RXCFG), lcu["LCU_RXCFG"])


def _int(sig, default=-1):
    try:
        return int(sig.value)
    except ValueError:
        return default


def bus_level(dut, chip_on):
    """The CAN bus as the nodes see it. chip_on is set by the test once the chip's TX is running
    (after a settle, so its pad has left its reset level 0): then pin 20 is the wired AND of the
    chip's TX pad (pin 11, uo_out[3]) and the model's drive (tb.v can_loop = 1). Otherwise the bus
    is the model's drive alone."""
    drive = (_int(dut.ext_ui, 16) >> 4) & 1
    if chip_on["v"]:
        drive &= (_int(dut.uo_out, 0) >> 3) & 1
    return drive


def can_node_test(fn):

    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=40_000_000,
        timeout_unit="ns",
    )(fn)


def can_tx_words(full_bits):
    """lcu_can_tx's FIFO: header (bits - 1), then the SOF..data bits packed 32 to a word, LSB
    first (the program stuffs and adds the CRC; NOTES.md of lcu_can_tx)."""
    words = [len(full_bits) - 1]
    for s in range(0, len(full_bits), 32):
        w = 0
        for j, b in enumerate(full_bits[s: s + 32]):
            w |= b << j
        words.append(w)
    return words


async def run_bus_nodes(dut, nodes, stop, chip_on):
    """The bus clock for the model nodes. An idle node starts a bit grid when it has a frame to
    send or when the bus falls (a SOF from the chip). Each bit: drive at the bit's first falling
    edge, sample at its middle. Returns when stop() is true and the bus is quiet."""
    prev = 1
    while not stop():
        await FallingEdge(dut.clk)
        bus = bus_level(dut, chip_on)
        if all(n.idle for n in nodes) and (any(n.queue for n in nodes) or (prev == 1 and bus == 0)):
            await _bit_loop(dut, nodes, chip_on)
            prev = 1
            continue
        prev = bus


async def _bit_loop(dut, nodes, chip_on):
    while True:
        drives = [n.drive() for n in nodes]
        dut.ext_ui.value = 0 if min(drives) == 0 else 16
        for i in range(CAN_BIT):
            if i == CAN_BIT // 2:
                bus = bus_level(dut, chip_on)
                for n in nodes:
                    n.sample(bus)
            await FallingEdge(dut.clk)
        if all(n.idle for n in nodes) and not any(n.queue for n in nodes):
            dut.ext_ui.value = 16
            return


def can_checks(frames):
    checks = []

    def add(annotation, expect):
        checks.append({"decoder": "can", "options": CAN_SIGROK, "annotation": annotation, "expect": expect})

    ids, dlcs, datas, crcs, acks = [], [], [], [], []
    for ident, data in frames:
        crc = crc15(body_bits(ident, data)[:-15])
        ids.append(f"Identifier: {ident} (0x{ident:x})")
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


@can_node_test
async def test_can_node_acks_lcu_can_tx(dut):
    """lcu_can_tx sends identifier 0x123 with one data byte; the model receives it and ACKs.
    The model must accept the frame (CRC good, no error), and the ACK slot must be dominant on
    the bus. The bus is decoded by sigrok's can decoder (make proto-sigrok)."""
    link = await start(dut)
    dut.can_loop.value = 1
    dut.ext_ui.value = 16
    prog = load_prog("lcu_can_tx")
    await install(link, 0, prog)
    frame = (0x123, [0xA5])
    full = body_bits(*frame)
    node = CanNode("rx", ack=True)
    stop = {"v": False}
    chip_on = {"v": False}
    # The program's first instruction drives pin 11 recessive (lcu_can_tx.pio). Only then does the
    # bus include the pad; the frame is pushed after that, so its SOF comes after the model's grid.
    await enable(link, 1)
    await ClockCycles(dut.clk, 200)
    if (_int(dut.uo_out, 0) >> 3) & 1 != 1:
        raise AssertionError("pin 11 is not recessive after the TX program starts")
    chip_on["v"] = True
    task = cocotb.start_soon(run_bus_nodes(dut, [node], lambda: stop["v"], chip_on))
    for w in can_tx_words(full[:-15]):
        await push_tx(link, 0, w)
    await ClockCycles(dut.clk, 60 * CAN_BIT + 40 * CAN_BIT)
    stop["v"] = True
    await task
    if node.received != [frame]:
        raise AssertionError(f"model received {node.received}, expected {[frame]}; events {node.events}")
    if node.events:
        raise AssertionError(f"model reported errors on a good frame: {node.events}")
    record_sigrok("test_can_node_acks_lcu_can_tx", can_checks([frame]))


@can_node_test
async def test_can_node_to_lcu_can_rx_acked(dut):
    """The model sends identifier 0x555 with two bytes; a second model node ACKs it. lcu_can_rx
    must deliver the SOF..CRC bits, its CRC register must be 0 and ERR 0; the sender's frame
    must finish with ACK."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    cfg = prog["lcu"]["LCU_CFG"]
    cfg = cfg & ~(3 << 9)  # RX_CODE 0 (the NRZ receiver, lcu.md 10.1)
    await install(link, 1, prog, lcu_cfg=cfg)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16
    tx_frame = Frame(0x555, [0x12, 0x34])
    full_len = len(body_bits(0x555, [0x12, 0x34]))
    sender = CanNode("tx", ack=False)
    acker = CanNode("ack", ack=True)
    sender.send(tx_frame)
    stop = {"v": False}
    await enable(link, 1 << 1)
    await push_tx(link, 1, full_len)
    await ClockCycles(dut.clk, IDLE_LEAD * CAN_BIT)  # the RX program syncs on idle first
    task = cocotb.start_soon(run_bus_nodes(dut, [sender, acker], lambda: stop["v"], {"v": False}))
    n_words = full_len // 32 + 3
    words = []
    for _ in range(20_000):
        if len(words) == n_words:
            break
        w = await pull_rx(link, 1)
        if w is not None:
            words.append(w)
    stop["v"] = True
    await task
    if len(words) != n_words:
        raise AssertionError(f"RX FIFO gave {len(words)} of {n_words} words")
    bits = []
    for w in words[:-3]:
        bits += [(w >> i) & 1 for i in range(32)]
    k = full_len % 32
    bits += [(words[-3] >> (32 - k + j)) & 1 for j in range(k)]
    expected = body_bits(0x555, [0x12, 0x34])
    if bits != expected:
        first = next((i for i, (a, b) in enumerate(zip(bits, expected)) if a != b), -1)
        raise AssertionError(f"chip RX bits differ from the model's frame at bit {first}")
    if ((words[-2] >> 17) & 0x7FFF) != 0:
        raise AssertionError(f"CRC register {words[-2]:#x} after a good frame, expected 0")
    if (words[-1] >> 26) & 1:
        raise AssertionError("ERR set on a good frame")
    if sender.done != [(0x555, "ok")]:
        raise AssertionError(f"sender status {sender.done}, events {sender.events}")
    if acker.received != [(0x555, [0x12, 0x34])]:
        raise AssertionError(f"acker received {acker.received}")


@can_node_test
async def test_can_node_bad_crc_to_lcu_can_rx(dut):
    """The model sends a frame with one CRC bit flipped. The chip's CRC register after the frame
    must equal the model's CRC register over the same bits (the residue is not 0), and the
    other node must not ACK: the sender reports an ACK error."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    cfg = prog["lcu"]["LCU_CFG"] & ~(3 << 9)
    await install(link, 1, prog, lcu_cfg=cfg)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16
    frame = Frame(0x321, [0x0F], crc_flip=0b10)
    full = body_bits(0x321, [0x0F], crc_flip=0b10)
    sender = CanNode("tx", ack=False)
    other = CanNode("other", ack=True)
    sender.send(frame)
    stop = {"v": False}
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(full))
    await ClockCycles(dut.clk, IDLE_LEAD * CAN_BIT)  # the RX program syncs on idle first
    task = cocotb.start_soon(run_bus_nodes(dut, [sender, other], lambda: stop["v"], {"v": False}))
    n_words = len(full) // 32 + 3
    words = []
    for _ in range(20_000):
        if len(words) == n_words:
            break
        w = await pull_rx(link, 1)
        if w is not None:
            words.append(w)
    stop["v"] = True
    await task
    if len(words) != n_words:
        raise AssertionError(f"RX FIFO gave {len(words)} of {n_words} words")
    want = crc15(full)
    got = (words[-2] >> 17) & 0x7FFF  # CRC-15/CAN is left-aligned in the register (lcu.md 5)
    if got != want:
        raise AssertionError(f"chip CRC register {got:#x}, model's register {want:#x}")
    if want == 0:
        raise AssertionError("the injected CRC error left a zero residue (bad test vector)")
    if other.received:
        raise AssertionError("a node ACKed a frame with a bad CRC")
    if sender.done != [(0x321, "fail:ack-error")]:
        raise AssertionError(f"sender status {sender.done}, events {sender.events}")


@can_node_test
async def test_can_node_stuff_error_to_lcu_can_rx(dut):
    """The model sends a frame with a sixth equal bit where a stuff bit belongs. lcu_can_rx
    must set ERR (its stuffing rule, from the standard)."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    cfg = prog["lcu"]["LCU_CFG"] & ~(3 << 9)
    await install(link, 1, prog, lcu_cfg=cfg)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16
    frame = Frame(0x000, [0x00], inject="stuff")
    body = body_bits(0x000, [0x00])  # the chip receives SOF..CRC unstuffed, as in test 2
    sender = CanNode("tx", ack=False)
    sender.send(frame)
    stop = {"v": False}
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(body))
    await ClockCycles(dut.clk, IDLE_LEAD * CAN_BIT)  # the RX program syncs on idle first
    task = cocotb.start_soon(run_bus_nodes(dut, [sender], lambda: stop["v"], {"v": False}))
    n_words = len(body) // 32 + 3
    words = []
    for _ in range(20_000):
        if len(words) == n_words:
            break
        x = await pull_rx(link, 1)
        if x is not None:
            words.append(x)
    stop["v"] = True
    await task
    if len(words) != n_words:
        raise AssertionError(f"RX FIFO gave {len(words)} of {n_words} words")
    if (words[-1] >> 26) & 1 != 1:
        raise AssertionError("ERR not set after a stuff error on the bus")
    if sender.done != [(0x000, "fail:stuff-error")]:
        raise AssertionError(f"sender status {sender.done}")


@can_node_test
async def test_can_node_data_flip_to_lcu_can_rx(dut):
    """The model sends a frame with one data bit inverted after its CRC was computed. The
    chip's CRC register after the frame must equal the model's CRC register over the same bits,
    and the frame must not be ACKed."""
    link = await start(dut)
    prog = load_prog("lcu_can_rx")
    cfg = prog["lcu"]["LCU_CFG"] & ~(3 << 9)
    await install(link, 1, prog, lcu_cfg=cfg)
    dut.can_loop.value = 0
    dut.ext_ui.value = 16
    frame = Frame(0x321, [0x0F], flip=(19,))
    full = body_bits(0x321, [0x0F], flip=(19,))
    sender = CanNode("tx", ack=False)
    other = CanNode("other", ack=True)
    sender.send(frame)
    stop = {"v": False}
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(full))
    await ClockCycles(dut.clk, IDLE_LEAD * CAN_BIT)
    task = cocotb.start_soon(run_bus_nodes(dut, [sender, other], lambda: stop["v"], {"v": False}))
    n_words = len(full) // 32 + 3
    words = []
    for _ in range(20_000):
        if len(words) == n_words:
            break
        w = await pull_rx(link, 1)
        if w is not None:
            words.append(w)
    stop["v"] = True
    await task
    if len(words) != n_words:
        raise AssertionError(f"RX FIFO gave {len(words)} of {n_words} words")
    want = crc15(full)
    got = (words[-2] >> 17) & 0x7FFF  # CRC-15/CAN is left-aligned in the register (lcu.md 5)
    if got != want:
        raise AssertionError(f"chip CRC register {got:#x}, model's register {want:#x}")
    if other.received:
        raise AssertionError("a node ACKed a frame with a corrupted data bit")
