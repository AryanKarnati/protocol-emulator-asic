# SPDX-License-Identifier: Apache-2.0
#
# Loads a block 7 protocol program (programs/<name>/) into page 0 of the chip's IMEM and configures
# its state machine from the program's pgsim config. The words are the pioasm JSON's instructions,
# the register values are <name>.config.json's. Used by test_prog_owire, test_prog_jtag and
# test_prog_swd.

import json
from pathlib import Path

from proto_common import configure_sm, load_program
from test import O_EXT, sm

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"


def load(name):
    """(words, config, public labels) of programs/<name>."""
    base = PROGRAMS / name
    j = json.loads((base / f"{name}.json").read_text())["programs"][0]
    cfg = json.loads((base / f"{name}.config.json").read_text())
    words = [int(i["hex"], 16) for i in j["instructions"]]
    return words, cfg, j.get("publicLabels", {})


async def install(link, n, name, clkdiv=None):
    """Load the program at IMEM 0 (page 0) and set SM n's registers from its config. clkdiv, if
    given, is the divider in whole cycles per tick (the program's own default otherwise).
    Returns the public labels (entry addresses)."""
    words, cfg, labels = load(name)
    await load_program(link, words, origin=0)
    clkdiv_word = int(cfg["clkdiv"], 16) if clkdiv is None else (int(clkdiv) << 16)
    await configure_sm(
        link, n,
        clkdiv=clkdiv_word,
        execctrl=int(cfg["execctrl"], 16),
        shiftctrl=int(cfg["shiftctrl"], 16),
        pinctrl=int(cfg["pinctrl"], 16),
    )
    await link.write(sm(n, O_EXT), 0)
    return labels
