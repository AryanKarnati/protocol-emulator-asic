"""lcu_can_rx host side: CAN 2.0A data frame receiver at 500 kbit/s, NRZ, one SM.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. The parse helper is
pure Python and is the FIFO format of NOTES.md in lcu_can_tx/. The chip-side class (load, init,
LCU registers, FIFO) is exercised by sw/host/test/test_lcu_host_programs.py against
`pgsim chip-serve --lcu --loop`.

Interface: expect(n) pushes the bit count of a frame with n data bytes (call it before the frame
is sent), collect(n) pops the words, and parse_frame(words, n) reads them.
"""

import polyglot as pg

PROGRAM = "lcu_can_rx.json"  # the pgasm JSON that the dune test checks
RX_PIN = 20  # ui_in[4]


def rx_count(n):
    """The RX FIFO word that starts a frame of n data bytes: the bits from SOF through the CRC,
    19 + 8n + 15. The program reads that many bits (its counter is the count)."""
    if n < 0 or n > 8:
        raise ValueError("CAN 2.0A carries 0 to 8 data bytes")
    return 19 + 8 * n + 15


def parse_frame(words, n):
    """The RX words of a frame of n data bytes, in the order collect() gives them. The N bits
    (N = 19 + 8n + 15) are packed LSB first into floor(N / 32) full words, then one partial word
    with the last N mod 32 bits right-aligned (bit 32 - k is the first of them), then the CRC
    register (0 for a good frame), then the pins (ERR is bit 26). Returns (ident, data, crc_ok,
    err)."""
    nb = rx_count(n)
    q, k = divmod(nb, 32)
    if len(words) != q + 1 + 2:
        raise ValueError("expected %d words, got %d" % (q + 3, len(words)))
    bits = []
    for w in words[:q]:
        bits += [(w >> i) & 1 for i in range(32)]
    part = words[q] >> (32 - k)
    bits += [(part >> i) & 1 for i in range(k)]
    ident = 0
    for b in bits[1:12]:
        ident = (ident << 1) | b
    got_n = 0
    for b in bits[15:19]:
        got_n = (got_n << 1) | b
    if got_n != n:
        raise ValueError("DLC %d in the frame, %d expected" % (got_n, n))
    data = []
    for j in range(n):
        v = 0
        for b in bits[19 + 8 * j:19 + 8 * j + 8]:
            v = (v << 1) | b
        data.append(v)
    crc_ok = words[q + 1] == 0
    err = (words[q + 2] >> 26) & 1
    return ident, data, crc_ok, err


class CanRx(object):
    """One CAN RX on SM `sm` (default 1). The RX pad is pin 20."""

    def __init__(self, chip, sm=1, path=None, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)  # called while waiting: a PC test runs the chip here
        self.sm = chip.sm(sm)
        text = open(path or PROGRAM).read()
        self.loaded = chip.load(text, page=1, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,  # one tick per cycle
            in_base=0,
            in_shiftdir=1,  # right: the first bit of a word ends up in bit 0 after 32 bits
            push_thresh=32,
            autopush=True,  # a word every 32 bits
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def expect(self, n):
        """Push the bit count for a frame of n data bytes. Call before the frame is sent."""
        self.sm.put(rx_count(n))

    def collect(self, n):
        """Pop the words of a frame of n data bytes (see parse_frame). The FIFO is 4 deep: a
        frame of more than four words needs the host to pop during the frame, through the
        idle hook (the RX stalls on a full FIFO and the staged bits then overflow, setting ERR)."""
        out = []
        for _ in range(rx_count(n) // 32 + 3):
            pg.wait_for(lambda: self.sm.rx_fifo() > 0, self.idle, "CAN RX collect")
            out.append(self.sm.get())
        return out
