"""owire host side: a 1-Wire bus master on the owire program (uio[0]).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip
model (`pgsim chip-serve`), where the test supplies `pump`: a callable that runs the chip and the
bus model until the program has answered. On a board, the default `pump` does nothing and the
FIFO is polled.

Ops are TX words that hold an entry address (bits 4:0): see owire.pio and NOTES.md.
Each op returns through RX only for reset (presence) and read (the bit).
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

PROGRAM = _here("owire.json")  # the pgasm JSON the dune test checks
DQ = 0  # uio[0]

CLKDIV = 60.0  # 60 MHz / 60 = one PIO tick per microsecond (AN126 timings, see NOTES.md)

CMD_READ_ROM = 0x33
CMD_SKIP_ROM = 0xCC


def crc8(data):
    """Dallas/Maxim CRC-8 (x^8 + x^5 + x^4 + 1, reflected 0x8C), as used for the ROM code."""
    crc = 0
    for b in data:
        for _ in range(8):
            mix = (crc ^ b) & 1
            crc >>= 1
            if mix:
                crc ^= 0x8C
            b >>= 1
    return crc


def _public_labels(text):
    return json.loads(text)["programs"][0]["publicLabels"]


class OneWire(object):
    """A 1-Wire bus master on SM `sm` (default 0), DQ on pin 0."""

    def __init__(self, chip, sm=0, path=None, wait=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        labels = _public_labels(text)
        self.loaded = chip.load(text)
        off = self.loaded.offset
        self.pc = {k: off + labels[k] for k in ("main", "w0", "w1", "rd", "reset")}
        self.sm.init(
            prog=self.loaded,
            clkdiv=CLKDIV,
            in_base=DQ,
            out_base=DQ,
            set_base=DQ,
            out_count=1,
            set_count=1,
            in_shiftdir=0,  # left: the bit lands in ISR bit 0
            out_shiftdir=1,
            push_thresh=32,
            pull_thresh=32,
            autopush=False,
            autopull=False,
        )
        # wait(us) lets the bus run for us microseconds. On a board the PIO times every slot, so the
        # default does nothing and the host only waits for RX. The chip-serve test passes a stepper
        # (the chip only runs in host-link frames, so the slave must see the bus between frames).
        self.wait = wait or (lambda us: None)
        self.sm.active(1)

    def _put(self, pc):
        while self.sm.tx_fifo() >= 4:  # FIFO depth 4: wait for room
            self.wait(70)
        self.sm.put(pc & 31)

    def _get(self):
        """One RX word (a presence or a read bit). The op has finished when this is called."""
        while self.sm.rx_fifo() == 0:
            pass
        return self.sm.get() & 1

    def reset(self):
        """Reset pulse and presence detect (about 1 ms). Returns True if a device answered."""
        self._put(self.pc["reset"])
        self.wait(1000)
        return bool(self._get())

    def write_bit(self, bit):
        self._put(self.pc["w1"] if bit else self.pc["w0"])
        self.wait(73)

    def read_bit(self):
        self._put(self.pc["rd"])
        self.wait(73)
        return self._get()

    def write_byte(self, value):
        for k in range(8):
            self.write_bit((value >> k) & 1)  # LSB first

    def read_byte(self):
        v = 0
        for k in range(8):
            v |= self.read_bit() << k
        return v

    def skip_rom(self):
        self.write_byte(CMD_SKIP_ROM)

    def read_rom(self):
        """Read ROM (0x33) on a single-device bus. Returns the 8 bytes; raises if the CRC fails."""
        self.write_byte(CMD_READ_ROM)
        rom = [self.read_byte() for _ in range(8)]
        if crc8(rom) != 0:
            raise ValueError("ROM CRC mismatch: %s" % ["%02x" % b for b in rom])
        return rom
