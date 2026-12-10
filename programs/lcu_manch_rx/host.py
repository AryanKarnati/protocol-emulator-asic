"""lcu_manch_rx host side: load the Manchester RX program, configure SM1, read frames.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. parse_words() is
pure Python and is the RX FIFO format of NOTES.md (in lcu_manch_tx/); the pgsim loopback test
in sw/pgsim/test checks it against the frames the TX program sends.

Interface (NOTES.md has the formats and limits):
  RX word: the payload byte in bits 31:24, one word per byte, then one status word
  (1 = CRC-32 good, 0 = CRC bad). A frame is read as its payload and its status.
"""

import polyglot as pg

PROGRAM = "lcu_manch_rx.json"  # the pgasm JSON that the dune test checks

RX_PIN = 20  # ui_in[4]: the line (chip-serve can drive pins 16 to 20); the TX pin 11 in the loopback
RESIDUE = 0xDEBB20E3  # the CRC-32 residue: the first TX word of this SM (see NOTES.md)


def parse_words(words):
    """Split the RX FIFO words of one frame into (payload bytes, crc_ok).

    The last word is the status; the words before it are payload bytes in bits 31:24."""
    if not words:
        raise ValueError("no words: a frame always ends with a status word")
    status = words[-1]
    if status not in (0, 1):
        raise ValueError("status word must be 0 or 1, got 0x%08x" % status)
    payload = [(w >> 24) & 0xFF for w in words[:-1]]
    return payload, status == 1


class ManchRx(object):
    """One Manchester RX on SM `sm` (default 1). RX_PIN is the line."""

    def __init__(self, chip, sm=1, path=None, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)
        self.sm = chip.sm(sm)
        text = open(path or PROGRAM).read()
        self.loaded = chip.load(text, page=1, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,
            in_base=RX_PIN,
            in_shiftdir=1,  # right: the bits come in LSB first (see NOTES.md)
            out_shiftdir=0,  # left: the length byte comes out MSB first
            push_thresh=8,
            autopush=False,
        )
        chip.lcu_write_regs(sm, self.loaded.program)
        # The residue is the first word the program reads: it seeds the CRC check.
        self.sm.put(RESIDUE)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def read_frame(self, count):
        """Pop `count` payload words and the status word. Returns (payload, crc_ok)."""
        words = []
        for _ in range(count + 1):
            while self.sm.rx_fifo() == 0:  # get() does not block
                self.idle()
            words.append(self.sm.get())
        return parse_words(words)
