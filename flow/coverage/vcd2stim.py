#!/usr/bin/env python3
"""Turn an input VCD (and, when present, its recorded outputs) into per-cycle words for the replay driver.

Usage:
  vcd2stim.py --verilog SRC.v --module NAME --vcd IN.vcd --clock CLK [--mclock CLK2]
              --out STEM [--ignore NAME,...] [--text] [--reset-cycles N]

Writes:
  STEM.bin          uint32 ncycles, then ncycles x n_in uint32 (module input order, clock excluded)
  STEM.ports        "prepended N", then "in NAME WIDTH" lines (same order as STEM.bin),
                    then "out NAME WIDTH" lines when outputs were recorded
  STEM.golden.bin   only when the VCD carries every output port of the module: uint32 ncycles, then
                    ncycles x n_out uint32, the outputs sampled before the rising edge of each cycle
                    (same convention as the inputs). Rows of prepended reset cycles are 0 and must be
                    skipped by the comparison.
  STEM.txt          with --text: one 8-hex-digit word per line, for the Icarus testbench (inputs only)

Exit 3 (and write nothing) when the VCD's signal set does not match the module, so the caller can
skip that VCD. The signal set must be: every module input except the clock, plus the VCD clock,
plus the module outputs if any output is present; anything else is an error unless listed in --ignore.

Sampling: a cycle's inputs (and outputs) are the values just before the clock's rising edge, that is
the values at strictly earlier timestamps. The VCDs change inputs on the falling edge, so this is the
value the design samples at that edge.
"""
import argparse
import re
import struct
import sys


def module_ports(src, module):
    text = open(src).read()
    m = re.search(r'^module\s+' + re.escape(module) + r'\s*\(', text, re.M)
    if not m:
        sys.exit(f"module {module} not found in {src}")
    end = re.search(r'^endmodule', text[m.end():], re.M)
    body = text[m.end(): m.end() + end.start()]
    ins, outs = [], []
    pat = r'^\s*(input|output)\s+(?:wire\s+|reg\s+)?(?:\[(\d+):(\d+)\]\s*)?([A-Za-z_]\w*)\s*;'
    for mm in re.finditer(pat, body, re.M):
        kind, hi, lo, name = mm.group(1), mm.group(2), mm.group(3), mm.group(4)
        width = 1 if hi is None else int(hi) - int(lo) + 1
        (ins if kind == 'input' else outs).append((name, width))
    return ins, outs


def read_header(path):
    """Return (id -> name, name -> width) from the VCD header."""
    ids, widths = {}, {}
    with open(path) as f:
        for line in f:
            if line.startswith('$var'):
                parts = line.split()
                width, code, name = int(parts[2]), parts[3], parts[4]
                if name in widths:
                    sys.exit(f"duplicate signal name {name} in {path}")
                widths[name] = width
                ids[code] = name
            elif line.startswith('$enddefinitions'):
                break
    return ids, widths


def sample_rising_edges(path, ids, clock, names):
    """Yield (snapshot-before-edge) dicts for every rising edge of clock, in file order."""
    state = {n: None for n in names}
    xcount = 0
    clk_prev = None
    rows = []
    block = []

    def flush(changes):
        nonlocal clk_prev
        newclk = None
        for n, v in changes:
            if n == clock:
                newclk = v
        if newclk is not None and clk_prev == 0 and newclk == 1:
            rows.append(dict(state))
        for n, v in changes:
            state[n] = v
        if newclk is not None:
            clk_prev = newclk

    seen_time = False
    past_header = False
    with open(path) as f:
        for line in f:
            if not past_header:
                if line.startswith('$enddefinitions'):
                    past_header = True
                continue
            line = line.strip()
            if not line or line.startswith('$'):
                continue
            if line[0] == '#':
                if seen_time and block:
                    flush(block)
                block = []
                seen_time = True
                continue
            if line[0] in 'bB':
                val, code = line[1:].split()
                if re.search('[xXzZ]', val):
                    xcount += 1
                    val = re.sub('[xXzZ]', '0', val)
                block.append((ids[code], int(val, 2)))
            elif line[0] in '01':
                block.append((ids[line[1:]], int(line[0])))
            elif line[0] in 'xXzZ':
                xcount += 1
                block.append((ids[line[1:]], 0))
        if block:
            flush(block)
    return rows, xcount


def convert(path, clock, ins, outs, ignore, want_outputs, alias=None):
    """alias maps a module output name to the VCD variable that records it (for example uo_out to
    out_uo_out, the cocotb recorder's name). Ports and the output columns keep the module names."""
    ids, widths = read_header(path)
    names = set(widths)
    alias = alias or {}
    in_names = {n for n, _ in ins}
    out_vcd = {n: alias.get(n, n) for n, _ in outs}
    out_names = set(out_vcd.values())
    have_outs = out_names & names
    if have_outs and have_outs != out_names:
        return None, f"partial outputs recorded: missing {sorted(out_names - names)}"
    want = in_names | {clock}
    extra = names - want - out_names - set(ignore)
    missing = want - names
    if missing or extra:
        return None, f"port set mismatch: missing {sorted(missing)} extra {sorted(extra)}"
    for n, w in ins + outs:
        v = out_vcd.get(n, n)
        if v in widths and widths[v] != w:
            return None, f"width mismatch on {v}: vcd {widths[v]} module {w}"
    rows, xcount = sample_rising_edges(path, ids, clock, names)
    return (rows, xcount, bool(have_outs and want_outputs)), None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--verilog', required=True)
    ap.add_argument('--module', required=True)
    ap.add_argument('--vcd', required=True)
    ap.add_argument('--clock', required=True, help='clock name in the VCD')
    ap.add_argument('--mclock', default=None, help='clock port name in the module (default: --clock)')
    ap.add_argument('--out', required=True)
    ap.add_argument('--ignore', default='')
    ap.add_argument('--output-prefix', default='', help='VCD name prefix of recorded outputs, for example out_ (cocotb)')
    ap.add_argument('--text', action='store_true')
    ap.add_argument('--reset-cycles', type=int, default=0,
                    help='if the first sampled rst_n is 1, prepend this many cycles with rst_n=0 and the '
                         'other inputs at their first values (chip lockstep VCDs start without reset)')
    a = ap.parse_args()

    ins, outs = module_ports(a.verilog, a.module)
    mclock = a.mclock or a.clock
    ins = [(n, w) for n, w in ins if n != mclock]
    ignore = [x for x in a.ignore.split(',') if x]
    alias = {}
    if a.output_prefix:
        _, widths = read_header(a.vcd)
        alias = {n: a.output_prefix + n for n, _ in outs if (a.output_prefix + n) in widths}
    res, err = convert(a.vcd, a.clock, ins, outs, ignore, True, alias)
    if err:
        print(f"SKIP {a.vcd}: {err}")
        sys.exit(3)
    rows, xcount, golden = res
    prepended = 0
    if a.reset_cycles and rows and 'rst_n' in dict(ins) and rows[0]['rst_n'] == 1:
        head = dict(rows[0])
        head['rst_n'] = 0
        rows = [dict(head) for _ in range(a.reset_cycles)] + rows
        prepended = a.reset_cycles
    n_in = len(ins)
    with open(a.out + '.bin', 'wb') as f:
        f.write(struct.pack('<I', len(rows)))
        for r in rows:
            f.write(struct.pack('<%dI' % n_in, *[(r[n] or 0) & 0xFFFFFFFF for n, _ in ins]))
    with open(a.out + '.ports', 'w') as f:
        f.write(f'prepended {prepended}\n')
        for n, w in ins:
            f.write(f'in {n} {w}\n')
        for n, w in outs:
            f.write(f'out {n} {w}\n')
    if golden:
        with open(a.out + '.golden.bin', 'wb') as f:
            f.write(struct.pack('<I', len(rows)))
            for _ in range(prepended):
                f.write(struct.pack('<%dI' % len(outs), *([0] * len(outs))))
            for r in rows[prepended:]:
                f.write(struct.pack('<%dI' % len(outs), *[(r[alias.get(n, n)] or 0) & 0xFFFFFFFF for n, _ in outs]))
    if a.text:
        with open(a.out + '.txt', 'w') as f:
            for r in rows:
                for n, w in ins:
                    f.write('%08x\n' % ((r[n] or 0) & 0xFFFFFFFF))
    print(f"OK {a.vcd}: cycles={len(rows)} inputs={n_in} x_or_z_bits_seen={xcount} "
          f"reset_prepended={prepended} first_rst_n={rows[0].get('rst_n') if rows else None} "
          f"golden_outputs={'yes' if golden else 'no'}")


if __name__ == '__main__':
    main()
