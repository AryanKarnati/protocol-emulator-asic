#!/usr/bin/env python3
"""Publish the gate-level test results as GitHub annotations.

The gl_test job's log needs repository admin rights to read, so a failing GL run shows only
"exit code 2" to everyone else. This prints one notice with the counts and one error per
failing test (name, file, line and the start of the failure message), read from the cocotb
results files the GL test leaves in test/.
"""
import glob
import os
import sys
import xml.etree.ElementTree as ET


def esc(text):
    return text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def main():
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "test")
    files = sorted(glob.glob(os.path.join(root, "results.xml")) +
                   glob.glob(os.path.join(root, "*results*.xml")))
    files = list(dict.fromkeys(files))
    if not files:
        print(f"::warning title=GL test results::no results.xml under {os.path.normpath(root)}")
        return 0
    passed, failed, skipped = [], [], 0
    for path in files:
        try:
            tree = ET.parse(path)
        except ET.ParseError as exc:
            print(f"::warning title=GL test results::{os.path.basename(path)} unreadable: {exc}")
            continue
        for case in tree.iter("testcase"):
            name = f"{case.get('classname', '')}.{case.get('name', '')}".strip(".")
            bad = case.find("failure")
            if bad is None:
                bad = case.find("error")
            if case.find("skipped") is not None:
                skipped += 1
            elif bad is not None:
                text = (bad.get("message") or "") + "\n" + (bad.text or "")
                failed.append((name, case.get("file", ""), case.get("lineno", ""), text.strip()))
            else:
                passed.append(name)
    print("::notice title=GL test results::" + esc(
        f"{len(passed)} passed, {len(failed)} failed, {skipped} skipped "
        f"(files: {', '.join(os.path.basename(f) for f in files)})\n"
        f"passed: {' '.join(passed)[:3000]}"))
    for name, path, line, text in failed[:9]:
        print(f"::error title=GL test failed: {name}::" + esc(f"{path}:{line}\n{text[:1500]}"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
