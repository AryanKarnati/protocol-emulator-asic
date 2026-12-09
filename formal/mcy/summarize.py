#!/usr/bin/env python3
"""Summarises an mcy run of formal/mcy/config.mcy.

usage: summarize.py LIST_FILE

LIST_FILE is the output of `mcy list --details -o FILE` in the project directory. Its entries:

  N: TAGS
    mutate -mode KIND -module M -cell C ... -src ...
    result from "cocotb": PASS|FAIL|ERROR
    result from "lockstep": PASS|FAIL|ABORT|ERROR

The entry `mutate -mode none` is the unmutated control, not a mutant. Every mutant falls in exactly
one class (a partition):

  strict kill  an observed difference: some bench reports FAIL
  ABORT        lockstep only: the Verilator model aborted (an assertion fired), no FAIL anywhere
  survived     both benches PASS
  undecided    anything else (an ERROR with no FAIL): a bench problem, not a result

Prints the control, the per-bench and overall rates, the survivors grouped by module and by
mutation kind, and the list of survivors and undecided mutants.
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


def classify(e):
    v = e["v"]
    if any(v.get(b) == "FAIL" for b in BENCHES):
        return "strict kill"
    if v.get("lockstep") == "ABORT":
        return "ABORT"
    if all(v.get(b) == "PASS" for b in BENCHES):
        return "survived"
    return "undecided"


def line_for(e):
    src = re.findall(r"-src (\S+)", e["mut"] or "")
    return "  %s  kind=%s  module=%s  cell=%s  signal=%s  src=%s" % (
        e["id"], field(e["mut"], "mode"), field(e["mut"], "module"), field(e["mut"], "cell"),
        field(e["mut"], "wire"), src[0] if src else "-")


def main():
    entries = parse(sys.argv[1])
    control = [e for e in entries if e["mut"] == "mutate -mode none"]
    mutants = [e for e in entries if e["mut"] != "mutate -mode none"]
    if control:
        print("control (unmutated chip): " + ", ".join(
            "%s %s" % (b, control[0]["v"].get(b, "MISSING")) for b in BENCHES))
    else:
        print("control (unmutated chip): NOT RUN")
    n = len(mutants)
    print("mutants: %d" % n)
    for b in BENCHES:
        c = Counter(e["v"].get(b, "MISSING") for e in mutants)
        k = c["FAIL"]
        print("%-9s strict kills %d of %d (%.1f%%); ABORT %d; survived %d; errors %d; missing %d" % (
            b, k, n, 100.0 * k / n if n else 0.0, c["ABORT"], c["PASS"], c["ERROR"], c["MISSING"]))
    classes = {e["id"]: classify(e) for e in mutants}
    cnt = Counter(classes.values())
    print("")
    print("strict kills (an observed difference, either bench): %d of %d (%.1f%%)" % (
        cnt["strict kill"], n, 100.0 * cnt["strict kill"] / n if n else 0.0))
    print("ABORT (lockstep model aborted, no output difference): %d" % cnt["ABORT"])
    print("survived (both benches PASS): %d of %d (%.1f%%)" % (
        cnt["survived"], n, 100.0 * cnt["survived"] / n if n else 0.0))
    print("undecided (an ERROR, no FAIL): %d" % cnt["undecided"])
    print("kill by both benches: %d; only cocotb: %d; only lockstep: %d" % (
        sum(1 for e in mutants if e["v"].get("cocotb") == "FAIL" and e["v"].get("lockstep") == "FAIL"),
        sum(1 for e in mutants if e["v"].get("cocotb") == "FAIL" and e["v"].get("lockstep") != "FAIL"),
        sum(1 for e in mutants if e["v"].get("lockstep") == "FAIL" and e["v"].get("cocotb") != "FAIL")))
    surv = [e for e in mutants if classes[e["id"]] == "survived"]
    print("")
    print("survivors by module:")
    for mod, k in Counter(field(e["mut"], "module") for e in surv).most_common():
        print("  %-12s %d" % (mod, k))
    print("survivors by mutation kind:")
    for kind, k in Counter(field(e["mut"], "mode") for e in surv).most_common():
        print("  %-8s %d" % (kind, k))
    print("")
    print("survivors (both benches pass): %d" % len(surv))
    for e in surv:
        print(line_for(e))
    ab = [e for e in mutants if classes[e["id"]] == "ABORT"]
    print("")
    print("ABORT (lockstep aborted, cocotb PASS): %d" % len(ab))
    for e in ab:
        print("  %s  %s" % (e["id"], e["mut"]))
    und = [e for e in mutants if classes[e["id"]] == "undecided"]
    print("")
    print("undecided: %d" % len(und))
    for e in und:
        print("  %s  %s  %s" % (e["id"], e["v"], e["mut"]))


if __name__ == "__main__":
    main()
