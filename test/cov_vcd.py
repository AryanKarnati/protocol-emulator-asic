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
from cocotb.triggers import Edge, ReadOnly, RisingEdge
from cocotb.utils import get_sim_time

OUT_DIR = Path(__file__).resolve().parent / "cov_vcd"

# (name, width, cocotb handle name on the testbench). The inputs keep their identifiers.
SIGNALS = [
    ("clk", 1, "clk"),
    ("rst_n", 1, "rst_n"),
    ("ena", 1, "ena"),
    ("ui_in", 8, "ui_in"),
    ("uio_in", 8, "uio_in"),
]
# The chip's outputs, recorded for the Flow lane's replay check (block 6). Prefixed out_ so they
# stay apart from the inputs. uio_oe is the output enable of uio_out (1 = the chip drives the pin).
OUTPUTS = [
    ("out_uo_out", 8, "uo_out"),
    ("out_uio_out", 8, "uio_out"),
    ("out_uio_oe", 8, "uio_oe"),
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
    module, name = _test_ident()  # called from the test's own stack, so both are the test's
    if name in _ACTIVE:
        return None
    _ACTIVE.add(name)
    return cocotb.start_soon(_record(dut, name, module))


def _sampled():
    """Inputs then outputs, in identifier order."""
    return SIGNALS + OUTPUTS


BRIDGE_TESTS = set()  # test names that drove the library through host_bridge.run_on_host


def mark_bridge():
    """Called by host_bridge when a test uses the bridge. The marker is per test: a test that
    never calls it (a plain-SPI test) is not marked, even if a bridge module was imported."""
    BRIDGE_TESTS.add(_test_ident()[1])


def _test_ident():
    """(module, test name) of the running test: the first frame up the call chain named test_*."""
    import inspect

    frame = inspect.currentframe()
    while frame is not None:
        name = frame.f_code.co_name
        if name.startswith("test_"):
            return frame.f_globals.get("__name__", "?"), name
        frame = frame.f_back
    return "?", "unnamed"


def _header(name, module, edge_aligned, edge_feedback):
    """The VCD header lines before the variable definitions: the build line for the config gate
    (the same form as the lockstep VCDs), the count of test-driven input changes at rising clk
    edges, the count of uio_in changes at rising edges that the chip's own pad outputs produced
    (tb.v: uio_in = ((uio_oe & uio_out) | ~uio_oe) & ext_uio), and the non-golden note for a bridge
    run."""
    gates = "yes" if os.environ.get("GATES") == "yes" else "no"
    lines = [
        "$timescale 1ps $end\n",
        f"$comment build: suite=cocotb dut=polyglot src=src/polyglot.v gates={gates} "
        f"test={module}.{name} $end\n",
        f"$comment edge_aligned_inputs={edge_aligned} $end\n",
        f"$comment edge_feedback={edge_feedback} $end\n",
    ]
    if name in BRIDGE_TESTS:
        lines.append("$comment bridge run (host_bridge.py): NOT reproducible cycle for cycle; "
                     "non-golden, see test/README.md $end\n")
    lines.append("$scope module tt_um_aryankarnati_polyglot $end\n")
    return "".join(lines)


async def _record(dut, name, module):
    OUT_DIR.mkdir(exist_ok=True)
    path = OUT_DIR / f"{name}.vcd"
    sigs = _sampled()
    handles = [getattr(dut, h) for (_, _, h) in sigs]
    last = [None] * len(sigs)
    # Test-driven inputs changed in the same time step as a rising clk edge (excluding t = 0):
    # rst_n, ena, ui_in, and the far end's level ext_uio (the BFM). A change at a rising-edge
    # timestamp shows up in a sample where clk is 1; a change at a falling-edge timestamp shows up
    # in a sample where clk is 0 and is not counted. This is an upper bound on changes at a rising
    # edge: a change made in the middle of a low phase is first seen in the next sample, which is
    # the rising-edge sample, so it counts too. uio_in changes at a rising edge with ext_uio
    # unchanged come from the chip's own pad outputs through tb.v (edge_feedback, reported apart).
    counted_inputs = {i for i, (sig, _, _) in enumerate(sigs) if sig in ("rst_n", "ena", "ui_in")}
    uio_idx = next(i for i, (sig, _, _) in enumerate(sigs) if sig == "uio_in")
    edge_aligned = 0
    edge_feedback = 0
    last_ext = None
    body = []  # the data lines; the header is written last, when the bridge use is known
    # The origin is the first rising edge after the recorder starts, and that edge is sample 0
    # (clk = 1 at t = 0). Every later sample is at an edge of clk, so the same run gives the same
    # file: the origin does not depend on when the recorder was started within the test.
    await RisingEdge(dut.clk)
    await ReadOnly()
    t0 = round(get_sim_time("ps"))
    first = True
    try:
        while True:
            if not first:
                await Edge(dut.clk)
                await ReadOnly()
            first = False
            t = round(get_sim_time("ps")) - t0
            lines = []
            clk_high = int(str(handles[0].value)[-1]) == 1  # sigs[0] is clk
            ext_now = int(str(dut.ext_uio.value), 2) if "x" not in str(dut.ext_uio.value).lower() else 0
            ext_changed = last_ext is not None and ext_now != last_ext
            last_ext = ext_now
            for i, (sig, width, _) in enumerate(sigs):
                raw = str(handles[i].value)
                if "x" in raw.lower() or "z" in raw.lower():
                    v = 0
                else:
                    v = int(raw, 2) if raw else 0
                if v != last[i]:
                    if last[i] is not None and clk_high:
                        if i in counted_inputs:
                            edge_aligned += 1
                        elif i == uio_idx and not ext_changed:
                            edge_feedback += 1
                    last[i] = v
                    lines.append(_value(width, v) + (" " + _id(i) if width > 1 else _id(i)))
            if ext_changed and clk_high:
                edge_aligned += 1
            if lines:
                body.append(f"#{t}\n" + "\n".join(lines) + "\n")
    finally:
        with open(path, "w") as f:
            f.write(_header(name, module, edge_aligned, edge_feedback))
            for i, (sig, width, _) in enumerate(sigs):
                f.write(f"$var wire {width} {_id(i)} {sig} $end\n")
            f.write("$upscope $end\n$enddefinitions $end\n")
            f.write("".join(body))
