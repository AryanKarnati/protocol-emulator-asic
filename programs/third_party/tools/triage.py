#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
#
# Static triage of every PIO program in the three pinned code bases (block 7, ruling 5).
# Each program is assembled by its own source's assembler:
#   pico-extras      official pioasm 2.3.1 (-o json); also assembled by pgasm and compared
#   Adafruit         adafruit_pioasm.py 1.3.8, by running each example under the recorder
#   micropython      ports/rp2/modules/rp2.py v1.29.0, by running each example under the recorder
# Writes triage.json next to the vendored trees and prints a table.
#   usage: triage.py [--pioasm PATH] [--pgasm PATH]
import json
import os
import signal
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
TP = os.path.abspath(os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(TP, "shims"))

import cp_shim  # noqa: E402
import mp_shim  # noqa: E402
from recorder import Recorder  # noqa: E402

PIOASM = os.path.expanduser("~/.cache/polyglot/pioasm-build/pioasm")
PGASM = os.path.join(TP, "..", "..", "_build", "default", "sw", "pgasm", "bin", "pgasm.exe")
args = sys.argv[1:]
if "--pioasm" in args:
    PIOASM = args[args.index("--pioasm") + 1]
if "--pgasm" in args:
    PGASM = args[args.index("--pgasm") + 1]

def _alarm(*a):
    from recorder import Stop

    raise Stop()


signal.signal(signal.SIGALRM, _alarm)  # a script that spins without sleeping is stopped after 3 s

out = {"pico-extras": [], "Adafruit_CircuitPython_PIOASM": [], "micropython": []}


def pico_extras():
    base = os.path.join(TP, "pico-extras")
    for dp, _, fns in sorted(os.walk(base)):
        for fn in sorted(fns):
            if not fn.endswith(".pio"):
                continue
            path = os.path.join(dp, fn)
            rel = os.path.relpath(path, TP)
            with tempfile.TemporaryDirectory() as td:
                o = os.path.join(td, "o.json")
                r = subprocess.run([PIOASM, "-o", "json", path, o], capture_output=True, text=True)
                if r.returncode != 0:
                    out["pico-extras"].append({"file": rel, "assembles": False, "error": r.stderr.strip().splitlines()[0:3]})
                    continue
                want = open(o).read()
                g = os.path.join(td, "g.json")
                r2 = subprocess.run([PGASM, path], capture_output=True, text=True)
                same = r2.returncode == 0 and r2.stdout == want
                data = json.loads(want)
            for p in data["programs"]:
                ins = p["instructions"]
                out["pico-extras"].append({
                    "file": rel, "assembles": True, "program": p["name"], "words": len(ins),
                    "pio_version": p["pioVersion"], "side_set": p["sideset"], "origin": p["origin"],
                    "wrap_target": p["wrapTarget"], "wrap": p["wrap"],
                    "hex": [i["hex"] for i in ins],
                    "pgasm_identical_file": same, "pgasm_rc": r2.returncode,
                    "pgasm_err": r2.stderr.strip().splitlines()[0:2] if r2.returncode else [],
                })


def adafruit():
    d = os.path.join(TP, "Adafruit_CircuitPython_PIOASM", "examples")
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".py"):
            continue
        rec = Recorder(max_sleeps=1)
        assembled = []

        def hook(mod):
            orig = mod.Program.__init__

            def init(self, text, **kw):
                orig(self, text, **kw)
                assembled.append({"text": text, "words": list(self.assembled), "kw": dict(self.pio_kwargs)})

            mod.Program.__init__ = init

        import io
        import contextlib

        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            try:
                signal.alarm(3)
                ns, err = cp_shim.run_script(os.path.join(d, fn), rec, stdin_lines=["16", "48000", "2", "2"], after_install=hook)
            except Exception as e:  # a script that needs a missing library or raises
                ns, err = {}, e
            signal.alarm(0)
        out["Adafruit_CircuitPython_PIOASM"].append({
            "file": "Adafruit_CircuitPython_PIOASM/examples/" + fn,
            "error": repr(err) if err else None,
            "programs": [{"words": len(a["words"]), "hex": ["%04x" % w for w in a["words"]], "kw": {k: v for k, v in a["kw"].items()}} for a in assembled],
            "state_machines": [{"frequency": s["frequency"], "kw": {k: (getattr(v, "name", v)) for k, v in s["kw"].items()}, "words": len(s["words"])} for s in rec.sms],
        })


def micropython():
    d = os.path.join(TP, "micropython", "examples", "rp2")
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".py"):
            continue
        txt = open(os.path.join(d, fn)).read()
        if "asm_pio" not in txt or fn == "pwm_fade.py":  # pwm_fade is not PIO (orchestrator)
            out["micropython"].append({"file": "micropython/examples/rp2/" + fn, "not_pio": True})
            continue
        rec = Recorder(max_sleeps=1)
        import io
        import contextlib

        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            signal.alarm(3)
            ns = mp_shim.run_script(os.path.join(d, fn), rec)
            signal.alarm(0)
        progs = {k: v for k, v in ns.items() if isinstance(v, list) and len(v) == 9}
        out["micropython"].append({
            "file": "micropython/examples/rp2/" + fn,
            "programs": {k: {"words": len(v[0]), "hex": ["%04x" % w for w in v[0]], "execctrl": hex(v[4]), "shiftctrl": hex(v[5]), "out_init": v[6], "set_init": v[7], "sideset_init": v[8]} for k, v in progs.items()},
            "state_machines": [{"id": s["id"], "kw": s["kw"]} for s in rec.sms],
        })


pico_extras()
adafruit()
micropython()
json.dump(out, open(os.path.join(TP, "triage.json"), "w"), indent=1, default=str)
for src, rows in out.items():
    print("==", src)
    for r in rows:
        print(json.dumps(r, default=str)[:400])
