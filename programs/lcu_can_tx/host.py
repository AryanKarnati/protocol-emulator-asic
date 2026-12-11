"""lcu_can_tx host side: CAN 2.0A data frame transmitter at 500 kbit/s, NRZ, one SM.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. The frame and parse
helpers are pure Python and are the FIFO formats of NOTES.md. The chip-side classes (load,
init, LCU registers, FIFO) are exercised by sw/host/test/test_lcu_host_programs.py against
`pgsim chip-serve --lcu --loop`.

Interface (NOTES.md has the formats and limits):
  CanTx.send_frame(ident, data): one data frame, SOF to the last data bit, then the CRC, the
    stuffing and the ten recessive tail bits are the program's.
"""

import polyglot as pg

TX_PROGRAM = "lcu_can_tx.json"  # the pgasm JSON that the dune test checks
RX_PROGRAM = "lcu_can_rx.json"

TX_PIN = 11  # uo_out[3], the CAN TX pad (the Manchester TX pad is the same pad: separate demos)
RX_PIN = 20  # ui_in[4]


def frame_bits(ident, data):
    """The bits from SOF to the last data bit, in order, before stuffing and the CRC: SOF (0),
    the 11-bit identifier MSB first, RTR, IDE and r0 (all 0), the 4-bit DLC MSB first, then each
    data byte MSB first. The CRC (15 bits) is the program's."""
    if ident < 0 or ident > 0x7FF:
        raise ValueError("identifier is 11 bits")
    n = len(data)
    if n > 8:
        raise ValueError("CAN 2.0A carries 0 to 8 data bytes")
    bits = [0]
    for i in range(10, -1, -1):
        bits.append((ident >> i) & 1)
    bits += [0, 0, 0]
    for i in range(3, -1, -1):
        bits.append((n >> i) & 1)
    for b in data:
        if b < 0 or b > 0xFF:
            raise ValueError("data bytes are 0 to 255")
        for i in range(7, -1, -1):
            bits.append((b >> i) & 1)
    return bits


def frame_words(ident, data):
    """The TX FIFO words: the header (the number of bits from frame_bits minus 1), then the bits
    packed 32 to a word, LSB first (the first bit is bit 0 of the first word)."""
    bits = frame_bits(ident, data)
    words = [len(bits) - 1]
    for start in range(0, len(bits), 32):
        w = 0
        for j, b in enumerate(bits[start:start + 32]):
            w |= b << j
        words.append(w)
    return words


class CanTx(object):
    """One CAN TX on SM `sm` (default 0). The TX pad is pin 11."""

    def __init__(self, chip, sm=0, path=None, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)  # called while waiting: a PC test runs the chip here
        self.sm = chip.sm(sm)
        text = open(path or TX_PROGRAM).read()
        self.loaded = chip.load(text, page=0, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,  # one tick per cycle: 120 cycles per bit at 500 kbit/s
            out_base=TX_PIN,
            out_count=1,
            set_base=TX_PIN,
            set_count=1,
            jmp_pin=28,  # STUFF_DUE
            out_shiftdir=1,  # right: LSB first
            pull_thresh=32,
            autopull=True,
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def send_frame(self, ident, data):
        """Push the frame words, header first, after start(). The header is the first word the
        program pulls, so SOF follows its put at once. Start the TX and arm the RX before this:
        the bus must be recessive for the RX to sync, which the host's accesses between start and
        the header provide. The TX FIFO holds 4 words, so this waits for room."""
        for w in frame_words(ident, data):
            pg.wait_for(lambda: self.sm.tx_fifo() < 4, self.idle, "CAN TX room")
            self.sm.put(w)
