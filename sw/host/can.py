"""CAN 2.0A bus node for the Polyglot chip (programs/can_node).

Runs on MicroPython with sw/host/polyglot.py (the board) and on CPython (the tests). The chip does
the real-time part with three state machines (SM0 sends, SM1 receives, SM2 acknowledges). This file
is the slow part: it builds frames (CRC-15, the stuff-bit count), loads and starts the node, sends a
frame and reports how it ended, and turns the receiver's bit streams into frames with a status.
programs/can_node/NOTES.md has the design, the FIFO formats, the pins and the limits.

Written from the Bosch CAN Specification 2.0, part A (CAN 2.0A, base frames, 11-bit identifiers).
"""

import polyglot as pg

SM_TX, SM_RX, SM_ACK = 0, 1, 2
PIN_TX = 11  # uo_out[3]; dominant (0) from reset until SM0 starts, see NOTES.md
PIN_RX = 20  # ui_in[4]
PIN_TXING = 9  # uo_out[1]: SM0 raises it while it sends, SM1 reads it
IRQ_GO, IRQ_ACK, IRQ_TOKEN = 4, 5, 6
MOV_PINS_RECESSIVE = 0xA00B  # mov pins, ~null
CLOCK = 60000000
STUFF_N = 5
HDR_BITS = 19  # SOF, identifier (11), RTR, IDE, r0, DLC (4)
IDLE_BITS = 5  # IDLE after 12 quiet bit times (ISO 11898-1: 11 recessive bits)

# status bits of a received Frame
ST_CRC = 1  # CRC error (the chip sends no ACK)
ST_STUFF = 2  # stuff error (the unstuffer found a wrong stuff bit)
ST_FORM = 4  # form error (CRC delimiter, ACK delimiter or EOF bits 1 to 6 dominant)
ST_EXT = 8  # IDE recessive: an extended frame, not supported
ST_DLC = 16  # DLC above 8
ST_OVERRUN = 32  # the chip's RX FIFO overflowed since the last poll (frames were lost)


# frames ------------------------------------------------------------------------------------------


def crc15(bits):
    """CRC-15/CAN of a list of bits, MSB first: x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1."""
    c = 0
    for b in bits:
        fb = ((c >> 14) & 1) ^ b
        c = (c << 1) & 0x7FFF
        if fb:
            c ^= 0x4599
    return c


def _bits(value, n):
    return [(value >> (n - 1 - i)) & 1 for i in range(n)]


def frame_bits(ident, data=b"", rtr=False, dlc=None):
    """The bits of a standard frame before stuffing: SOF, identifier, RTR, IDE, r0, DLC, data, the
    CRC and the CRC delimiter (1). A remote frame has no data; dlc is then the requested length."""
    if not 0 <= ident < 0x800:
        raise ValueError("identifier is 11 bits")
    if ident >= 0x7F0:
        raise ValueError("identifiers 0x7F0 to 0x7FF are not allowed (Part A 3.1.1: ID-10 to ID-4 not all recessive)")
    data = bytes(data)
    if rtr:
        if data:
            raise ValueError("a remote frame has no data")
        n = 0 if dlc is None else dlc
    else:
        n = len(data) if dlc is None else dlc
        if n != len(data):
            raise ValueError("dlc must equal the data length")
    if not 0 <= n <= 8:
        raise ValueError("CAN 2.0A carries 0 to 8 data bytes")
    b = [0] + _bits(ident, 11) + [1 if rtr else 0, 0, 0] + _bits(n, 4)
    for x in data:
        b += _bits(x, 8)
    return b + _bits(crc15(b), 15) + [1]


def stuff(bits, n=STUFF_N):
    """Insert a bit of the opposite value after n equal bits (6.1 of the spec as 'bit stuffing'),
    the way the LCU does: a stuff bit starts the next run. Returns the list of bits as sent."""
    out = []
    v, run = 0, 0
    for d in bits:
        if run >= n:
            s = 1 - v
            out.append(s)
            v, run = s, 1
        out.append(d)
        if run > 0 and d == v:
            run += 1
        else:
            v, run = d, 1
    return out


def tx_words(ident, data=b"", rtr=False, dlc=None):
    """The words for SM0's TX FIFO: one stream, LSB first: the slot count minus 1 (8 bits), then the
    frame bits (SOF to the CRC delimiter, before stuffing). At most 4 words."""
    b = frame_bits(ident, data, rtr, dlc)
    stream = _bits(len(stuff(b)) - 1, 8)[::-1] + b
    words = []
    for i in range(0, len(stream), 32):
        w = 0
        for j, bit in enumerate(stream[i : i + 32]):
            w |= bit << j
        words.append(w)
    return words


# receiver streams --------------------------------------------------------------------------------


class Frame(object):
    def __init__(self):
        self.ident = 0
        self.rtr = False
        self.dlc = 0
        self.data = b""
        self.status = 0
        self.ack_seen = False  # the ACK slot was dominant (some node acknowledged)
        self.bits = []

    @property
    def ok(self):
        return self.status == 0

    def __repr__(self):
        return "Frame(id=0x%03X rtr=%d dlc=%d data=%s status=%d ack=%d)" % (
            self.ident, self.rtr, self.dlc, self.data.hex() if hasattr(self.data, "hex") else self.data,
            self.status, self.ack_seen)


def stream_words(first):
    """How many words the receiver stream that begins with this word occupies. The first word has
    the first 32 frame bits; the header is bits 0 to 18. Bf = 19 + 8n + 15 bits go out as
    Bf // 32 full words and one partial word, then one status word. n is 0 for a remote frame."""
    rtr = (first >> (31 - 12)) & 1
    dlc = (first >> (31 - 18)) & 15
    n = 0 if rtr else dlc
    bf = HDR_BITS + 8 * n + 15
    return bf // 32 + 2, bf


def parse_stream(words):
    """One receiver stream (stream_words says how long it is) to a Frame."""
    q, bf = stream_words(words[0])
    if len(words) < q:
        raise ValueError("stream needs %d words" % q)
    full = bf // 32
    bits = []
    for w in words[:full]:
        bits += _bits(w, 32)
    bits += _bits(words[full], bf - 32 * full)
    status = words[full + 1]
    f = Frame()
    f.bits = bits
    h = bits[:HDR_BITS]
    f.ident = int("".join(str(x) for x in h[1:12]), 2)
    f.rtr = bool(h[12])
    ide = h[13]
    f.dlc = int("".join(str(x) for x in h[15:19]), 2)
    n = 0 if f.rtr else f.dlc
    body = bits[HDR_BITS : HDR_BITS + 8 * n]
    f.data = bytes(sum(body[8 * i + j] << (7 - j) for j in range(8)) for i in range(n))
    crc_ok = crc15(bits) == 0
    err = status & 1
    st = 0
    if ide:
        st |= ST_EXT
    if f.dlc > 8:
        st |= ST_DLC
    if err:
        st |= ST_STUFF
    if not crc_ok:
        st |= ST_CRC
    else:
        t = _bits(status >> 1, 10)  # CRC delimiter, ACK slot, ACK delimiter, EOF 1 to 7
        f.ack_seen = t[1] == 0
        if t[0] == 0 or t[2] == 0 or 0 in t[3:9]:
            st |= ST_FORM
    f.status = st
    return f


# the node ----------------------------------------------------------------------------------------


class SendResult(object):
    SENT = "sent"  # on the bus whole and acknowledged
    LOST = "arbitration lost"  # the node released the bus and received the winner's frame
    ACK_ERROR = "ack error"  # on the bus whole, nobody acknowledged
    BIT_ERROR = "bit error"  # the bus differed from what the node sent
    PENDING = "pending"

    def __init__(self):
        self.status = self.PENDING
        self.whole = False  # SM0 sent every bit to the CRC delimiter; the ACK slot is still to judge
        self.slot = None  # the slot of the mismatch for LOST and BIT_ERROR


class CanNode(object):
    """The node. chip is a polyglot.Chip. The three SMs are fixed: SM0 TX, SM1 RX, SM2 ACK."""

    def __init__(self, chip, tx_path, rx_path, ack_path, bitrate=500000):
        if CLOCK % bitrate or (CLOCK // bitrate) % 120:
            raise ValueError("bitrate must divide 500 kbit/s by an integer (tick = 120 per bit)")
        self.chip = chip
        self.paths = (tx_path, rx_path, ack_path)
        self.bitrate = bitrate
        self.div = (CLOCK // bitrate) // 120
        self.words = []  # words popped from SM1 and not yet a whole stream
        self.frames = []  # parsed, not yet taken
        self.sent = None  # (SendResult, bits, stuffed bits, ident, arbitration slots) in flight
        self.overrun = False

    def _load(self, path, page, offset):
        with open(path) as f:
            return self.chip.load(f.read(), page=page, offset=offset)

    def start(self):
        c = self.chip
        tx = self._load(self.paths[0], 0, 0)
        rx = self._load(self.paths[1], 1, 0)
        ack = self._load(self.paths[2], 0, 26)
        self.prog = (tx, rx, ack)
        s0, s1, s2 = c.sm(SM_TX), c.sm(SM_RX), c.sm(SM_ACK)
        for sm in (s0, s1, s2):
            sm.active(0)
        d = float(self.div)
        s0.init(prog=tx, clkdiv=d, in_base=PIN_TX, out_base=PIN_TX, out_count=1, set_base=PIN_TXING,
                set_count=1, jmp_pin=PIN_RX, out_shiftdir=1, autopull=True, pull_thresh=32,
                autopush=False)
        s1.init(prog=rx, clkdiv=d, in_base=26, jmp_pin=PIN_TXING, in_shiftdir=0, autopush=True,
                push_thresh=32, fifo_join=pg.PIO_JOIN_RX)
        s2.init(prog=ack, clkdiv=d, out_base=PIN_TX, out_count=1)
        c.lcu_write_regs(0, tx.program)
        regs = dict(rx.program.lcu)
        regs["LCU_RXCFG"] = (regs["LCU_RXCFG"] & ~(0xFFFFF << 8)) | ((1920 * self.div) << 8)
        c.lcu_write_regs(1, regs)
        for sm in (s0, s1, s2):
            sm.active(1)

    # sending -------------------------------------------------------------------------------------

    def _flush_tx(self):
        c = self.chip
        base = pg.REG_SM + pg.SM_STRIDE * SM_TX + pg.SM_SHIFTCTRL
        sc = c._reg_read(base)
        c._reg_write(base, sc | (1 << 30))  # FJOIN_TX changes: both FIFOs flush
        c._reg_write(base, sc)

    def send(self, ident, data=b"", rtr=False, dlc=None):
        """Queue one frame and start it. The chip sends it when the bus is idle. result() says how
        it went. One frame at a time."""
        if self.sent is not None and self.sent[0].status == SendResult.PENDING:
            raise RuntimeError("a frame is still in flight")
        bits = frame_bits(ident, data, rtr, dlc)
        words = tx_words(ident, data, rtr, dlc)
        sm = self.chip.sm(SM_TX)
        self._flush_tx()
        for w in words:
            sm.put(w)
        self.sent = (SendResult(), bits, stuff(bits), ident, len(stuff(bits[:13])))
        self.chip.write(pg.REG_IRQ_FORCE, [1 << IRQ_GO])

    def result(self):
        """The SendResult of the frame sent last (status PENDING until it ends)."""
        self.poll()
        return self.sent[0] if self.sent else None

    # receiving -----------------------------------------------------------------------------------

    def poll(self):
        """Read the chip: SM0's report and SM1's words. Frames go to self.frames."""
        c = self.chip
        s0, s1 = c.sm(SM_TX), c.sm(SM_RX)
        while s0.rx_fifo():
            self._report(s0.get())
        while s1.rx_fifo():
            self.words.append(s1.get())
        if c._reg_read(pg.REG_FDEBUG) & (1 << SM_RX):  # RXSTALL: SM1 found its FIFO full
            self.overrun = True
            c._reg_write(pg.REG_FDEBUG, 1 << SM_RX)
        while self.words:
            q, _ = stream_words(self.words[0])
            if len(self.words) < q:
                break
            f = parse_stream(self.words[:q])
            del self.words[:q]
            if self.overrun:
                f.status |= ST_OVERRUN
                self.overrun = False
            self._own(f)
            self.frames.append(f)

    def _report(self, word):
        if self.sent is None:
            return
        res, bits, stuffed, ident, arb = self.sent
        if res.status != SendResult.PENDING:
            return
        if word == 0xFFFFFFFF:
            res.whole = True  # settled by the own-frame stream (ack slot and bit check)
            return
        slot = len(stuffed) - 1 - word
        res.slot = slot
        if slot < arb and stuffed[slot] == 1 and slot != 0:
            res.status = SendResult.LOST
        else:
            res.status = SendResult.BIT_ERROR

    def _own(self, f):
        """A frame that is the one we sent whole: decide ACK error or a bit error."""
        if self.sent is None:
            return
        res, bits, stuffed, ident, arb = self.sent
        if res.status != SendResult.PENDING or not res.whole:
            return
        if f.bits[:HDR_BITS] != bits[:HDR_BITS]:
            return  # another node's frame: the own stream has our header
        if f.bits[: len(bits) - 1] != bits[:-1]:
            res.status = SendResult.BIT_ERROR
        elif not f.ack_seen:
            res.status = SendResult.ACK_ERROR
        else:
            res.status = SendResult.SENT
        f.own = True

    def stop(self):
        """Disable the three SMs and release pin 11. Disabling during an ACK pulse would leave pin 11
        dominant, so a forced `mov pins, ~null` on SM0 (OUT_BASE 11) follows."""
        c = self.chip
        for n in (SM_TX, SM_RX, SM_ACK):
            c.sm(n).active(0)
        c.sm(SM_TX).exec(MOV_PINS_RECESSIVE)

    def take(self):
        """Pop the received frames since the last call (our own frames are included)."""
        self.poll()
        out, self.frames = self.frames, []
        return out
