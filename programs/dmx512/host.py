"""dmx512 host side: a DMX512-A transmitter on the dmx512 program (DI = pin 8, DE = pin 9).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip
model (`pgsim chip-serve`), where the test passes `wait` to run the chip while the host waits.

send(channels) builds one packet: the start code 0x00 and then the channel bytes, four slots per
TX word (byte 0 in [7:0]). The count word is the slot count minus 1. The PIO sends the break and
mark-after-break itself. The host must keep the TX FIFO ahead: a word lasts 176 us per slot, so
one full universe (512 channels plus the start code, 513 slots) needs 129 data words in about 22.7 ms.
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

PROGRAM = _here("dmx512.json")

CLKDIV = 15.0  # 60 MHz / 15 = 4 MHz PIO tick: 16 ticks per bit = 250 kbit/s (E1.11)
SET_PINS_2 = 0xE002  # set pins, 2: BREAK (DI low, DE high)
SET_PINS_3 = 0xE003  # set pins, 3: mark (DI high, DE high)

SLOT_US = 44.0  # 11 bits x 4 us
BREAK_US = 96.5  # 2 + 12 x 32 ticks of 250 ns in the program (E1.11 transmitter minimum 92 us)
MAB_US = 12.5  # 48 ticks plus two pull ticks (50 ticks) (E1.11 transmitter minimum 12 us)
MARK_US = 1282.75  # DI high after the last slot, from the program: set x + 5 x 1026 ticks. Gives break to break >= 1.39 ms
BREAK_TO_BREAK_MIN_US = 1204.0  # E1.11 transmitter minimum (secondary sources: OpenLighting wiki table, Microchip DMX app note)


def packet_us(slots):
    """Packet time in us for a packet of `slots` slots (start code included)."""
    return BREAK_US + MAB_US + slots * SLOT_US


def packet_words(channels):
    """The TX words of one packet: the count word (slots - 1), then the slot bytes four per word,
    byte 0 in [7:0]. The start code 0x00 is the first slot."""
    data = bytes([0]) + bytes(channels)
    if not 2 <= len(data) <= 513:
        raise ValueError("a packet has 1 to 512 channels")
    words = [len(data) - 1]
    for i in range(0, len(data), 4):
        w = 0
        for k, b in enumerate(data[i:i + 4]):
            w |= b << (8 * k)
        words.append(w)
    return words


class Dmx512(object):
    """A DMX512 transmitter on SM `sm` (default 0)."""

    def __init__(self, chip, sm=0, path=None, wait=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        self.loaded = chip.load(text)
        self.sm.init(
            prog=self.loaded,
            clkdiv=CLKDIV,
            out_base=8,
            out_count=1,
            set_base=8,
            set_count=2,
            out_shiftdir=1,  # right: LSB first
            pull_thresh=32,
            push_thresh=32,
            autopush=False,
            autopull=False,
        )
        self.wait = wait or (lambda us: None)
        self.sm.active(1)

    def _put(self, w):
        while self.sm.tx_fifo() >= 4:  # FIFO depth 4
            self.wait(44)
        self.sm.put(w & 0xFFFFFFFF)

    def send(self, channels):
        """Send one packet: the start code and the channel bytes (up to 512). Returns the slot count."""
        words = packet_words(channels)
        for w in words:
            self._put(w)
        return words[0] + 1



def break_to_break_us(slots):
    """Break to break of back-to-back packets: the packet plus the program's mark (more if the host is late)."""
    return packet_us(slots) + MARK_US


def refresh_interval_us(slots=513):
    """The least refresh period: the packet time plus the program's mark. For a full universe this is
    23.96 ms (41.7 packets per second, at or below 44)."""
    return break_to_break_us(slots)
