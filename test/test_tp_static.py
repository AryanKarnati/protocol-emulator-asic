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

    def test_sd_checker_crcs_against_known_vectors(self):
        """tp_sd_check.py's CRCs (the checker shares no code with the card model or the host port): CMD0 and CMD8 command
        CRC7 (0x4A, 0x43: the well-known 0x95 and 0x87 command bytes), and the CCITT CRC16 against the standard library's."""
        import binascii
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        import tp_sd_check as c
        bits = lambda b: [int(x) for x in "".join(format(v, "08b") for v in b)]
        self.assertEqual(c.crc7(bits([0x40, 0, 0, 0, 0])), 0x4A)
        self.assertEqual(c.crc7(bits([0x48, 0, 0, 1, 0xAA])), 0x43)
        for data in (b"\x12\x34", bytes(range(64)), bytes((i * 7 + 3) & 0xFF for i in range(512))):
            self.assertEqual(c.crc16(bits(data)), binascii.crc_hqx(data, 0))

    def test_spdif_decoder_on_a_hand_built_subframe(self):
        """tp_spdif.py on a subframe written out by hand from the standard's layout (preamble M after a low level, audio
        0x000001, V = U = C = 0, parity 1 so the 28 bits are even): biphase-mark, a 1 has a mid-cell transition."""
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        import tp_spdif
        levels = []
        cur = 1  # the level before the subframe; the M preamble's first half-cell must differ from it
        pre = (0, 0, 0, 1, 1, 1, 0, 1)  # M after a high level: the table's (1,1,1,0,0,0,1,0) inverted
        levels += list(pre)
        cur = pre[-1]
        bits = [1] + [0] * 23 + [0, 0, 0] + [1]  # audio LSB first, V, U, C, P (even parity over the 28 bits)
        for b in bits:
            cur = 1 - cur
            levels.append(cur)
            if b:
                cur = 1 - cur
            levels.append(cur)
        t_first_rise = levels.index(1)
        got = tp_spdif.decode(lambda t: levels[int(t)], t_first_rise, 1.0, 1)[0]
        self.assertEqual(got, {"pre": "M", "audio": 1, "v": 0, "u": 0, "c": 0, "parity_ok": True, "bmc_ok": True})


if __name__ == "__main__":
    unittest.main()
