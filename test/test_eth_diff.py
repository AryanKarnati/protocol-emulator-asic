# SPDX-License-Identifier: Apache-2.0
#
# Step 4, the RTL side of the Ethernet link differential. The host code of eth_diff_host.py runs
# in the bridge thread (host_bridge.py) against src/polyglot.v at sck_half 2, cs_high 2 (SCK
# clk/4). Clock units are rising clk edges, counted in this module. Each test starts from a reset
# of its own: "micro" (one transaction of each kind) and "burst" (burst_send of two frames). The
# chip-serve side is eth_diff_serve.py with the same two modes, at sck_half 2, cs_setup 3, cs_gap 2 (cs_setup 2 for a second run).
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


@cocotb.test(skip=GATES, timeout_time=600_000_000, timeout_unit="ns")
async def test_eth_diff_micro(dut):
    """One transaction of each kind (FLEVEL read, TXF writes of 1, 4, 8 words), three times each."""
    res = await _measure(dut, "micro")
    assert "micro" in res


@cocotb.test(skip=GATES, timeout_time=600_000_000, timeout_unit="ns")
async def test_eth_diff_burst(dut):
    """burst_send() of two 82-byte frames back to back, at the RTL link."""
    res = await _measure(dut, "burst")
    assert "burst" in res


@cocotb.test(skip=GATES, timeout_time=600_000_000, timeout_unit="ns")
async def test_eth_diff_send(dut):
    """send() of two 82-byte frames, at the RTL link (FastLink): one put per link transaction."""
    res = await _measure(dut, "send")
    assert "send" in res


@cocotb.test(skip=GATES, timeout_time=600_000_000, timeout_unit="ns")
async def test_eth_diff_burst6(dut):
    """burst_send(min_room=6) of two 82-byte frames, at the RTL link (FastLink)."""
    res = await _measure(dut, "burst6")
    assert "burst6" in res
