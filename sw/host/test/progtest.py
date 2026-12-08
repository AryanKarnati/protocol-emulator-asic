"""Shared helpers for the programs' host scripts (programs/<name>/host.py), tested on a PC.

The host scripts run against the whole-chip model through `pgsim chip-serve` (SimTransport). The
chip only advances in `run`, `xfer` and the frames: a frame costs cycles, and no pad or ext
change happens during it. So a test that needs the chip to react cycle by cycle (a waveform, or
a target that answers MISO) calls `run 1`, `pads` and `ext` itself, and does not call a host
helper in the middle of that loop.

Expected values come from the protocol standards, the pico-examples sources and the contracts,
never from the traces.
"""

import importlib.util
import os

import pytest

import polyglot as pg

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
PGSIM = os.path.join(REPO, "_build", "default", "sw", "pgsim", "cli", "pgsim_cli.exe")
PROGRAMS = os.path.join(REPO, "programs")

needs_pgsim = pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")


def host_module(name):
    """Import programs/<name>/host.py under its own module name."""
    path = os.path.join(PROGRAMS, name, "host.py")
    spec = importlib.util.spec_from_file_location("host_" + name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def program_path(name):
    """The pgasm JSON of programs/<name>/<name>.json (the file the host script loads)."""
    return os.path.join(PROGRAMS, name, name + ".json")


def make_chip(num_sms=3, imem_depth=32):
    """A chip behind SimTransport. Returns (transport, chip); the caller closes the transport."""
    t = pg.SimTransport(pgsim=PGSIM, num_sms=num_sms, imem_depth=imem_depth)
    return t, pg.Chip(t)


def version(chip):
    return chip.hwcfg()["version"]


def needs_v2(chip):
    """Skip unless the chip has DBG_CTRL and PAD_INV (HWCFG version 2). The Model lane adds them to
    chip-serve; until then these tests say they are waiting."""
    if version(chip) < 2:
        pytest.skip("waiting for the Model lane: chip-serve has HWCFG version 1 (no DBG_CTRL or PAD_INV)")


def decode_uart(levels, bit_cycles, pad_samples_per=1):
    """Decode 8n1 from a list of levels, one per sample, each sample `pad_samples_per` cycles long.

    Finds each falling edge (a start bit), samples the eight data bits at their centres, and
    returns the bytes. A frame whose stop bit is low is returned as None (a framing error).
    """
    per = bit_cycles / float(pad_samples_per)
    out = []
    i = 1
    n = len(levels)
    while i < n:
        if levels[i - 1] == 1 and levels[i] == 0:
            b = 0
            ok = True
            for k in range(8):
                pos = int(i + per * (k + 1.5))
                if pos >= n:
                    ok = False
                    break
                b |= levels[pos] << k
            stop = int(i + per * 9.5)
            if ok and stop < n:
                out.append(b if levels[stop] == 1 else None)
            i = int(i + per * 10)
        else:
            i += 1
    return out


class FakeFifoSM(object):
    """A FIFO stand-in for the host scripts' C-helper loops (no PIO behind it).

    TX words are moved to RX one at a time, each time tx_fifo() or rx_fifo() is read, so the
    loops in the helpers see a FIFO that is sometimes full and sometimes empty. The word that
    reaches RX is the TX word with its low byte kept, which is the loopback an SPI read needs.
    Depth is 4 (no join), or 8 when joined.
    """

    def __init__(self, depth=4):
        self.depth = depth
        self.tx = []
        self.rx = []
        self.log = []  # every TX word, in order
        self.execs = []

    def put(self, w):
        assert len(self.tx) < self.depth, "host pushed into a full TX FIFO"
        self.tx.append(w & 0xFFFFFFFF)
        self.log.append(w & 0xFFFFFFFF)

    def _move(self):
        if self.tx and len(self.rx) < 4:
            self.rx.append(self.tx.pop(0))

    def tx_fifo(self):
        self._move()
        return len(self.tx)

    def rx_fifo(self):
        self._move()
        return len(self.rx)

    def get(self):
        assert self.rx, "host popped an empty RX FIFO"
        return self.rx.pop(0)

    def exec(self, instr):
        self.execs.append(instr)
