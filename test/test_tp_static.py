# SPDX-License-Identifier: Apache-2.0
import sys
sys.dont_write_bytecode = True
#
# Simulator-free checks of the third-party programs (docs/third_party.md): the vendored files are the pinned ones
# (MANIFEST.md in sync), every pico-extras .pio that pioasm 2.3.1 assembles has its JSON on file, and the static triage
# (programs/third_party/triage.json) accounts for every example file. `make tp-static`.
import json
import subprocess
import sys
import unittest
from pathlib import Path

TP = Path(__file__).resolve().parent.parent / "programs" / "third_party"


class ThirdPartyStatic(unittest.TestCase):
    def test_manifest_in_sync(self):
        r = subprocess.run([sys.executable, "-B", str(TP / "tools" / "manifest.py"), "--check"])
        self.assertEqual(r.returncode, 0, "MANIFEST.md differs from the vendored files: run tools/manifest.py")

    def test_pioasm_json_present(self):
        t = json.load(open(TP / "triage.json"))
        names = {Path(p["file"]).stem for p in t["pico-extras"] if p.get("assembles")}
        for n in names:
            self.assertTrue((TP / "generated" / f"{n}.pioasm.json").exists(), n)
        for f in (TP / "generated").glob("*.pioasm.json"):
            self.assertEqual(json.load(open(f))["pioASMVersion"], "2.3.1", f.name)

    def test_triage_accounts_for_every_file(self):
        t = json.load(open(TP / "triage.json"))
        cp = {Path(e["file"]).name for e in t["Adafruit_CircuitPython_PIOASM"]}
        mp = {Path(e["file"]).name for e in t["micropython"]}
        self.assertEqual(cp, {p.name for p in (TP / "Adafruit_CircuitPython_PIOASM" / "examples").glob("*.py")})
        self.assertEqual(mp, {p.name for p in (TP / "micropython" / "examples" / "rp2").glob("*.py")})
        self.assertEqual(len(cp), 19)
        self.assertEqual(len(mp), 9)  # pwm_fade.py is not PIO
        pe = [p for p in t["pico-extras"]]
        self.assertEqual([p["file"].split("/")[-1] for p in pe if not p.get("assembles")], ["control.pio"])
        self.assertEqual(sum(1 for p in pe if p.get("assembles")), 11)

    def test_control_pio_error_recorded(self):
        t = json.load(open(TP / "triage.json"))
        c = next(p for p in t["pico-extras"] if p["file"].endswith("control.pio"))
        self.assertFalse(c["assembles"])
        self.assertTrue(c["error"])

    def test_no_pio_v1_in_tested_programs(self):
        t = json.load(open(TP / "triage.json"))
        for p in t["pico-extras"]:
            if p.get("assembles"):
                self.assertEqual(p["pio_version"], 0, p["program"])


if __name__ == "__main__":
    unittest.main()
