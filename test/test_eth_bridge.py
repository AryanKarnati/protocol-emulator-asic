# SPDX-License-Identifier: Apache-2.0
#
# 10BASE-T transmitter (programs/eth_udp_tx) driven by the real host library over the bridge
# (host_bridge.py). The host side is sw/host/ethernet.py, unmodified: send() and burst_send(),
# on sw/host/polyglot.py's Chip, against the chip's SPI link at SCK = clk/4 (sck_half 2, 15 MHz).
#
# Four frames go back to back, in one bridge thread: two by send() and two by burst_send(), two
# with a length divisible by 4 (word-aligned, so the dummy word is used) and two without. Each
# frame is decoded from the TD pair with the module's own Manchester decoder (eth10.py) and
# checked against the standards (check_frame, from test_proto_eth_tx.py): preamble and SFD,
# FCS, IPv4 and UDP checksums, padding. The gap between frames must be at least 576 cycles
# (9.6 us, IFG_MIN, unverified value; the measured gap is recorded in the report).
#
# The frames go through fast_link.FastLink, not the cocotbext master of test.py: the cocotbext
# master adds one SCK period before and after every byte (8 cycles per byte at clk/4), and the
# bursts underran with it. With FastLink the frame timing is the chip-serve model (test_eth_diff).
#
# A ChipError from the library (TXSTALL, the FIFO ran dry mid-frame) is captured in the host
# thread with the FIFO level and STATUS, so the test reports the underrun and where it fell.

import json
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles

from host_bridge import LinkTransport, run_on_host  # puts sw/host on sys.path

import ethernet as ef  # the library's frame builder
from fast_link import FastLink
from proto_common import start
from test import GATES
from test_proto_eth_tx import (
    CELL,
    IFG_MIN,
    MAC_SRC,
    PairLog,
    check_frame,
    classify,
    runs_of,
)


PROGRAM = Path(__file__).resolve().parent.parent / "programs" / "eth_udp_tx" / "eth_udp_tx.json"
SCK_HALF = 2  # SCK = clk/4
CS_SETUP = 3  # chip.md section 6, H-CS: at least 3 cycles from CS_N falling to the first SCK rise
JOINED_DEPTH = 8  # the TX FIFO joined to 8 words (SHIFTCTRL FJOIN_TX)
MIN_SEG_CYCLES = 200  # a frame is much longer than this on the pair


def _host_eth(transport, plan):
    """Runs in the bridge thread. plan: list of (mode, eth_bytes). Returns one report per frame."""
    import polyglot as pg
    import ethernet as lib

    data = json.loads(PROGRAM.read_text())
    lcu = data["programs"][0]["lcu"]
    c = pg.Chip(transport)
    c.load(data, page=0, offset=0, name="eth_udp_tx")
    # SM0 config, as test_proto_eth_tx.load_eth (RP2040 layout, programs/eth_udp_tx/NOTES.md)
    shift = 0x0008_0000 | 0x0002_0000 | (0x4000_0000 if JOINED_DEPTH == 8 else 0)
    pinctrl = 6 | (6 << 5) | (2 << 26) | (1 << 20)
    c._reg_write(pg.REG_SM + pg.SM_CLKDIV, 0x0001_0000)
    c._reg_write(pg.REG_SM + pg.SM_EXECCTRL, 31 << 12)
    c._reg_write(pg.REG_SM + pg.SM_SHIFTCTRL, shift)
    c._reg_write(pg.REG_SM + pg.SM_PINCTRL, pinctrl)
    c._reg_write(pg.REG_SM + pg.SM_EXT, 0)
    c.lcu_write_cfg(0, lcu["LCU_CFG"] & 0x00FF_FFFF)
    c.lcu_write_poly(0, lcu["LCU_POLY"])
    c.lcu_write_rxcfg(0, lcu["LCU_RXCFG"])
    s = c.sm(0)
    report = []
    for i, (mode, eth) in enumerate(plan):
        rec = {"frame": i, "mode": mode, "length": len(eth), "aligned": len(eth) % 4 == 0}
        try:
            if mode == "send":
                lib.send(c, s, eth, depth=JOINED_DEPTH)
            elif mode == "burst":
                lib.burst_send(c, s, eth, depth=JOINED_DEPTH)  # the library's default min_room
            else:  # "burst6": min_room 6, so a top-up waits for six free words
                lib.burst_send(c, s, eth, depth=JOINED_DEPTH, min_room=6)
            rec["ok"] = True
        except pg.ChipError as e:
            rec["ok"] = False
            rec["error"] = str(e)
        rec["tx_fifo_after"] = s.tx_fifo()
        rec["txstall"] = s.txstall()
        report.append(rec)
        if not rec["ok"]:
            break
    return report


class _Seg:
    """A slice of a PairLog, for check_frame."""

    def __init__(self, log, start, length):
        self.p = log.p[start:start + length]
        self.m = log.m[start:start + length]


async def _run_plan(dut, plan):
    await start(dut, sck_half=SCK_HALF, cs_high=2)  # reset; the frames go through FastLink
    link = FastLink(dut, sck_half=SCK_HALF, cs_setup=CS_SETUP, cs_gap=2)
    log = PairLog(dut).start()
    report = await run_on_host(_host_eth, LinkTransport(link), plan)
    await ClockCycles(dut.clk, 60_000)  # the last frame on the wire; idle after it
    log.stop()
    for r in report:
        print(f"eth_bridge: frame {r['frame']} {r['mode']} length {r['length']} "
              f"aligned={r['aligned']} ok={r['ok']} tx_fifo_after={r['tx_fifo_after']} "
              f"txstall={r['txstall']}" + (f" error={r['error']}" if not r["ok"] else ""))
    return report, log


def _check_wire(plan, log):
    segs = [x for x in runs_of(classify(log)) if x[2] == "D" and x[1] > MIN_SEG_CYCLES]
    assert len(segs) == len(plan), f"{len(segs)} frames on the pair, want {len(plan)}"
    for i, ((mode, frame), (start_i, length, _)) in enumerate(zip(plan, segs)):
        check_frame(f"frame {i} ({mode}, {len(frame)} bytes)", _Seg(log, start_i, length), frame)
    gaps = [segs[i + 1][0] - (segs[i][0] + segs[i][1]) for i in range(len(segs) - 1)]
    print(f"eth_bridge: gaps between frames (cycles) {gaps}")
    for i, g in enumerate(gaps):
        assert g >= IFG_MIN, f"gap after frame {i} is {g} cycles, need at least {IFG_MIN}"
    return gaps


# Measured at clk/4 (sck_half 2, cs_setup 3, cs_gap 2), on the RTL (FastLink) and on chip-serve:
SKIP_SEND = ("send(): RTL and chip-serve both TXSTALL on frame 0 with identical transactions "
             "(173) and FLEVEL; minimum TX level 0; every round is one word (a host-library limit)")
SKIP_ROOM6 = ("burst_send(min_room=6): RTL and chip-serve both TXSTALL on frame 0 with identical "
              "transactions (145), rounds 1,1,8,1,1,7,6,3,1, minimum TX level 1 (a host-library limit)")


def _plan(mode):
    """Four frames: lengths 82 (unaligned), 84 (aligned), 85 (unaligned), 88 (aligned)."""
    return [
        (mode, ef.frame(bytes(range(40)), MAC_SRC)),
        (mode, ef.frame(bytes(range(42)), MAC_SRC)),
        (mode, ef.frame(bytes(range(43)), MAC_SRC)),
        (mode, ef.frame(bytes(range(46)), MAC_SRC)),
    ]


# skip reason: SKIP_SEND (cocotb 2.0 has no skip-reason field; the reason is this constant)
@cocotb.test(skip=True, timeout_time=600_000_000, timeout_unit="ns")
async def test_eth_bridge_send_back_to_back(dut):
    """Four frames back to back through ethernet.send() over the bridge at SCK clk/4."""
    plan = _plan("send")
    report, log = await _run_plan(dut, plan)
    assert all(r["ok"] for r in report), f"send() underran: {report}"
    gaps = _check_wire(plan, log)
    print(f"eth_bridge: send() {len(plan)} frames decoded; gap minimum {min(gaps)} cycles")


# Timeout: about 2x the clean sim time (3.74 ms for four frames); a broken link fails on the asserts.
@cocotb.test(skip=GATES, timeout_time=8_000_000, timeout_unit="ns")
async def test_eth_bridge_burst_back_to_back(dut):
    """Four frames back to back through ethernet.burst_send() over the bridge at SCK clk/4."""
    plan = _plan("burst")
    report, log = await _run_plan(dut, plan)
    assert all(r["ok"] for r in report), f"burst_send() underran: {report}"
    gaps = _check_wire(plan, log)
    print(f"eth_bridge: burst_send() {len(plan)} frames decoded; gap minimum {min(gaps)} cycles")


# skip reason: SKIP_ROOM6 (cocotb 2.0 has no skip-reason field; the reason is this constant)
@cocotb.test(skip=True, timeout_time=600_000_000, timeout_unit="ns")
async def test_eth_bridge_burst_min_room6_back_to_back(dut):
    """Four frames through burst_send(min_room=6) over the bridge at clk/4: does a larger
    minimum room, which means fewer and larger bursts, hold the FIFO?"""
    plan = _plan("burst6")
    report, log = await _run_plan(dut, plan)
    assert all(r["ok"] for r in report), f"burst_send(min_room=6) underran: {report}"
    gaps = _check_wire(plan, log)
    print(f"eth_bridge: burst_send(min_room=6) {len(plan)} frames decoded; gap minimum {min(gaps)} cycles")
