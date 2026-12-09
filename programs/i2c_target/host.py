"""i2c_target host side: a 7-bit register-file target on the one-SM i2c_target program.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython for the PC self-test
(`python3 host.py --pgsim PATH`), which runs the whole-chip model through `pgsim chip-serve` and
bit-bangs an I2C controller on the protocol pins (SDA = pin 2 = uio[2], SCL = pin 3 = uio[3]).

Protocol (NOTES.md has the formats and the limits):
  - RX words come in two kinds:
      START marker 0xFFFFFFFF: pushed at every START and repeated START. The next byte is an address.
      byte 0..0xFF: every byte the SM completes (received, or a loopback of a byte the target sent).
    The host answers each byte with exactly one TX word, which the SM pulls at the ACK slot:
      [ack drive][next PC][8 drive bits for the next byte]
    The SM stretches SCL until that word is there. A marker needs no TX word.
  - Register file: the first byte after the address is the register pointer; later bytes are
    stored at the pointer, which then advances. Reads return the registers from the pointer.
  - The PCs of the dispatch labels come from the assembled JSON (publicLabels), plus the load offset.
"""

import json

import polyglot as pg

PROGRAM = "i2c_target.json"  # the pgasm JSON that the dune test checks

SDA = 2
SCL = 3

MARKER = 0xFFFFFFFF  # RX word the SM pushes at START and repeated START

# Divider 2 (one PIO tick = 33 ns) at both 100 and 400 kHz. After a late host word the target
# releases SCL about 9 ticks after the word: 150 ns at divider 1 (below the 250 ns Standard-mode
# tSU;DAT of UM10204 Table 10), 300 ns at divider 2 (NOTES.md, timing; a count, not a measurement).
CLKDIV = 2.0

SET_PINS_0 = 0xE000  # set pins, 0: both pads drive 0 when their direction is 1
SET_PINDIRS_0 = 0xE080  # set pindirs, 0: release both


def word(ack, pc, drive=0):
    """One host word: bit 31 = ACK drive (1 drives SDA low), bits 30:26 = next PC,
    bits 25:18 = drive bits for the next byte (1 drives low, 0 releases)."""
    return ((ack & 1) << 31) | ((pc & 31) << 26) | ((drive & 0xFF) << 18)


def _program_text(path=None):
    with open(path or PROGRAM) as f:
        return f.read()


def _public_labels(text):
    return json.loads(text)["programs"][0]["publicLabels"]


class I2cTarget(object):
    """One 7-bit I2C target on SM `sm` (default 0)."""

    def __init__(self, chip, addr7=0x28, sm=0, path=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        self.addr7 = addr7 & 0x7F
        text = _program_text(path)
        labels = _public_labels(text)
        self.loaded = chip.load(text)
        off = self.loaded.offset
        self.pc_byte = off + labels["byte"]
        self.pc_txchk = off + labels["txchk"]
        self.pc_idle = off + labels["idle"]
        self.entry = off + labels["idle"]
        self.sm.init(
            prog=self.loaded,
            clkdiv=CLKDIV,  # divider 2 at 60 MHz for both 100 and 400 kHz (NOTES.md, timing)
            in_base=SDA,
            out_base=SDA,
            set_base=SDA,
            out_count=1,
            set_count=2,
            sideset_base=SCL,
            jmp_pin=SCL,
            in_shiftdir=0,  # left: MSB first
            out_shiftdir=0,  # left: MSB first
            push_thresh=8,
            pull_thresh=8,
            autopush=True,
            autopull=False,
        )
        self.sm.exec(SET_PINS_0)
        self.sm.exec(SET_PINDIRS_0)
        self.sm.exec(0x0000 | self.entry)  # jmp to idle (entry)
        self.regs = [0] * 256
        self.ptr = 0  # register pointer; it persists across transactions
        self.mode = "addr"  # addr, wfirst, wdata, read, ignore
        self.written = []  # (register, value) written, in order

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def _tx(self, w):
        if self.sm.tx_fifo() >= pg.FIFO_DEPTH:
            raise RuntimeError("TX FIFO full: the host fell behind the bus")
        self.sm.put(w)

    def _drive(self, p):
        return (~self.regs[p]) & 0xFF

    def _rx(self, w):
        if w == MARKER:
            self.mode = "addr"  # START or repeated START: an address byte comes next
            return
        b = w & 0xFF
        if self.mode == "addr":
            a, rw = b >> 1, b & 1
            if a != self.addr7:
                self._tx(word(0, self.pc_idle))  # NACK: not ours, the SM goes idle
                self.mode = "ignore"
            elif rw == 0:
                self.mode = "wfirst"
                self._tx(word(1, self.pc_byte))  # ACK, next byte is the pointer (or data)
            else:
                self.mode = "read"
                self._tx(word(1, self.pc_txchk, self._drive(self.ptr)))  # ACK, send register ptr
        elif self.mode == "wfirst":
            self.ptr = b
            self.mode = "wdata"
            self._tx(word(1, self.pc_byte))
        elif self.mode == "wdata":
            self.regs[self.ptr] = b
            self.written.append((self.ptr, b))
            self.ptr = (self.ptr + 1) & 0xFF
            self._tx(word(1, self.pc_byte))
        elif self.mode == "read":
            # The loopback of the byte just sent: it was ACKed, so the controller takes the next
            # byte. The word preloads the register after it. If the controller NACKs, the
            # preloaded byte is discarded and the pointer stays on the next unsent register.
            self.ptr = (self.ptr + 1) & 0xFF
            self._tx(word(0, self.pc_txchk, self._drive(self.ptr)))
        # mode "ignore": no RX words come until the next START marker

    def service(self):
        """Answer every RX word the SM has pushed (drains RX, so it never fills at depth 4)."""
        while self.sm.rx_fifo() > 0:
            self._rx(self.sm.get())


def _selftest(pgsim_path):
    """Bit-bang I2C on the PC model at 400 kHz and 100 kHz. Asserts each transaction."""
    for rate, half in ((400000, 75), (100000, 300)):  # SCL half period in 60 MHz cycles
        t = pg.SimTransport(pgsim=pgsim_path)
        try:
            chip = pg.Chip(t)
            chip.check()
            _transactions(t, chip, half)
            print("i2c_target self-test at %d kHz: 3 transactions OK" % rate)
        finally:
            t.close()


def _transactions(t, chip, half):
    tgt = I2cTarget(chip)
    ctl = _Controller(t, tgt, half)
    ctl.idle(40)
    tgt.start()

    # 1. Write: address 0x28 W, pointer 2, then two data bytes (stored at 2 and 3).
    ctl.start()
    assert ctl.write_byte(0x50) == 0, "address W not ACKed"
    assert ctl.write_byte(0x02) == 0
    assert ctl.write_byte(0xAB) == 0
    assert ctl.write_byte(0xCD) == 0
    ctl.stop()
    tgt.service()
    assert tgt.regs[2] == 0xAB and tgt.regs[3] == 0xCD, (tgt.regs[2], tgt.regs[3])

    # 2. Write the pointer, repeated START, read 2 bytes (ACK, then NACK), STOP.
    ctl.start()
    assert ctl.write_byte(0x50) == 0
    assert ctl.write_byte(0x02) == 0
    ctl.rstart()
    assert ctl.write_byte(0x51) == 0, "address R not ACKed after repeated START"
    got = [ctl.read_byte(ack=True), ctl.read_byte(ack=False)]
    ctl.stop()
    tgt.service()
    assert got == [0xAB, 0xCD], got

    # 3. Wrong address: NACK, then STOP. Nothing is written.
    before = list(tgt.regs[:8])
    n_written = len(tgt.written)
    ctl.start()
    assert ctl.write_byte(0x52) == 1, "wrong address was ACKed"
    ctl.stop()
    tgt.service()
    assert tgt.regs[:8] == before and len(tgt.written) == n_written
    tgt.stop()


class _Controller(object):
    """I2C controller on uio[2:3]: one SCL half period is H cycles. The target stretches SCL when
    the bus SCL is low while the controller wants it high; the host service runs during each step."""

    def __init__(self, t, target, half):
        self.t = t
        self.target = target
        self.H = half
        self.sda = 1  # controller's level (1 = released)
        self.scl = 1
        self._drive()

    def _drive(self):
        self.t.ext(0, (self.sda << SDA) | (self.scl << SCL))

    def _bus(self):
        """Bus levels: the controller's level, pulled low where the target's pad drives low."""
        uo, uio_out, uio_oe = self.t.pads()

        def level(pin, master):
            driven_low = ((uio_oe >> pin) & 1) and not ((uio_out >> pin) & 1)
            return 0 if driven_low else master

        return level(SDA, self.sda), level(SCL, self.scl)

    def _run(self, n):
        self.t.run(n)
        self.target.service()

    def idle(self, n):
        self._run(n)

    def _wait_scl_high(self):
        for _ in range(400):
            _, scl = self._bus()
            if scl:
                return
            self._run(5)
        raise RuntimeError("SCL stayed low: the host did not answer in time")

    def _clock_high(self):
        """Raise SCL, wait for the bus (stretch), sample SDA, lower SCL."""
        self.scl = 1
        self._drive()
        self._wait_scl_high()
        sda, _ = self._bus()
        self._run(self.H)
        self.scl = 0
        self._drive()
        self._run(self.H)
        return sda

    def start(self):
        self.sda, self.scl = 1, 1
        self._drive()
        self._run(self.H)
        self.sda = 0
        self._drive()
        self._run(self.H)
        self.scl = 0
        self._drive()
        self._run(self.H)

    def rstart(self):
        """Repeated START: SDA released while SCL is low, SCL high, SDA falls, SCL low."""
        self.sda = 1
        self._drive()
        self._run(self.H)
        self.scl = 1
        self._drive()
        self._wait_scl_high()
        self._run(self.H)
        self.sda = 0
        self._drive()
        self._run(self.H)
        self.scl = 0
        self._drive()
        self._run(self.H)

    def stop(self):
        self.sda = 0
        self.scl = 0
        self._drive()
        self._run(self.H)
        self.scl = 1
        self._drive()
        self._wait_scl_high()
        self._run(self.H)
        self.sda = 1
        self._drive()
        self._run(self.H)

    def write_byte(self, value):
        """Returns 0 if the target ACKed, 1 if it NACKed."""
        for i in range(8):
            self.sda = (value >> (7 - i)) & 1
            self._drive()
            self._run(self.H)
            self._clock_high()
        self.sda = 1  # release for the target's ACK
        self._drive()
        self._run(self.H)
        return self._clock_high()

    def read_byte(self, ack):
        value = 0
        self.sda = 1
        self._drive()
        for i in range(8):
            self._run(self.H)
            value = (value << 1) | self._clock_high()
            self.sda = 1
            self._drive()
        self.sda = 0 if ack else 1
        self._drive()
        self._run(self.H)
        self._clock_high()
        self.sda = 1
        self._drive()
        return value


if __name__ == "__main__":
    import sys

    if len(sys.argv) >= 3 and sys.argv[1] == "--pgsim":
        _selftest(sys.argv[2])
    else:
        print("usage: host.py --pgsim PATH (PC self-test); on the board, import I2cTarget")
