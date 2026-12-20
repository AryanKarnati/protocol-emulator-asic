# SPDX-License-Identifier: Apache-2.0
#
# Machinery for the third-party program tests (block 7, ruling 5): runs an unmodified example
# script (MicroPython or CircuitPython) in a bridge thread against the shipped chip, through the
# real host library, and records the pads.
#
# The script's hardware modules are the shims in programs/third_party/shims. The chip is driven
# over the host link exactly as test_host_bridge.py does. Expected values live in the test
# modules and come from each script's own source (and from the protocol's specification where
# it implements one), never from what the chip does.
import os
import sys
from pathlib import Path

import cocotb
from cocotb._bridge import resume
from cocotb.triggers import Edge, Timer
from cocotb.utils import get_sim_time

from host_bridge import run_on_host, LinkTransport
from proto_common import start  # noqa: F401
from test import CLK_PERIOD_PS

TP = Path(__file__).resolve().parent.parent / "programs" / "third_party"
for sub in ("shims",):
    p = str(TP / sub)
    if p not in sys.path:
        sys.path.insert(0, p)

SLOW = os.environ.get("POLYGLOT_SLOW") == "1"
HZ = 1e12 / CLK_PERIOD_PS  # the simulated clock, 60 MHz nominal (16666 ps)


class PadLog:
    """Every change of the pads: (time_ps, uo_out, uio_pad, ui_in). uio_pad is the pad after the
    open-drain AND with the far end (tb.v uio_in)."""

    def __init__(self, dut):
        self.dut = dut
        self.t0 = get_sim_time("ps")
        self.rows = [self._now()]
        self._tasks = [cocotb.start_soon(self._watch(s)) for s in (dut.uo_out, dut.uio_in, dut.uio_oe)]

    def _now(self):
        d = self.dut
        def v(s):
            try:
                return int(s.value)
            except ValueError:
                return 0
        return (get_sim_time("ps"), v(d.uo_out), v(d.uio_in), v(d.uio_oe))

    async def _watch(self, sig):
        while True:
            await Edge(sig)
            r = self._now()
            if self.rows[-1][0] == r[0]:
                self.rows[-1] = r
            else:
                self.rows.append(r)

    def stop(self):
        for t in self._tasks:
            t.cancel()

    def pin(self, p):
        """Level history of program pin p (0-7 uio pad, 8-14 uo_out) as [(cycle, level)]: only changes."""
        out = []
        last = None
        for (t, uo, uio, oe) in self.rows:
            lv = (uio >> p) & 1 if p < 8 else (uo >> (p - 8)) & 1
            if lv != last:
                out.append(((t - self.t0) / CLK_PERIOD_PS, lv))
                last = lv
        return out

    def oe(self, p):
        return (self.rows[-1][3] >> p) & 1


def runs(hist, end_cycle=None):
    """(level, start_cycle, length_cycles) of every complete run of a pin history; the open
    last run is dropped unless end_cycle is given."""
    out = []
    for (c0, v0), (c1, v1) in zip(hist, hist[1:]):
        out.append((v0, c0, c1 - c0))
    if end_cycle is not None and hist:
        out.append((hist[-1][1], hist[-1][0], end_cycle - hist[-1][0]))
    return out


class SimSide:
    """What the bridge thread sees of the simulator."""

    def __init__(self, dut, t0_ps):
        self.dut = dut
        self.t0 = t0_ps
        self.t_ps = t0_ps
        self.hooks = {}
        self.uart_calls = []

    def cycle(self):
        return int((self.t_ps - self.t0) / CLK_PERIOD_PS)

    def sleep_cycles(self, n):
        self.t_ps = _sleep(self, int(n))
        return None

    def uart_write(self, id, baud, kw, data):
        self.uart_calls.append((id, baud, kw, bytes(data)))
        return _uart(self, id, baud, kw, bytes(data))

    def dio_set(self, name, v):
        h = self.hooks.get("dio")
        if h:
            h(name, v)


@resume
async def _sleep(sim, n):
    await Timer(n * CLK_PERIOD_PS, unit="ps")
    return get_sim_time("ps")


@resume
async def _uart(sim, id, baud, kw, data):
    h = sim.hooks.get("uart")
    if h is None:
        raise RuntimeError("script wrote to a UART and the test has no far end for it")
    return h(id, baud, kw, data)


class TimedTransport(LinkTransport):
    """LinkTransport that keeps the simulator time current for the thread."""

    def __init__(self, link, sim):
        super().__init__(link)
        self.sim = sim
        self.xfers = []

    def xfer(self, data, timeout_us=None):
        r = super().xfer(data, timeout_us)
        self.sim.t_ps = _now()
        self.xfers.append(self.sim.cycle())  # the cycle each host-link transfer ended
        return r


@resume
async def _now():
    return get_sim_time("ps")


def _thread_run(kind, path, backend, extra):
    import contextlib
    import io
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        if kind == "mp":
            import mp_shim
            res = mp_shim.run_script(path, backend)
        else:
            import cp_shim
            res = cp_shim.run_script(path, backend, **extra)
        tail = getattr(backend, "tail_until", None)
        if tail is not None:  # keep servicing IRQ handlers and background writes until the window ends
            from chip_backend import Stop
            try:
                while backend.sim.cycle() < tail:
                    backend.sleep(max(2000, min(20000, tail - backend.sim.cycle())) / HZ * backend.sleep_scale)
            except Stop:
                pass
    backend.printed = buf.getvalue()
    return res


async def run_thread(dut, link, fn, *, max_cycles, sleep_scale=1.0, max_sleeps=None, freq_scale=1.0,
                     hooks=None, pinmap=None, chunk=20000):
    """Run fn(backend, sim) in the bridge thread (the library blocks). Returns (fn's value, backend, sim)."""
    from chip_backend import ChipBackend
    sim = SimSide(dut, get_sim_time("ps"))
    if hooks:
        sim.hooks.update(hooks)
    be = ChipBackend(TimedTransport(link, sim), sim, pinmap or {}, sleep_scale=sleep_scale,
                     freq_scale=freq_scale, max_cycles=max_cycles, max_sleeps=max_sleeps, chunk=chunk)
    res = await run_on_host(fn, be, sim)
    return res, be, sim


def load_cp(be, script):
    """In the thread: install the CircuitPython shims and exec the script (unmodified) as a module
    called __main__ would. Returns (namespace, error). Call cp_shim.uninstall() when done."""
    import cp_shim
    import builtins
    cp_shim.install(be)
    path = str(TP / script)
    ns = {"__name__": "tp_script", "__file__": path}
    exec(compile(open(path).read(), path, "exec"), ns)
    return ns


async def run_script(dut, link, kind, script, pinmap, *, max_cycles, sleep_scale=1.0, max_sleeps=None,
                     freq_scale=1.0, hooks=None, stdin_lines=None, after_install=None, chunk=20000,
                     tail_cycles=None):
    """Run an unmodified script in a bridge thread. Returns (script result, backend, sim). tail_cycles: after
    the script ends, keep the chip servicing (IRQ handlers, background writes) until this cycle."""
    from chip_backend import ChipBackend
    sim = SimSide(dut, get_sim_time("ps"))
    if hooks:
        sim.hooks.update(hooks)
    tr = TimedTransport(link, sim)
    be = ChipBackend(tr, sim, pinmap, sleep_scale=sleep_scale, freq_scale=freq_scale,
                     max_cycles=max_cycles, max_sleeps=max_sleeps, chunk=chunk)
    be.tail_until = tail_cycles
    be.transport = tr
    extra = {"stdin_lines": stdin_lines, "after_install": after_install} if kind == "cp" else {}
    path = str(TP / script)
    res = await run_on_host(_thread_run, kind, path, be, extra)
    return res, be, sim


# ---------------------------------------------------------------------------------------------
# sigrok-cli on the recorded pads. A VCD is written from the pad history (1 unit = 10 ns, cycle
# times rounded), and sigrok's own decoder is run on it. The decoder is nobody's on this project.
# ---------------------------------------------------------------------------------------------
import re
import shutil
import subprocess
import tempfile


def _cli():
    env = os.environ.get("SIGROK_CLI")
    if env:
        return env
    return shutil.which("sigrok-cli") or str(Path.home() / ".local" / "sigrok" / "sigrok-cli")


def sigrok_decode(channels, end_cycle, decoder, options, annotation, stack=None):
    """channels: {name: [(cycle, level), ...]} (changes). options: sigrok option string using the
    channel names (e.g. 'baudrate=115200:rx=tx'). Returns the annotation texts, in order, or None
    when sigrok-cli is absent (and REQUIRE_SIGROK is not 1)."""
    cli = _cli()
    if not Path(cli).exists() and not shutil.which(cli):
        if os.environ.get("REQUIRE_SIGROK") == "1":
            raise AssertionError("sigrok-cli not found and REQUIRE_SIGROK=1")
        return None
    names = list(channels)
    ids = {n: chr(33 + i) for i, n in enumerate(names)}
    ev = []
    for n, hist in channels.items():
        for c, v in hist:
            ev.append((round(c * CLK_PERIOD_PS / 1e4), ids[n], v))
    ev.sort(key=lambda e: e[0])
    lines = ["$timescale 10 ns $end", "$scope module tp $end"]
    for n in names:
        lines.append(f"$var wire 1 {ids[n]} {n} $end")
    lines += ["$upscope $end", "$enddefinitions $end"]
    first = {}
    for t, i, v in ev:
        first.setdefault(i, (t, v))
    lines.append("#0")
    for n in names:
        i = ids[n]
        lines.append(f"{channels[n][0][1] if channels[n] else 1}{i}")
    cur = 0
    for t, i, v in ev:
        if t != cur:
            lines.append(f"#{t}")
            cur = t
        lines.append(f"{v}{i}")
    lines.append(f"#{round(end_cycle * CLK_PERIOD_PS / 1e4)}")
    with tempfile.NamedTemporaryFile("w", suffix=".vcd", delete=False) as f:
        f.write("\n".join(lines) + "\n")
        vcd = f.name
    proto = f"{decoder}:{options}"
    if stack:
        proto = f"{stack},{proto}"
    res = subprocess.run([cli, "-i", vcd, "-I", "vcd", "-P", proto, "-A", f"{decoder}={annotation}"],
                         capture_output=True, text=True, timeout=900)
    os.unlink(vcd)
    if res.returncode != 0:
        raise AssertionError(f"sigrok-cli failed: {res.stderr.strip()[:300]}")
    pat = re.compile(rf"^{re.escape(decoder)}-\d+: (.*)$")
    return [m.group(1).strip() for m in (pat.match(l) for l in res.stdout.splitlines()) if m]


# ---------------------------------------------------------------------------------------------
# Small decoders written from the protocol descriptions (second decoder next to sigrok's).
# ---------------------------------------------------------------------------------------------
import bisect


class Wave:
    """Level lookup over a pin history [(cycle, level)]."""

    def __init__(self, hist, end):
        self.c = [c for c, _ in hist]
        self.v = [v for _, v in hist]
        self.end = end

    def at(self, cyc):
        i = bisect.bisect_right(self.c, cyc) - 1
        return self.v[i] if i >= 0 else 1


def uart_decode(hist, end, baud, nbits=8, lsb_first=True):
    """8N1 (or nbits) frames from a pin history: start bit low, nbits data LSB first, stop bit high.
    Samples the middle of each bit from the falling edge of the start bit. Returns (bytes, errors)
    where errors lists the cycles of frames with a low stop bit."""
    bit = HZ / baud
    w = Wave(hist, end)
    out, errs = [], []
    t = 0
    edges = [c for (c, v), (c0, v0) in zip(hist[1:], hist) if v == 0 and v0 == 1]
    i = 0
    while i < len(edges):
        s = edges[i]
        if s + 10 * bit > end:
            break
        if w.at(s + 0.5 * bit) != 0:
            i += 1
            continue
        val = 0
        for k in range(nbits):
            b = w.at(s + (1.5 + k) * bit)
            val |= b << k if lsb_first else b << (nbits - 1 - k)
        if w.at(s + (1.5 + nbits) * bit) != 1:
            errs.append(s)
        out.append(val)
        e = s + (nbits + 1) * bit
        while i < len(edges) and edges[i] < e:
            i += 1
    return out, errs


def ws2812_frames(hist, end, thr_cycles, reset_cycles=2400):
    """WS2812-style pulse-width decode: a high pulse longer than thr_cycles is a 1. A low gap
    longer than reset_cycles ends a frame. Returns a list of frames, each a list of bits."""
    frames, cur = [], []
    r = runs(hist, end)
    for lv, c, n in r:
        if lv == 1:
            cur.append(1 if n > thr_cycles else 0)
        elif n > reset_cycles and cur:
            frames.append(cur)
            cur = []
    if cur:
        frames.append(cur)
    return frames


def bits_to_bytes(bits, msb_first=True):
    out = []
    for i in range(0, len(bits) - len(bits) % 8, 8):
        v = 0
        for b in bits[i:i + 8]:
            v = (v << 1 | b) if msb_first else v
        out.append(v)
    return out


def pad_word(log, pins, cyc):
    """Value of chip pins (a list, LSB first) at a cycle, from the PadLog."""
    t = log.t0 + cyc * CLK_PERIOD_PS
    row = log.rows[0]
    for r in log.rows:
        if r[0] > t:
            break
        row = r
    v = 0
    for k, p in enumerate(pins):
        lv = (row[2] >> p) & 1 if p < 8 else (row[1] >> (p - 8)) & 1
        v |= lv << k
    return v


# ---------------------------------------------------------------------------------------------
# Test decorator: a simulated-time bound on every test (a hung script ends at the bound), skipped at gate
# level (these runs are RTL-only), and POLYGLOT_SLOW tests skipped unless POLYGLOT_SLOW=1.
# ---------------------------------------------------------------------------------------------
GATES = os.environ.get("GATES") == "yes"


def tp_test(ms=20, slow=False):
    """cocotb test with a sim-time timeout of `ms` milliseconds (1 ms = 60000 chip cycles)."""
    def deco(fn):
        return cocotb.test(skip=GATES or (slow and not SLOW), timeout_time=ms * 1_000_000, timeout_unit="ns")(fn)
    return deco
