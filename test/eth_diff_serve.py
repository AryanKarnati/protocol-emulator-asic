#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
#
# Step 4, the chip-serve side: the host measurement of eth_diff_host.py through SimTransport to
# `pgsim chip-serve` (the shipped 3 SMs, 64 words), at sck_half 2, cs_setup 2, cs_gap 2. Prints one
# JSON line, "ETH_DIFF_SERVE {...}", for comparison with the RTL run (test_eth_diff.py).
#
# Usage: eth_diff_serve.py PGSIM_CLI (micro|burst)
#   PGSIM_CLI is the built pgsim_cli.exe (the chip-serve subcommand is its first argument).

import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "sw", "host"))
sys.path.insert(0, HERE)

import polyglot as pg  # noqa: E402
import eth_diff_host as ed  # noqa: E402


def main():
    pgsim, mode = sys.argv[1], sys.argv[2]  # mode: micro or burst (a fresh chip-serve for each)
    tr = pg.SimTransport(pgsim=pgsim, num_sms=3, imem_depth=64,
                         sck_half=2, cs_setup=2, cs_gap=2, lcu=True)
    try:
        logged = ed.Logged(tr, clock=tr.cycle)
        chip = pg.Chip(logged)
        res = ed.run(chip, logged, mode)
        res["clock"] = "chip-serve cycles"
        print("ETH_DIFF_SERVE " + json.dumps(res, sort_keys=True))
    finally:
        tr.close()


if __name__ == "__main__":
    main()
