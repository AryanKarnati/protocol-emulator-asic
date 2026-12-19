# SPDX-License-Identifier: Apache-2.0
#
# Step 4, the RTL side of the Ethernet link differential. The host code of eth_diff_host.py runs
# in the bridge thread (host_bridge.py) against src/polyglot.v at sck_half 2, cs_high 2 (SCK
# clk/4). Clock units are rising clk edges, counted in this module. Each test starts from a reset
# of its own: "micro" (one transaction of each kind) and "burst" (burst_send of two frames). The
# chip-serve side is eth_diff_serve.py with the same modes, at sck_half 2, cs_setup 3, cs_gap 2.
#
# The result is printed as "ETH_DIFF_RTL {json}": each transaction's clock before and after, the
# CS_N falling edges (the rising-edge index at each one), and the FLEVEL reads in order.

import json

import cocotb
from cocotb.triggers import FallingEdge, RisingEdge
from cocotb._bridge import resume

from host_bridge import LinkTransport, run_on_host  # puts sw/host on sys.path first

import eth_diff_host as ed
import polyglot as pg
from proto_common import start
from fast_link import FastLink
from test import GATES

CS_SETUP = 3  # chip.md section 6, H-CS: at least 3 cycles from CS_N falling to the first SCK rise
EDGES = [0]  # rising clk edges since the test started
CS_FALLS = []  # the value of EDGES at each falling edge of CS_N


@resume
async def _edges():
    return EDGES[0]


def _host(transport, mode):
    chip = pg.Chip(transport)
    return ed.run(chip, transport, mode)


async def _count_edges(dut):
    while True:
        await RisingEdge(dut.clk)
        EDGES[0] += 1


async def _watch_cs(dut):
    while True:
        await FallingEdge(dut.spi_cs_n)
        CS_FALLS.append(EDGES[0])


def _report(mode, res):
    res["mode"] = mode
    res["clock"] = "rising clk edges"
    res["cs_falls"] = list(CS_FALLS)
    print("ETH_DIFF_RTL " + json.dumps(res, sort_keys=True))


async def _measure(dut, mode):
    EDGES[0] = 0
    CS_FALLS.clear()
    cocotb.start_soon(_count_edges(dut))
    cocotb.start_soon(_watch_cs(dut))
    link = await start(dut, sck_half=2, cs_high=2)
    fl = FastLink(dut, sck_half=2, cs_setup=CS_SETUP, cs_gap=2)
    transport = ed.Logged(LinkTransport(fl), clock=_edges)
    res = await run_on_host(_host, transport, mode)
    _report(mode, res)
    return res


# Pinned reference values. They are the chip-serve numbers of eth_diff_serve.py at cs_setup 3
# (sck_half 2, cs_gap 2, 3 SMs, 64 words, LCU), which the RTL run matched exactly at 88cd5fa:
#   micro:  FLEVEL read 261 cycles (value 0 with the FIFO empty); TXF writes of 1, 4, 8 words 229,
#           613, 1125 cycles; each identical on all three repeats.
#   burst:  two 82-byte frames, no error, no TXSTALL; 145 and 139 transactions; minimum FLEVEL TX
#           level 3 in both frames.
#   send:   TXSTALL on frame 0 after 173 transactions, minimum TX level 0 (one word per round).
#   burst6: TXSTALL on frame 0 after 145 transactions, minimum TX level 1.
# The transaction traces and FLEVEL sequences were compared element by element on both sides.
MICRO_FLEVEL_CYCLES = 261
MICRO_WRITE_CYCLES = {"txf_write_1": 229, "txf_write_4": 613, "txf_write_8": 1125}
BURST_TXNS = [145, 139]
BURST_MIN_LEVEL = [3, 3]
SEND_TXNS, SEND_MIN_LEVEL = 173, 0
BURST6_TXNS, BURST6_MIN_LEVEL = 145, 1


def _min_level(frame):
    return min(t["flevel"] & 0xF for t in frame["txns"] if t["kind"] == "flevel_read")


def _check_micro(res):
    for k, runs in res["micro"].items():
        assert len(runs) == 3, f"{k}: {len(runs)} repeats"
        for run in runs:
            assert len(run) == 1, f"{k}: {len(run)} transactions in one op"
            cyc = run[0]["cycles"]
            if k == "flevel_read":
                assert cyc == MICRO_FLEVEL_CYCLES, f"FLEVEL read took {cyc} cycles, want {MICRO_FLEVEL_CYCLES}"
                assert run[0]["flevel"] == 0, f"FLEVEL = {run[0]['flevel']:#x} with the FIFO empty"
            else:
                want = MICRO_WRITE_CYCLES[k]
                assert cyc == want, f"{k} took {cyc} cycles, want {want}"


def _check_burst(res):
    frames = res["burst"]["frames"]
    assert len(frames) == 2, f"{len(frames)} frames ran, want 2"
    for i, f in enumerate(frames):
        assert f["error"] is None, f"frame {i}: {f['error']}"
        assert not f["txstall"], f"frame {i}: TXSTALL"
        assert len(f["txns"]) == BURST_TXNS[i], f"frame {i}: {len(f['txns'])} transactions"
        assert _min_level(f) == BURST_MIN_LEVEL[i], f"frame {i}: minimum level {_min_level(f)}"


def _check_stall(frame, want_txns, want_min):
    assert frame["error"] and "TXSTALL" in frame["error"], f"no TXSTALL: {frame['error']}"
    assert len(frame["txns"]) == want_txns, f"{len(frame['txns'])} transactions, want {want_txns}"
    assert _min_level(frame) == want_min, f"minimum level {_min_level(frame)}, want {want_min}"


# Timeouts: about 2x the clean sim time (micro 0.22 ms, burst 1.44 ms, send 0.86 ms, burst6 0.79 ms),
# so a broken link fails quickly on the assertions above rather than running to a long timeout.
@cocotb.test(skip=GATES, timeout_time=500_000, timeout_unit="ns")
async def test_eth_diff_micro(dut):
    """One transaction of each kind (FLEVEL read, TXF writes of 1, 4, 8 words), three times each."""
    res = await _measure(dut, "micro")
    _check_micro(res)


@cocotb.test(skip=GATES, timeout_time=3_000_000, timeout_unit="ns")
async def test_eth_diff_burst(dut):
    """burst_send() of two 82-byte frames back to back, at the RTL link."""
    res = await _measure(dut, "burst")
    _check_burst(res)


@cocotb.test(skip=GATES, timeout_time=2_000_000, timeout_unit="ns")
async def test_eth_diff_send(dut):
    """send() of two 82-byte frames, at the RTL link (FastLink): one put per link transaction."""
    res = await _measure(dut, "send")
    assert len(res["send"]["frames"]) == 1, "send() should stop at the TXSTALL on frame 0"
    _check_stall(res["send"]["frames"][0], SEND_TXNS, SEND_MIN_LEVEL)


@cocotb.test(skip=GATES, timeout_time=2_000_000, timeout_unit="ns")
async def test_eth_diff_burst6(dut):
    """burst_send(min_room=6) of two 82-byte frames, at the RTL link (FastLink)."""
    res = await _measure(dut, "burst6")
    assert len(res["burst6"]["frames"]) == 1, "burst6 should stop at the TXSTALL on frame 0"
    _check_stall(res["burst6"]["frames"][0], BURST6_TXNS, BURST6_MIN_LEVEL)
