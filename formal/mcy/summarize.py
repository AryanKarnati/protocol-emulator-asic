#!/usr/bin/env python3
"""Summarises an mcy run of formal/mcy/config.mcy.

usage: summarize.py LIST_FILE

LIST_FILE is the output of `mcy list --details -o FILE` in the project directory. Its entries:

  N: TAGS
    mutate -mode KIND -module M -cell C ... -src ...
    result from "cocotb": PASS|FAIL|ERROR
    result from "lockstep": PASS|FAIL|ERROR

The entry `mutate -mode none` is the unmutated control, not a mutant: it must pass both benches,
and it is reported apart from the kill rates. Prints the kill rate per bench and overall, the
errors, and the survivors (both benches pass) with their module, kind, signal and source.
"""
import re
import sys
from collections import Counter

BENCHES = ("cocotb", "lockstep")


def parse(path):
    entries = []
    cur = None
    for line in open(path):
        line = line.rstrip("\n")
        m = re.match(r"^(\d+): ", line)
        if m:
            cur = {"id": m.group(1), "mut": None, "v": {}}
            entries.append(cur)
            continue
        if cur is None:
            continue
        s = line.strip()
        if s.startswith("mutate "):
            cur["mut"] = s
        m = re.match(r'^result from "(\w+)": (\w+)$', s)
        if m:
            cur["v"][m.group(1)] = m.group(2)
    return entries


def field(mut, name):
    m = re.search(r"-%s (\S+)" % name, mut or "")
    return m.group(1) if m else "-"


def main():
    entries = parse(sys.argv[1])
    control = [e for e in entries if e["mut"] == "mutate -mode none"]
    mutants = [e for e in entries if e["mut"] != "mutate -mode none"]
    print("control (unmutated chip): " + ", ".join(
        "%s %s" % (b, e["v"].get(b, "MISSING")) for e in control for b in BENCHES) if control else
        "control (unmutated chip): NOT RUN")
    n = len(mutants)
    print("mutants: %d" % n)
    for b in BENCHES:
        c = Counter(e["v"].get(b, "MISSING") for e in mutants)
        k = c["FAIL"]
        print("%-9s killed %d of %d (%.1f%%); survived %d; errors %d; missing %d" % (
            b, k, n, 100.0 * k / n if n else 0.0, c["PASS"], c["ERROR"], c["MISSING"]))
    killed = [e for e in mutants if any(e["v"].get(b) == "FAIL" for b in BENCHES)]
    both = [e for e in mutants if all(e["v"].get(b) == "FAIL" for b in BENCHES)]
    surv = [e for e in mutants if all(e["v"].get(b) == "PASS" for b in BENCHES)]
    # Partition: killed (some bench FAIL), survived (both PASS), undecided (the rest: an ERROR or
    # MISSING with no FAIL). A mutant killed by one bench is never also counted as undecided.
    errs = [e for e in mutants if e not in killed and e not in surv]
    print("overall   killed %d of %d (%.1f%%); survived %d; undecided %d" % (
        len(killed), n, 100.0 * len(killed) / n if n else 0.0, len(surv), len(errs)))
    print("killed by both benches: %d; only cocotb: %d; only lockstep: %d" % (
        len(both),
        sum(1 for e in mutants if e["v"].get("cocotb") == "FAIL" and e["v"].get("lockstep") == "PASS"),
        sum(1 for e in mutants if e["v"].get("lockstep") == "FAIL" and e["v"].get("cocotb") == "PASS")))
    print("")
    print("survivors (both benches pass): %d" % len(surv))
    for e in surv:
        print(line_for(e))
    print("")
    print("undecided (not killed, not both PASS; an ERROR or MISSING verdict): %d" % len(errs))
    for e in errs:
        print("  %s  %s  %s" % (e["id"], e["v"], e["mut"]))


def line_for(e):
    src = re.findall(r"-src (\S+)", e["mut"] or "")
    return "  %s  kind=%s  module=%s  cell=%s  signal=%s  src=%s" % (
        e["id"], field(e["mut"], "mode"), field(e["mut"], "module"), field(e["mut"], "cell"),
        field(e["mut"], "wire"), src[0] if src else "-")


if __name__ == "__main__":
    main()
