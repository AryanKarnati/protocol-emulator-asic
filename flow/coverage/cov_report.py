#!/usr/bin/env python3
"""Summarise a merged Verilator coverage file: toggle and line coverage per instance and per module.

Usage:
  cov_report.py MERGED.dat [--exclusions FILE] [--holes-out FILE] [--json OUT.json]

Metrics (Verilator's own point definitions):
  toggle points: one per bit and direction (sig[b]:0->1 and sig[b]:1->0). Covered when hit.
  line points:   one per line-coverage point, as verilator_coverage counts them.

Exclusion categories (exclusions.txt, one per line: MODULE SIGNAL BITS CATEGORY REASON):
  CONST  the contract makes the bit constant (tie-off, write mask, cut, field layout, Manchester only
         under cut 2). Excluded from the denominator in the "excl. CONST" figure.
  UNOBS  the host can store the bit, the chip stores it and it has no effect (documented). Excluded in
         the "excl. CONST+UNOBS" figure only, and reported as its own count.
  UNSUP  reachable, but the configuration is unsupported (documented). Never excluded: it is a hole
         until a test reaches it.
A point is HOLE when it has no exclusion and was not hit.

Per-instance numbers are the headline. The per-module union counts a point covered when any instance
of that module covers it. Time-0 start-up transitions are not counted: the driver zeroes the counters
when the stimulus first leaves reset.
"""
import argparse
import collections
import json
import re
import sys

CATEGORIES = ('CONST', 'UNOBS', 'UNSUP')


def parse_fields(line):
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
    lines = {}    # (module, hier, file, line, obj, S) -> count
    with open(path, errors='replace') as f:
        for raw in f:
            if not raw.startswith('C '):
                continue
            d, count = parse_fields(raw.rstrip('\n'))
            if d is None:
                continue
            page = d.get('page', '')
            hier = d.get('h', '')
            if page.startswith('v_toggle/'):
                mod = page[len('v_toggle/'):]
                sig_bit, direction = d.get('o', '').rsplit(':', 1)
                m = re.match(r'^(.*)\[(\d+)\]$', sig_bit)
                sig, bit = (m.group(1), int(m.group(2))) if m else (sig_bit, 0)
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
            parts = s.split(None, 4)
            if len(parts) < 5 or parts[3] not in CATEGORIES:
                sys.exit(f'bad exclusion line (need MODULE SIGNAL BITS CATEGORY REASON): {s}')
            mod, sig, bits, cat, reason = parts
            if bits == '*':
                rng = None
            elif '-' in bits:
                lo, hi = bits.split('-')
                rng = (int(lo), int(hi))
            else:
                rng = (int(bits), int(bits))
            ex.append((mod, sig, rng, cat, reason))
    return ex


def category(ex, mod, sig, bit):
    for m, s, rng, cat, _ in ex:
        if m == mod and s == sig and (rng is None or rng[0] <= bit <= rng[1]):
            return cat
    return None


def pct(a, b):
    return 100.0 * a / b if b else float('nan')


class Tally:
    """Toggle counts: total points, covered points, and the same with CONST and CONST+UNOBS removed."""

    def __init__(self):
        self.tot = self.cov = 0
        self.tot_c = self.cov_c = 0     # without CONST
        self.tot_cu = self.cov_cu = 0   # without CONST and UNOBS
        self.unsup = 0

    def add(self, cat, hit):
        self.tot += 1
        self.cov += hit
        if cat != 'CONST':
            self.tot_c += 1
            self.cov_c += hit
        if cat not in ('CONST', 'UNOBS'):
            self.tot_cu += 1
            self.cov_cu += hit
        if cat == 'UNSUP':
            self.unsup += 1


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('merged')
    ap.add_argument('--exclusions')
    ap.add_argument('--holes-out')
    ap.add_argument('--json')
    a = ap.parse_args()

    toggles, lines = load(a.merged)
    ex = load_exclusions(a.exclusions)

    inst = collections.defaultdict(Tally)       # (mod, hier)
    union = collections.defaultdict(Tally)      # mod
    missing = collections.defaultdict(set)      # (mod, sig, bit, dir) -> instances that missed it
    seen_inst = collections.defaultdict(set)    # (mod, sig, bit, dir) -> instances seen
    for (mod, hier, sig, bit, direction), cnt in toggles.items():
        cat = category(ex, mod, sig, bit)
        hit = 1 if cnt > 0 else 0
        inst[(mod, hier)].add(cat, hit)
        seen_inst[(mod, sig, bit, direction)].add(hier)
        if not hit:
            missing[(mod, sig, bit, direction)].add(hier)
    # union: a point is covered when any instance covers it
    union_hit = collections.defaultdict(int)
    for (mod, hier, sig, bit, direction), cnt in toggles.items():
        union_hit[(mod, sig, bit, direction)] |= 1 if cnt > 0 else 0
    for (mod, sig, bit, direction), hit in union_hit.items():
        union[mod].add(category(ex, mod, sig, bit), hit)

    line_inst = collections.defaultdict(lambda: [0, 0])
    line_mod = collections.defaultdict(lambda: [0, 0])
    line_union_hit = {}
    for key, cnt in lines.items():
        mod, hier = key[0], key[1]
        hit = 1 if cnt > 0 else 0
        line_inst[(mod, hier)][0] += hit
        line_inst[(mod, hier)][1] += 1
        pt = (mod,) + key[2:]
        line_union_hit[pt] = line_union_hit.get(pt, 0) | hit
    for pt, hit in line_union_hit.items():
        line_mod[pt[0]][0] += hit
        line_mod[pt[0]][1] += 1

    out = []
    w = out.append
    w('## Per instance (headline). toggle: raw / excl. CONST / excl. CONST+UNOBS; UNSUP stays in every figure')
    w('| instance | module | toggle % raw | toggle % excl. CONST | toggle % excl. CONST+UNOBS | '
      'toggle covered/total (raw) | UNSUP points | line % | line covered/total |')
    w('| --- | --- | --- | --- | --- | --- | --- | --- | --- |')
    for k in sorted(inst):
        t = inst[k]
        l = line_inst.get(k, [0, 0])
        w(f'| {k[1]} | {k[0]} | {pct(t.cov, t.tot):.2f} | {pct(t.cov_c, t.tot_c):.2f} | '
          f'{pct(t.cov_cu, t.tot_cu):.2f} | {t.cov}/{t.tot} | {t.unsup} | {pct(l[0], l[1]):.2f} | {l[0]}/{l[1]} |')
    w('')
    w('## Per module, union over instances (beside the headline, not instead of it)')
    w('| module | toggle % raw | toggle % excl. CONST | toggle % excl. CONST+UNOBS | toggle covered/total (raw) | '
      'UNSUP points | line % | line covered/total |')
    w('| --- | --- | --- | --- | --- | --- | --- | --- |')
    for mod in sorted(union):
        t = union[mod]
        l = line_mod.get(mod, [0, 0])
        w(f'| {mod} | {pct(t.cov, t.tot):.2f} | {pct(t.cov_c, t.tot_c):.2f} | {pct(t.cov_cu, t.tot_cu):.2f} | '
          f'{t.cov}/{t.tot} | {t.unsup} | {pct(l[0], l[1]):.2f} | {l[0]}/{l[1]} |')
    w('')
    # missed points, with the missing direction and the instances that missed it
    w('## Missed toggle points (category: HOLE if no exclusion; otherwise the exclusion category)')
    w('| module.signal[bit] | missing direction | category | instances missing / seen | missing instances | union covered | reason |')
    w('| --- | --- | --- | --- | --- | --- | --- |')
    rows = []
    for (mod, sig, bit, direction), who in missing.items():
        cat = category(ex, mod, sig, bit) or 'HOLE'
        reason = next((r for m, s, rng, c, r in ex if m == mod and s == sig and
                       (rng is None or rng[0] <= bit <= rng[1])), '')
        names = ','.join(sorted(h.replace('TOP.pio_block.', '') for h in who))
        covered = 'yes' if union_hit.get((mod, sig, bit, direction)) else 'no'
        rows.append((mod, sig, bit, direction, cat, len(who), len(seen_inst[(mod, sig, bit, direction)]), names, covered, reason))
    for mod, sig, bit, direction, cat, nmiss, nseen, names, covered, reason in sorted(rows):
        w(f'| {mod}.{sig}[{bit}] | {direction} | {cat} | {nmiss}/{nseen} | {names} | {covered} | {reason} |')
    text = '\n'.join(out) + '\n'
    sys.stdout.write(text)
    if a.holes_out:
        with open(a.holes_out, 'w') as f:
            f.write(text)
    if a.json:
        with open(a.json, 'w') as f:
            json.dump({
                'instance': {f'{k[0]}|{k[1]}': vars(v) for k, v in inst.items()},
                'union': {k: vars(v) for k, v in union.items()},
                'line_instance': {f'{k[0]}|{k[1]}': v for k, v in line_inst.items()},
                'line_union': {k: v for k, v in line_mod.items()},
            }, f, indent=1)


if __name__ == '__main__':
    main()
