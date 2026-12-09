#!/usr/bin/env python3
"""Stratified sample of the survivors for the equivalence check.

usage: sample.py SUMMARY N SEED OUT

SUMMARY is build/summary.txt from run.sh (its "survivors (both benches pass)" section). The
survivors are grouped by module. Each module gets at least one slot if it has survivors, the rest
are allocated in proportion to its size (largest remainder). Within a module the ids are drawn
without replacement by random.Random(SEED). The ids are written one per line to OUT.
"""
import random
import re
import sys
from collections import defaultdict


def survivors(path):
    out = []
    in_sec = False
    for line in open(path):
        if line.startswith("survivors (both benches pass)"):
            in_sec = True
            continue
        if in_sec and line.startswith(("ABORT", "undecided")):
            break
        m = re.match(r"^\s+(\d+)\s+kind=\S+\s+module=(\S+)", line)
        if in_sec and m:
            out.append((int(m.group(1)), m.group(2)))
    return out


def main():
    summary, n, seed, dst = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    surv = survivors(summary)
    by_mod = defaultdict(list)
    for sid, mod in surv:
        by_mod[mod].append(sid)
    total = len(surv)
    if total <= n:
        chosen = [i for m in by_mod for i in by_mod[m]]
    else:
        mods = sorted(by_mod)
        alloc = {m: 1 for m in mods}
        left = n - len(mods)
        raw = {m: left * len(by_mod[m]) / total for m in mods}
        for m in mods:
            alloc[m] += int(raw[m])
        rest = n - sum(alloc.values())
        for m in sorted(mods, key=lambda m: raw[m] - int(raw[m]), reverse=True)[:rest]:
            alloc[m] += 1
        rng = random.Random(seed)
        chosen = []
        for m in mods:
            pool = sorted(by_mod[m], key=int)
            chosen += rng.sample(pool, min(alloc[m], len(pool)))
    with open(dst, "w") as f:
        f.write("\n".join(str(c) for c in sorted(chosen, key=int)) + "\n")
    print("survivors %d; sampled %d (seed %d): %s" % (
        total, len(chosen), seed, " ".join("%s=%d" % (m, sum(1 for s in chosen if s in by_mod[m]))
                                           for m in sorted(by_mod))))


if __name__ == "__main__":
    main()
