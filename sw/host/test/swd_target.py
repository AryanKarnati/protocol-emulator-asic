"""An ARM SWD target (DP) model for the swd tests, written from ADIv5 (IHI 0031) section 5.

It works on SWCLK edges: it samples SWDIO on each rising edge and drives its bits after each falling
edge. A host bit is driven by the chip (the chip's SWDIO output enable is set). The model keeps the
DP registers DPIDR (address 0, read only), CTRL/STAT (address 4) and SELECT (address 8). The
JTAG-to-SWD switch is the 16-bit sequence 0xE79E (LSB first). A line reset is at least 50 ones.
A request is 8 bits: start 1, APnDP, RnW, A[2:3], even parity, stop 0, park 1.
"""

OK, WAIT, FAULT = 0b001, 0b010, 0b100
SWITCH = [(0xE79E >> k) & 1 for k in range(16)]


def _lsb(value, n):
    return [(value >> k) & 1 for k in range(n)]


class SwdTarget(object):
    def __init__(self, idcode=0x2BA01477, bad_read_parity=False):
        self.idcode = idcode
        self.regs = {0: idcode, 4: 0, 8: 0}
        self.swd = False
        self.bits = []
        self.ones = 0
        self.sched = []  # per-clock slot kinds for the transaction in progress: 'R', 'T', 'H'
        self.tbits = []
        self.ti = 0
        self.hbits = []
        self.nack = None  # the next ACK to send (one transaction), or None for OK
        self.bad_read_parity = bad_read_parity
        self.req = None
        self.pending = (None, None)
        self.log = []  # (op, addr, ack, value) per transaction
        self.drive = None  # what the target drives on SWDIO now: None (released), 0 or 1 (push-pull)
        self.contention = []  # cycles in which the chip and the target both drove SWDIO

    def rising(self, chip_drives, bit):
        """SWCLK rising edge: the chip's SWDIO value is sampled here."""
        if self.sched:
            kind = self.sched.pop(0)
            if kind != "T":  # as silicon does: the last driven bit (ACK[2] or the read parity) is held
                self.drive = None  # through the turnaround clock's low phase and released at its rising edge
            if kind == "H":
                self.hbits.append(bit)
            if not self.sched:
                self._complete()
            return
        if not chip_drives:
            return
        self.bits.append(bit)
        self.ones = self.ones + 1 if bit else 0
        if self.ones >= 50:  # line reset
            self.bits = []
            return
        if not self.swd:
            if len(self.bits) >= 16 and self.bits[-16:] == SWITCH:
                self.swd = True
                self.bits = []
            return
        while self.bits and self.bits[0] == 0:  # idle clocks before a request
            self.bits.pop(0)
        if len(self.bits) >= 8:
            req = self.bits[:8]
            self.bits = []
            self._start(req)

    def falling(self):
        """SWCLK falling edge: the target drives the next bit for the coming rising edge. During the turnaround
        clock ('H' first) it keeps the last bit; it is released in rising(). Returns what is driven now."""
        if self.sched and self.sched[0] == "T":
            self.drive = self.tbits[self.ti]
            self.ti += 1
        elif not (self.sched and self.sched[0] == "H" and self.drive is not None):
            self.drive = None
        return self.drive

    def _start(self, b):
        if b[0] != 1 or b[6] != 0 or b[7] != 1 or (b[1] + b[2] + b[3] + b[4]) & 1 != b[5]:
            # a bad request: the target sends nothing and the host sees no ACK
            self.sched = ["R"]
            self.tbits = []
            self.ti = 0
            self.hbits = []
            self.log.append(("bad-request", None, None, None))
            return
        ap, rnw = b[1], b[2]
        addr = (b[3] << 2) | (b[4] << 3)
        ack = self.nack if self.nack is not None else OK
        self.nack = None
        self.req = (ap, rnw, addr)
        self.hbits = []
        self.ti = 0
        if rnw:  # read
            data = self.regs.get(addr, 0) if ap == 0 else 0
            parity = bin(data).count("1") & 1
            if self.bad_read_parity:
                parity ^= 1
            self.tbits = _lsb(ack, 3) + (_lsb(data, 32) + [parity] if ack == OK else [])
            self.sched = ["R"] + ["T"] * 3 + (["T"] * 33 if ack == OK else []) + ["H"]
            self.pending = (ack, data if ack == OK else None)
        else:  # write
            self.tbits = _lsb(ack, 3)
            # after an OK ACK the host sends the data phase (turnaround, 32 data, parity); after WAIT or
            # FAULT (ORUNDETECT clear) only the turnaround. Any further bits are parsed as line traffic.
            self.sched = ["R"] + ["T"] * 3 + (["H"] * 34 if ack == OK else ["H"])
            self.pending = (ack, None)

    def _complete(self):
        if self.req is None:
            return
        ap, rnw, addr = self.req
        self.req = None
        ack, data = self.pending
        if rnw:
            self.log.append(("read", addr, ack, data))
            return
        if ack != OK:  # no data phase after WAIT or FAULT: one turnaround bit, no value
            self.log.append(("write", addr, ack, None))
            return
        # the first host bit is the turnaround; then 32 data bits LSB first and the parity bit
        if len(self.hbits) < 34:
            return
        value = sum(b << k for k, b in enumerate(self.hbits[1:33]))
        parity_ok = (bin(value).count("1") & 1) == self.hbits[33]
        if ack == OK and parity_ok and ap == 0 and addr in (4, 8):
            self.regs[addr] = value
        self.log.append(("write", addr, ack, value if parity_ok else None))
