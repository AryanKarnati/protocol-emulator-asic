#!/usr/bin/env python3
"""Writes MANIFEST.md: the pinned sources (commit, tag, licence) and the sha256 of every vendored file.
usage: manifest.py [--check]   (--check fails if a vendored file differs from the manifest)"""
import hashlib
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = [
    ("pico-extras", "https://github.com/raspberrypi/pico-extras", "sdk-2.3.1",
     "52fd7a786ce47c989afeaee67e0c6aebee56ed2d", "BSD-3-Clause (pico-extras/LICENSE.TXT)"),
    ("Adafruit_CircuitPython_PIOASM", "https://github.com/adafruit/Adafruit_CircuitPython_PIOASM", "1.3.8",
     "4c47f966aeea7983783e2f1e08641d5ef15abd74", "MIT (Adafruit_CircuitPython_PIOASM/LICENSE)"),
    ("micropython", "https://github.com/micropython/micropython", "v1.29.0",
     "0fd6c573ea815774668bbb16b8e197c8822368b2", "MIT (micropython/LICENSE)"),
]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def build():
    out = ["# Third-party sources (block 7 ruling 5)", "",
           "Files here are copies, byte for byte, of the pinned upstream files (tools/vendor.sh copies them; nothing is "
           "edited). `generated/` (pioasm 2.3.1 output), `shims/`, `tools/`, `dune` and `triage.json` are this project's.", ""]
    for d, url, tag, commit, lic in SRC:
        out += [f"## {d}", "", f"- repository: {url}", f"- tag: {tag}", f"- commit: {commit}", f"- licence: {lic}", "",
                "| path | sha256 |", "|---|---|"]
        for p in sorted((ROOT / d).rglob("*")):
            if p.is_file() and "__pycache__" not in p.parts and p.suffix != ".pyc":
                out.append(f"| {p.relative_to(ROOT / d)} | {sha(p)} |")
        out.append("")
    return "\n".join(out)


if __name__ == "__main__":
    text = build()
    m = ROOT / "MANIFEST.md"
    if "--check" in sys.argv:
        sys.exit(0 if m.exists() and m.read_text() == text else 1)
    m.write_text(text)
