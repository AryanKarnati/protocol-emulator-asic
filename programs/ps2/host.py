"""ps2 host side: an IBM PS/2 keyboard (device) on the ps2 program (CLK = pin 6, DATA = pin 7, open drain).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip model,
where the test passes `run_clocks`. The device generates CLK at 12.0 kHz (clkdiv 3, 41.6 us per half period).

send_byte(b): a device-to-host frame (start 0, data LSB first, odd parity, stop 1). DATA changes while CLK
is high; the host samples on CLK falling edges.
receive_byte(): a host-to-device frame, read by the device on CLK rising edges, and the 12th clock's ACK
(the device pulls DATA low). Returns the data byte and whether its parity and start/stop bits are good.
"""

import os

import polyglot as pg

PROGRAM = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ps2.json")

PIN_CLK, PIN_DATA = 6, 7
CLOCK_CYCLES = 4992  # one CLK period at clkdiv 3: 2 x 832 ticks x 3 cycles (41.6 us per half period)
TX_MODE, RX_MODE = 0, 1
ACK_PATTERN = 1 << 11  # the 12th clock drives DATA low


def frame_bits(b):
    """The 11 bits of a frame: start 0, data LSB first, odd parity, stop 1."""
    data = [(b >> k) & 1 for k in range(8)]
    parity = 0 if bin(b & 0xFF).count("1") % 2 else 1  # odd parity over the data bits
    return [0] + data + [parity, 1]


def frame_word(b):
    """The TX frame word: bit i is the pindir of frame bit i, so a 0 bit is driven low (pindir 1)."""
    return sum((1 - bit) << i for i, bit in enumerate(frame_bits(b)))


class Ps2Device(object):
    """A PS/2 device on SM `sm` (default 0). The host and device transfers are one frame each."""

    def __init__(self, chip, sm=0, path=None, run_clocks=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        self.loaded = chip.load(text)
        self.sm.init(
            prog=self.loaded,
            clkdiv=3.0,
            set_base=PIN_CLK,
            set_count=1,
            out_base=PIN_DATA,
            out_count=1,
            in_base=PIN_DATA,
            in_shiftdir=1,
            out_shiftdir=1,
            push_thresh=32,
            pull_thresh=32,
            autopush=False,
            autopull=False,
        )
        self.run_clocks = run_clocks or (lambda cycles: None)
        self.sm.active(0)

    def send_byte(self, b):
        """Sends one byte to the host: 11 clocks."""
        self.sm.active(0)
        self.sm.put(TX_MODE)
        self.sm.put(frame_word(b))
        self.sm.active(1)
        self.run_clocks(11 * CLOCK_CYCLES + 200)

    def receive_byte(self):
        """Receives one byte from the host: 12 clocks (11 frame bits and the ACK). Returns (byte, ok)."""
        self.sm.active(0)
        self.sm.put(RX_MODE)
        self.sm.put(ACK_PATTERN)
        self.sm.active(1)
        self.run_clocks(12 * CLOCK_CYCLES + 200)
        while self.sm.rx_fifo() == 0:
            self.run_clocks(40)
        v = self.sm.get() & 0xFFFFFFFF
        bits = [(v >> (20 + k)) & 1 for k in range(11)]  # 12 samples, the first at bit 20
        data = sum(bits[1 + k] << k for k in range(8))
        ok = bits[0] == 0 and bits[10] == 1 and (bin(data).count("1") + bits[9]) % 2 == 1
        return data, ok
