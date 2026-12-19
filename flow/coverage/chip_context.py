#!/usr/bin/env python3
"""Classify coverage points in the shipped chip's context (block 6 ruling 15).

Usage:
  yosys -q -s flow/coverage/chip_context.yss   (writes flat.json in the working directory)
  chip_context.py FLAT.JSON MERGED.dat [--examples 5] [--groups 15]

The netlist is the polyglot top flattened and techmapped to single-bit gates and flops, so a
backward cone walk over the cell connections is exact at bit level. Every cell's input ports
(from port_directions) are fan-in of its output ports; a flop's D, C, R and E count as fan-in.

CONST: the coverage bit's netname bit is the constant "0" or "1".
UNOBS: the bit's net id is not in the backward cone of the polyglot output bits uo_out, uio_out
       and uio_oe. A bit whose name has no netname is reported as UNMAPPED, not UNOBS; the
       numbers of unmapped points are printed separately.
Coverage names map to netnames by stripping TOP.polyglot. and joining signal and bit:
TOP.polyglot.pio_block.sm.lcu + dm[3] -> pio_block.sm.lcu.dm, bit 3.
"""
import argparse
import collections
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cov_report  # noqa: E402

OUTPUTS = ('uo_out', 'uio_out', 'uio_oe')


def net_of(c):
    if isinstance(c, int):
        return c
    return c  # '0' or '1' (constants)


def build(flat):
    m = flat['modules']['polyglot']
    cells = m['cells']
    driver = {}
    for name, c in cells.items():
        if c['type'] == '$scopeinfo':
            continue
        dirs = c.get('port_directions', {})
        for port, bits in c['connections'].items():
            if dirs.get(port) == 'output':
                for b in bits:
                    if isinstance(b, int):
                        driver.setdefault(b, []).append((name, port))
    ports = {}
    for pname, p in m['ports'].items():
        ports[pname] = p['bits']
    return m, cells, driver, ports


def cone(cells, driver, roots):
    """Backward cone (net ids) from the root net ids."""
    seen = set()
    stack = [b for b in roots if isinstance(b, int)]
    while stack:
        n = stack.pop()
        if n in seen:
            continue
        seen.add(n)
        for cname, _ in driver.get(n, []):
            c = cells[cname]
            dirs = c.get('port_directions', {})
            for port, bits in c['connections'].items():
                if dirs.get(port) == 'input':
                    for b in bits:
                        if isinstance(b, int) and b not in seen:
                            stack.append(b)
    return seen


GATES = {'$_AND_', '$_OR_', '$_XOR_', '$_NOT_', '$_MUX_', '$_NAND_', '$_NOR_', '$_XNOR_', '$_ANDNOT_',
         '$_ORNOT_'}


FLOP_RESET = {'$_DFF_PN0_': 0, '$_DFF_PN1_': 1, '$_DFFE_PN0P_': 0, '$_DFFE_PN1P_': 1}


def gate_result(t, ins):
    """Output of a single-bit gate from its input values (None where unknown)."""
    if t == '$_NOT_':
        return None if ins.get('A') is None else 1 - ins['A']
    if t == '$_MUX_':
        a, b_, sel = ins.get('A'), ins.get('B'), ins.get('S')
        if sel is not None:
            return a if sel == 0 else b_
        if a is not None and a == b_:
            return a
        return None
    a, b_ = ins.get('A'), ins.get('B')
    if t == '$_AND_' and (a == 0 or b_ == 0):
        return 0
    if t == '$_OR_' and (a == 1 or b_ == 1):
        return 1
    if a is None or b_ is None:
        return None
    return {'$_AND_': a & b_, '$_OR_': a | b_, '$_XOR_': a ^ b_, '$_NAND_': 1 - (a & b_),
            '$_NOR_': 1 - (a | b_), '$_XNOR_': 1 - (a ^ b_), '$_ANDNOT_': a & (1 - b_),
            '$_ORNOT_': a | (1 - b_)}.get(t)


def propagate_constants(cells):
    """Forward constant propagation over single-bit gates and reset flops. A net is constant when its
    value follows from constant inputs. A reset flop bit is constant c when every value it can load is
    c: its enable is constant 0 (it never loads), or its D input evaluates to c under the hypothesis
    that the flop itself holds c (so a hold mux between Q and the constant c is covered). Flops with no
    reset never qualify. Returns net -> 0|1."""
    val = {}
    drv = {}
    for c in cells.values():
        dirs = c.get('port_directions', {})
        for port, bits in c['connections'].items():
            for b in bits:
                if b in ('0', '1'):
                    val[b] = int(b)
            if dirs.get(port) == 'output':
                for b in bits:
                    if isinstance(b, int):
                        drv.setdefault(b, []).append(c)

    def eval_net(net, hyp, depth, memo):
        if net in ('0', '1'):
            return int(net)
        if net in val:
            return val[net]
        if net in hyp:
            return hyp[net]
        if net in memo:
            return memo[net]
        if depth == 0:
            return None
        memo[net] = None
        res = None
        for c in drv.get(net, []):
            if c['type'] not in GATES:
                continue
            dirs = c.get('port_directions', {})
            ins = {p: (eval_net(bits[0], hyp, depth - 1, memo) if bits else None)
                   for p, bits in c['connections'].items() if dirs.get(p) == 'input'}
            res = gate_result(c['type'], ins)
            if res is not None:
                break
        memo[net] = res
        return res

    changed = True
    while changed:
        changed = False
        for c in cells.values():
            t = c['type']
            dirs = c.get('port_directions', {})
            conn = c['connections']
            if t in FLOP_RESET:
                qs = conn.get('Q', [])
                ds = conn.get('D', [])
                if len(qs) != 1 or len(ds) != 1 or not isinstance(qs[0], int) or qs[0] in val:
                    continue
                q, r = qs[0], FLOP_RESET[t]
                en = conn.get('E', [None])[0] if t.startswith('$_DFFE') else None
                if en is not None and eval_net(en, {}, 8, {}) == 0:
                    val[q] = r
                    changed = True
                    continue
                if eval_net(ds[0], {q: r}, 8, {}) == r:
                    val[q] = r
                    changed = True
                continue
            if t not in GATES:
                continue
            outs = [b for p, bits in conn.items() if dirs.get(p) == 'output' for b in bits]
            if len(outs) != 1 or not isinstance(outs[0], int) or outs[0] in val:
                continue
            ins = {p: (eval_net(bits[0], {}, 8, {}) if bits else None)
                   for p, bits in conn.items() if dirs.get(p) == 'input'}
            r = gate_result(t, ins)
            if r is not None:
                val[outs[0]] = r
                changed = True
    return val


def prefix_for(hier):
    rest = hier[len('TOP.polyglot'):] if hier.startswith('TOP.polyglot') else None
    if rest is None:
        return None
    rest = rest.lstrip('.')
    return (rest + '.') if rest else ''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('flat')
    ap.add_argument('merged')
    ap.add_argument('--examples', type=int, default=5)
    ap.add_argument('--groups', type=int, default=15)
    ap.add_argument('--json-out')
    ap.add_argument('--chip-dat', help='merged .dat of chip-level (polyglot top) stimulus only')
    a = ap.parse_args()
    flat = json.load(open(a.flat))
    m, cells, driver, ports = build(flat)
    netnames = {k: v['bits'] for k, v in m['netnames'].items()}
    out_roots = []
    for o in OUTPUTS:
        out_roots += ports[o]
    C = cone(cells, driver, out_roots)
    const_val = propagate_constants(cells)
    # undriven nets: referenced as a cell input, with no driving cell and not a top-level input
    driven = set(driver.keys())
    for pname, p in m['ports'].items():
        if p.get('direction') == 'input':
            driven.update(b for b in p['bits'] if isinstance(b, int))
    undriven = set()
    for c in cells.values():
        dirs = c.get('port_directions', {})
        for port, bits in c['connections'].items():
            if dirs.get(port) == 'input':
                for b in bits:
                    if isinstance(b, int) and b not in driven:
                        undriven.add(b)
    for b in undriven:
        const_val.setdefault(b, 'x')
    print('undriven nets feeding cells:', len(undriven))
    toggles, _ = cov_report.load(a.merged)

    stats = collections.defaultdict(collections.Counter)
    examples = collections.defaultdict(lambda: collections.defaultdict(list))
    unmapped = []
    holes = collections.defaultdict(collections.Counter)  # (hier,sig,dir) -> uncovered count
    point_rows = []
    for (mod, hier, sig, bit, direction), count in toggles.items():
        pre = prefix_for(hier)
        if pre is None:
            continue
        name = pre + sig
        cls = None
        if name in netnames and bit < len(netnames[name]):
            b = netnames[name][bit]
            if b in ('0', '1') or (isinstance(b, int) and b in const_val):
                cls = 'CONST'
            elif b == 'x':
                cls = 'CONST'
                stats[hier]['undriven'] += 1
            elif isinstance(b, int) and b not in C:
                cls = 'UNOBS'
            else:
                cls = 'LIVE'
        else:
            cls = 'UNMAPPED'
            if len(unmapped) < 10:
                unmapped.append(f'{hier} {sig}[{bit}] {direction}')
        stats[hier]['points'] += 1
        stats[hier]['unmapped' if cls == 'UNMAPPED' else cls.lower()] += 1
        if count > 0:
            stats[hier]['hit_all'] += 1
            if cls != 'CONST':
                stats[hier]['hit_nonconst'] += 1
        if cls in ('CONST', 'UNOBS') and len(examples[hier][cls]) < a.examples:
            examples[hier][cls].append(f'{sig}[{bit}] {direction}')
        if cls == 'LIVE' or cls == 'UNMAPPED':
            if count > 0:
                stats[hier]['hit'] += 1
            else:
                holes[hier][(sig, direction)] += 1
    print('UNMAPPED coverage points:', sum(s['unmapped'] for s in stats.values()), 'first 10:', unmapped)
    print('cone size (nets):', len(C))
    print('sanity: lcu.pins[24..31] CONST?')
    for lcu in ('pio_block.sm.lcu', 'pio_block.sm_0.lcu', 'pio_block.sm_1.lcu'):
        n = lcu + '.pins'
        if n in netnames:
            bits = netnames[n]
            print('  %s bits 24..31:' % n, [bits[i] for i in range(24, 32)])
        else:
            print('  %s: no netname' % n)
    n = 'pio_block.sm_0.lvl_new_val'
    if n in netnames:
        b = netnames[n][20]
        print('sanity: sm_0.lvl_new_val[20] net', b, 'in cone:', b in C if isinstance(b, int) else 'const')
    n = 'pio_block.pins_out'
    if n in netnames:
        bits = netnames[n]
        inc = [isinstance(bits[i], int) and bits[i] in C for i in range(32)]
        print('sanity: pins_out bit in cone (0..15):', inc[:16])
        print('sanity: pins_out[0..14] all in cone:', all(inc[:15]), '| pins_out[15] in cone:', inc[15])
    else:
        print('sanity: pins_out has no netname')
    print('constant-propagated nets:', len(const_val))
    print('pins_in bits 24..31:', [netnames['pio_block.pins_in'][i] for i in range(24, 32)] if 'pio_block.pins_in' in netnames else 'no netname')
    for hier in sorted(stats):
        s = stats[hier]
        print(hier, dict(s))
    def const_literal(key):
        hier, sig, bit = key[1], key[2], key[3]
        pre = prefix_for(hier)
        if pre is None or pre + sig not in netnames or bit >= len(netnames[pre + sig]):
            return False
        return netnames[pre + sig][bit] in ('0', '1', 'x')
    # chip-level sources: must be 0. pio_block-top-only hits are informational.
    if a.chip_dat:
        chip_toggles, _ = cov_report.load(a.chip_dat)
        chip_keys = {k[1:]: c for k, c in chip_toggles.items()}
        n_chip = sum(1 for k, c in chip_toggles.items() if c > 0 and const_literal(k))
        print('CONST points hit by chip-level sources (must be 0):', n_chip)
    else:
        chip_keys = None
        print('CONST points hit by chip-level sources: not computed (no --chip-dat)')
    n_pio_only = sum(1 for k, c in toggles.items()
                     if c > 0 and const_literal(k)
                     and (chip_keys is None or chip_keys.get(k[1:], 0) == 0))
    print('CONST points hit only by pio_block-top stimulus (informational, not a failure):', n_pio_only)
    if a.json_out:
        json.dump({h: dict(stats[h]) for h in stats}, open(a.json_out, 'w'), indent=1)
    for hier in sorted(examples):
        for cls in ('CONST', 'UNOBS'):
            if examples[hier][cls]:
                print('EXAMPLES', hier, cls, examples[hier][cls])
    # top hole groups per instance (uncovered, not CONST/UNOBS)
    for hier in sorted(holes):
        top = holes[hier].most_common(a.groups)
        print('HOLES', hier, [(f'{s}', d, n) for (s, d), n in top])


if __name__ == '__main__':
    main()
