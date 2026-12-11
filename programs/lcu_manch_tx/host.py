"""lcu_manch_tx host side: load the Manchester TX program, configure SM0, send frames.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. frame_words() is
pure Python and is what the FIFO format of NOTES.md means; the pgsim loopback test in
sw/pgsim/test checks the frames the program puts on the wire.

Interface (NOTES.md has the formats and limits):
  send_frame(payload): the frame body is the length byte and the payload (1 to 255 bytes),
  the preamble and SFD are the 8 raw bytes. The program adds the CRC-32.
  TX words: the header, then the bytes packed 4 per word, first byte in bits 7:0 (frame_words).
  send_frame preloads the first 4 words, starts the TX, and tops up the rest. A word takes 1920
  cycles of TX time (32 bits at 60 cycles), and a host access through the chip-serve link is
  about 1200 cycles; the top-up is one check and one put per word (about 2400 cycles), so the host
  keeps up only while the frame is at most about 4 words plus a few more (the test frames are 5
  words). A longer frame needs a host that writes a word per 1920 cycles without the check.
"""

import polyglot as pg

PROGRAM = "lcu_manch_tx.json"  # the pgasm JSON that the dune test checks

LINE = 11  # uo_out[3], the TX pin (pin 14 is HOST_IRQ when HOSTIRQ_EN is set)
SET_PINDIRS_1 = 0xE081  # set pindirs, 1 (SET base 14, count 1): not used, the program does it
# seven 0xAA bytes and the SFD, sent raw (not CRC-covered). 0xAA, not 0x55: its first bit, sent
# first, is 0, which the pico-examples manchester_rx init assumes (its C-SDK init says so)
PREAMBLE = [0xAA] * 7 + [0xD5]


def pack_bytes(stream):
    """Pack bytes 4 per 32-bit word, the first in [7:0]; a partial last word is zero-padded."""
    words = []
    for i in range(0, len(stream), 4):
        w = 0
        for j, b in enumerate(stream[i : i + 4]):
            w |= b << (8 * j)
        words.append(w)
    return words


def frame_words(payload, pad=0):
    """The TX FIFO words for one frame: the header, then the packed bytes: the raw preamble
    bytes, the length byte and the payload. Header: [15:0] = raw bits - 1, [31:16] = CRC-covered
    bits - 1. pad extra 0xAA bytes go before the SFD (the same frame, longer preamble): a receiver
    that pushes whole words (the pico-examples RX, programs/manchester_pico_rx) needs the frame's
    bit count to be a multiple of 32, and pad_for() picks pad for that."""
    n = len(payload)
    if n < 1 or n > 255:
        raise ValueError("payload is 1 to 255 bytes (the length byte is 8 bits)")
    if pad < 0:
        raise ValueError("pad is a count of extra preamble bytes, 0 or more")
    preamble = [0xAA] * (7 + pad) + [0xD5]
    covered = 1 + n  # the length byte and the payload are covered by the CRC-32
    header = (8 * len(preamble) - 1) | ((8 * covered - 1) << 16)
    return [header] + pack_bytes(preamble + [n] + list(payload))


class ManchTx(object):
    """One Manchester TX on SM `sm` (default 0). Pin 11 is the line."""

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
            pull_thresh=32,  # the OSR refills at each 4 bytes (see the program)
            autopull=False,
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def send_frame(self, payload, rx_drain=None, pad=0):
        """Preload the first 4 words, start the TX, then top up the rest of the frame.

        rx_drain, if given, is called before each top-up. A host that also receives must pop the
        RX FIFO there: the RX has 4 words of room, and a frame's RX words fill it during the TX,
        so an undrained RX stalls its autopush and loses bits (NOTES.md, Throughput)."""
        words = frame_words(payload, pad)
        for w in words[:4]:
            self.sm.put(w)
        # The flag is re-set while the SM is stalled (a stalled SM at its header pull re-sets it every
        # cycle), so stop the SM, clear the flag, then start it.
        self.stop()
        self.sm.clear_txstall()
        self.start()
        for w in words[4:]:
            if rx_drain is not None:
                rx_drain()
            pg.wait_for(lambda: self.sm.tx_fifo() < 4, self.idle, "Manchester TX room")
            self.sm.put(w)
        # The FIFO ran dry before the last word was put if the SM stalled on it: the frame on the
        # wire is then short or wrong. The stall after the frame's last bit comes later, so this
        # check sees only a mid-frame underrun.
        if self.sm.txstall():
            raise pg.ChipError("Manchester TX: FIFO ran dry mid-frame (TXSTALL); host top-up too slow")
