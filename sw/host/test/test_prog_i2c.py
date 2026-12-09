"""programs/i2c/host.py: the pio_i2c.c words and loops, and the bus paths on chip-serve.

Two kinds of test:

- Against a consuming FIFO stand-in (no PIO behind it): the 16-bit words and escape sequences of
  start, stop, repstart and the write and read loops, as pio_i2c.c builds them. These run now.
- On chip-serve: the bus paths with the pads held by ext (pull-ups high, or SDA held low by a
  slave that ACKs everything). These need PAD_INV (OE_INV on SDA and SCL), so they wait for
  HWCFG version 2, the Model lane's chip-serve change.

The bus behaviour (clock stretching, a real slave's ACK and read data, the open-drain waveform) is
checked in the cocotb tests (protocols.md 5), not here.
"""

import pytest

from progtest import FakeFifoSM, host_module, make_chip, needs_pgsim, needs_v2, program_path

I2C = host_module("i2c")


class ConsumingFifo(FakeFifoSM):
    """A TX FIFO that the 'program' drains: each word is consumed as it is pushed, as the PIO takes
    it, so the FIFO is never full. For a read, the header (the fifth word consumed: four for START)
    makes the address byte that the library drops, and each word after it makes one RX byte.
    on_consume(n), if set, is called after the n-th word is consumed (to raise an error flag)."""

    def __init__(self, reads=False):
        FakeFifoSM.__init__(self, depth=4)
        self.reads = reads
        self.consumed = []
        self.on_consume = None
        self.autopush = False

    def put(self, w):
        FakeFifoSM.put(self, w)
        self.tx.pop()
        self.consumed.append(w & 0xFFFF)
        n = len(self.consumed)
        if self.reads:
            if n == 5:
                self.rx.append(0x00)  # the returned address byte
            elif n > 5:
                self.rx.append(0x5A)  # a data byte from the slave
        if self.on_consume:
            self.on_consume(n)

    def tx_fifo(self):
        return 0

    def rx_fifo(self):
        return len(self.rx)

    def get(self):
        return self.rx.pop(0)

    def set_autopush(self, on):
        self.autopush = on


class FakeIrqChip(object):
    """The part of Chip that PioI2c uses: IRQ flags and FDEBUG reads, and the writes it does."""

    def __init__(self, irq=0):
        self._irq = irq
        self.cleared = []
        self.fdebug_writes = []

    def irq(self):
        return self._irq

    def irq_clear(self, mask):
        self.cleared.append(mask)
        self._irq &= ~mask

    def write(self, addr, words):
        if addr == 0x010:
            self.fdebug_writes.append(words[0])

    def read(self, addr):
        # TXSTALL of SM 0 is set at once: the 'program' has drained the TX FIFO
        return [1 << 24]


def helper(fifo, chip=None):
    """A PioI2c without the chip (no init): only the SM, the chip's IRQ and FDEBUG functions."""
    obj = I2C.PioI2c.__new__(I2C.PioI2c)
    obj.sm = fifo
    obj.sm_index = 0
    obj.chip = chip or FakeIrqChip()
    obj.sda = 0
    obj.scl = 1
    obj.prog = type("P", (), {"offset": 0, "program": type("Q", (), {"wrap_target": 12})()})()
    return obj


# -- words and sequences (pio_i2c.c) ------------------------------------------


def test_start_stop_repstart_words_are_the_set_scl_sda_table():
    # The table is in i2c.pio's set_scl_sda program (pioasm output): SC0_SD0, SC0_SD1, SC1_SD0, SC1_SD1.
    assert (I2C.I2C_SC0_SD0, I2C.I2C_SC0_SD1, I2C.I2C_SC1_SD0, I2C.I2C_SC1_SD1) == (0xF780, 0xF781, 0xFF80, 0xFF81)
    assert I2C.MOV_ISR_NULL == 0xA0C3


def test_start_pushes_an_escape_of_three_then_the_table_and_clears_the_isr():
    fifo = ConsumingFifo()
    obj = helper(fifo)
    obj.start()
    # Each word is a 16-bit store, replicated to both halves of the 32-bit FIFO word.
    assert fifo.log == [
        (0x0800 << 16) | 0x0800,  # escape: 2 << 10, three instructions follow
        (0xFF80 << 16) | 0xFF80,  # SC1_SD0: SDA low, SCL released
        (0xF780 << 16) | 0xF780,  # SC0_SD0: SCL low
        (0xA0C3 << 16) | 0xA0C3,  # mov isr, null
    ]


def test_stop_pushes_an_escape_of_three_then_the_table():
    fifo = ConsumingFifo()
    helper(fifo).stop()
    assert [w & 0xFFFF for w in fifo.log] == [0x0800, 0xF780, 0xFF80, 0xFF81]


def test_repstart_is_a_four_instruction_escape_then_clears_the_isr():
    fifo = ConsumingFifo()
    helper(fifo).repstart()
    assert [w & 0xFFFF for w in fifo.log] == [0x1000, 0xF781, 0xFF81, 0xFF80, 0xF780, 0xA0C3]


def test_write_blocking_sends_the_header_then_the_bytes_with_final_on_the_last():
    fifo = ConsumingFifo()
    err = helper(fifo).write_blocking(0x44, [0x5A, 0x0F])
    assert err == 0
    seq = [w & 0xFFFF for w in fifo.log]
    # start (4 words), header, two data bytes, stop (4 words)
    assert seq[4] == ((0x44 << 2) | 1)  # header: address << 2 | 1 (the 8-bit address with R/W = 0 in bit 1)
    assert seq[5] == ((0x5A << 1) | 0 | 1)  # data, not final: bit 9 clear, NAK-ignore bit 0 set
    assert seq[6] == ((0x0F << 1) | (1 << 9) | 1)  # final byte: bit 9 set
    assert seq[7] == 0x0800  # stop escape


def test_read_blocking_sends_0xff_per_byte_and_ends_with_final_nak():
    fifo = ConsumingFifo(reads=True)
    err, rx = helper(fifo).read_blocking(0x44, 2)
    assert err == 0
    seq = [w & 0xFFFF for w in fifo.log]
    assert seq[4] == ((0x44 << 2) | 3)  # header, read
    assert seq[5] == (0xFF << 1)  # not final
    assert seq[6] == (0xFF << 1) | (1 << 9) | 1  # final: FINAL and NAK
    assert rx == [0x5A, 0x5A]


def test_error_flag_stops_the_write_and_sends_a_stop_after_a_resume():
    chip = FakeIrqChip(irq=0)

    def raise_flag_after_header(n):
        if n == 5:  # the header is consumed, and the slave does not acknowledge it
            chip._irq |= 1

    fifo = ConsumingFifo()
    fifo.on_consume = raise_flag_after_header
    err = helper(fifo, chip).write_blocking(0x44, [0x5A])
    assert err == -1
    assert chip.cleared and chip.cleared[0] == 1  # pio_interrupt_clear
    # After the error the TX FIFO is already empty, so the drain loop does nothing. The resume still forces
    # one out null, 32 (0x6060) before the JMP to the wrap bottom (the entry point, 12). Never a PULL.
    assert fifo.execs == [0x6060, 0x000C]
    assert [w & 0xFFFF for w in fifo.log[-4:]] == [0x0800, 0xF780, 0xFF80, 0xFF81]  # the second stop


class DrainFifo(object):
    """A TX FIFO whose words are popped only by the program's OUT (0x6060), as the SM does it: a forced
    out null, 32 takes one word from TX into the OSR. The log keeps every exec, in order."""

    def __init__(self, words):
        self.tx = list(words)
        self.execs = []

    def tx_fifo(self):
        return len(self.tx)

    def exec(self, instr):
        self.execs.append(instr)
        if instr == 0x6060 and self.tx:
            self.tx.pop(0)


def test_resume_drains_with_out_null_never_pull_noblock():
    # pio_i2c_resume_after_error with three TX words at the error (engine.md R4: under autopull a PULL is a
    # no-op while the OSR is full, so the drain must be OUT). Each word needs one 0x6060; then one more 0x6060
    # (the OSR can still hold the last drained word, engine.md R5); then the JMP to the wrap bottom.
    fifo = DrainFifo([0x11, 0x22, 0x33])
    chip = FakeIrqChip(irq=1)
    helper(fifo, chip)._resume_after_error()
    assert fifo.tx == []
    assert 0x8080 not in fifo.execs  # never PULL noblock
    assert fifo.execs == [0x6060] * 4 + [0x000C]  # three drains, the extra OUT, then the JMP
    assert chip.cleared == [1]  # the error flag is cleared last


def test_fdebug_is_cleared_before_waiting_for_txstall():
    fifo = ConsumingFifo()
    chip = FakeIrqChip()
    helper(fifo, chip).write_blocking(0x44, [0x01])
    assert chip.fdebug_writes[0] == 1 << 24  # pio->fdebug = 1 << (TXSTALL + sm)


def test_get_returns_the_low_byte():
    fifo = ConsumingFifo()
    fifo.rx = [0x12345678]
    assert helper(fifo).get() == 0x78


# -- the chip (needs PAD_INV: waiting for the Model lane) ----------------------

@pytest.fixture
def chip_i2c():
    t, chip = make_chip()
    try:
        yield t, chip
    finally:
        t.close()


@needs_pgsim
def test_i2c_init_registers_are_the_c_config(chip_i2c):
    t, chip = chip_i2c
    needs_v2(chip)  # i2c_program_init inverts the OE on SDA and SCL: PAD_INV
    obj = I2C.PioI2c(chip, sm=0, freq=100000, program_path=program_path("i2c"))
    regs = obj.sm.regs()
    assert regs["clkdiv"] == 0x0012C000  # 60 MHz / (32 * 100 kHz) = 18 + 192/256
    assert regs["shiftctrl"] == 0x20830000  # left shifts, autopull 16, autopush 8
    assert (regs["execctrl"] >> 29) & 0x3 == 0x3  # side-set pindirs and side-set enable (optional side-set)
    # The program sits at the highest free offset (pico-sdk find_offset_for_program), so the absolute
    # wrap addresses are the program's relative ones plus that offset: wrap 17, wrap target 12 (the entry).
    off = obj.prog.offset
    assert (regs["execctrl"] >> 12) & 0x1F == off + 17  # wrap top
    assert (regs["execctrl"] >> 7) & 0x1F == off + 12  # wrap bottom (the entry point)
    assert regs["pinctrl"] == 0x44100400  # side-set 2 (opt) at SCL, set 1 and out 1 at SDA


@needs_pgsim
@pytest.mark.parametrize("freq,clkdiv", [(100000, 0x0012C000), (400000, 0x0004B000)])
def test_i2c_clkdiv_for_both_rates(chip_i2c, freq, clkdiv):
    t, chip = chip_i2c
    needs_v2(chip)
    obj = I2C.PioI2c(chip, sm=0, freq=freq, program_path=program_path("i2c"))
    assert obj.sm.regs()["clkdiv"] == clkdiv


@needs_pgsim
def test_write_to_an_absent_slave_is_refused_by_nack(chip_i2c):
    # Pull-ups high on both lines, no slave: the header is not acknowledged, so the program raises its
    # error flag (irq wait 0 rel) and the write returns -1 (pio_i2c_write_blocking). The resume that follows
    # must leave the SM usable: then a slave that ACKs everything (SDA held low) gets a clean write.
    t, chip = chip_i2c
    needs_v2(chip)
    t.ext(0x00, 0b11)
    obj = I2C.PioI2c(chip, sm=0, freq=400000, program_path=program_path("i2c"))
    assert obj.write_blocking(0x44, [0x5A]) == -1
    t.ext(0x00, 0b10)  # SDA held low: every ACK slot reads low, so the header and the data are acknowledged
    assert obj.write_blocking(0x44, [0x5A]) == 0
    assert obj.sm.tx_fifo() == 0


@needs_pgsim
def test_write_with_sda_held_low_is_acknowledged_every_byte(chip_i2c):
    # SDA held low by a slave that ACKs everything, SCL pulled up: every ACK slot reads low, so the
    # write completes with no error and every TX word is consumed.
    t, chip = chip_i2c
    needs_v2(chip)
    t.ext(0x00, 0b10)
    obj = I2C.PioI2c(chip, sm=0, freq=400000, program_path=program_path("i2c"))
    assert obj.write_blocking(0x44, [0x5A, 0xA5]) == 0
    assert obj.sm.tx_fifo() == 0
