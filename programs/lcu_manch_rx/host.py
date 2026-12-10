"""lcu_manch_rx host side: load the Manchester RX program, configure SM1, read frames.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. parse_words() is
pure Python and is the RX FIFO format of NOTES.md (in lcu_manch_tx/); the pgsim loopback test
in sw/pgsim/test checks it against the frames the TX program sends.

Interface (NOTES.md has the formats and limits):
  RX words: the payload bytes packed 4 per word (the autopush, first byte in [7:0]), one flush
  word with the n mod 4 partial bytes at the top (stale if that is 0), then the CRC register.
  rx_word_count(n) = n // 4 + 2 words. crc_ok is the register equal to RESIDUE.
"""

import polyglot as pg

PROGRAM = "lcu_manch_rx.json"  # the pgasm JSON that the dune test checks

RX_PIN = 20  # ui_in[4]: the line (chip-serve can drive pins 16 to 20); the TX pin 11 in the loopback
RESIDUE = 0xDEBB20E3  # the CRC-32 residue of a good frame (the host compares the register)


def rx_word_count(payload_len):
    """The RX words of an n-byte payload: the packed bytes in full words, the flush word, and the
    CRC register."""
    return payload_len // 4 + 2


def parse_words(words, payload_len):
    """Split the RX FIFO words of one frame into (payload bytes, crc_ok).

    The autopushed words hold 4 payload bytes each (first in [7:0]); the flush word holds the
    k = n mod 4 partial bytes at the top ([31:32-8k]; stale if k is 0); the last word is the CRC
    register."""
    n = payload_len
    if len(words) != rx_word_count(n):
        raise ValueError("expected %d words, got %d" % (rx_word_count(n), len(words)))
    stream = []
    for w in words[:-2]:
        stream += [(w >> (8 * j)) & 0xFF for j in range(4)]
    k = n % 4
    flush = words[-2]
    stream += [(flush >> (32 - 8 * k + 8 * j)) & 0xFF for j in range(k)]
    return stream[:n], (words[-1] & 0xFFFFFFFF) == RESIDUE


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
            push_thresh=32,  # autopush: a word every 4 payload bytes
            autopush=True,
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def read_frame(self, payload_len):
        """Pop the frame's words. Returns (payload, crc_ok)."""
        words = []
        for _ in range(rx_word_count(payload_len)):
            while self.sm.rx_fifo() == 0:  # get() does not block
                self.idle()
            words.append(self.sm.get())
        return parse_words(words, payload_len)
