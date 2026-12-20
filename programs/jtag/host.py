"""jtag host side: an IEEE 1149.1 controller on the jtag program (TCK = pin 1, TMS = 2, TDI = 3, TDO = 16).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip model,
where the test passes `run_clocks` (a stepper that runs the chip and the TAP model cycle by cycle).

A transfer is up to 32 TCK clocks. The host pushes the header and the TMS/TDI words with the state machine
disabled, then enables it. The TAP sees TMS and TDI on every rising TCK edge, and the TDO bits come back
right aligned in one RX word.
"""

import json
import os


def _here(name):
    """The file next to this module. MicroPython on the RP2 port has no os.path or __file__: then the
    plain name is used (the program is run from its own folder there)."""
    try:
        return os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    except (NameError, AttributeError):
        return name

import polyglot as pg

PROGRAM = _here("jtag.json")

PIN_TCK, PIN_TMS, PIN_TDI, PIN_TDO = 1, 2, 3, 16
CLOCK_TICKS = 6  # ticks per TCK clock in jtag.pio
DEFAULT_CLKDIV = 2.0  # TCK 5 MHz; the TDO margin is 5 x clkdiv - 4 cycles (NOTES.md)
MAX_CLOCKS = 32  # per transfer (one header word, 2 data words)


def _split(bits_tms, bits_tdi):
    return list(bits_tms), list(bits_tdi)


def _tap_words(tms, tdi):
    """Pack n clock pairs into words: 16 clocks per word, TMS at bit 2j and TDI at 2j+1."""
    words = []
    for base in range(0, len(tms), 16):
        w = 0
        for j in range(16):
            k = base + j
            if k >= len(tms):
                break
            w |= (tms[k] & 1) << (2 * j)
            w |= (tdi[k] & 1) << (2 * j + 1)
        words.append(w)
    return words


class Jtag(object):
    """A TAP controller on SM `sm` (default 0), clock divider `clkdiv` (TCK = 60 MHz / (6 x clkdiv))."""

    def __init__(self, chip, sm=0, clkdiv=DEFAULT_CLKDIV, path=None, run_clocks=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        self.loaded = chip.load(text)
        self.clkdiv = clkdiv
        self.sm.init(
            prog=self.loaded,
            clkdiv=clkdiv,
            in_base=PIN_TDO,
            out_base=PIN_TMS,
            out_count=2,
            set_base=PIN_TCK,
            set_count=3,
            sideset_base=PIN_TCK,
            in_shiftdir=1,  # right: the first TDO bit ends at bit 32 - n
            out_shiftdir=1,
            push_thresh=32,
            pull_thresh=32,
            autopush=False,
            autopull=False,
        )
        # pins 1 (TCK), 2 (TMS) and 3 (TDI) are outputs; pin 16 (TDO) stays an input
        self.sm.set_pindirs_with_mask(0b1110, 0b1110)
        self.run_clocks = run_clocks or self._poll
        self.sm.active(0)

    def _poll(self, cycles):
        """Board default: wait for the transfer by polling RX. The cycles argument is unused."""
        return None

    def _xfer(self, tms, tdi):
        """One transfer of len(tms) clocks (at most 32). Returns the TDO bits, LSB first in clock order."""
        n = len(tms)
        if not 1 <= n <= MAX_CLOCKS:
            raise ValueError("a transfer is 1 to 32 clocks")
        self.sm.active(0)
        self.sm.put(n - 1)  # header
        for w in _tap_words(tms, tdi):
            self.sm.put(w)
        self.sm.active(1)
        self.run_clocks(n * CLOCK_TICKS * self.clkdiv + 40)
        while self.sm.rx_fifo() == 0:
            self.run_clocks(40)
        v = self.sm.get() & 0xFFFFFFFF
        return [(v >> (32 - n + k)) & 1 for k in range(n)]

    def clocks(self, tms, tdi):
        """Any number of clocks, split into transfers of up to 32. Returns the TDO bits."""
        out = []
        for i in range(0, len(tms), MAX_CLOCKS):
            out += self._xfer(tms[i:i + MAX_CLOCKS], tdi[i:i + MAX_CLOCKS])
        return out

    def tap_reset(self):
        """Five TMS=1 clocks reach Test-Logic-Reset from any state, then TMS=0 goes to Run-Test/Idle."""
        self.clocks([1, 1, 1, 1, 1, 0], [0] * 6)

    def shift_ir(self, value, n):
        """From Run-Test/Idle: shift n bits into the IR and return the bits captured out (LSB first)."""
        bits = [(value >> k) & 1 for k in range(n)]
        tms = [1, 1, 0, 0] + [0] * (n - 1) + [1] + [1, 0]
        tdi = [0, 0, 0, 0] + bits + [0, 0]
        tdo = self.clocks(tms, tdi)
        return sum(b << k for k, b in enumerate(tdo[4:4 + n]))

    def shift_dr(self, value, n):
        """From Run-Test/Idle: shift n bits through the DR and return the bits captured out."""
        bits = [(value >> k) & 1 for k in range(n)]
        tms = [1, 0, 0] + [0] * (n - 1) + [1] + [1, 0]
        tdi = [0, 0, 0] + bits + [0, 0]
        tdo = self.clocks(tms, tdi)
        return sum(b << k for k, b in enumerate(tdo[3:3 + n]))

    def read_idcode(self):
        """Test-Logic-Reset, then shift 32 bits through the (default) IDCODE register."""
        self.tap_reset()
        return self.shift_dr(0, 32)
