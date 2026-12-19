"""A second CAN 2.0A node, in Python, written from the Bosch CAN Specification 2.0 part A.

It shares no code with sw/host/can.py, with programs/can_node or with the cocotb lane: the CRC, the
bit stuffing, the frame layout, arbitration, the ACK and the bit timing are written here from the
specification. It is the independent check of the chip node (programs/can_node), and the bus it
shares with the chip is a wired AND: the bus is recessive (1) unless some node drives dominant (0).

Time is in chip clock cycles (60 MHz). The harness (CanBus) steps the chip in chunks of CHUNK
cycles, reads the chip's TX pad, ANDs it with every model node, and drives ui_in[4] with the result.
So the bus reaches the chip with up to CHUNK cycles of delay, like a transceiver loop delay.
"""

CHUNK = 2


# coding -------------------------------------------------------------------------------------------


def crc15(bits):
    """The CRC sequence (spec 'CRC sequence'): CRC_RG = 0; for each bit, CRCNXT = bit XOR CRC_RG(14);
    shift CRC_RG left; if CRCNXT then CRC_RG = CRC_RG XOR 0x4599."""
    rg = 0
    for b in bits:
        nxt = b ^ ((rg >> 14) & 1)
        rg = (rg << 1) & 0x7FFF
        if nxt:
            rg ^= 0x4599
    return rg


def field_bits(value, width):
    return [(value >> i) & 1 for i in reversed(range(width))]


def frame_fields(ident, data=b"", rtr=False, dlc=None, bad_crc=False):
    """The unstuffed frame as a list of (field name, bit) up to the CRC sequence."""
    n = len(data) if dlc is None else dlc
    out = [("sof", 0)]
    out += [("id", b) for b in field_bits(ident, 11)]
    out += [("rtr", 1 if rtr else 0), ("ide", 0), ("r0", 0)]
    out += [("dlc", b) for b in field_bits(n, 4)]
    for byte in data:
        out += [("data", b) for b in field_bits(byte, 8)]
    crc = crc15([b for _, b in out])
    if bad_crc:
        crc ^= 0x0010
    out += [("crc", b) for b in field_bits(crc, 15)]
    return out


def stuffed(fields, limit=5):
    """Spec 'Coding': after five consecutive bits of the same value the transmitter inserts one bit
    of the opposite value. Returns (field, bit, is_stuff) triples."""
    out = []
    last, count = None, 0
    for name, b in fields:
        out.append((name, b, False))
        if b == last:
            count += 1
        else:
            last, count = b, 1
        if count == limit:
            s = 1 - b
            out.append((name, s, True))  # a stuff bit belongs to the field it follows
            last, count = s, 1
    return out


def wire_frame(ident, data=b"", rtr=False, dlc=None, bad_crc=False):
    """The wire bits of a data or remote frame, SOF to the end of the CRC delimiter, as
    (field, bit, is_stuff). The trailing stuff bit after the CRC is included (spec: it is part of
    the stuffed region)."""
    f = stuffed(frame_fields(ident, data, rtr, dlc, bad_crc))
    return f + [("crcdel", 1, False)]


# a node ------------------------------------------------------------------------------------------


class Frame(object):
    def __init__(self, ident, data, rtr, dlc, crc_ok):
        self.ident, self.data, self.rtr, self.dlc, self.crc_ok = ident, bytes(data), rtr, dlc, crc_ok

    def __repr__(self):
        return "Frame(0x%03X %s rtr=%s dlc=%d crc_ok=%s)" % (
            self.ident, self.data.hex(), self.rtr, self.dlc, self.crc_ok)


class Node(object):
    """One CAN node. bit is the nominal bit time in cycles (120 at 500 kbit/s), rate scales this
    node's own bit clock (1.02 is 2 percent slow), sample is the sample point (fraction of the
    bit), sjw is the resynchronisation limit in cycles."""

    def __init__(self, bit=120, rate=1.0, sample=0.75, sjw=None, ack=True, name="model"):
        self.bit = bit
        self.tb = bit * rate
        self.sample = sample
        self.sjw = sjw if sjw is not None else 0.1 * bit
        self.ack = ack
        self.name = name
        self.drive = 1
        self.queue = []  # [(wire bits, start rule, frame args, label)]
        self.mode = "integrate"
        self.rec_count = 0
        self.received = []
        self.events = []  # (cycle, text)
        self.results = []  # results of our own frames: (label, status)
        self.sof_times = []
        self._reset_rx()
        self.tx = None

    # control -----------------------------------------------------------------------------------

    def send(self, ident, data=b"", rtr=False, dlc=None, start="idle", at=None, bad_crc=False,
             corrupt=None, label=None):
        """Queue a frame. start: 'idle' (when the bus is idle, spec 'Interframe space'), 'sof' (at
        the cycle another node's SOF is seen: a simultaneous start) or 'at' (cycle given by at)."""
        wire = wire_frame(ident, data, rtr, dlc, bad_crc)
        if corrupt:
            wire = corrupt(wire)
        self.queue.append(dict(wire=wire, start=start, at=at, ident=ident, label=label or ident,
                               data=data, rtr=rtr))

    def _log(self, now, text):
        self.events.append((now, text))

    # receiver state -------------------------------------------------------------------------------

    def _reset_rx(self):
        self.d = []  # destuffed bits so far
        self.run_v, self.run_n = None, 0
        self.pos = 0  # tail position: 0 crc delimiter, 1 ACK slot, 2 ACK delimiter, 3 to 9 EOF, 10 to 12 IFS
        self.stage = "frame"
        self.err = None
        self.bf = None
        self.crc_ok = False

    def _rx_bit(self, b, now):
        """The receiver of the spec: destuffing, field decoding, CRC check, form checks."""
        if self.stage == "frame" or (self.stage == "post" and self.pos == 0):
            if self.run_n == 5:
                if b == self.run_v:
                    self.err = "stuff"
                    return
                self.run_v, self.run_n = b, 1
                return  # a stuff bit: dropped
            if self.run_v == b:
                self.run_n += 1
            else:
                self.run_v, self.run_n = b, 1
        if self.stage == "frame":
            self.d.append(b)
            if len(self.d) == 19:
                n = self._dlc()
                self.bf = 19 + 8 * n + 15
            if self.bf is not None and len(self.d) == self.bf:
                self.crc_ok = crc15(self.d) == 0
                self.stage = "post"
                self.pos = 0
            return
        # tail: CRC delimiter (after any trailing stuff bit), ACK slot, ACK delimiter, EOF, IFS
        p = self.pos
        if p == 0 and b == 0:
            self.err = "form"
        if p == 2 and b == 0:
            self.err = "form"
        if 3 <= p <= 8 and b == 0:
            self.err = "form"  # EOF 1 to 6; a dominant 7th bit is an overload condition
        self.pos += 1

    def _dlc(self):
        d = self.d
        n = int("".join(str(x) for x in d[15:19]), 2)
        return 0 if d[12] else min(n, 8)

    def _frame_done(self, now, own=False):
        d = self.d
        n = self._dlc()
        ident = int("".join(str(x) for x in d[1:12]), 2)
        data = bytes(int("".join(str(x) for x in d[19 + 8 * i : 27 + 8 * i]), 2) for i in range(n))
        dlc = int("".join(str(x) for x in d[15:19]), 2)
        f = Frame(ident, data, bool(d[12]), dlc, self.crc_ok)
        f.own = own
        self.received.append(f)
        self._log(now, "received %r%s" % (f, " (own)" if own else ""))

    # the bit machine ----------------------------------------------------------------------------

    def step(self, now, bus):
        """One chunk: bus is the wired-AND level seen now. Sets self.drive for the next chunk."""
        # a falling edge on the bus: hard synchronisation at SOF, resynchronisation inside a frame
        edge = self._prev_bus == 1 and bus == 0 if hasattr(self, "_prev_bus") else False
        self._prev_bus = bus
        if self.mode in ("integrate", "wait_idle"):
            return self._integrate(now, bus)
        if self.mode == "idle":
            return self._idle(now, bus, edge)
        self._frame_step(now, bus, edge)

    def _integrate(self, now, bus):
        """Bus integration: eleven consecutive recessive bit times (ISO 11898-1; spec 'bus idle')."""
        if bus == 0:
            self.rec_count = 0
            self._rec_start = now
        else:
            if self.rec_count == 0:
                self._rec_start = now
            self.rec_count = 1
            if now - self._rec_start >= 11 * self.tb:
                self.mode = "idle"
                self._idle_since = now
        self.drive = 1

    def _begin(self, now, tx=None):
        self.mode = "frame"
        self.bit_start = now
        self.k = 0
        self.tx = tx
        self._reset_rx()
        self.sampled = False
        self.drive_bit = None
        self.sof_times.append(now)
        self.ack_drive = False
        self.lost = False
        self.tx_status = None

    def _idle(self, now, bus, edge):
        self.drive = 1
        if edge:
            # SOF from another node (or a simultaneous start): hard sync
            q = self.queue[0] if self.queue else None
            if q and q["start"] == "sof":
                self.queue.pop(0)
                self._begin(now, q)
            else:
                self._begin(now)
            self._frame_step(now, bus, True)
            return
        if self.queue:
            q = self.queue[0]
            go = (q["start"] == "idle") or (q["start"] == "at" and now >= q["at"])
            if go:
                self.queue.pop(0)
                self._begin(now, q)
                self._frame_step(now, bus, False)

    def _frame_step(self, now, bus, edge):
        tb = self.tb
        # resynchronisation on a recessive to dominant edge, limited to sjw (spec 'Bit timing')
        if edge and self.k > 0 and not self.drive == 0:
            err = (now - self.bit_start) % tb
            if err > tb / 2:
                err -= tb
            if abs(err) <= self.sjw:
                self.bit_start += err
            else:
                self.bit_start += self.sjw if err > 0 else -self.sjw
        while now >= self.bit_start + tb:
            self.bit_start += tb
            self.k += 1
            self.sampled = False
            self.drive_bit = None
        # drive at the start of each bit
        if self.drive_bit is None:
            self.drive_bit = self._bit_to_drive(now)
        self.drive = self.drive_bit
        # sample at the sample point
        if not self.sampled and now >= self.bit_start + self.sample * tb:
            self.sampled = True
            self._sampled_bit(bus, now)

    def _bit_to_drive(self, now):
        # ACK slot of a good frame that is not ours: dominant for exactly that bit
        if self.tx and not self.lost and self.k < len(self.tx["wire"]):
            return self.tx["wire"][self.k][1]
        if self.tx and not self.lost:
            # after the frame: ACK slot and the rest are recessive for the transmitter
            return 1
        if self.stage == "post" and self.pos == 1 and self.ack and self.crc_ok and not self.err:
            return 0
        return 1

    def _sampled_bit(self, bus, now):
        sent = None
        if self.tx and not self.lost:
            w = self.tx["wire"]
            if self.k < len(w):
                sent = w[self.k]
                field, bit, is_stuff = sent
                if bit != bus:
                    arb = field in ("id", "rtr", "sof") and field != "sof"
                    if bit == 1 and arb:
                        self.lost = True
                        self._log(now, "arbitration lost at wire bit %d" % self.k)
                        self.tx_status = "lost"
                    else:
                        self._log(now, "bit error at wire bit %d" % self.k)
                        self.tx_status = "bit_error"
                        self.lost = True
                        self.mode = "wait_idle"
                        self.rec_count = 0
                        self.tx = None
                        self.drive = 1
                        return
            else:
                # the ACK slot is the first bit after the wire bits: recessive from us
                self._tx_tail(bus, now)
        self._rx_bit(bus, now)
        if self.err:
            self._log(now, "receive error: %s" % self.err)
            if self.tx and not self.lost:
                self.tx_status = "bit_error"
            self._finish_tx(now)
            self.mode = "wait_idle"
            self.rec_count = 0
            self._rec_start = now
            self.tx = None
            return
        if self.stage == "post" and self.pos == 13:
            self._end_frame(now)

    def _tx_tail(self, bus, now):
        # bit k - len(wire) of the tail after the CRC delimiter: 0 is the ACK slot
        j = self.k - len(self.tx["wire"])
        if j == 0:
            self.tx_status = "acked" if bus == 0 else "ack_error"
            self._log(now, "ack slot %s" % ("dominant" if bus == 0 else "recessive"))

    def _finish_tx(self, now):
        if self.tx:
            self.results.append((self.tx["label"], self.tx_status or "sent"))
            self.tx = None

    def _end_frame(self, now):
        """The 13 tail bits are done: EOF 7 and IFS 3. The bus is idle for the next bit."""
        own = bool(self.tx and not self.lost)
        if self.tx:
            self.results.append((self.tx["label"], "lost" if self.lost else (self.tx_status or "acked")))
        self._frame_done(now, own)
        self.tx = None
        self.mode = "idle"
        self._idle_since = now


class CanBus(object):
    """The wired-AND bus between the chip (uo_out[3] -> ui_in[4]) and the model nodes.

    delay is a one-way propagation delay in cycles between the chip and the model nodes: the nodes
    see the chip's pad delay cycles late, and the chip sees the nodes' drive delay cycles late (the
    chip's own pad reaches its input at once). It is rounded down to whole chunks."""

    def __init__(self, t, nodes, chunk=CHUNK, delay=0):
        self.t, self.nodes, self.chunk = t, list(nodes), chunk
        self.k = delay // chunk
        self.cycle = t.cycle()
        self.level = 1
        t.ext(0x10, 0)
        self.chip = None
        self.chip_hist = []
        self.drv_hist = []
        self.chip_edges = []  # (cycle, level) of every change of the chip's TX pad
        self.bus_edges = []

    def sync(self):
        """After host operations (SPI transfers) advanced the simulation by themselves."""
        self.cycle = self.t.cycle()

    def _back(self, hist):
        return hist[-1 - self.k] if len(hist) > self.k else 1

    def step(self, n=None):
        n = n or self.chunk
        self.t.run(n)
        self.cycle += n
        uo, _, _ = self.t.pads()
        chip = (uo >> 3) & 1
        if chip != self.chip:
            self.chip_edges.append((self.cycle, chip))
            self.chip = chip
        self.chip_hist.append(chip)
        seen = self._back(self.chip_hist)
        for nd in self.nodes:
            drv = 1
            for o in self.nodes:
                drv &= o.drive
            nd.step(self.cycle, seen & drv)
        drv = 1
        for nd in self.nodes:
            drv &= nd.drive
        self.drv_hist.append(drv)
        new = chip & self._back(self.drv_hist)
        if new != self.level:
            self.t.ext(new << 4, 0)
            self.level = new
            self.bus_edges.append((self.cycle, new))

    def run(self, cycles):
        end = self.cycle + cycles
        while self.cycle < end:
            self.step(min(self.chunk, end - self.cycle))

    def run_until(self, cond, limit):
        end = self.cycle + limit
        while self.cycle < end:
            if cond():
                return True
            self.step()
        return cond()
