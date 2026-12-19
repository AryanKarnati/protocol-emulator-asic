"""ps2 host side: an IBM PS/2 keyboard device on the ps2 program (CLK = pin 6, DATA = pin 7, open drain).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip model,
where the test passes `run_clocks`. The device needs no host software for its own behaviour: it waits for a
request to send (CLK low, then released with DATA low), clocks in the 11-bit command with its ACK on the
12th clock, then answers 0xFA. Before each frame it requires CLK high for about 100 us. A host inhibit
(CLK low) during its transmission makes it release DATA and send the frame again.

Limits (see NOTES.md): the 0xAA that follows 0xFF and the 0xFE for a bad parity are not implemented.
"""

import os


def _here(name):
    """The file next to this module. MicroPython on the RP2 port has no os.path or __file__: then the
    plain name is used (the program is run from its own folder there)."""
    try:
        return os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    except (NameError, AttributeError):
        return name

import polyglot as pg

PROGRAM = _here("ps2.json")

PIN_CLK, PIN_DATA = 6, 7
CLOCK_CYCLES = 4992  # one CLK period at clkdiv 6 is about 83 us (12 kHz); used to size run_clocks
RX_BITS = 11


def frame_bits(b):
    """The 11 bits of a host command: start 0, data LSB first, odd parity, stop 1."""
    data = [(b >> k) & 1 for k in range(8)]
    parity = 0 if bin(b & 0xFF).count("1") % 2 else 1
    return [0] + data + [parity, 1]


class Ps2Device(object):
    """A PS/2 keyboard on SM `sm` (default 0)."""

    def __init__(self, chip, sm=0, path=None, run_clocks=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        self.loaded = chip.load(text)
        self.sm.init(
            prog=self.loaded,
            clkdiv=6.0,
            sideset_base=PIN_CLK,
            set_base=PIN_DATA,
            set_count=1,
            out_base=PIN_DATA,
            out_count=1,
            in_base=PIN_DATA,
            jmp_pin=PIN_CLK,
            in_shiftdir=1,
            out_shiftdir=1,
            push_thresh=32,
            pull_thresh=32,
            autopush=False,
            autopull=False,
        )
        self.run_clocks = run_clocks or (lambda cycles: None)
        self.sm.active(1)

    def command_bits(self, cycles):
        """Runs the device for `cycles` cycles (a command and its response) and returns the 11 sampled bits
        of the host's command (start first), read from the RX FIFO."""
        self.run_clocks(cycles)
        while self.sm.rx_fifo() == 0:
            self.run_clocks(40)
        v = self.sm.get() & 0xFFFFFFFF
        return [(v >> (21 + k)) & 1 for k in range(RX_BITS)]

    def command_byte(self, cycles):
        bits = self.command_bits(cycles)
        return sum(bits[1 + k] << k for k in range(8)), bits
