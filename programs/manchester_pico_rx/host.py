"""manchester_pico_rx host side: the pico-examples manchester_encoding RX, unmodified, on one SM.

The shipped chip has no Manchester receiver in the LCU (lcu.md section 9, cut 2; HWCFG bit 27),
so its receiver is the plain PIO program from pico-examples, `manchester_rx`. The program is not
ours and is not edited: this host loads it from the corpus copy (byte-identical with pioasm, as in
block 4) and decodes the bits on the host. The program has no framing, so the host finds the SFD
in the bit stream, reads the length byte and the payload, and checks the CRC-32 with zlib (stdlib).

Line convention: pico-examples (1 = low then high, 0 = high then low) is the same as lcu_manch_tx
with manch_inv 0 (IEEE 802.3 polarity in its header). Rate: the RX takes 12 PIO cycles per bit, so
clkdiv 5 gives 60 system cycles per bit, the 1 Mbit/s of lcu_manch_tx at 60 MHz.

Start (see NOTES.md): the SM enters at offset 3 (start_of_1, `wait 1 pin 0`), as the pico code
asks before enabling, and X is set to 1 (`set x, 1`, the pico host's init). Entry 0 misses a bit.

The RX pushes a word per 32 bits, so a frame's bit count must be a multiple of 32; the host refuses
another count, because the last bits would never be pushed.
"""

import binascii
import json
import os

import polyglot as pg

HERE = os.path.dirname(os.path.abspath(__file__))
PICO_JSON = os.path.join(
    HERE, "..", "..", "sw", "pgasm", "test", "corpus", "pico-examples", "pio",
    "manchester_encoding", "manchester_encoding.pio.json",
)
RX_PIN = 20  # ui_in[4]: the loopback of uo_out[3] (the TX pin 11), as the other pairs use
CLKDIV = 5.0  # 12 PIO cycles per bit * 5 = 60 system cycles per bit (1 Mbit/s at 60 MHz)
# The pico-examples C init (manchester_encoding.pio.c-sdk.h, manchester_rx_program_init) starts the
# SM at offset 0, then executes these before enabling: set x, 1; set y, 0; wait 1 pin 0 [2].
SET_X_1 = 0xE021  # set x, 1 (SET, dest X, data 1)
SET_Y_0 = 0xE040  # set y, 0 (SET, dest Y, data 0)
WAIT_1_PIN_0_D2 = 0x20A0 | (2 << 8)  # wait 1 pin 0 with delay 2
SFD = 0xD5


def program_text():
    """A single-program pgasm JSON text for manchester_rx, taken from the pico-examples copy."""
    src = json.load(open(PICO_JSON))
    rx = [p for p in src["programs"] if p["name"] == "manchester_rx"]
    if len(rx) != 1:
        raise ValueError("manchester_rx not found in %s" % PICO_JSON)
    return json.dumps(
        {
            "pioASMVersion": src["pioASMVersion"],
            "publicSymbols": src.get("publicSymbols", {}),
            "programs": rx,
        }
    )


def frame_bits(n, pad=0):
    """The bits of a frame with an n-byte payload and `pad` extra preamble bytes: the raw
    preamble and SFD (8 + pad bytes), the length byte, the payload and the 32-bit CRC."""
    return 8 * (8 + pad) + 8 * (1 + n) + 32


def pad_for(n):
    """The extra preamble bytes that make the frame a whole number of 32-bit words (the RX pushes
    only whole words): n + pad = 3 mod 4."""
    return (3 - n) % 4


def word_bits(words):
    """The bits of RX words, first bit in bit 0 of the first word (the RX shifts right)."""
    return [(w >> i) & 1 for w in words for i in range(32)]


def _byte(bits, pos):
    return sum(bits[pos + i] << i for i in range(8))


def decode_bits(bits):
    """Find the frame in the bit stream. Returns (payload, crc_ok). The SFD is the first place
    where the bits read 0xD5 LSB first AND the bit before it is 1 (the 0xAA preamble ends in 1).
    The bare pattern also occurs inside the preamble's alternation (1010101 then the SFD's 1), so
    the 1 before it is what picks the SFD. The CRC is checked with zlib."""
    sfd_bits = [(SFD >> i) & 1 for i in range(8)]
    idx = None
    for i in range(1, len(bits) - 8):
        if bits[i - 1] == 1 and bits[i : i + 8] == sfd_bits:
            idx = i
            break
    if idx is None:
        raise ValueError("no SFD (0xD5) in the received bits")
    pos = idx + 8
    n = _byte(bits, pos)
    payload = [_byte(bits, pos + 8 + 8 * k) for k in range(n)]
    crc_pos = pos + 8 + 8 * n
    if crc_pos + 32 > len(bits):
        raise ValueError("the frame is longer than the bits received")
    got = sum(bits[crc_pos + i] << i for i in range(32))
    want = binascii.crc32(bytes([n] + payload)) & 0xFFFFFFFF
    return payload, got == want


class PicoRx(object):
    """The pico-examples manchester_rx on SM `sm` (default 1), line on RX_PIN."""

    def __init__(self, chip, sm=1, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)
        self.sm = chip.sm(sm)
        self._buf = []  # RX words popped early (drain), in order
        self.loaded = chip.load(program_text(), page=1, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=CLKDIV,
            in_base=RX_PIN,
            jmp_pin=RX_PIN,
            in_shiftdir=1,  # right: the bits come in LSB first
            push_thresh=32,
            autopush=True,
        )

    def start(self):
        """Set X to 1 (as the pico host does) and enable the SM at its wait state."""
        self.sm.exec(SET_X_1)
        self.sm.exec(SET_Y_0)
        self.sm.exec(WAIT_1_PIN_0_D2)
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def drain(self):
        """Pop the words the RX has pushed so far into the host's buffer. Call it during a send
        (the RX has 4 words of room; a frame of more than 4 words needs this during the TX)."""
        while self.sm.rx_fifo() > 0:
            self._buf.append(self.sm.get())

    def read_frame(self, bits):
        """Pop the RX words for a frame of `bits` bits and decode it. Returns (payload, crc_ok).
        The bit count must be a multiple of 32 (the RX pushes whole words). Words already drained
        are used first; each wait is bounded (pg.wait_for)."""
        if bits % 32:
            raise ValueError("a frame of %d bits is not a whole number of 32-bit words" % bits)
        need = bits // 32
        while len(self._buf) < need:
            pg.wait_for(lambda: self.sm.rx_fifo() > 0, self.idle, "pico Manchester RX read")
            self._buf.append(self.sm.get())
        words, self._buf = self._buf[:need], self._buf[need:]
        return decode_bits(word_bits(words))
