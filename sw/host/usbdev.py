"""USB 1.1 low-speed device stack for the Polyglot chip (programs/usb_dev).

Runs on MicroPython with sw/host/polyglot.py (the board) and on CPython (the tests). The chip does
the time-critical part: it matches our address, ACKs good SETUP and OUT data, answers an IN token
with the packet staged in SM2's TX FIFO or with a NAK. This file is the slow part: descriptors, the
control state machine, data toggles, packet staging (CRC16, stuff-bit count) and keyboard reports.
programs/usb_dev/NOTES.md has the architecture, the FIFO formats and the limits.
"""

import polyglot as pg

VID = 0x1209  # pid.codes
PID = 0x0001  # pid.codes' test PID: TEST ONLY, not a product ID
SYNC = 0x80
PID_DATA0 = 0xC3
PID_DATA1 = 0x4B
PID_ACK = 0xD2
PID_NAK = 0x5A
PID_STALL = 0x1E
RESIDUE = 0xB001  # CRC-16/USB register after a good packet (hardware form)

# pins (docs/protocols.md, USB device entry)
DP = 4  # D+ (uio[4]); D- is pin 5
PIN_ARMED = 8
PIN_TAG = 9
PIN_ZERO = 13  # SM0's JMP_PIN: a uo_out nobody sets, always 0
IRQ_REPLY = 2

# forced instruction words
I_PULL = 0x80A0  # pull block
I_MOV_Y_OSR = 0xA047
I_MOV_X_OSR = 0xA027
I_MOV_ISR_OSR = 0xA0C7
I_JMP0 = 0x0000



def crc16(data):
    """CRC-16/USB of the byte string, as sent on the bus (complemented)."""
    c = 0xFFFF
    for b in data:
        for i in range(8):
            fb = ((b >> i) & 1) ^ (c & 1)
            c >>= 1
            if fb:
                c ^= 0xA001
    return c ^ 0xFFFF


def crc5(v11):
    c = 0x1F
    for i in range(11):
        fb = ((v11 >> i) & 1) ^ (c & 1)
        c >>= 1
        if fb:
            c ^= 0x14
    return c ^ 0x1F


def token_field(addr, endp):
    """The 16 bits after the PID of a token, first bit on the wire in bit 0."""
    v = (addr & 0x7F) | ((endp & 0xF) << 7)
    return v | (crc5(v) << 11)


def stuffed_count(data):
    """Coded OUT executions the LCU needs for these bytes (data bits, LSB first, plus the stuff
    bits it inserts after six 1s, including one after the last bit)."""
    n = 0
    run = 0
    for b in data:
        for i in range(8):
            n += 1
            if (b >> i) & 1:
                run += 1
                if run == 6:
                    n += 1
                    run = 0
            else:
                run = 0
    return n


def packet_words(pid, payload=None):
    """The 4 TX FIFO words of a staged packet: the header (OUT executions - 1) and 3 body words.
    payload None: a handshake (sync and PID only). Otherwise DATA with CRC16."""
    body = [SYNC, pid]
    if payload is not None:
        body += list(payload)
        c = crc16(payload)
        body += [c & 0xFF, c >> 8]
    if len(body) > 12:
        raise ValueError("a low-speed packet is at most 8 payload bytes")
    n = stuffed_count(body)
    body += [0] * (12 - len(body))
    words = [n - 1]
    for i in range(0, 12, 4):
        words.append(body[i] | (body[i + 1] << 8) | (body[i + 2] << 16) | (body[i + 3] << 24))
    return words


# descriptors ------------------------------------------------------------------------------------

HID_REPORT = bytes(
    [
        0x05, 0x01, 0x09, 0x06, 0xA1, 0x01, 0x05, 0x07, 0x19, 0xE0, 0x29, 0xE7, 0x15, 0x00, 0x25, 0x01,
        0x75, 0x01, 0x95, 0x08, 0x81, 0x02, 0x95, 0x01, 0x75, 0x08, 0x81, 0x01, 0x95, 0x05, 0x75, 0x01,
        0x05, 0x08, 0x19, 0x01, 0x29, 0x05, 0x91, 0x02, 0x95, 0x01, 0x75, 0x03, 0x91, 0x01, 0x95, 0x06,
        0x75, 0x08, 0x15, 0x00, 0x25, 0x65, 0x05, 0x07, 0x19, 0x00, 0x29, 0x65, 0x81, 0x00, 0xC0,
    ]
)


def descriptors(ep1=False):
    """(device, config, strings) for the keyboard (ep1) or the vendor-class EP0-only device."""
    dev = bytes(
        [18, 1, 0x10, 0x01, 0, 0, 0, 8, VID & 0xFF, VID >> 8, PID & 0xFF, PID >> 8, 0x00, 0x01, 1, 2, 0, 1]
    )
    if ep1:
        cfg = bytes([9, 2, 34, 0, 1, 1, 0, 0x80, 50]) + bytes([9, 4, 0, 0, 1, 3, 1, 1, 0])
        cfg += bytes([9, 0x21, 0x11, 0x01, 0, 1, 0x22, len(HID_REPORT), 0])
        cfg += bytes([7, 5, 0x81, 3, 8, 0, 10])
    else:
        cfg = bytes([9, 2, 18, 0, 1, 1, 0, 0x80, 50]) + bytes([9, 4, 0, 0, 0, 0xFF, 0, 0, 0])

    def s(text):
        raw = text.encode("utf-16-le") if hasattr(text, "encode") else b""
        return bytes([2 + len(raw), 3]) + raw

    strings = [bytes([4, 3, 0x09, 0x04]), s("Polyglot"), s("Polyglot HID keyboard" if ep1 else "Polyglot vendor device")]
    return dev, cfg, strings


# the device -------------------------------------------------------------------------------------

STATE_IDLE = 0
STATE_IN = 1  # an IN data stage or a status stage: packets staged one at a time, each until ACKed
STATE_OUT = 3  # waiting for the OUT data stage

IRQ_HOST_ACK = 3  # SM2: the host ACKed our DATA packet
IRQ_NAK_SENT = 4  # SM2: it sent a NAK
MASK_ACK = 1 << IRQ_HOST_ACK
MASK_NAK = 1 << IRQ_NAK_SENT


class UsbDevice(object):
    """The device. chip is a polyglot.Chip. The three SMs are fixed: SM0 token, SM1 data, SM2 TX.

    A DATA packet stays "in flight" until SM2 reports the host's ACK (irq 3). A packet whose ACK
    never comes and whose IN is repeated (SM2 sends a NAK, irq 4) is staged again with the same
    data toggle (USB 2.0 8.5.3, 8.6.4)."""

    RX_AGE_US = 2000  # a carried RX tail with no new word for this long is dropped
    ADDR_APPLY_US = 1000  # SET_ADDRESS: apply the address this long after the status ZLP left the FIFO

    def __init__(self, chip, rx_path, tx_path, ep1=False, clock=None):
        # clock() returns microseconds. The tests pass the simulated chip time; on a board it is the
        # MCU's microsecond tick.
        self.clock = clock or _default_clock()
        self.sent_at = 0
        self.rx_buf = []  # words popped from SM1's RX FIFO and not yet part of a packet
        self.rx_seen = self.clock()  # when the last word came
        self.max_words_per_pass = None  # tests: pop at most this many words in a pass
        self.chip = chip
        self.ep1 = ep1
        self.rx_path = rx_path
        self.tx_path = tx_path
        self.address = 0
        self.pending_address = None
        self.configuration = 0
        self.state = STATE_IDLE
        self.pkts = []  # the payloads of the IN transfer in progress, 8 bytes at most each
        self.idx = 0  # the packet being staged or in flight; the toggle is DATA1 for even idx
        self.inflight = False
        self.sent_seen = False
        self.stalled = False
        self.leds = 0
        self.log = []
        self.dev_desc, self.cfg_desc, self.strings = descriptors(ep1)
        self.setup_count = 0

    # chip configuration ------------------------------------------------------------------------

    def _load_reg(self, sm, instr, value):
        """Load a 32-bit value into X or Y of SM sm: push it, then force pull and mov."""
        s = self.chip.sm(sm)
        s.put(value)
        s.exec(I_PULL)
        s.exec(instr)

    def start(self):
        c = self.chip
        rx = c.load(open(self.rx_path).read(), page=0, offset=0)
        tx = c.load(open(self.tx_path).read(), page=1, offset=0)
        self.rx, self.tx = rx, tx
        s0, s1, s2 = c.sm(0), c.sm(1), c.sm(2)
        for sm in (s0, s1, s2):
            sm.active(0)
        s0.init(prog=rx, clkdiv=1.0, in_base=0, set_base=PIN_ARMED, set_count=1, jmp_pin=PIN_ZERO,
                in_shiftdir=1, out_shiftdir=1, autopush=False, push_thresh=32)
        s1.init(prog=rx, clkdiv=1.0, in_base=0, set_base=PIN_TAG, set_count=1, jmp_pin=PIN_ARMED,
                in_shiftdir=1, out_shiftdir=1, autopush=True, push_thresh=32)
        s2.init(prog=tx, clkdiv=5.0, in_base=DP, out_base=DP, out_count=1, set_base=DP, set_count=2,
                jmp_pin=PIN_TAG, in_shiftdir=1, out_shiftdir=1, autopull=False, pull_thresh=32)
        base = pg.REG_SM + pg.SM_STRIDE * 2
        ex = c._reg_read(base + pg.SM_EXECCTRL)
        ex = pg.field_set(ex, pg.EXECCTRL_STATUS_N, 4)
        ex = pg.field_set(ex, pg.EXECCTRL_STATUS_SEL, 0)
        c._reg_write(base + pg.SM_EXECCTRL, ex)
        c.lcu_write_regs(0, rx.program)
        c.lcu_write_regs(1, rx.program)
        c.lcu_write_regs(2, tx.program)
        self._load_reg(0, I_MOV_Y_OSR, token_field(0, 0) << 16)
        self._load_reg(1, I_MOV_Y_OSR, RESIDUE)
        self._load_reg(2, I_MOV_ISR_OSR, (PID_NAK << 8) | SYNC)
        self._load_reg(2, I_MOV_Y_OSR, (PID_ACK << 8) | SYNC)
        # autopull is on only once the constants are loaded: a forced pull does not load under it
        sc = base + pg.SM_SHIFTCTRL
        c._reg_write(sc, c._reg_read(sc) | (1 << 17))
        for sm in (s0, s1, s2):
            sm.active(1)

    def set_address_register(self, addr):
        """Reload SM0's token constant for the new address (SM0 is idle between packets)."""
        s0 = self.chip.sm(0)
        s0.active(0)
        self._load_reg(0, I_MOV_Y_OSR, token_field(addr, 0) << 16)
        s0.exec(I_JMP0 | self.rx.offset)
        s0.active(1)
        self.address = addr

    # packet staging ----------------------------------------------------------------------------

    def _flush_tx(self):
        c = self.chip
        base = pg.REG_SM + pg.SM_STRIDE * 2 + pg.SM_SHIFTCTRL
        sc = c._reg_read(base)
        c._reg_write(base, sc | (1 << 30))  # FJOIN_TX changes: both FIFOs flush
        c._reg_write(base, sc)

    def tx_fifo_level(self):
        return self.chip.sm(2).tx_fifo()

    def stage(self, pid, payload=None):
        self._flush_tx()
        self.chip.irq_clear(MASK_NAK)
        s2 = self.chip.sm(2)
        for w in packet_words(pid, payload):
            s2.put(w)

    def _stage_current(self):
        pid = PID_DATA1 if self.idx % 2 == 0 else PID_DATA0
        self.stage(pid, self.pkts[self.idx])
        self.inflight = True
        self.sent_seen = False

    # control transfers -------------------------------------------------------------------------

    def _descriptor(self, wvalue, windex):
        t, i = wvalue >> 8, wvalue & 0xFF
        if t == 1:
            return self.dev_desc
        if t == 2:
            return self.cfg_desc
        if t == 3:
            if i < len(self.strings):
                return self.strings[i]
            return None
        if t == 0x21 and self.ep1:
            return self.cfg_desc[18:27]
        if t == 0x22 and self.ep1:
            return HID_REPORT
        return None

    def _stall(self):
        self.stalled = True
        self.state = STATE_IDLE
        self.stage(PID_STALL)
        self.log.append("stall")

    def _begin_in(self, data, wlength):
        """An IN data stage: the data cut to wLength, 8 bytes a packet, and a zero-length packet
        when it ends short on a multiple of 8 (USB 2.0 5.5.3, 8.5.3). wLength 0 is a no-data
        transfer: only the status stage."""
        if wlength == 0:
            return self._status_in()
        data = bytes(data[:wlength])
        pkts = [data[i : i + 8] for i in range(0, len(data), 8)]
        if len(data) < wlength and len(data) % 8 == 0:
            pkts.append(b"")
        self._start_in(pkts)

    def _status_in(self):
        self._start_in([b""])

    def _start_in(self, pkts):
        self.pkts = pkts
        self.idx = 0
        self.state = STATE_IN
        self._stage_current()

    def handle_setup(self, pkt):
        bm, br, wv, wi, wl = pkt[0], pkt[1], pkt[2] | (pkt[3] << 8), pkt[4] | (pkt[5] << 8), pkt[6] | (pkt[7] << 8)
        self.setup_count += 1
        self.log.append(("setup", bm, br, wv, wi, wl))
        self.pending_address = None
        self.state = STATE_IDLE
        self.inflight = False
        self.stalled = False
        # SM2 dropped any staged words when it ACKed this SETUP
        self.chip.irq_clear(MASK_ACK | MASK_NAK)
        if bm == 0x80 and br == 6:  # GET_DESCRIPTOR
            d = self._descriptor(wv, wi)
            if d is None:
                return self._stall()
            return self._begin_in(d, wl)
        if bm == 0x00 and br == 5:  # SET_ADDRESS
            self.pending_address = wv & 0x7F
            return self._status_in()
        if bm == 0x00 and br == 9:  # SET_CONFIGURATION
            if wv not in (0, 1):
                return self._stall()
            self.configuration = wv
            self.on_configured(wv)
            return self._status_in()
        if bm == 0x80 and br == 8:  # GET_CONFIGURATION
            return self._begin_in(bytes([self.configuration]), wl)
        if bm in (0x80, 0x81, 0x82) and br == 0:  # GET_STATUS
            return self._begin_in(bytes([0, 0]), wl)
        if bm == 0x21 and br == 0x0A:  # SET_IDLE
            return self._status_in()
        if bm == 0x21 and br == 0x0B:  # SET_PROTOCOL
            return self._status_in()
        if bm == 0x21 and br == 0x09 and wl >= 1:  # SET_REPORT
            self.state = STATE_OUT
            return
        return self._stall()

    def on_configured(self, value):
        pass

    # receive side ------------------------------------------------------------------------------

    def rx_idle(self):
        """True when SM1 waits for a packet (its PC is at the program start), so every packet whose
        words are in the FIFO is complete."""
        pc = self.chip._reg_read(pg.REG_SM + pg.SM_STRIDE * 1 + pg.SM_ADDR)
        return pc == self.rx.offset

    def read_packets(self):
        """Pop the words SM1 has pushed and return the good packets as (pid, payload).

        A packet's words can arrive over more than one pass: SM1 pushes a word every 4 bytes while the
        packet is still on the wire. So the words are kept between passes:
        - SM1's PC is read BEFORE popping. If SM1 is inside a packet, the words are only collected and
          nothing is parsed (the packet may be unfinished), however many passes that takes, until the
          packet ends or RX_AGE_US passes with no new word (a stuck SM1: a full FIFO, a token read as
          data), when whatever is complete is parsed and the rest is dropped.
        - When SM1 is idle every packet that exists has been pushed. A tail that still looks incomplete
          is kept if words arrived in this pass (SM1 may have started a packet after the PC read) and
          dropped if the FIFO was empty: a complete packet would have been pushed by now.
        - A bus reset clears the buffer.
        """
        s1 = self.chip.sm(1)
        idle = self.rx_idle()
        words = []
        while s1.rx_fifo() > 0 and (self.max_words_per_pass is None or len(words) < self.max_words_per_pass):
            words.append(s1.get())
        self.rx_buf += words
        now = self.clock()
        if words or not self.rx_buf:
            self.rx_seen = now
        stale = now - self.rx_seen >= self.RX_AGE_US
        if not idle and not stale:
            return []
        pkts, rest = split_rx_words(self.rx_buf)
        if rest and ((idle and not words) or stale):
            rest = []
        self.rx_buf = rest
        return pkts

    def poll_bus(self):
        """Bus reset detection (USB 2.0 7.1.7.5): the host holds SE0 (both lines low) for at least
        10 ms. The chip cannot see it, so the firmware reads PAD_IN: two reads with SE0 in a row
        arm the reset, and the first read with the bus back at J completes it."""
        pad = self.chip._reg_read(pg.REG_PAD_IN)
        se0 = ((pad >> DP) & 3) == 0
        if se0:
            self._se0_polls = getattr(self, "_se0_polls", 0) + 1
        else:
            if getattr(self, "_se0_polls", 0) >= 2:
                self.bus_reset()
            self._se0_polls = 0

    def bus_reset(self):
        self.log.append("reset")
        self.state = STATE_IDLE
        self.configuration = 0
        self.pending_address = None
        self.inflight = False
        self.stalled = False
        self.pkts = []
        self.rx_buf = []
        self._flush_tx()
        if self.address != 0:
            self.set_address_register(0)

    def _confirmed(self):
        """The host ACKed the packet in flight: next packet, or the end of the transfer."""
        self.chip.irq_clear(MASK_ACK | MASK_NAK)
        self.inflight = False
        if self.tx_fifo_level() > 0:
            self._flush_tx()
        self.idx += 1
        if self.idx < len(self.pkts):
            self._stage_current()
            return
        self.state = STATE_IDLE
        if self.pending_address is not None:
            # SET_ADDRESS takes effect after its status stage (USB 2.0 9.4.6)
            self.set_address_register(self.pending_address)
            self.pending_address = None

    def service(self):
        """One pass of the firmware: new packets, then the transmit side."""
        self.poll_bus()
        for pid, payload in self.read_packets():
            if pid == PID_DATA0 and len(payload) == 8 and self.state != STATE_OUT:
                self.handle_setup(payload)
            elif self.state == STATE_OUT and pid in (PID_DATA0, PID_DATA1):
                self.leds = payload[0] if payload else 0
                self.log.append(("led", self.leds))
                self.chip.irq_clear(MASK_ACK | MASK_NAK)
                self._status_in()
            elif pid in (PID_DATA0, PID_DATA1) and len(payload) == 0:
                # the OUT status stage of an IN transfer: the host has the last data (8.5.3.3)
                self.state = STATE_IDLE
                self.inflight = False
            else:
                self.log.append(("ignored", pid, payload))
        fl = self.chip.irq()
        if self.inflight:
            if fl & MASK_ACK:
                self._confirmed()
            elif self.tx_fifo_level() < 4:  # SM2 pulled the header: sent (short packets leave words)
                if not self.sent_seen:
                    # NAKs raised before this point are older than the packet: forget them
                    self.sent_seen = True
                    self.sent_at = self.clock()
                    self.chip.irq_clear(MASK_NAK)
                elif fl & MASK_NAK:
                    self.log.append(("resend", self.idx))
                    self._stage_current()
                elif self.pending_address is not None and self.clock() - self.sent_at >= self.ADDR_APPLY_US:
                    # USB 2.0 9.2.6.3: the status stage is done when the device sent the ZLP or saw
                    # the ACK. No ACK and no repeated IN for 1 ms: take the address (the host starts
                    # using it within 2 ms).
                    self.log.append("addr-timeout")
                    self._confirmed()
        elif self.stalled and self.tx_fifo_level() < 4 and fl & MASK_NAK:
            self.stage(PID_STALL)


def _default_clock():
    import time

    if hasattr(time, "ticks_us"):  # MicroPython
        return lambda: time.ticks_us()
    return lambda: int(time.monotonic() * 1e6)


def _start_like(word):
    """A word that can begin a good packet: its second byte is a DATA0 or DATA1 PID."""
    return ((word >> 8) & 0xFF) in (PID_DATA0, PID_DATA1)


def split_rx_words(words):
    """Find the good packets in the words SM1 pushed. A packet starts with a word whose second byte
    is a valid DATA PID; its bytes are sync, PID, payload and CRC16, and the chip pushes one flush word
    after the full words. A candidate is good when the CRC16 of its payload matches. Bad packets leave
    junk words before it, so every start is tried.

    Returns (packets, rest). Every start is tried first, so every complete packet in the words is
    found. rest is the span after the last complete packet that begins at a word that looks like a
    packet start, has fewer than 4 words after it and matches nothing yet: that packet may still be
    arriving (a packet is at most 4 words, 2 + 8 + 2 bytes and the flush word). A span that contains a
    complete packet is never rest. The caller keeps rest for the next pass."""
    out = []
    cand = None
    i = 0
    n = len(words)
    while i < n:
        found = None
        # longest first: a packet with zero bytes up front also looks like a shorter one (a zero-length
        # packet is sync, PID and two zero CRC bytes), and only the longer match can be the whole packet
        for length in range(8, -1, -1):
            nbytes = 2 + length + 2
            # the chip always pushes one more word (the flush) after the full words
            total = nbytes // 4 + 1
            if i + total > n:
                continue
            stream = []
            full = nbytes // 4
            for w in words[i : i + full]:
                stream += [(w >> (8 * j)) & 0xFF for j in range(4)]
            k = nbytes % 4
            if k:
                w = words[i + full]
                stream += [(w >> (32 - 8 * k + 8 * j)) & 0xFF for j in range(k)]
            pid = stream[1]
            if (pid >> 4) != ((~pid) & 0xF) or pid not in (PID_DATA0, PID_DATA1):
                continue
            payload = stream[2 : 2 + length]
            crc = stream[2 + length] | (stream[3 + length] << 8)
            if crc == crc16(payload):
                found = (pid, payload, total)
                break
        if found:
            out.append((found[0], found[1]))
            i += found[2]
            cand = None  # what came before is junk or part of this packet's span
        else:
            if cand is None and n - i < 4 and _start_like(words[i]):
                cand = i
            i += 1
    return out, (list(words[cand:]) if cand is not None else [])


def parse_rx_words(words):
    """The good packets in the words, as (pid, payload). A tail that may still be arriving is left out."""
    return split_rx_words(words)[0]
