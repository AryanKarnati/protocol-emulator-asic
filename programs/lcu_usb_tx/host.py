"""lcu_usb_tx host side: load the USB low-speed TX program, configure SM0, send DATA packets.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython. frame_words() is pure
Python and is the FIFO format of NOTES.md. The chip-side functions (load, init, LCU registers,
push) are exercised by sw/host/test/test_lcu_host_programs.py against `pgsim chip-serve --lcu`.

Interface (NOTES.md has the formats and limits):
  send_packet(payload, pid=0xC3): one DATA packet. Sync and EOP are the program's.
  TX words: the header, then the sync byte, the PID and the payload, 4 bytes per word (LSB first).
  A packet is at most 8 payload bytes, so its words fit the 4-deep TX FIFO: send_packet preloads
  them, and the caller starts the TX after that. No refill happens during the packet.
"""

import polyglot as pg

PROGRAM = "lcu_usb_tx.json"  # the pgasm JSON that the dune test checks

DP = 4  # D+ (uio[4]); D- is DP + 1 (uio[5]), written with NOT D+ by TX_DIFF
SYNC = 0x80
DATA0 = 0xC3  # PID byte: DATA0 (the low nibble 0011 and its complement)
DATA1 = 0x4B


def check_pid(pid):
    """The sync and the PID are not stuffed by this program (NOTES.md): their longest run of
    1s, including the sync's last 1, must stay below six. DATA0 and DATA1 do."""
    if not (isinstance(pid, int) and 0 <= pid <= 255):
        raise ValueError("PID must be a byte 0..255, got %r" % (pid,))
    if (pid >> 4) != ((~pid) & 0xF):
        raise ValueError("PID 0x%02x: the high nibble must be the complement of the low nibble" % pid)
    run = 1  # the sync's last bit is 1
    best = 0
    for i in range(8):
        if (pid >> i) & 1:
            run += 1
            best = max(best, run)
        else:
            run = 0
    if best >= 6:
        raise ValueError("PID 0x%02x has a run of six 1s with the sync: not supported" % pid)
    return pid


def pack_bytes(stream):
    """Pack bytes into 32-bit words, 4 per word, the first byte in [7:0]. A partial last word is
    zero-padded; the header says how many bits are used."""
    words = []
    for i in range(0, len(stream), 4):
        w = 0
        for j, b in enumerate(stream[i : i + 4]):
            w |= b << (8 * j)
        words.append(w)
    return words


def frame_words(payload, pid=DATA0):
    """The TX FIFO words of one DATA packet: the header (payload bits - 1, shifted left, bit 0 is
    the idle 0), then the packed bytes: the sync, the PID and the payload (4 bytes per word)."""
    n = len(payload)
    if n < 1 or n > 8:
        raise ValueError("payload is 1 to 8 bytes (the low-speed packet limit, so it fits the FIFO)")
    for b in payload:
        if b < 0 or b > 0xFF:
            raise ValueError("payload bytes are 0 to 255")
    header = (8 * n - 1) << 1
    return [header] + pack_bytes([SYNC, check_pid(pid)] + list(payload))


class UsbTx(object):
    """One USB LS TX on SM `sm` (default 0). D+ is pin 4 and D- is pin 5."""

    def __init__(self, chip, sm=0, path=None, idle=None):
        self.chip = chip
        self.idle = idle or (lambda: None)  # called while waiting: a PC test runs the chip here
        self.sm = chip.sm(sm)
        text = open(path or PROGRAM).read()
        self.loaded = chip.load(text, page=0, offset=0)
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,  # one tick per cycle: 40 cycles per bit at 1.5 Mbit/s
            out_base=DP,
            out_count=1,  # TX_DIFF writes D- too
            set_base=DP,
            set_count=2,  # the SE0 and J of the EOP
            jmp_pin=28,  # STUFF_DUE
            out_shiftdir=1,  # right: LSB first
            pull_thresh=32,  # autopull: the OSR refills every 32 bits (4 bytes per word)
            autopull=True,
        )
        chip.lcu_write_regs(sm, self.loaded.program)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def send_packet(self, payload, pid=DATA0):
        """Preload the packet words. Call it before start(): the words fit the 4-deep FIFO, so the
        TX never waits for the host during the packet."""
        words = frame_words(payload, pid)
        if len(words) > 4:
            raise ValueError("the packet needs %d FIFO words; the FIFO holds 4" % len(words))
        for w in words:
            self.sm.put(w)
