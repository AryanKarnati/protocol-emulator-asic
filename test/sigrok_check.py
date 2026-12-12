#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
#
# Decode one protocol test's VCD with sigrok-cli and compare the decoded values with the
# expected values the test recorded (proto_expect/<test>.json, written by record_sigrok in
# proto_common.py). The decoder is sigrok's, which no one on this project wrote.
#
# usage: sigrok_check.py <test name>     reads proto_vcd/<test name>.vcd
#
# sigrok-cli is found from $SIGROK_CLI, then the PATH, then ~/.local/sigrok/sigrok-cli.
# If it is absent the check is skipped with a message and exit status 0, unless
# REQUIRE_SIGROK=1 (CI), where a missing sigrok-cli is an error.

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

LOCAL_CLI = Path.home() / ".local" / "sigrok" / "sigrok-cli"


def find_cli():
    env = os.environ.get("SIGROK_CLI")
    if env:
        return env if Path(env).exists() else None
    found = shutil.which("sigrok-cli")
    if found:
        return found
    if LOCAL_CLI.exists():
        return str(LOCAL_CLI)
    return None


def reduce_vcd(src, names, dst):
    """Write dst: src with only the 1-bit variables in names (the probes the checks decode) and
    their value changes. sigrok's VCD reader stops on multi-bit variables in the full dump, so
    the decode gets the same waveform for the probes it needs, with the buses left out."""
    keep = set()
    lines = Path(src).read_text().splitlines()
    out, in_header, t_line, last_t = [], True, None, "#0"
    for line in lines:
        if in_header:
            if line.strip() == "1ps":
                # The testbench's timescale. Rescale to 10 ns: sigrok's decoders step one sample
                # per timestamp, and 1 ps made the rgb decoder crawl. 10 ns is far finer than
                # every tolerance checked (WS2812B: 150 ns).
                out.append("\t10 ns")
                continue
            if line.startswith("$var"):
                parts = line.split()
                # $var wire 1 <id> <name> $end
                if parts[2] == "1" and parts[4] in names:
                    keep.add(parts[3])
                    out.append(line)
                continue
            if line.startswith("$enddefinitions"):
                in_header = False
                out.append(line)
                continue
            out.append(line)
            continue
        if line.startswith("#"):
            # 1 ps units in the dump, 10 ns in the reduced file (rounded to the nearest unit)
            t_line = f"#{round(int(line[1:]) / 10000)}"
            last_t = t_line
            continue
        if len(line) >= 2 and line[0] in "01xzXZ" and line[1:] in keep:
            if t_line is not None:
                out.append(t_line)
                t_line = None
            out.append(line)
    # The dump's last timestamp: a decoder needs the trace to run to the end of the run (a pin
    # that stays low after the last change, as the WS2812 reset does, is only seen this way).
    out.append(last_t)
    Path(dst).write_text("\n".join(out) + "\n")
    return keep


def probe_names(options):
    """The VCD names of the channels in a sigrok option string (e.g. rx=probe_uart_tx)."""
    return set(re.findall(r"=(probe_\w+)", options))


def decoder_names(check):
    """The decoders a check runs: its stack (e.g. usb_signalling under usb_packet), then its own."""
    names = [check["decoder"]]
    if check.get("stack"):
        names.insert(0, check["stack"].split(":", 1)[0])
    return names


def installed_decoders(cli):
    """The decoder names sigrok-cli -L lists (the second word of each decoder line)."""
    res = subprocess.run([cli, "-L"], capture_output=True, text=True, timeout=120)
    names = set()
    for line in (res.stdout + res.stderr).splitlines():
        m = re.match(r"^\s{2}([a-z0-9_]+)\s{2,}\S", line)
        if m:
            names.add(m.group(1))
    return names


def decode(cli, vcd, check):
    """Return the list of annotation texts the decoder produced for this check."""
    proto = f"{check['decoder']}:{check['options']}"
    if check.get("stack"):
        proto = f"{check['stack']},{proto}"
    cmd = [
        cli,
        "-i", str(vcd), "-I", "vcd",
        "-P", proto,
        "-A", f"{check['decoder']}={check['annotation']}",
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
    if res.returncode != 0:
        raise RuntimeError(f"sigrok-cli failed ({res.returncode}): {res.stderr.strip()}")
    pat = re.compile(rf"^{re.escape(check['decoder'])}-\d+: (.*)$")
    out = []
    for line in res.stdout.splitlines():
        m = pat.match(line)
        if m:
            out.append(m.group(1).strip())
    return out


def want_text(v):
    if isinstance(v, int):
        return f"{v:02X}"
    return str(v).strip()


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    name = sys.argv[1]
    require = os.environ.get("REQUIRE_SIGROK") == "1"
    cli = find_cli()
    if cli is None:
        msg = "sigrok-cli not found (set SIGROK_CLI, or install it: apt-get install sigrok-cli)"
        if require:
            print(f"FAIL {name}: {msg}; REQUIRE_SIGROK=1")
            return 1
        print(f"SKIP {name}: {msg}")
        return 0

    expect_file = Path("proto_expect", f"{name}.json")
    if not expect_file.exists():
        # The test writes this only after its own checks pass, so a missing file is a failed test.
        print(f"FAIL {name}: no sigrok expectation ({expect_file}); the test did not reach its record_sigrok call")
        return 1
    checks = json.loads(expect_file.read_text())
    vcd = Path("proto_vcd", f"{name}.vcd")
    if not vcd.exists():
        print(f"FAIL {name}: {vcd} is missing (run the test with PROTO=1 first)")
        return 1

    # A decoder that sigrok-cli does not have is a failure under REQUIRE_SIGROK=1, never a skip.
    installed = installed_decoders(cli)
    ok = True
    for i, c in enumerate(checks):
        missing = [d for d in decoder_names(c) if d not in installed]
        if missing:
            msg = f"sigrok-cli has no decoder {', '.join(missing)}"
            if require:
                print(f"FAIL {name}: {c['decoder']} {c['annotation']}: {msg}; REQUIRE_SIGROK=1")
                ok = False
            else:
                print(f"SKIP {name}: {c['decoder']} {c['annotation']}: {msg}")
            continue
        reduced = Path("proto_vcd", f"{name}.{i}.{c['decoder']}.vcd")
        names = probe_names(c["options"] + " " + c.get("stack", ""))
        if not names or not reduce_vcd(vcd, names, reduced):
            print(f"FAIL {name}: no probe of {c['options']} in {vcd}")
            ok = False
            continue
        try:
            got = decode(cli, reduced, c)
        except RuntimeError as e:
            print(f"FAIL {name}: {c['decoder']} {c['annotation']}: {e}")
            ok = False
            continue
        want = [want_text(v) for v in c["expect"]]
        if got != want:
            ok = False
            print(f"FAIL {name}: {c['decoder']} {c['annotation']} decoded {got}, expected {want}")
        else:
            print(f"ok   {name}: {c['decoder']} {c['annotation']} decoded {len(got)} values as expected")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
