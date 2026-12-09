"""Merge cocotb JUnit result files into one, for `make proto-sigrok`.

usage: merge_results.py <out.xml> <in.xml>...

Each input is one simulation's results (one sigrok test). The output has one testsuite with
every run testcase (skipped ones are left out), and the failure and error counts summed. Exit
status 1 if any input had a failure or error, so the target fails even if a later step would pass.
"""

import sys
import xml.etree.ElementTree as ET


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    out, inputs = argv[1], argv[2:]
    suite = ET.Element("testsuite", name="proto-sigrok")
    tests = failures = errors = 0
    for path in inputs:
        root = ET.parse(path).getroot()
        for ts in root.iter("testsuite"):
            for tc in ts.iter("testcase"):
                if tc.find("skipped") is not None:
                    continue  # a skipped test (GATES=yes subset, or a filtered run) is not a result
                suite.append(tc)
                tests += 1
                if tc.find("failure") is not None:
                    failures += 1
                if tc.find("error") is not None:
                    errors += 1
    suite.set("tests", str(tests))
    suite.set("failures", str(failures))
    suite.set("errors", str(errors))
    ET.ElementTree(_wrap(suite)).write(out, encoding="utf-8", xml_declaration=True)
    print(f"{out}: {tests} tests, {failures} failures, {errors} errors")
    return 1 if failures or errors else 0


def _wrap(suite):
    root = ET.Element("testsuites")
    root.append(suite)
    return root


if __name__ == "__main__":
    sys.exit(main(sys.argv))
