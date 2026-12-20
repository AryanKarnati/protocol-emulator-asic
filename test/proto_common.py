# SPDX-License-Identifier: Apache-2.0
#
# Shared helpers for the protocol tests (docs/protocols.md section 5).
#
# The chip is driven through the host link exactly as test.py does it (Link, start, check).
# Programs and their configuration come from programs/<name>/ (the NOTES.md files). Expected
# values come from the far-end models, the protocol standards and the contracts. Nothing here
# reads pgsim, the RTL or the traces.
#
# Sigrok. A test that is decoded by sigrok-cli calls record_sigrok() with what the decoder must
# produce. The test writes proto_expect/<name>.json. The Makefile target `proto-sigrok` runs
# that test alone with -DVCD_DUMP, moves tb.vcd to proto_vcd/<name>.vcd, and runs
# sigrok_check.py on the pair.

import functools
import json
import os
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, Edge, FallingEdge
from cocotb.utils import get_sim_time

from test import (  # noqa: F401  (re-exported for the protocol modules)
    CLK_PERIOD_PS,
    DEFAULT_TIMEOUT_NS,
    TIMEOUT_NS,
    A_CTRL,
    A_FDEBUG,
    A_FLEVEL,
    A_FSTAT,
    A_IRQ,
    A_PAD_OE,
    A_PAD_OUT,
    A_PAD_IN,
    A_PAD_OD,
    A_DBG_CTRL,
    A_HWCFG,
    O_CLKDIV,
    O_EXECCTRL,
    O_SHIFTCTRL,
    O_PINCTRL,
    O_INSTR,
    O_ADDR,
    O_DBG_X,
    O_DBG_Y,
    O_DBG_ISR,
    O_DBG_OSR,
    O_DBG_CNT,
    Link,
    check,
    check_list,
    imem,
    rxf,
    sm,
    start as _chip_start,
    txf,
)

# Pad addresses added in block 4 (chip.md 8.1)
A_PAD_INV = 0x03C

# Clock: 60 MHz nominal (protocols.md section 3). The simulated clock period is CLK_PERIOD_PS.
CLK_HZ_NOMINAL = 60e6
CLK_HZ_SIM = 1e12 / CLK_PERIOD_PS

# PIO instructions (pioasm 2.3.1), as in test.py
SET_PINS_1 = 0xE001
SET_PINS_0 = 0xE000
SET_PINDIRS_1 = 0xE081
SET_PINDIRS_0 = 0xE080
PULL_BLOCK = 0x80A0


def clkdiv_word(div):
    """CLKDIV for a divider (INT, FRAC/256), RP2040 layout: INT [31:16], FRAC [15:8]."""
    whole = int(div)
    frac = int((div - whole) * 256)
    return (whole << 16) | (frac << 8)


def pinctrl_with_bases(base_word, pin):
    """Replace the OUT, SET and SIDESET bases of a PINCTRL word with one pin (RP2040 layout:
    SIDESET_BASE [14:10], SET_BASE [9:5], OUT_BASE [4:0])."""
    cleared = base_word & ~((0x1F << 10) | (0x1F << 5) | 0x1F)
    return cleared | (pin << 10) | (pin << 5) | pin


async def load_program(link, words, origin=0):
    """Write the words to IMEM (one host-link frame each, F = 0 writes are per word)."""
    for k, w in enumerate(words):
        await link.write(imem(origin + k), w)


async def configure_sm(link, n, *, clkdiv, execctrl, shiftctrl, pinctrl):
    """The four SM registers a program needs. Writes go in this order: CLKDIV, EXECCTRL,
    SHIFTCTRL, PINCTRL."""
    await link.write(sm(n, O_CLKDIV), clkdiv)
    await link.write(sm(n, O_EXECCTRL), execctrl)
    await link.write(sm(n, O_SHIFTCTRL), shiftctrl)
    await link.write(sm(n, O_PINCTRL), pinctrl)


async def force(link, n, instr):
    """Run one forced instruction on SM n (engine.md F1)."""
    await link.write(sm(n, O_INSTR), instr)


async def enable(link, mask):
    """CTRL.SM_ENABLE = mask. Writes no restart pulses."""
    await link.write(A_CTRL, mask & 0xF)


async def settle(dut, cycles=3):
    await ClockCycles(dut.clk, cycles)


async def wait_cycles(dut, cycles):
    await ClockCycles(dut.clk, cycles)


PUSH_TX_POLLS = 200_000  # status polls before a full FIFO is reported as a stall (each poll is one frame)


async def push_tx(link, n, word, polls=PUSH_TX_POLLS):
    """Push one word to TX FIFO n, waiting while the FIFO is full. STATUS bit 4 + n is
    TXNFULL[n] (chip.md 9.3). A FIFO still full after `polls` status reads is a stall: AssertionError,
    not a wait without end."""
    for _ in range(polls):
        st = await link.status()
        if st & (1 << (4 + n)):
            await link.write(txf(n), word)
            return
    raise AssertionError(f"TX FIFO {n} stayed full for {polls} status reads (the program is not draining)")


async def pull_rx(link, n):
    """One word from RX FIFO n, or None if the FIFO is empty (STATUS bit n = RXNEMPTY[n])."""
    st = await link.status()
    if not (st & (1 << n)):
        return None
    _, (w,) = await link.read(rxf(n))
    return w


# ---------------------------------------------------------------------------
# Expected values for sigrok-cli (protocols.md section 5, sigrok-cli decodes)
# ---------------------------------------------------------------------------
_EXPECT_DIR = Path("proto_expect")


def record_sigrok(name, checks):
    """Record what sigrok-cli must decode from this test's VCD.

    checks: list of dicts with
      decoder: sigrok protocol decoder name ("uart", "spi", "i2c", "rgb_led_ws281x")
      options: sigrok channel and option string, e.g. "baudrate=115200:rx=probe_uart_tx"
      annotation: the annotation class to collect, e.g. "rx-data"
      expect: the values, in order (ints for byte streams, strings for annotation text)
    """
    _EXPECT_DIR.mkdir(exist_ok=True)
    (_EXPECT_DIR / f"{name}.json").write_text(json.dumps(checks, indent=1))


# Bytes for the UART tests: all-zero and all-one frames, single bits, and mixed patterns.
UART_PAYLOAD = [0x00, 0xFF, 0xA5, 0x5A, 0x01, 0x80, 0x3C, 0xC3, 0x7E, 0x55, 0xAA, 0x0F]


async def drive_ticks(dut, n):
    """Wait n falling edges of clk. Pin changes made by the host happen at falling edges."""
    for _ in range(n):
        await FallingEdge(dut.clk)


# ---------------------------------------------------------------------------
# Far-end pins. The testbench's external levels are packed buses (ext_ui, ext_uio). A
# third-party far end (cocotbext-uart, cocotbext-i2c) takes one signal per line with a
# .value setter, so each line is an ExtBit: a view of one bit of the bus that keeps a shadow
# copy, so two bits of the same bus can change in the same time step.
# ---------------------------------------------------------------------------
_EXT = {}


def ext_reset(dut, ui=0x00, uio=0xFF):
    """Set ext_ui and ext_uio and their shadows (call after start(): start() drives 0 and 0xFF)."""
    _EXT["ext_ui"] = ui
    _EXT["ext_uio"] = uio
    dut.ext_ui.value = ui
    dut.ext_uio.value = uio


class ExtBit:
    """One bit of ext_ui or ext_uio, as a signal for a far-end model."""

    def __init__(self, dut, signal, bit):
        self._dut = dut
        self._signal = signal
        self._bit = bit
        self._path = f"{signal}[{bit}]"  # cocotbext loggers read _path

    @property
    def value(self):
        return (_EXT[self._signal] >> self._bit) & 1

    @value.setter
    def value(self, v):
        cur = _EXT[self._signal]
        cur = (cur | (1 << self._bit)) if int(v) else (cur & ~(1 << self._bit))
        _EXT[self._signal] = cur
        getattr(self._dut, self._signal).value = cur

    def setimmediatevalue(self, v):
        self.value = v


# ---------------------------------------------------------------------------
# GATES=yes subset (protocols.md section 5). One short test per family. The Makefile and
# the Flow lane's CI select these by name with GATES=yes.
# ---------------------------------------------------------------------------
GATES = os.environ.get("GATES") == "yes"
GL_PROTO_SUBSET = {
    "test_uart_tx_115200",
    "test_spi_controller_mode0_1mhz",
    "test_i2c_controller_write_100k",
    "test_ws2812_800k",
}


# The sim-time budget of the running protocol test. Bounded poll loops check past_budget() and raise
# their named assertion (with a register dump) before the cocotb sim timeout kills the test.
_BUDGET = {"start_ps": None, "limit_ps": None}
BUDGET_FRACTION = 0.8  # the named assertion fires at 80% of the test's timeout


def past_budget(fraction=BUDGET_FRACTION):
    """True once the running protocol test has used `fraction` of its sim-time timeout."""
    if _BUDGET["start_ps"] is None:
        return False
    return get_sim_time("ps") >= _BUDGET["start_ps"] + fraction * _BUDGET["limit_ps"]


def proto_test(fn):
    """A cocotb test that the GATES=yes run keeps only if it is in GL_PROTO_SUBSET, with the
    sim-time timeout of test.TIMEOUT_NS (10 times its normal sim time). The wrapper starts the sim-time
    budget that past_budget() reads."""
    limit_ns = TIMEOUT_NS.get(fn.__name__, DEFAULT_TIMEOUT_NS)

    @functools.wraps(fn)
    async def wrapped(dut):
        _BUDGET["start_ps"] = get_sim_time("ps")
        _BUDGET["limit_ps"] = limit_ns * 1000
        await fn(dut)

    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_PROTO_SUBSET,
        timeout_time=limit_ns,
        timeout_unit="ns",
    )(wrapped)


async def start(dut, **kwargs):
    """Reset the chip (test.start), then clear the state a previous test may have left in the
    testbench: the far-end drive regs and their selects (tb.v spit_*, spic_*) and the ext_ui and
    ext_uio shadows. Every protocol test starts here."""
    dut.can_tx_clr.value = 1  # clear the CAN TX latch (tb.v can_tx_seen) for this test
    link = await _chip_start(dut, **kwargs)
    dut.can_tx_clr.value = 0
    for name in ("spit_en", "spit_sck", "spit_mosi", "spit_cs_n", "spic_en", "spic_miso"):
        getattr(dut, name).value = 0
    dut.spit_cs_n.value = 1  # idle high; the spi_target tests drive it
    dut.spic_cs_n.value = 1  # the spi controller far end's frame select: inactive until the test frames
    _EXT["ext_ui"] = 0
    _EXT["ext_uio"] = 0xFF
    dut.ext_ui.value = 0
    dut.ext_uio.value = 0xFF
    return link


def _level(sig):
    """The probe's level as an int, or -1 while it is X or Z (before reset)."""
    try:
        return int(sig.value)
    except ValueError:
        return -1


class EdgeLog:
    """Records every change of a 1-bit probe as (time_ps, level). level_at(t) is the level at a
    sim time, and low_pulses() gives the widths of the low runs. Start it after reset."""

    def __init__(self, sig):
        self.sig = sig
        self.changes = [(get_sim_time("ps"), _level(sig))]
        self._task = None

    def _record(self, t_ps, v):
        # Several deltas in one timestep are one sample: the last value wins.
        if self.changes and self.changes[-1][0] == t_ps:
            self.changes[-1] = (t_ps, v)
        else:
            self.changes.append((t_ps, v))

    def start(self):
        self._task = cocotb.start_soon(self._run())
        return self

    async def _run(self):
        while True:
            await Edge(self.sig)
            self._record(get_sim_time("ps"), _level(self.sig))

    def stop(self):
        if self._task is not None:
            self._task.cancel()

    def rising_edges(self):
        """Times of the 0 to 1 transitions (a repeated level is not an edge)."""
        return [t2 for (_, v1), (t2, v2) in zip(self.changes, self.changes[1:]) if v1 == 0 and v2 == 1]

    def level_at(self, t_ps):
        lvl = self.changes[0][1]
        for tc, v in self.changes:
            if tc > t_ps:
                break
            lvl = v
        return lvl

    def low_pulses(self):
        """(start_ps, width_ps) of each low run that ends with a rising edge."""
        out = []
        for (t0, v0), (t1, v1) in zip(self.changes, self.changes[1:]):
            if v0 == 0 and v1 == 1:
                out.append((t0, t1 - t0))
        return out
