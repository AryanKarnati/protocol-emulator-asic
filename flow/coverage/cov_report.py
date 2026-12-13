#!/usr/bin/env python3
"""Summarise a merged Verilator coverage file: line and toggle % per module and per instance.

Usage:
  cov_report.py MERGED.dat [--exclusions FILE] [--untoggled MODULE[,MODULE]] [--json OUT.json]

Metrics (Verilator's own point definitions):
  toggle points: one per bit and direction (sig[b]:0->1 and sig[b]:1->0). Covered when hit.
  line points:   one per line-coverage point (block, if, else, ...) as verilator_coverage counts them.

Exclusions file: one entry per line, "MODULE SIGNAL BIT_OR_STAR REASON...". BIT_OR_STAR is a
bit number, a range lo-hi, or "*" for every bit of the signal. An excluded toggle point
is removed from the denominator in the "excl." figures; line points are not excluded.
Lines starting with "#" are comments.
"""
import argparse
import collections
import json
import re
import sys


def parse_fields(line):
    # C '\x01k\x02v\x01k\x02v...' count
    m = re.match(r"^C '(.*)' (\d+)\s*$", line)
    if not m:
        return None, None
    body, count = m.group(1), int(m.group(2))
    d = {}
    for field in body.split('\x01'):
        if '\x02' in field:
            k, v = field.split('\x02', 1)
            d[k] = v
    return d, count


def load(path):
    toggles = {}  # (module, hier, sig, bit, dir) -> count
    lines = {}    # (module, hier, file, line, obj) -> count
    with open(path, errors='replace') as f:
        for raw in f:
            if not raw.startswith('C '):
                continue
            d, count = parse_fields(raw.rstrip('\n'))
            if d is None:
                continue
            page = d.get('page', '')
            hier = d.get('h', '')
            kind = d.get('t', '')
            if page.startswith('v_toggle/'):
                mod = page[len('v_toggle/'):]
                obj = d.get('o', '')
                sig_bit, direction = obj.rsplit(':', 1)
                m = re.match(r'^(.*)\[(\d+)\]$', sig_bit)
                if m:
                    sig, bit = m.group(1), int(m.group(2))
                else:
                    sig, bit = sig_bit, 0
                key = (mod, hier, sig, bit, direction)
                toggles[key] = toggles.get(key, 0) + count
            elif page.startswith('v_line/'):
                mod = page[len('v_line/'):]
                key = (mod, hier, d.get('f', ''), d.get('l', ''), d.get('o', ''), d.get('S', ''))
                lines[key] = lines.get(key, 0) + count
    return toggles, lines


def load_exclusions(path):
    ex = []
    if not path:
        return ex
    with open(path) as f:
        for raw in f:
            s = raw.strip()
            if not s or s.startswith('#'):
                continue
            parts = s.split(None, 3)
            if len(parts) < 4:
                sys.exit(f'bad exclusion line: {s}')
            mod, sig, bits, reason = parts
            if bits == '*':
                rng = None
            elif '-' in bits:
                lo, hi = bits.split('-')
                rng = (int(lo), int(hi))
            else:
                rng = (int(bits), int(bits))
            ex.append((mod, sig, rng, reason))
    return ex


def excluded(ex, mod, sig, bit):
    for m, s, rng, _ in ex:
        if m == mod and s == sig and (rng is None or rng[0] <= bit <= rng[1]):
            return True
    return False


def pct(a, b):
    return 100.0 * a / b if b else float('nan')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('merged')
    ap.add_argument('--exclusions')
    ap.add_argument('--untoggled', default='sm,lcu')
    ap.add_argument('--json')
    a = ap.parse_args()

    toggles, lines = load(a.merged)
    ex = load_exclusions(a.exclusions)

    # per module and per instance: toggle (raw and with exclusions), line
    per_mod = collections.defaultdict(lambda: [0, 0, 0, 0])  # tog_cov, tog_tot, tog_excl_cov, tog_excl_tot
    per_inst = collections.defaultdict(lambda: [0, 0, 0, 0])
    line_mod = collections.defaultdict(lambda: [0, 0])
    line_inst = collections.defaultdict(lambda: [0, 0])
    unt = collections.defaultdict(lambda: collections.defaultdict(list))  # module -> sig -> [(hier,bit,dir)]
    # keys: (mod, hier, sig, bit, dir): toggles dict has only hit or seen points; the full set of
    # points is the union over instances, so count each instance's points from the point list.
    points = set(toggles.keys())
    for key, cnt in toggles.items():
        mod, hier, sig, bit, direction = key
        ex_flag = excluded(ex, mod, sig, bit)
        hit = 1 if cnt > 0 else 0
        for tgt, k in ((per_mod, mod), (per_inst, (mod, hier))):
            r = tgt[k]
            r[1] += 1
            r[0] += hit
            if not ex_flag:
                r[3] += 1
                r[2] += hit
        if cnt == 0 and mod in a.untoggled.split(','):
            unt[mod][sig].append((hier, bit, direction))
    for key, cnt in lines.items():
        mod, hier = key[0], key[1]
        hit = 1 if cnt > 0 else 0
        line_mod[mod][0] += hit
        line_mod[mod][1] += 1
        line_inst[(mod, hier)][0] += hit
        line_inst[(mod, hier)][1] += 1

    out = []
    w = out.append
    w('## Per module (toggle points = bit x direction; excl. = with exclusions)')
    w('| module | toggle % | toggle covered/total | toggle % excl. | line % | line covered/total |')
    w('| --- | --- | --- | --- | --- | --- |')
    for mod in sorted(set(per_mod) | set(line_mod)):
        t = per_mod.get(mod, [0, 0, 0, 0])
        l = line_mod.get(mod, [0, 0])
        w(f'| {mod} | {pct(t[0], t[1]):.2f} | {t[0]}/{t[1]} | {pct(t[2], t[3]):.2f} | '
          f'{pct(l[0], l[1]):.2f} | {l[0]}/{l[1]} |')
    w('')
    w('## Per instance')
    w('| instance | module | toggle % | toggle covered/total | toggle % excl. | line % | line covered/total |')
    w('| --- | --- | --- | --- | --- | --- | --- |')
    for k in sorted(set(per_inst) | set(line_inst)):
        mod, hier = k
        t = per_inst.get(k, [0, 0, 0, 0])
        l = line_inst.get(k, [0, 0])
        w(f'| {hier} | {mod} | {pct(t[0], t[1]):.2f} | {t[0]}/{t[1]} | {pct(t[2], t[3]):.2f} | '
          f'{pct(l[0], l[1]):.2f} | {l[0]}/{l[1]} |')
    w('')
    w('## Untoggled toggle points in ' + a.untoggled)
    for mod in sorted(unt):
        for sig in sorted(unt[mod]):
            items = unt[mod][sig]
            bits = sorted({b for _, b, _ in items})
            insts = sorted({h for h, _, _ in items})
            dirs = sorted({d for _, _, d in items})
            ex_mark = 'EXCL' if all(excluded(ex, mod, sig, b) for b in bits) else ''
            w(f'- {mod}.{sig} bits {bits} dirs {dirs} instances {len(insts)} {ex_mark}')
    text = '\n'.join(out) + '\n'
    sys.stdout.write(text)
    if a.json:
        with open(a.json, 'w') as f:
            json.dump({
                'per_module': {k: v for k, v in per_mod.items()},
                'per_instance': {f'{k[0]}|{k[1]}': v for k, v in per_inst.items()},
                'line_module': {k: v for k, v in line_mod.items()},
                'line_instance': {f'{k[0]}|{k[1]}': v for k, v in line_inst.items()},
            }, f, indent=1)


if __name__ == '__main__':
    main()
