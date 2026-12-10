"""lcu_usb_rx host side: load the USB low-speed RX program, configure SM1, receive DATA packets.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. The pure helpers
(count_word, parse_packet) are the FIFO format of NOTES.md (in lcu_usb_tx/). The chip-side
functions are exercised by sw/host/test/test_lcu_host_programs.py against `pgsim chip-serve`.

Interface (NOTES.md has the formats and limits):
  count word: the payload bytes + 2 CRC bytes, pushed before the packet.
  RX words: the PID, the payload bytes and the 2 CRC bytes, packed 4 per word (the autopush, first
  byte in [7:0]), then one flush word with the partial bytes (k = (n + 3) % 4 of them, at the top,
  [31:32-8k]; stale if k is 0), then the CRC register (low 16 bits), then the end-of-packet pins
  (bit 24 SE0, bit 26 ERR).
  rx_word_count(n) = (n + 3) // 4 + 3 words for an n-byte payload.
"""

import polyglot as pg

PROGRAM = "lcu_usb_rx.json"  # the pgasm JSON that the dune test checks

DP = 4  # RX_PIN: D+; SE0 is read from pin 24 (the LCU) with the partner pin 5
RESIDUE = 0xB001  # the CRC-16/USB register after a good packet (no final XOR)
SE0_BIT = 24
ERR_BIT = 26


def count_word(payload_len):
    """The word that tells the RX how many bytes follow the PID: the payload and 2 CRC bytes."""
    if payload_len < 1 or payload_len > 255:
        raise ValueError("payload is 1 to 255 bytes")
    return payload_len + 2


def rx_word_count(payload_len):
    """The RX words of one packet: the packed bytes (PID, payload, 2 CRC bytes) in full words
    plus the flush word, then the CRC register and the end-of-packet pins."""
    return (payload_len + 3) // 4 + 3


def parse_packet(words, payload_len):
    """Split the RX words of one packet. Returns (pid, payload, crc_ok, se0, err).

    crc_ok is the CRC register equal to the residue. se0 is the SE0 bit of the end-of-packet
    word, err its ERR bit."""
    n = payload_len
    if len(words) != rx_word_count(n):
        raise ValueError("expected %d words, got %d" % (rx_word_count(n), len(words)))
    # The autopushed words hold 4 bytes each, first byte in [7:0]. The flush word holds the k
    # partial bytes (k = (n + 3) % 4) at the top: the ISR shifts right, so after k bytes the first
    # is at bit 32 - 8k. When k is 0 the flush word is stale and is skipped.
    stream = []
    for w in words[:-3]:
        stream += [(w >> (8 * j)) & 0xFF for j in range(4)]
    k = (n + 3) % 4
    flush = words[-3]
    stream += [(flush >> (32 - 8 * k + 8 * j)) & 0xFF for j in range(k)]
    pid = stream[0]
    payload = stream[1 : 1 + n]
    crc_reg = words[-2] & 0xFFFF
    eop = words[-1]
    return (
        pid,
        payload,
        crc_reg == RESIDUE,
        (eop >> SE0_BIT) & 1 == 1,
        (eop >> ERR_BIT) & 1 == 1,
    )


class UsbRx(object):
    """One USB LS RX on SM `sm` (default 1). The RX reads D+ on pin 4."""

    def __init__(self, chip, sm=1, path=None, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)
        self.sm = chip.sm(sm)
        text = open(path or PROGRAM).read()
        self.loaded = chip.load(text, page=1, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,
            in_base=0,  # the program waits on pin 4 and reads pins with IN_BASE 0
            in_shiftdir=1,  # right: the bits come in LSB first
            push_thresh=32,  # autopush: a word every 4 bytes
            autopush=True,
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        """Start the RX after the TX has started and driven J (the TX's program sets the idle):
        until then D+ reads the reset level, which releases the RX's wait on the first K."""
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def expect(self, payload_len):
        """Push the count. Call it before the packet is sent: the RX waits for it at start."""
        self.sm.put(count_word(payload_len))

    def collect(self, payload_len):
        """Pop the packet's words (waiting for each). Returns parse_packet's result."""
        words = []
        for _ in range(rx_word_count(payload_len)):
            while self.sm.rx_fifo() == 0:  # get() does not block
                self.idle()
            words.append(self.sm.get())
        return parse_packet(words, payload_len)
