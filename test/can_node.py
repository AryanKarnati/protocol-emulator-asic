# SPDX-License-Identifier: Apache-2.0
#
# An independent CAN 2.0A node for the bus tests (docs/protocols.md, Tier 2 in ai-usage ruling 17).
#
# Written from the standards, not from the chip's programs, pgsim or the RTL. The sources are the
# Bosch CAN Specification 2.0, Part A (standard frame format, bit stuffing, CRC sequence, ACK,
# error frames, intermission) and ISO 11898-1 for the same frame format. The citations name the
# topic only: no clause numbers are given, because the text could not be opened in this lane.
# test/README.md lists what is unverified.
#
# The node is bit-level. Each bit time the caller asks for the node's level (drive()), then
# gives the wired-AND bus level at the sample point (sample(bus)). Several nodes and the chip's
# pin make one bus: the bus is 0 whenever any driver is 0 (dominant). run_bus() does that for
# pure-Python runs; the cocotb tests do it on the pins (test_can_node.py).
#
# Scope: standard data frames (IDE = 0) and error-active behaviour. Not modelled: remote frames,
# extended frames, overload frames, error-passive and bus-off counters, and bit-rate changes.
#
# Injected faults (on the sending node's frame): a bad CRC (crc_flip), a stuff error (inject
# "stuff": a sixth equal bit in place of a stuff bit) and a form error (inject "form": the CRC
# delimiter driven dominant).

from dataclasses import dataclass, field

CRC_POLY = 0x4599  # x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1 (CAN CRC sequence)

IDLE, FRAME, ERR_FLAG, ERR_DELIM, INTER = "idle", "frame", "err_flag", "err_delim", "inter"


def crc15(bits):
    """CRC sequence of the bits SOF to the end of the data field: shift register, initial 0,
    MSB first. Fed the frame and its CRC, the register ends at 0."""
    reg = 0
    for b in bits:
        top = (reg >> 14) & 1
        reg = (reg << 1) & 0x7FFF
        if b ^ top:
            reg ^= CRC_POLY
    return reg


def _msb(v, n):
    return [(v >> (n - 1 - i)) & 1 for i in range(n)]


def body_bits(ident, data, crc_flip=0, flip=(), rtr=False, dlc=None):
    """Unstuffed SOF..CRC bits of a standard data frame (Bosch: frame format, arbitration,
    control, data and CRC fields; RTR, IDE and r0 dominant). crc_flip XORs the CRC sequence;
    flip lists body positions whose bit is inverted after the CRC is computed (a corrupted
    frame, whose CRC then does not match)."""
    if not 0 <= ident < 0x800:
        raise ValueError("identifier is 11 bits")
    if len(data) > 8:
        raise ValueError("at most 8 data bytes")
    if rtr and data:
        raise ValueError("a remote frame has no data")
    n = len(data) if dlc is None else dlc  # a remote frame's DLC is the length it requests
    head = [0] + _msb(ident, 11) + [1 if rtr else 0, 0, 0] + _msb(n, 4)
    for b in data:
        head += _msb(b, 8)
    crc = crc15(head) ^ crc_flip
    body = head + _msb(crc, 15)
    for i in flip:
        body[i] ^= 1
    return body


def field_kinds(n_data):
    """The field of each unstuffed body bit: sof, arb (ID and RTR), ctrl (IDE, r0, DLC), data,
    crc."""
    return ["sof"] + ["arb"] * 12 + ["ctrl"] * 6 + ["data"] * (8 * n_data) + ["crc"] * 15


def stuff(body, kinds):
    """Bit stuffing (Bosch: bit stuffing): after five equal bits, one bit of the opposite value.
    The stuff bit starts the next run. Stuffing covers SOF to the CRC sequence, so a stuff bit
    after the last CRC bit is included. Returns (bit, field, is_stuff) triples; a stuff bit
    takes the field of the bit it precedes."""
    out, prev, run = [], None, 0
    for b, k in zip(body, kinds):
        if run == 5:
            s = 1 - prev
            out.append((s, k, True))
            prev, run = s, 1
        out.append((b, k, False))
        if b == prev:
            run += 1
        else:
            prev, run = b, 1
    if run == 5:
        out.append((1 - prev, kinds[-1], True))
    return out


# CRC delimiter, ACK slot (sent recessive by the transmitter), ACK delimiter, 7 EOF bits.
TAIL = [(1, "crc_delim", False), (1, "ack", False), (1, "ack_delim", False)] + [(1, "eof", False)] * 7


@dataclass
class Frame:
    ident: int
    data: list = field(default_factory=list)
    crc_flip: int = 0
    inject: str = None  # None, "stuff" or "form"
    flip: tuple = ()  # body positions inverted after the CRC (corrupted data)
    attempts: int = 1  # transmissions before the frame is dropped with a failure
    attempts_used: int = 0
    rtr: bool = False  # a remote frame (no data; dlc is the requested length)
    dlc: int = None  # a remote frame's DLC (default 0)


def wire(frame):
    """The bits a transmitter drives for this frame: (bit, field, is_stuff) from SOF to EOF."""
    body = body_bits(frame.ident, frame.data, frame.crc_flip, frame.flip, frame.rtr, frame.dlc)
    w = stuff(body, field_kinds(0 if frame.rtr else len(frame.data)))
    tail = list(TAIL)
    if frame.inject == "stuff":
        j = next((i for i, t in enumerate(w) if t[2]), None)
        if j is None:
            raise ValueError("no stuff bit to turn into a sixth equal bit")
        w[j] = (w[j - 1][0], w[j][1], True)
    elif frame.inject == "form":
        tail[0] = (0, "crc_delim", False)
    elif frame.inject is not None:
        raise ValueError(f"unknown injection {frame.inject}")
    return w + tail


class CanNode:
    """A CAN 2.0A node. queue holds Frames to send (the head is the one in progress).
    received: (identifier, data bytes) of frames this node accepted as a receiver.
    done: (identifier, status) of this node's own frames, status "ok" or "fail:<reason>".
    events: (bit index, what) for errors and arbitration losses, for the tests' messages."""

    def __init__(self, name, ack=True):
        self.name = name
        self.ack = ack
        self.queue = []
        self.received = []
        self.done = []
        self.events = []
        self.phase = IDLE
        self.n = 0
        self.bit = 0
        self.tx = None  # the Frame being sent, while the node is a transmitter
        self.tx_wire = []
        self.tx_pos = 0
        self.start = False
        self.cur = 1
        self._reset_rx()

    def _reset_rx(self):
        self.bits = []
        self.run = 0
        self.run_val = None
        self.part = "body"
        self.body_end = None
        self.tail_i = 0
        self.crc_ok = False
        self.will_ack = False

    @property
    def idle(self):
        return self.phase == IDLE

    def send(self, frame):
        self.queue.append(frame)

    def drive(self):
        """The level this node drives for the next bit (1 recessive, 0 dominant)."""
        d = 1
        if self.phase == IDLE:
            if self.queue and self.tx is None:
                self.tx = self.queue[0]
                self.tx_wire = wire(self.tx)
                self.tx_pos = 0
                self.start = True
                d = 0  # SOF
        elif self.phase == FRAME:
            if self.tx is not None:
                d = self.tx_wire[self.tx_pos][0]
            elif self.part == "tail" and self.tail_i == 1 and self.will_ack:
                d = 0  # ACK slot: a receiver that accepted the frame
        elif self.phase == ERR_FLAG:
            d = 0
        self.cur = d
        return d

    def sample(self, bus):
        """The bus level at the sample point of this bit."""
        self.bit += 1
        if self.phase == IDLE:
            if not self.start and bus == 1:
                return
            self.start = False
            self.phase = FRAME
            self._reset_rx()
        if self.phase == FRAME:
            self._frame(bus)
        elif self.phase == ERR_FLAG:
            self.n -= 1
            if self.n == 0:
                self.phase, self.n = ERR_DELIM, 8
        elif self.phase == ERR_DELIM:
            self.n -= 1
            if self.n == 0:
                self.phase, self.n = INTER, 3
        elif self.phase == INTER:
            self.n -= 1
            if self.n == 0:
                self.phase = IDLE

    # -- frame reception and transmit monitoring --------------------------------------------
    def _frame(self, bus):
        if self.tx is not None:
            _, kind, _ = self.tx_wire[self.tx_pos]
            sent = self.cur
            self.tx_pos += 1
            if kind == "ack":
                if bus == 1:
                    return self._error("ack-error")  # no receiver acknowledged (ACK slot recessive)
            elif sent != bus:
                if sent == 1 and kind == "arb":
                    # a recessive arbitration bit read dominant: lost arbitration, now a receiver
                    self.events.append((self.bit, "arb-lost"))
                    self.tx = None
                else:
                    return self._error("bit-error")
        if self.part == "body":
            if self.run == 5:  # the next bit is a stuff bit
                if bus == self.run_val:
                    return self._error("stuff-error")
                self.run, self.run_val = 1, bus
                if self._body_done():
                    self._enter_tail()
                return
            self.bits.append(bus)
            if bus == self.run_val:
                self.run += 1
            else:
                self.run, self.run_val = 1, bus
            if len(self.bits) == 19:  # DLC known: data bytes and the 15 CRC bits follow
                dlc = min(int("".join(map(str, self.bits[15:19])), 2), 8)
                rtr = self.bits[12] == 1
                self.body_end = 19 + (0 if rtr else 8 * dlc) + 15
            if self._body_done() and self.run != 5:
                self._enter_tail()
            return
        # the tail: CRC delimiter, ACK slot, ACK delimiter, EOF
        i = self.tail_i
        self.tail_i += 1
        if i == 0 or i == 2 or 3 <= i <= 9:
            if bus != 1:
                return self._error("form-error")
        if i == 2 and not self.crc_ok:
            return self._error("crc-error")  # the error flag starts after the ACK delimiter
        if i == 9:
            self._frame_done()

    def _body_done(self):
        return self.body_end is not None and len(self.bits) == self.body_end

    def _enter_tail(self):
        self.part = "tail"
        self.tail_i = 0
        body = self.bits
        self.crc_ok = crc15(body[:-15]) == int("".join(map(str, body[-15:])), 2)
        self.will_ack = self.crc_ok and self.ack and self.tx is None

    def _frame_done(self):
        self.phase, self.n = INTER, 3
        self.part = None
        if self.tx is not None:
            f = self.queue.pop(0)
            self.done.append((f.ident, "ok"))
            self.tx = None
        else:
            dlc = min(int("".join(map(str, self.bits[15:19])), 2), 8)
            ident = int("".join(map(str, self.bits[1:12])), 2)
            if self.bits[12] == 1:  # a remote frame: no data, the DLC is the requested length
                self.received.append((ident, "rtr", dlc))
            else:
                data = [int("".join(map(str, self.bits[19 + 8 * i: 27 + 8 * i])), 2) for i in range(dlc)]
                self.received.append((ident, data))

    def _error(self, reason):
        """An error: the error flag (6 dominant bits) starts with the next bit."""
        self.events.append((self.bit, reason))
        if self.tx is not None:
            f = self.queue[0]
            f.attempts_used += 1
            if f.attempts_used >= f.attempts:
                self.queue.pop(0)
                self.done.append((f.ident, f"fail:{reason}"))
            self.tx = None
        self._reset_rx()
        self.phase, self.n = ERR_FLAG, 6
        return None


def run_bus(nodes, nbits):
    """Run nodes on one bus for nbits bit times. Returns the bus levels, one per bit."""
    trace = []
    for _ in range(nbits):
        drives = [n.drive() for n in nodes]
        bus = min(drives)  # wired AND: any dominant driver makes the bus dominant
        trace.append(bus)
        for n in nodes:
            n.sample(bus)
    return trace


def run_until_quiet(nodes, limit=20000):
    """Run until every node is idle with an empty queue, then one more intermission. Returns
    the bus trace."""
    trace = []
    for _ in range(limit):
        trace += run_bus(nodes, 1)
        if all(n.idle and not n.queue for n in nodes):
            break
    else:
        raise AssertionError("bus did not go quiet")
    return trace


def bus_changes(trace, bit_ps, t0=0):
    """(time_ps, level) changes of a bit trace, starting at t0, for a VCD."""
    out = []
    prev = None
    for k, v in enumerate(trace):
        if v != prev:
            out.append((t0 + k * bit_ps, v))
            prev = v
    return out
