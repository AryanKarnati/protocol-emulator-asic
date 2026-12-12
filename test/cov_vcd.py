# SPDX-License-Identifier: Apache-2.0
#
# COVERAGE_VCD recorder (block 6 ruling 3). When the suite runs with COVERAGE_VCD=1 (make
# COVERAGE_VCD=1), each test that starts the chip (test.start) records the top-level input
# ports of tt_um_aryankarnati_polyglot to test/cov_vcd/<test>.vcd: clk, rst_n, ena, ui_in and
# uio_in. The Flow & proofs lane replays these in Verilator for toggle coverage.
#
# The VCD is written by this module, not by the simulator, so it has only these signals and
# one sample per clock edge (both edges, after the inputs of that time step have settled). A
# test that never calls test.start records nothing (for example the pure encoder checks).
# Off by default: without COVERAGE_VCD=1 nothing is started and normal runs are unchanged.

import os
from pathlib import Path

import cocotb
from cocotb.triggers import Edge, ReadOnly
from cocotb.utils import get_sim_time

OUT_DIR = Path(__file__).resolve().parent / "cov_vcd"

# (name, width, cocotb handle name on the testbench)
SIGNALS = [
    ("clk", 1, "clk"),
    ("rst_n", 1, "rst_n"),
    ("ena", 1, "ena"),
    ("ui_in", 8, "ui_in"),
    ("uio_in", 8, "uio_in"),
]


def enabled():
    return os.environ.get("COVERAGE_VCD", "") == "1"


def _test_name():
    """The test coroutine's name: the first frame up the call chain named test_*."""
    import inspect

    frame = inspect.currentframe()
    while frame is not None:
        name = frame.f_code.co_name
        if name.startswith("test_"):
            return name
        frame = frame.f_back
    return "unnamed"


def _id(i):
    # VCD identifiers: printable ASCII from '!' (33) upward
    return chr(33 + i)


def _value(width, v):
    if width == 1:
        return f"{v & 1}"
    return "b" + format(v, f"0{width}b")


_ACTIVE = set()  # one recorder per test: a second start in the same test does not reopen the file


def maybe_start(dut):
    """Start the recorder for the running test, when COVERAGE_VCD=1. Returns the task or None."""
    if not enabled():
        return None
    name = _test_name()
    if name in _ACTIVE:
        return None
    _ACTIVE.add(name)
    return cocotb.start_soon(_record(dut, name))


async def _record(dut, name):
    OUT_DIR.mkdir(exist_ok=True)
    path = OUT_DIR / f"{name}.vcd"
    handles = [getattr(dut, h) for (_, _, h) in SIGNALS]
    last = [None] * len(SIGNALS)
    t0 = round(get_sim_time("ps"))  # timestamps are relative to the start of the test
    with open(path, "w") as f:
        f.write("$timescale 1ps $end\n$scope module tt_um_aryankarnati_polyglot $end\n")
        for i, (sig, width, _) in enumerate(SIGNALS):
            f.write(f"$var wire {width} {_id(i)} {sig} $end\n")
        f.write("$upscope $end\n$enddefinitions $end\n")
        try:
            while True:
                await Edge(dut.clk)
                await ReadOnly()
                t = round(get_sim_time("ps")) - t0
                lines = []
                for i, (sig, width, _) in enumerate(SIGNALS):
                    raw = str(handles[i].value)
                    if "x" in raw.lower() or "z" in raw.lower():
                        v = 0
                    else:
                        v = int(raw, 2) if raw else 0
                    if v != last[i]:
                        last[i] = v
                        lines.append(_value(width, v) + (" " + _id(i) if width > 1 else _id(i)))
                if lines:
                    f.write(f"#{t}\n" + "\n".join(lines) + "\n")
                    f.flush()
        finally:
            f.flush()
