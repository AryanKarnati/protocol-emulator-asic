#!/usr/bin/env python3
"""Checks the cocotb reference run (run.sh) against the exclusion list.

usage: check_cocotb_ref.py RESULTS_XML EXCLUDE_REGEX_BODY

Every test in the results that is not excluded must pass. Prints "ran N, kept K, excluded E",
one "FAILED name" line per failing kept test, then PASS or FAIL. A missing or unreadable results
file prints "ERROR no results" and FAIL.
"""
import re
import sys
import xml.etree.ElementTree as ET


def main():
    path, ex = sys.argv[1], sys.argv[2]
    out = sys.argv[3] if len(sys.argv) > 3 else None
    excl = re.compile(r"^(?:.*\.)?(%s)$" % ex) if ex else None
    try:
        cases = list(ET.parse(path).iter("testcase"))
    except Exception as e:  # missing file, bad XML
        print("ERROR no results: %s" % e)
        print("FAIL")
        return
    kept = [c for c in cases if not (excl and excl.match(c.get("name", "")))]
    bad = [c.get("name") for c in kept if c.find("failure") is not None or c.find("error") is not None]
    print("ran %d, kept %d, excluded %d" % (len(cases), len(kept), len(cases) - len(kept)))
    for b in bad:
        print("FAILED %s" % b)
    verdict = "FAIL" if bad or not kept else "PASS"
    if out and verdict == "PASS":
        # The kept test names, comma-separated, for COCOTB_TESTCASE (no shell-special characters).
        with open(out, "w") as f:
            f.write(",".join(c.get("name") for c in kept) + "\n")
    print(verdict)


if __name__ == "__main__":
    main()
