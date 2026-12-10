"""lcu_manch_tx host side: load the Manchester TX program, configure SM0, send frames.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. frame_words() is
pure Python and is what the FIFO format of NOTES.md means; the pgsim loopback test in
sw/pgsim/test checks the frames the program puts on the wire.

Interface (NOTES.md has the formats and limits):
  send_frame(payload): the frame body is the length byte and the payload (1 to 255 bytes),
  the preamble and SFD are the 8 raw bytes. The program adds the CRC-32.
  TX word: one byte in bits 7:0. The header word is described in frame_words().
"""

import polyglot as pg

PROGRAM = "lcu_manch_tx.json"  # the pgasm JSON that the dune test checks

LINE = 11  # uo_out[3], the TX pin (pin 14 is HOST_IRQ when HOSTIRQ_EN is set)
SET_PINDIRS_1 = 0xE081  # set pindirs, 1 (SET base 14, count 1): not used, the program does it
PREAMBLE = [0x55] * 7 + [0xD5]  # seven 0x55 bytes and the SFD, sent raw (not CRC-covered)


def frame_words(payload):
    """The TX FIFO words for one frame: the header, the 8 raw bytes, then the length byte and
    the payload. Header: [15:0] = raw bits - 1 (64 - 1), [31:16] = CRC-covered bits - 1."""
    n = len(payload)
    if n < 1 or n > 255:
        raise ValueError("payload is 1 to 255 bytes (the length byte is 8 bits)")
    covered = 1 + n  # the length byte and the payload are covered by the CRC-32
    header = (8 * len(PREAMBLE) - 1) | ((8 * covered - 1) << 16)
    return [header] + PREAMBLE + [n] + list(payload)


class ManchTx(object):
    """One Manchester TX on SM `sm` (default 0). Pin 14 is the line."""

    def __init__(self, chip, sm=0, path=None, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)  # called while waiting: a PC test runs the chip here
        self.sm = chip.sm(sm)
        text = open(path or PROGRAM).read()
        self.loaded = chip.load(text, page=0, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,  # one tick per sysclk: 60 cycles per bit at 1 Mbit/s
            out_base=LINE,
            out_count=1,
            set_base=LINE,
            set_count=1,
            out_shiftdir=1,  # right: the bits go out LSB first
            pull_thresh=8,  # the OSR refills at each byte (see the program)
            autopull=False,
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def send_frame(self, payload):
        """Push the frame words. The TX FIFO holds 4 words, so this waits for room."""
        for w in frame_words(payload):
            while self.sm.tx_fifo() >= 4:
                self.idle()
            self.sm.put(w)
