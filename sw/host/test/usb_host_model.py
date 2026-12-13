"""A USB 1.1 low-speed host, written from USB 2.0 chapters 7 to 9 (usb_20.pdf), for the device tests.

It shares no code with sw/host/usbdev.py or with the cocotb lane: the CRCs, the bit stuffing, the
NRZI coder and the packet formats are written here from the spec. It drives D+ and D- through
`ext` on `pgsim chip-serve` and watches the device through `pads`, one cycle at a time while it
listens, so every reply is captured as a waveform (cycle, D+, D-).

Timing (60 MHz chip clock, 1.5 Mbit/s): one bit is 40 cycles.
Bus model: the host drives ext (J when idle, as a pull-up would); a device that drives a pad
(uio_oe set) overrides it. Where the device drives neither line, the bus is what the host drives.
"""

BIT = 40


# ---- coding (USB 2.0 chapter 7 and 8) -------------------------------------------------------


def crc5_bits(bits):
    """CRC5 over a list of bits (USB 2.0 8.3.5.1): seed 11111, G = x^5 + x^2 + 1, the high bit of
    the remainder xor the data bit, shift left; the CRC is sent inverted, MSb first."""
    r = 0x1F
    for b in bits:
        top = (r >> 4) & 1
        r = (r << 1) & 0x1F
        if top ^ b:
            r ^= 0x05
    r ^= 0x1F
    return [(r >> (4 - i)) & 1 for i in range(5)]


def crc16_bits(bits):
    """CRC16 over a list of bits (8.3.5.2): G = x^16 + x^15 + x^2 + 1, seed all ones."""
    r = 0xFFFF
    for b in bits:
        top = (r >> 15) & 1
        r = (r << 1) & 0xFFFF
        if top ^ b:
            r ^= 0x8005
    r ^= 0xFFFF
    return [(r >> (15 - i)) & 1 for i in range(16)]


def byte_bits(bs):
    out = []
    for b in bs:
        out += [(b >> i) & 1 for i in range(8)]  # LSb first (8.1)
    return out


def pid_byte(pid4):
    return pid4 | ((~pid4 & 0xF) << 4)


PID = {"OUT": 0x1, "IN": 0x9, "SOF": 0x5, "SETUP": 0xD, "DATA0": 0x3, "DATA1": 0xB, "ACK": 0x2, "NAK": 0xA, "STALL": 0xE}
PID_NAME = {v: k for k, v in PID.items()}


def token_bits(name, addr, endp, bad_crc=False):
    v = [(addr >> i) & 1 for i in range(7)] + [(endp >> i) & 1 for i in range(4)]
    crc = crc5_bits(v[::-1][::-1])  # the CRC is computed over the bits in transmission order
    if bad_crc:
        crc[0] ^= 1
    return byte_bits([pid_byte(PID[name])]) + v + crc


def data_bits(name, payload, bad_crc=False):
    crc = crc16_bits(byte_bits(payload))
    if bad_crc:
        crc[3] ^= 1
    return byte_bits([pid_byte(PID[name])]) + byte_bits(payload) + crc


def handshake_bits(name):
    return byte_bits([pid_byte(PID[name])])


def stuff(bits):
    """Insert a 0 after six consecutive 1s (7.1.9), including after the last bit."""
    out = []
    run = 0
    for b in bits:
        out.append(b)
        run = run + 1 if b else 0
        if run == 6:
            out.append(0)
            run = 0
    return out


def nrzi(bits, start_level):
    """NRZI (7.1.8): a 0 is a transition, a 1 keeps the level. Level 1 is K, level 0 is J here is
    NOT assumed: levels are returned as 'J'/'K' symbols given the starting symbol."""
    sym = start_level
    out = []
    for b in bits:
        if b == 0:
            sym = "K" if sym == "J" else "J"
        out.append(sym)
    return out


SYNC_BITS = [0, 0, 0, 0, 0, 0, 0, 1]


def packet_symbols(bits):
    """sync + bits, stuffed, NRZI from idle J, as a list of J/K symbols (one per bit time)."""
    return nrzi(stuff(SYNC_BITS + bits), "J")


def decode_symbols(syms, start="J"):
    """NRZI decode a symbol list given the symbol before it. Returns bits."""
    prev = start
    out = []
    for s in syms:
        out.append(1 if s == prev else 0)
        prev = s
    return out


def unstuff(bits):
    """Remove stuffed zeros. Returns (bits, ok). A stuff position holding a 1 is an error."""
    out = []
    run = 0
    i = 0
    ok = True
    while i < len(bits):
        b = bits[i]
        out.append(b)
        run = run + 1 if b else 0
        i += 1
        if run == 6:
            if i < len(bits):
                if bits[i] != 0:
                    ok = False
                i += 1
            run = 0
    return out, ok


def bits_to_bytes(bits):
    return [sum(bits[i + j] << j for j in range(8)) for i in range(0, len(bits) - len(bits) % 8, 8)]


class Reply(object):
    """What the device sent after a host packet."""

    def __init__(self):
        self.start = None  # cycle of the J to K transition that starts the reply
        self.delay = None  # cycles from the SE0 to J transition that ended the host EOP
        self.edges = []  # (cycle, dp, dm) of every change of the bus while the device drove it
        self.syms = []  # sampled J/K symbols between sync start and EOP
        self.pid = None
        self.payload = None
        self.crc_ok = None
        self.stuff_ok = True
        self.eop_se0 = None  # SE0 length in cycles
        self.eop_j = None  # the J driven after the SE0, in cycles
        self.released = None  # cycles from the start of the SE0 until the device stopped driving
        self.raw_bits = []
        self.release = None  # cycle at which the device stopped driving D+ and D-
        self.eop_j_start = None  # cycle of the SE0 to J transition of the device's EOP

    @property
    def name(self):
        return PID_NAME.get(self.pid & 0xF) if self.pid is not None else None


class Host(object):
    """The host side of one bus. `t` is a polyglot.SimTransport."""

    def __init__(self, t):
        self.t = t
        self.cycle = t.cycle()
        self.dp = 0
        self.dm = 1
        self._apply()
        self.trace = []

    # low level ---------------------------------------------------------------------------

    def _apply(self):
        self.t.ext(0, (self.dm << 5) | (self.dp << 4))

    def drive(self, dp, dm):
        self.dp, self.dm = dp, dm
        self._apply()

    def run(self, n):
        if n > 0:
            self.t.run(n)
            self.cycle += n

    def bus(self):
        """(D+, D-) as the wire has them: the device's outputs where it drives, else the host's."""
        uo, out, oe = self.t.pads()
        dp = (out >> 4) & 1 if (oe >> 4) & 1 else self.dp
        dm = (out >> 5) & 1 if (oe >> 5) & 1 else self.dm
        return dp, dm, (oe >> 4) & 3

    def resync_cycle(self):
        self.cycle = self.t.cycle()

    # host transmit -----------------------------------------------------------------------

    LEVEL = {"J": (0, 1), "K": (1, 0)}

    # The host's bit clock may be off by 1.5 percent (USB 2.0 7.1.11, low speed) and its SE0 is 75 to
    # 90 cycles at 60 MHz (7.1.13.2). The tests set these two; the defaults are the nominal 40 and 80.
    rate = 1.0
    se0_cycles = 2 * BIT

    def send_symbols(self, syms, eop=True):
        start = self.cycle
        for k, s in enumerate(syms):
            self.drive(*self.LEVEL[s])
            self.run(start + int(round((k + 1) * BIT * self.rate)) - self.cycle)
        if eop:
            self.eop()

    def eop(self):
        """EOP (7.1.13.2): SE0 for two bit times, then J for one bit time. Returns the cycle of
        the SE0 to J transition."""
        self.drive(0, 0)
        self.run(self.se0_cycles)
        self.drive(0, 1)
        self.t_eop_end = self.cycle
        return self.cycle

    def send_bits(self, bits, eop=True):
        self.send_symbols(packet_symbols(bits), eop)

    def idle(self, bits=0):
        self.drive(0, 1)
        self.run(bits * BIT)

    # host receive ------------------------------------------------------------------------

    def listen(self, timeout_bits=18, t0=None, max_bits=200):
        """Wait for the device's reply after the host EOP that ended at cycle t0 (the SE0 to J
        transition). Samples the bus every cycle until the reply's SOP, then through the reply to
        its EOP. Returns a Reply; reply.start is None if nothing came within the timeout."""
        r = Reply()
        t0 = self.t_eop_end if t0 is None else t0
        deadline = t0 + timeout_bits * BIT
        # wait for a J to K transition driven by the device
        while self.cycle < deadline:
            dp, dm, drv = self.bus()
            if (dp, dm) == (1, 0):
                r.start = self.cycle
                break
            self.run(1)
        if r.start is None:
            return r
        r.delay = r.start - t0
        # per-cycle capture of the whole reply
        last = (1, 0)
        r.edges.append((self.cycle, 1, 0))
        se0_start = None
        while True:
            self.run(1)
            dp, dm, drv = self.bus()
            if (dp, dm) != last:
                r.edges.append((self.cycle, dp, dm))
                last = (dp, dm)
            if (dp, dm) == (0, 0) and se0_start is None:
                se0_start = self.cycle
            if se0_start is None and self.cycle - r.start > max_bits * BIT:
                break
            if se0_start is not None and drv == 0:
                r.release = self.cycle  # the device stopped driving both lines
                break
            if se0_start is not None and self.cycle - se0_start > 10 * BIT:
                break
        self._analyse(r, se0_start)
        return r

    def _analyse(self, r, se0_start):
        # symbols: sample each bit time at its middle, counted from the first K edge
        edges = r.edges
        # build the line state per cycle from the edges
        def state_at(c):
            s = (0, 1)
            for (ec, dp, dm) in edges:
                if ec <= c:
                    s = (dp, dm)
                else:
                    break
            return s

        syms = []
        c = r.start + BIT // 2
        end = se0_start if se0_start is not None else r.edges[-1][0]
        while c < end:
            s = state_at(c)
            if s == (1, 0):
                syms.append("K")
            elif s == (0, 1):
                syms.append("J")
            else:
                break
            c += BIT
        r.syms = syms
        bits = decode_symbols(syms, "J")
        bits, ok = unstuff(bits)
        r.stuff_ok = ok
        r.raw_bits = bits
        if bits[:8] != SYNC_BITS:
            r.pid = None
            return
        body = bits[8:]
        bs = bits_to_bytes(body)
        if bs:
            r.pid = bs[0]
            if (r.pid >> 4) != (~r.pid & 0xF):
                r.pid = None
        if r.pid is not None and (r.pid & 3) == 3:
            # data: payload then CRC16; residual check (8.3.5.2)
            if len(body) >= 8 + 16:
                dat = body[8:]
                n = len(dat)
                resid = 0xFFFF
                for b in dat:
                    top = (resid >> 15) & 1
                    resid = (resid << 1) & 0xFFFF
                    if top ^ b:
                        resid ^= 0x8005
                r.crc_ok = resid == 0x800D
                r.payload = bits_to_bytes(dat[: n - 16]) if (n - 16) % 8 == 0 else None
        # EOP timing
        if se0_start is not None:
            nxt = None
            for (ec, dp, dm) in edges:
                if ec > se0_start:
                    nxt = ec
                    break
            if nxt is not None:
                r.eop_se0 = nxt - se0_start
                # J that follows and its length until the device stops driving
            j_start = nxt
            r.eop_j_start = j_start

    # transactions ------------------------------------------------------------------------

    def token(self, name, addr, endp, bad_crc=False):
        self.send_bits(token_bits(name, addr, endp, bad_crc))

    def data(self, name, payload, bad_crc=False):
        self.send_bits(data_bits(name, payload, bad_crc))

    def handshake(self, name):
        self.send_bits(handshake_bits(name))


class Stack(object):
    """A host stack in the style of USB 2.0 chapter 8 and 9: transactions with the data toggle
    rules, NAK retry and error counting. `pump` is called when the host lets time pass, so the
    device firmware (the RP2350) can run; in the simulation it runs the chip's clock too."""

    GAP = 4  # bit times of J between a host packet and the next host packet (7.1.18.1: at least 2)
    RETRY_GAP = 12

    def __init__(self, host, pump=None):
        self.h = host
        self.pump = pump or (lambda: None)
        self.log = []
        self.replies = []

    def _note(self, what, r):
        self.replies.append((what, r))
        return r

    def reset(self, bits=100):
        """Bus reset (7.1.7.5): SE0 for at least 10 ms on a real bus. SHORTENED here to `bits` bit
        times so the simulation stays small."""
        self.h.drive(0, 0)
        self.h.run(bits * BIT // 2)
        self.pump()
        self.h.run(bits * BIT // 2)
        self.pump()
        self.h.drive(0, 1)
        self.h.run(10 * BIT)
        self.pump()
        self.h.run(10 * BIT)

    def setup(self, addr, endp, req, retries=3):
        for _ in range(retries):
            self.h.token("SETUP", addr, endp)
            self.h.idle(self.GAP)
            self.h.data("DATA0", list(req))
            r = self._note("setup", self.h.listen())
            self.h.idle(self.GAP)
            self.pump()
            if r.start is not None and r.name == "ACK":
                return r
        raise AssertionError("SETUP not acknowledged: %r" % (r.name,))

    def out(self, addr, endp, toggle, payload, bad_crc=False, retries=40):
        for _ in range(retries):
            self.h.token("OUT", addr, endp)
            self.h.idle(self.GAP)
            self.h.data("DATA1" if toggle else "DATA0", list(payload), bad_crc=bad_crc)
            r = self._note("out", self.h.listen())
            self.h.idle(self.GAP)
            self.pump()
            if r.start is None:
                return r
            if r.name == "NAK":
                self.pump()
                self.h.idle(self.RETRY_GAP)
                continue
            return r
        raise AssertionError("OUT stuck on NAK")

    def in_(self, addr, endp, retries=40):
        """One IN transaction. Returns the reply; on DATA the host sends the ACK."""
        for _ in range(retries):
            self.h.token("IN", addr, endp)
            r = self._note("in", self.h.listen())
            if r.start is None:
                self.h.idle(self.GAP)
                return r
            if r.name == "NAK":
                self.h.idle(self.GAP)
                self.pump()
                self.h.idle(self.RETRY_GAP)
                continue
            if r.pid is not None and (r.pid & 3) == 3 and r.crc_ok:
                self.h.idle(self.GAP)
                self.h.handshake("ACK")
                self.h.idle(self.GAP)
                self.pump()
                return r
            self.h.idle(self.GAP)
            return r
        raise AssertionError("IN stuck on NAK")

    def control_read(self, addr, req, maxpkt=8):
        """SETUP, IN data stage until a short packet or wLength bytes, OUT status. Returns the bytes
        or the string 'STALL'."""
        wlength = req[6] | (req[7] << 8)
        self.setup(addr, 0, req)
        data = []
        toggle = 1
        while True:
            r = self.in_(addr, 0)
            if r.name == "STALL":
                return "STALL"
            assert r.start is not None, "no reply to IN"
            assert r.crc_ok, "bad CRC from device"
            exp = "DATA1" if toggle else "DATA0"
            assert r.name == exp, "toggle: %s expected %s" % (r.name, exp)
            toggle ^= 1
            data += r.payload
            if len(r.payload) < maxpkt or len(data) >= wlength:
                break
        s = self.out(addr, 0, 1, [])
        assert s.name == "ACK", "status stage: %s" % (s.name,)
        return data

    def control_write(self, addr, req, payload=None):
        """SETUP, optional OUT data stage, IN status stage. Returns 'ok' or 'STALL'."""
        self.setup(addr, 0, req)
        if payload:
            r = self.out(addr, 0, 1, payload)
            assert r.name == "ACK", "data stage: %s" % (r.name,)
        r = self.in_(addr, 0)
        if r.name == "STALL":
            return "STALL"
        assert r.start is not None and r.crc_ok and r.payload == [], "status stage"
        return "ok"
