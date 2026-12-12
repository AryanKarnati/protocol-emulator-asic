#!/usr/bin/env python3
"""Print the hardening numbers that matter as GitHub ::notice annotations.

Run from the repository root after the Tiny Tapeout action (CI does this in the
`gds` job). Reads the LibreLane metrics that tt-support-tools reads:

  runs/wokwi/final/metrics.csv   key,value rows (project.py get_metrics_path)
  runs/wokwi/resolved.json       the resolved config, for CLOCK_PERIOD

Corner-specific metrics are keys with a `__corner:<name>` suffix. Every corner present is
reported. Nothing here fails the job: any problem is printed as a ::warning and the script
exits 0. A missing key is reported with the list of keys that do exist.

Usage: python3 flow/metrics_notice.py [repo_root]
"""

import collections
import csv
import glob
import json
import os
import re
import sys

ROOT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
MAX_KEYS_SHOWN = 60


def esc(text):
    """Escape a string for a GitHub workflow command message."""
    return text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def emit(level, title, lines):
    """One annotation per call. Lines are joined with %0A so one step gives few messages."""
    message = esc("\n".join(lines))
    print(f"::{level} title={title}::{message}")


def load_metrics(path):
    with open(path, newline="") as fh:
        return {row[0]: row[1] for row in csv.reader(fh) if len(row) >= 2}


def load_clock_period(run_dir):
    for name in ("resolved.json", "config_merged.json"):
        path = os.path.join(run_dir, name)
        if os.path.exists(path):
            try:
                with open(path) as fh:
                    cfg = json.load(fh)
                if "CLOCK_PERIOD" in cfg:
                    return f"{cfg['CLOCK_PERIOD']} ns ({name})"
            except (OSError, ValueError) as err:
                return f"unreadable {name}: {err}"
    return None


def as_float(text):
    try:
        return float(text)
    except (TypeError, ValueError):
        return None


def fmt(value, scale=1.0, digits=3):
    """Format a metric value, or 'missing' when the key was absent."""
    if value is None:
        return "missing"
    number = as_float(value)
    if number is None:
        return str(value)
    return f"{number * scale:.{digits}f}"


def tail(path, n):
    try:
        with open(path, errors="replace") as fh:
            return fh.read().splitlines()[-n:]
    except OSError as err:
        return [f"unreadable: {err}"]


def diagnose(run_dir):
    """When the flow stops early, say where and why: the last step directory, error lines and log tails."""
    if not os.path.isdir(run_dir):
        emit("warning", "Hardening failure", [f"{run_dir} does not exist."])
        return
    steps = sorted(d for d in os.listdir(run_dir) if os.path.isdir(os.path.join(run_dir, d)) and re.match(r"^\d+-", d))
    lines = [f"steps run: {len(steps)}; last 5: " + ", ".join(steps[-5:])]
    errors = []
    for log in sorted(glob.glob(os.path.join(run_dir, "**", "*.log"), recursive=True)):
        try:
            with open(log, errors="replace") as fh:
                for line in fh:
                    if re.search(r"\[ERROR|ERROR:|Error:|GPL-0302|\bFAILED\b", line):
                        errors.append(os.path.relpath(log, run_dir) + ": " + line.strip()[:300])
        except OSError:
            pass
    lines.append(f"error lines found: {len(errors)}")
    lines.extend(errors[-25:])
    emit("warning", "Hardening failure: errors", lines)
    for name in ("error.log", "flow.log"):
        path = os.path.join(run_dir, name)
        if os.path.exists(path):
            emit("warning", f"Hardening failure: tail of {name}", tail(path, 40))
    if steps:
        last = os.path.join(run_dir, steps[-1])
        logs = sorted(glob.glob(os.path.join(last, "*.log")), key=os.path.getmtime)
        if logs:
            emit("warning", f"Hardening failure: tail of {steps[-1]}/{os.path.basename(logs[-1])}", tail(logs[-1], 40))


def synthesis_report(run_dir):
    """Publish the flow's own synthesis numbers: chip area, cell count, top cell types, SYNTH_* settings."""
    lines = []
    for path in sorted(glob.glob(os.path.join(run_dir, "*-yosys-synth*", "**", "*"), recursive=True)):
        if not os.path.isfile(path) or not re.search(r"stat|\.rpt$|\.log$", os.path.basename(path)):
            continue
        try:
            with open(path, errors="replace") as fh:
                text = fh.read().splitlines()
        except OSError:
            continue
        hits = [l.strip() for l in text if re.search(r"Chip area|Number of cells|Number of wire bits", l)]
        cells = []
        for l in text:
            m = re.match(r"^\s+(\d+)\s+([\d.]+)?\s*(\S*sg13\S+)", l) or re.match(r"^\s+(\S*sg13\S+)\s+(\d+)", l)
            if m:
                cells.append(l.strip())
        if hits or cells:
            lines.append(f"-- {os.path.relpath(path, run_dir)}")
            lines.extend(hits[-6:])
            lines.extend(cells[:40])
    cfg = {}
    for name in ("resolved.json", "config_merged.json"):
        p = os.path.join(run_dir, name)
        if os.path.exists(p):
            try:
                with open(p) as fh:
                    cfg = json.load(fh)
            except (OSError, ValueError):
                pass
            break
    synth = {k: v for k, v in cfg.items() if k.startswith("SYNTH") or k in ("PL_TARGET_DENSITY_PCT", "FP_CORE_UTIL", "DIE_AREA", "CLOCK_PERIOD")}
    lines.append("settings: " + json.dumps(synth, sort_keys=True)[:3000])
    emit("notice", "Synthesis report", lines[:120] if lines else ["no synthesis report found"])


def compact_path(rpt):
    """The first path of an OpenSTA report, one short line per cell: fanout, slew, delay, arrival, pin and cell."""
    out, net = [], ""
    with open(rpt, errors="replace") as fh:
        lines = fh.readlines()
    started = False
    for l in lines:
        t = l.split()
        if l.startswith("Startpoint") or l.startswith("Endpoint"):
            out.append(l.strip()); continue
        if "data arrival time" in l and started:
            out.append(l.strip())
        if "slack" in l and started:
            out.append(l.strip()); break
        if l.strip().endswith("(net)") and t:
            net = t[0]; continue
        if "(sg13" in l or l.strip().endswith("(in)") or l.strip().endswith("(out)"):
            started = True
            nums = [x for x in t if re.match(r"^-?\d+\.\d+$", x)]
            fo = t[0] if t and t[0].isdigit() else ""
            pin = next((x for x in t if "/" in x or x in ("clk",)), t[-2] if len(t) > 1 else "")
            cell = t[-1]
            if fo:
                out.append(f"fo{fo} slew {nums[1] if len(nums)>1 else '?'} d {nums[2] if len(nums)>2 else '?'} at {nums[-1] if nums else '?'} {pin} {cell} in={net}")
        if l.startswith("Fanout"):
            pass
    return out[:120]


def net_group(name):
    """A net's instance path without bit indices or generated wire numbers, for counting which
    blocks' wires cross a congested region."""
    name = re.sub(r"^net:", "", name.strip().replace("\\", ""))
    name = re.sub(r"\[\d+\]", "", name)
    parts = [p for p in re.split(r"[./]", name) if p]
    keep = [p for p in parts if not re.fullmatch(r"_?\d+_?", p)]
    return ".".join(keep[:3]) if keep else "(generated)"


def congestion_regions(step_dir):
    """Where global routing overflowed and whose wires cross there (block 5 trials sat at the
    edge of Metal3 capacity). Reads OpenROAD's congestion report in the DRC text format:
    'violation type:', 'srcs: net:...', 'bbox = ( x1, y1 ) - ( x2, y2 ) on Layer ...'."""
    files = [f for f in glob.glob(os.path.join(step_dir, "**", "*"), recursive=True) if os.path.isfile(f)]
    listing = [f"{os.path.relpath(f, step_dir)} {os.path.getsize(f)} B" for f in sorted(files)]
    reports = [f for f in files if "congestion" in os.path.basename(f).lower()]
    out = []
    if not reports:
        out.append("no congestion report file (" + ", ".join(os.path.basename(f) for f in sorted(files))[:300] + ")")
    for path in reports:
        with open(path, errors="replace") as fh:
            text = fh.read()
        blocks = re.split(r"(?m)^\s*violation type:\s*", text)[1:]
        if not blocks:
            out.append(f"-- {os.path.basename(path)} (unparsed, first lines):")
            out.extend(text.splitlines()[:40])
            continue
        regions = []
        for b in blocks:
            kind = b.splitlines()[0].strip()
            box = re.search(r"bbox\s*=\s*\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)\s*-\s*\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)(.*)", b)
            ovf = re.search(r"overflow:?\s*(-?\d+)", b)
            nets = re.findall(r"net:(\S+)", b)
            regions.append((int(ovf.group(1)) if ovf else 1, kind,
                            tuple(float(box.group(i)) for i in range(1, 5)) if box else None,
                            box.group(5).strip() if box else "", nets))
        lines = [f"{len(regions)} regions; by type: " +
                 ", ".join(f"{k} {n}" for k, n in collections.Counter(r[1] for r in regions).most_common())]
        boxes = [r[2] for r in regions if r[2]]
        if boxes:
            lines.append("union bbox: (%.0f, %.0f) - (%.0f, %.0f) um" % (min(b[0] for b in boxes), min(b[1] for b in boxes),
                                                                   max(b[2] for b in boxes), max(b[3] for b in boxes)))
            grid = collections.Counter()
            for r in regions:
                if r[2]:
                    grid[(int(r[2][0] // 100) * 100, int(r[2][1] // 100) * 100)] += r[0]
            lines.append("overflow by 100 um bin (x, y lower-left): " +
                         ", ".join(f"({x},{y}) {n}" for (x, y), n in grid.most_common(15)))
        groups = collections.Counter(net_group(n) for r in regions for n in set(r[4]))
        lines.append("net groups crossing congested regions (count of region-net pairs): " +
                     ", ".join(f"{g} {n}" for g, n in groups.most_common(25)))
        for r in sorted(regions, key=lambda r: -r[0])[:12]:
            where = "(%.0f, %.0f)-(%.0f, %.0f) %s" % (r[2] + (r[3],)) if r[2] else "no bbox"
            lines.append(f"overflow {r[0]} {r[1]} at {where}; {len(r[4])} nets, e.g. {' '.join(r[4][:6])}")
        out.append(f"-- congestion regions from {os.path.basename(path)}:")
        out.extend(lines)
    return out


def read_def(path):
    """Cell origins, die box and nets (name, use, cells) from a placed DEF, in microns."""
    with open(path, errors="replace") as fh:
        text = fh.read()
    unit = float((re.search(r"UNITS DISTANCE MICRONS (\d+)", text) or [0, 1000])[1])
    die = re.search(r"DIEAREA\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)", text)
    die = tuple(int(v) / unit for v in die.groups()) if die else None
    pos = {}
    comp = re.search(r"(?s)\nCOMPONENTS \d+ ;(.*?)\nEND COMPONENTS", text)
    for m in re.finditer(r"-\s+(\S+)\s+\S+[^;]*?\+\s+(?:PLACED|FIXED)\s+\(\s*(-?\d+)\s+(-?\d+)\s*\)", comp.group(1) if comp else ""):
        pos[m.group(1)] = (int(m.group(2)) / unit, int(m.group(3)) / unit)
    pins = re.search(r"(?s)\nPINS \d+ ;(.*?)\nEND PINS", text)
    for m in re.finditer(r"-\s+(\S+)\s+\+\s+NET[^;]*?\+\s+(?:PLACED|FIXED)\s+\(\s*(-?\d+)\s+(-?\d+)\s*\)", pins.group(1) if pins else ""):
        pos["PIN " + m.group(1)] = (int(m.group(2)) / unit, int(m.group(3)) / unit)
    nets = []
    sec = re.search(r"(?s)\nNETS \d+ ;(.*?)\nEND NETS", text)
    for entry in (sec.group(1) if sec else "").split(";"):
        m = re.match(r"\s*-\s+(\S+)", entry)
        if not m:
            continue
        use = re.search(r"\+\s+USE\s+(\w+)", entry)
        conns = re.findall(r"\(\s*(PIN\s+\S+|\S+)\s+\S*\s*\)", entry.split("+", 1)[0])
        nets.append((m.group(1), use.group(1) if use else "SIGNAL",
                     [("PIN " + c[4:].strip()) if c.startswith("PIN ") else c for c in conns]))
    return die, pos, nets


def inst_label(name):
    """The instance path of a named net or cell ('u_polyglot.pio_block.sm_0'), None for names the
    synthesis or resizer generated. Numbered copies (imem_17) count as one block."""
    name = name.replace("\\", "")
    if re.fullmatch(r"_?\d+_?|net\d+|.*\$.*|ANTENNA.*|FILLER.*|TAP.*|PHY.*|.*tie.*", name, re.I):
        return None
    parts = re.sub(r"\[\d+\]", "", name).split(".")
    if len(parts) < 2:
        return None
    path = [re.sub(r"_\d+$", "_N", p) if p.startswith("imem") else p for p in parts[:-1]]
    path = [p for p in path if p != "u_polyglot"] or ["top"]
    return ".".join(path[:3])


def propagate_labels(nets):
    """Cells take the majority label of the named nets they touch; unnamed nets then take the
    majority label of their cells; three rounds."""
    net_lab = {i: inst_label(n) for i, (n, use, conns) in enumerate(nets)}
    cell_lab = {}
    for _ in range(3):
        votes = collections.defaultdict(collections.Counter)
        for i, (n, use, conns) in enumerate(nets):
            lab = net_lab.get(i)
            if lab and 1 < len(conns) <= 64:
                for c in conns:
                    votes[c][lab] += 1.0 / len(conns)
        cell_lab = {c: v.most_common(1)[0][0] for c, v in votes.items()}
        for i, (n, use, conns) in enumerate(nets):
            if inst_label(n) is None:
                v = collections.Counter(cell_lab[c] for c in conns if c in cell_lab)
                net_lab[i] = v.most_common(1)[0][0] if v else None
    return net_lab, cell_lab


def placement_demand(run_dir, gr_step):
    """Where the placed design wants horizontal wire, from the last placed DEF before global
    routing (RUDY estimate: each net's horizontal span spread over its bounding box), and which
    blocks' nets make the hottest bins. OpenROAD's own congestion map is not written by this
    flow, and Metal3 is the only horizontal routing layer."""
    num = int(os.path.basename(gr_step).split("-", 1)[0])
    steps = sorted((d for d in glob.glob(os.path.join(run_dir, "[0-9]*-*")) if os.path.isdir(d)
                    and int(os.path.basename(d).split("-", 1)[0]) < num),
                   key=lambda d: int(os.path.basename(d).split("-", 1)[0]))
    defs = [f for d in reversed(steps) for f in sorted(glob.glob(os.path.join(d, "*.def")))]
    if not defs:
        return ["placement demand: no placed DEF before " + os.path.basename(gr_step)]
    die, pos, nets = read_def(defs[0])
    if not die or not pos:
        return [f"placement demand: could not parse {os.path.relpath(defs[0], run_dir)}"]
    BIN, PITCH = 50.0, 0.48
    nx, ny = int((die[2] - die[0]) // BIN) + 1, int((die[3] - die[1]) // BIN) + 1
    dem = collections.defaultdict(float)
    contrib = collections.defaultdict(collections.Counter)
    total = collections.Counter()
    count = collections.Counter()
    longest = []
    used = 0
    net_lab, cell_lab = propagate_labels(nets)
    cells_in = collections.defaultdict(collections.Counter)
    for c, (x, y) in pos.items():
        cells_in[(int((x - die[0]) // BIN), int((y - die[1]) // BIN))][cell_lab.get(c, "(unlabelled)")] += 1
    for idx, (name, use, conns) in enumerate(nets):
        if use in ("CLOCK", "POWER", "GROUND"):
            continue
        pts = [pos[c] for c in conns if c in pos]
        if len(pts) < 2:
            continue
        used += 1
        x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
        y0, y1 = min(p[1] for p in pts), max(p[1] for p in pts)
        w = x1 - x0
        if w <= 0:
            continue
        g = net_lab.get(idx) or "(unlabelled)"
        total[g] += w
        count[g] += 1
        longest.append((w, len(pts), name))
        h = max(y1 - y0, 1e-3)
        bx0, bx1 = int((x0 - die[0]) // BIN), int((x1 - die[0]) // BIN)
        by0, by1 = int((y0 - die[1]) // BIN), int((y1 - die[1]) // BIN)
        for bx in range(bx0, bx1 + 1):
            ox = min(x1, die[0] + (bx + 1) * BIN) - max(x0, die[0] + bx * BIN)
            for by in range(by0, by1 + 1):
                oy = (min(y1, die[1] + (by + 1) * BIN) - max(y0, die[1] + by * BIN)) if y1 > y0 else 1.0
                share = (ox / w) * (oy / h if y1 > y0 else 1.0) * w
                if share > 0:
                    dem[(bx, by)] += share
                    contrib[(bx, by)][g] += share
    cap = BIN / PITCH  # Metal3 tracks across one bin, before any adjustment or blockage
    usage = {b: (d / BIN) / cap for b, d in dem.items()}
    out = [f"placement demand (RUDY, horizontal) from {os.path.relpath(defs[0], run_dir)}: die {die[2] - die[0]:.0f} x {die[3] - die[1]:.0f} um, "
           f"{len(pos)} placed cells and pins, {used} signal nets, {BIN:.0f} um bins; usage = tracks wanted / Metal3 tracks (pitch {PITCH} um, raw)"]
    vals = sorted(usage.values(), reverse=True)
    if vals:
        out.append("bin usage percentiles: max %.0f%%, p99 %.0f%%, p90 %.0f%%, p50 %.0f%%" % (
            100 * vals[0], 100 * vals[len(vals) // 100], 100 * vals[len(vals) // 10], 100 * vals[len(vals) // 2]))
        # Row profile: congestion in a horizontal-only layer often lines up along y.
        rows = [sum(usage.get((bx, by), 0) for bx in range(nx)) / nx for by in range(ny)]
        out.append("mean usage by row (y bins bottom to top): " + " ".join(f"{100 * r:.0f}" for r in rows))
        cols = [sum(usage.get((bx, by), 0) for by in range(ny)) / ny for bx in range(nx)]
        out.append("mean usage by column (x bins left to right): " + " ".join(f"{100 * c:.0f}" for c in cols))
    hot = sorted(usage, key=lambda b: -usage[b])[:12]
    out.append("hottest bins (x0,y0 um: usage): " + ", ".join(
        f"({die[0] + b[0] * BIN:.0f},{die[1] + b[1] * BIN:.0f}): {100 * usage[b]:.0f}%" for b in hot))
    for b in hot[:4]:
        tot = sum(contrib[b].values())
        out.append(f"  bin ({die[0] + b[0] * BIN:.0f},{die[1] + b[1] * BIN:.0f}) wire by block: " + ", ".join(
            f"{g} {100 * v / tot:.0f}%" for g, v in contrib[b].most_common(8)) + "; cells placed: " + ", ".join(
            f"{g} {n}" for g, n in cells_in[b].most_common(6)))
    # Where each block sits: centroid and spread of its labelled cells.
    where = collections.defaultdict(list)
    for c, (x, y) in pos.items():
        if c in cell_lab:
            where[cell_lab[c]].append((x, y))
    out.append("block placement (cells, centroid x,y, x range p10-p90 um): " + "; ".join(
        f"{g} {len(v)} ({sum(p[0] for p in v) / len(v):.0f},{sum(p[1] for p in v) / len(v):.0f}) "
        f"{sorted(p[0] for p in v)[len(v) // 10]:.0f}-{sorted(p[0] for p in v)[9 * len(v) // 10]:.0f}"
        for g, v in sorted(where.items(), key=lambda kv: -len(kv[1]))[:14]))
    grand = sum(total.values())
    out.append(f"total horizontal span {grand / 1000:.0f} mm by block (share, nets): " + ", ".join(
        f"{g} {100 * v / grand:.1f}% ({count[g]})" for g, v in total.most_common(20)))
    out.append("longest horizontal nets (um, pins, name): " + "; ".join(
        f"{w:.0f} {n} {nm}" for w, n, nm in sorted(longest, reverse=True)[:12]))
    out.append("sample net names: " + " ".join(nm for _, _, nm in longest[::max(1, len(longest) // 12)][:12]))
    return out


def routing_report(run_dir):
    """Where the time went and how hard routing was, on success, failure or step timeout.

    Per-step wall time (from file times in each step directory), the global-route congestion
    table, and the detailed router's violation count per iteration. Block 5 LCU builds took
    about 4.5 h on CI against 2.5 h without the LCU, and one hit the 6 h job limit."""
    steps = sorted((d for d in glob.glob(os.path.join(run_dir, "[0-9]*-*")) if os.path.isdir(d)),
                   key=lambda d: int(os.path.basename(d).split("-", 1)[0]))
    spans = []
    prev_end = None
    for d in steps:
        times = [os.path.getmtime(f) for f in glob.glob(os.path.join(d, "**", "*"), recursive=True)
                 if os.path.isfile(f)]
        if not times:
            continue
        start = prev_end if prev_end is not None else min(times)
        end = max(times)
        spans.append((end - start, os.path.basename(d)))
        prev_end = end
    lines = [f"steps with files: {len(spans)}; last: {spans[-1][1] if spans else 'none'}"]
    total = sum(t for t, _ in spans)
    lines.append(f"sum of step times: {total / 60:.1f} min")
    for t, name in sorted(spans, reverse=True)[:10]:
        lines.append(f"{t / 60:7.1f} min  {name}")
    emit("notice", "Step times", lines)

    for log in sorted(glob.glob(os.path.join(run_dir, "*-openroad-globalrouting", "*.log"))):
        with open(log, errors="replace") as fh:
            text = fh.read().splitlines()
        idx = [i for i, l in enumerate(text) if "Final congestion report" in l]
        block = text[idx[-1]:idx[-1] + 12] if idx else ["no congestion report in " + os.path.basename(log)]
        block += [l for l in text if ("GRT-0704" in l or "GRT-0116" in l) and l not in block][:3]
        # In the same annotation: GitHub keeps about 10 per step, and a passing run already has 10.
        block += congestion_regions(os.path.dirname(log))
        try:
            block += placement_demand(run_dir, os.path.dirname(log))
        except Exception as exc:  # diagnostics must never fail the job
            block.append(f"placement demand: {type(exc).__name__}: {exc}")
        emit("notice", f"Global routing: {os.path.basename(os.path.dirname(log))}", block)

    for log in sorted(glob.glob(os.path.join(run_dir, "*-openroad-detailedrouting", "*.log"))):
        with open(log, errors="replace") as fh:
            text = fh.read().splitlines()
        viol = [re.sub(r"\s+", " ", l.strip()) for l in text if re.search(r"Number of violations|optimization iteration|elapsed time", l)]
        counts = [int(m.group(1)) for l in text for m in [re.search(r"Number of violations = (\d+)", l)] if m]
        head = [f"iterations: {len(counts)}; violations per iteration: {counts[:70]}"]
        emit("notice", f"Detailed routing: {os.path.basename(os.path.dirname(log))}", head + viol[-12:])


def main():
    final_dir = os.path.join(ROOT, "runs", "wokwi", "final")
    metrics_path = os.path.join(final_dir, "metrics.csv")
    if not os.path.exists(metrics_path):
        found = sorted(glob.glob(os.path.join(ROOT, "runs", "**", "metrics.csv"), recursive=True))
        if not found:
            emit("warning", "Hardening metrics",
                 ["metrics.csv not found under runs/wokwi/final.",
                  "runs/ contents: " + ", ".join(sorted(os.listdir(os.path.join(ROOT, "runs"))))
                  if os.path.isdir(os.path.join(ROOT, "runs")) else "runs/ does not exist."])
            diagnose(os.path.join(ROOT, "runs", "wokwi"))
            synthesis_report(os.path.join(ROOT, "runs", "wokwi"))
            routing_report(os.path.join(ROOT, "runs", "wokwi"))
            return
        metrics_path = found[0]

    metrics = load_metrics(metrics_path)
    run_dir = os.path.join(ROOT, "runs", "wokwi")

    def get(*names):
        """First present key among the candidate names, or None."""
        for name in names:
            if name in metrics:
                return metrics[name]
        return None

    keys = sorted(metrics)
    lines = [f"metrics file: {os.path.relpath(metrics_path, ROOT)} ({len(metrics)} keys)"]

    # Utilisation and area.
    util = get("design__instance__utilization", "design__instance__utilization__stdcell")
    util_pct = fmt(util, 100.0, 2) + "%" if util is not None and as_float(util) is not None else "missing"
    lines.append(f"utilisation: {util_pct} (gate: at most 55%)")
    core = get("design__core__area")
    stdcell = get("design__instance__area__stdcell")
    if stdcell is not None:
        area_label = "standard-cell area"
    else:
        # Fallback: includes macros (the SRAM is about 0.08 mm2), so it is not the std-cell figure.
        stdcell = get("design__instance__area")
        area_label = "instance area (incl. macros)"
    lines.append(f"core area: {fmt(core)} um2; {area_label}: {fmt(stdcell)} um2")

    # Timing per corner: timing__{setup,hold}__{ws,tns}__corner:<name>, plus the plain keys.
    corner_re = re.compile(r"^timing__(setup|hold)__(ws|tns)__corner:(.+)$")
    missing = []
    corners = sorted({m.group(3) for k in keys for m in [corner_re.match(k)] if m})
    if not corners:
        # Some flows write the timing keys without a corner suffix.
        corners = ["(no corner suffix)"]
    for corner in corners:
        suffix = "" if corner == "(no corner suffix)" else f"__corner:{corner}"
        setup_ws = get(f"timing__setup__ws{suffix}")
        setup_tns = get(f"timing__setup__tns{suffix}")
        hold_ws = get(f"timing__hold__ws{suffix}")
        hold_tns = get(f"timing__hold__tns{suffix}")
        lines.append(
            f"corner {corner}: setup worst slack {fmt(setup_ws)} ns, setup TNS {fmt(setup_tns)} ns; "
            f"hold worst slack {fmt(hold_ws)} ns, hold TNS {fmt(hold_tns)} ns"
        )
        for label, value in (("setup ws", setup_ws), ("setup tns", setup_tns),
                             ("hold ws", hold_ws), ("hold tns", hold_tns)):
            if value is None:
                missing.append(f"{label} ({corner})")

    # Overall worst slacks (all corners together), when the flow writes them.
    overall_setup = get("timing__setup__ws")
    overall_hold = get("timing__hold__ws")
    if overall_setup is not None or overall_hold is not None:
        lines.append(f"overall (all corners): setup worst slack {fmt(overall_setup)} ns; "
                     f"hold worst slack {fmt(overall_hold)} ns")
    lines.append(f"clock period used:{load_clock_period(run_dir) or 'missing (no resolved.json)'}")

    # Violation counts: the plain key and every corner-suffixed key.
    for base in ("design__max_slew_violation__count",
                 "design__max_cap_violation__count",
                 "design__max_fanout_violation__count"):
        values = []
        if base in metrics:
            values.append(f"all {metrics[base]}")
        for k in keys:
            if k.startswith(base + "__corner:"):
                values.append(f"{k.split(':', 1)[1]} {metrics[k]}")
        label = base.replace("design__", "").replace("__count", "")
        lines.append(f"{label}: {', '.join(values) if values else 'missing'}")
        if not values:
            missing.append(base)

    if util is None:
        missing.append("design__instance__utilization")
    if core is None:
        missing.append("design__core__area")
    if stdcell is None:
        missing.append("design__instance__area__stdcell")
    if not any(corner_re.match(k) for k in keys):
        missing.append("timing__setup__ws (any corner)")
    if missing:
        shown = ", ".join(keys[:MAX_KEYS_SHOWN])
        more = "" if len(keys) <= MAX_KEYS_SHOWN else f" (+{len(keys) - MAX_KEYS_SHOWN} more)"
        lines.append("missing keys: " + ", ".join(missing))
        lines.append("keys present: " + shown + more)
        emit("warning", "Hardening metrics", lines)
    else:
        emit("notice", "Hardening metrics", lines)

    # Every non-zero error or violation count (DRC, LVS, antenna, timing checkers), so a flow that
    # finishes but fails a checker shows why without the logs.
    bad = []
    for k in keys:
        if re.search(r"error|violat|antenna|lvs|drc|disconnected|unmapped|inferred_latch", k, re.I) and ":" not in k.split("__")[-1]:
            v = as_float(metrics[k])
            if v is not None and v != 0:
                bad.append(f"{k} = {metrics[k]}")
    emit("warning" if bad else "notice", "Hardening checks", bad or ["no non-zero error or violation counts"])
    # The worst setup paths at each corner, from the last post-PnR STA step.
    sta_dirs = sorted(glob.glob(os.path.join(run_dir, "*-openroad-stapostpnr")))
    if sta_dirs:
        for corner_dir in sorted(glob.glob(os.path.join(sta_dirs[-1], "*"))):
            if not os.path.isdir(corner_dir):
                continue
            for name in ("max.rpt", "max_paths.rpt"):
                rpt = os.path.join(corner_dir, name)
                if os.path.exists(rpt):
                    emit("notice", f"Worst setup path: {os.path.basename(corner_dir)}", compact_path(rpt))
                    break
    else:
        emit("notice", "Worst setup path", ["no *-openroad-stapostpnr directory"])
    # The flow's own error lines, even when final/metrics.csv exists.
    diagnose(run_dir)
    routing_report(run_dir)


if __name__ == "__main__":
    try:
        main()
    except Exception as err:  # never fail the job from a reporting step
        print(f"::warning title=Hardening metrics::metrics step failed: {esc(repr(err))}")
    sys.exit(0)
