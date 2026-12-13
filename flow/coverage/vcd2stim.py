#!/usr/bin/env python3
"""Turn a lockstep or cocotb input VCD into per-cycle input words for the replay driver.

Usage:
  vcd2stim.py --verilog SRC.v --module NAME --vcd IN.vcd --clock CLK [--mclock CLK2] --out STEM
              [--ignore NAME,...] [--text]

Writes STEM.bin (little-endian: uint32 ncycles, then ncycles x n_in uint32 words, in the
order of the module's input declarations minus the clock) and, with --text, STEM.txt (one
8-hex-digit word per line, the same order, for the Icarus testbench). Prints a one-line
summary to stdout. Exits 3 (and writes nothing) when the VCD's signal set does not match
the module's inputs, so the caller can skip that suite.

Sampling convention: a cycle's inputs are the values just before the clock's rising edge
(strictly earlier timestamps). The Model & tests VCDs change inputs on the falling edge,
so this is the value the design samples at that edge.
"""
import argparse
import re
import struct
import sys


def module_inputs(src, module):
    text = open(src).read()
    m = re.search(r'^module\s+' + re.escape(module) + r'\s*\(', text, re.M)
    if not m:
        sys.exit(f"module {module} not found in {src}")
    end = re.search(r'^endmodule', text[m.end():], re.M)
    body = text[m.end(): m.end() + end.start()]
    ports = []
    for mm in re.finditer(r'^\s*input\s+(?:wire\s+|reg\s+)?(?:\[(\d+):(\d+)\]\s*)?([A-Za-z_]\w*)\s*;', body, re.M):
        hi, lo, name = mm.group(1), mm.group(2), mm.group(3)
        width = 1 if hi is None else int(hi) - int(lo) + 1
        ports.append((name, width))
    return ports


def parse_vcd(path, clock, wanted):
    """Return (signals, rows). signals: name -> (width, id). rows: list of dicts name->int."""
    ids = {}
    widths = {}
    scope_depth = 0
    with open(path) as f:
        header_done = False
        for line in f:
            if not header_done:
                if line.startswith('$scope'):
                    scope_depth += 1
                elif line.startswith('$upscope'):
                    scope_depth -= 1
                elif line.startswith('$var'):
                    parts = line.split()
                    width, code, name = int(parts[2]), parts[3], parts[4]
                    if name in widths:
                        sys.exit(f"duplicate signal name {name} in {path}")
                    widths[name] = width
                    ids[code] = name
                elif line.startswith('$enddefinitions'):
                    header_done = True
                continue
            break
    return ids, widths


def convert(path, clock, ports, ignore):
    ids, widths = parse_vcd(path, clock, None)
    names = set(widths)
    want = {n for n, _ in ports} | {clock}
    extra = names - want - set(ignore)
    missing = want - names
    if missing or extra:
        return None, f"port set mismatch: missing {sorted(missing)} extra {sorted(extra)}"
    for n, w in ports:
        if widths[n] != w:
            return None, f"width mismatch on {n}: vcd {widths[n]} module {w}"

    state = {n: None for n in widths}
    xcount = 0
    clk_prev = None
    rows = []
    in_body = False
    pending = []  # changes at current timestamp
    code_name = ids

    def flush(changes):
        nonlocal clk_prev
        rising = False
        # snapshot before applying
        newclk = None
        for n, v in changes:
            if n == clock:
                newclk = v
        if newclk is not None and clk_prev == 0 and newclk == 1:
            rising = True
        if rising:
            rows.append({n: state[n] for n, _ in ports})
        for n, v in changes:
            state[n] = v
        if newclk is not None:
            clk_prev = newclk

    cur_changes = []
    seen_time = False
    with open(path) as f:
        past_header = False
        for line in f:
            if not past_header:
                if line.startswith('$enddefinitions'):
                    past_header = True
                continue
            line = line.strip()
            if not line or line.startswith('$') and line not in ('$end',):
                if line.startswith('$'):
                    continue
                continue
            if line == '$end':
                continue
            if line[0] == '#':
                if seen_time and cur_changes:
                    flush(cur_changes)
                cur_changes = []
                seen_time = True
                continue
            if line[0] in 'bB':
                val, code = line[1:].split()
                name = code_name[code]
                if 'x' in val.lower() or 'z' in val.lower():
                    xcount += 1
                    val = re.sub('[xXzZ]', '0', val)
                cur_changes.append((name, int(val, 2)))
            elif line[0] in '01':
                name = code_name[line[1:]]
                cur_changes.append((name, int(line[0])))
            elif line[0] in 'xXzZ':
                name = code_name[line[1:]]
                xcount += 1
                cur_changes.append((name, 0))
            else:
                continue
        if cur_changes:
            flush(cur_changes)
    return (rows, xcount), None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--verilog', required=True)
    ap.add_argument('--module', required=True)
    ap.add_argument('--vcd', required=True)
    ap.add_argument('--clock', required=True, help='clock name in the VCD')
    ap.add_argument('--mclock', default=None, help='clock port name in the module (default: --clock)')
    ap.add_argument('--out', required=True)
    ap.add_argument('--ignore', default='')
    ap.add_argument('--text', action='store_true')
    ap.add_argument('--reset-cycles', type=int, default=0,
                    help='if the first sampled rst_n is 1, prepend this many cycles with rst_n=0 and the '
                         'other inputs at their first values (chip lockstep VCDs start without reset)')
    a = ap.parse_args()

    ports = module_inputs(a.verilog, a.module)
    mclock = a.mclock or a.clock
    ports = [(n, w) for n, w in ports if n != mclock]
    ignore = [x for x in a.ignore.split(',') if x]
    res, err = convert(a.vcd, a.clock, ports, ignore)
    if err:
        print(f"SKIP {a.vcd}: {err}")
        sys.exit(3)
    rows, xcount = res
    n_in = len(ports)
    prepended = 0
    if a.reset_cycles and rows and 'rst_n' in dict((n, w) for n, w in ports) and rows[0]['rst_n'] == 1:
        head = dict(rows[0])
        head['rst_n'] = 0
        rows = [dict(head) for _ in range(a.reset_cycles)] + rows
        prepended = a.reset_cycles
    first_rst = rows[0].get('rst_n') if rows and 'rst_n' in rows[0] else None
    with open(a.out + '.bin', 'wb') as f:
        f.write(struct.pack('<I', len(rows)))
        for r in rows:
            f.write(struct.pack('<%dI' % n_in, *[(r[n] or 0) & 0xFFFFFFFF for n, _ in ports]))
    if a.text:
        with open(a.out + '.txt', 'w') as f:
            for r in rows:
                for n, w in ports:
                    f.write('%08x\n' % ((r[n] or 0) & 0xFFFFFFFF))
    print(f"OK {a.vcd}: cycles={len(rows)} inputs={n_in} x_or_z_bits_seen={xcount} "
          f"reset_prepended={prepended} first_rst_n={first_rst}")


if __name__ == '__main__':
    main()
