# i2c: host side for the Polyglot chip (MicroPython on the RP2350, or CPython on a PC).
#
# Mirrors pico-examples pio/i2c/i2c.pio (copied unmodified into this directory; program `i2c`, and
# the instruction table `set_scl_sda`, which is sent through the FIFO and not loaded) and
# pio/i2c/pio_i2c.c: i2c_program_init, pio_i2c_start, pio_i2c_stop, pio_i2c_repstart,
# pio_i2c_write_blocking, pio_i2c_read_blocking and the helpers they use. See NOTES.md,
# "Host script", for the FIFO word formats and the deviations from the C code.
#
# Open drain: i2c.pio expects the output enable inverted on SDA and SCL (PAD_INV OE_INV,
# protocols.md 2.2), so this needs HWCFG version 2. The pads are pulled up on the board or the
# testbench (the chip has no pull-ups).

import polyglot as pg

PROGRAM_FILE = "i2c.json"  # pgasm JSON of i2c.pio (both programs in the file)
PROGRAM_NAME = "i2c"
PIN_SDA = 0  # program pin 0 = uio[0]
PIN_SCL = 1  # program pin 1 = uio[1]; SCL must be SDA + 1 (for WAIT on the pin)
ENTRY_POINT = 12  # i2c_offset_entry_point: the public label entry_point in i2c.pio

# The set_scl_sda table (i2c.pio, the enum in its C block): the words the host sends for START and
# STOP. Order: I2C_SC0_SD0, I2C_SC0_SD1, I2C_SC1_SD0, I2C_SC1_SD1 (pioasm output).
I2C_SC0_SD0 = 0xF780
I2C_SC0_SD1 = 0xF781
I2C_SC1_SD0 = 0xFF80
I2C_SC1_SD1 = 0xFF81
MOV_ISR_NULL = 0xA0C3  # pio_encode_mov(pio_isr, pio_null): clears the ISR counter after a START or repSTART

PIO_I2C_ICOUNT_LSB = 10
PIO_I2C_FINAL_LSB = 9
PIO_I2C_DATA_LSB = 1
PIO_I2C_NAK_LSB = 0
FDEBUG_TXSTALL_LSB = 24  # FDEBUG bit for TXSTALL of SM n is 24 + n (pio.h, RP2040 layout)


def _read_program(path=None):
    with open(path or PROGRAM_FILE) as f:
        return f.read()


class PioI2c(object):
    """i2c_program_init and the pio_i2c.c functions, on one SM. The FIFO writes are 16 bits wide, as
    `*(io_rw_16 *)&pio->txf[sm] = data` is, which the bus replicates into both halves of the word."""

    def __init__(self, chip, sm=0, sda=PIN_SDA, scl=PIN_SCL, freq=100000, program_path=None):
        self.chip = chip
        self.sm_index = sm
        self.sm = chip.sm(sm)
        self.sda = sda
        self.scl = scl
        self.prog = chip.load(pg.program(_read_program(program_path), name=PROGRAM_NAME))
        self.init(freq)

    # -- setup -------------------------------------------------------------

    def init(self, freq):
        """i2c_program_init. freq is the bus clock: the C divider is clk_sys / (32 * freq), so the SM
        tick rate is 32 * freq (3.2 MHz at 100 kHz, 12.8 MHz at 400 kHz)."""
        sm = self.sm
        both = (1 << self.sda) | (1 << self.scl)
        sm.init(
            self.prog,
            freq=32 * freq,
            entry=ENTRY_POINT,
            out_base=self.sda,
            out_count=1,
            set_base=self.sda,
            set_count=1,
            in_base=self.sda,
            sideset_base=self.scl,
            jmp_pin=self.sda,
            out_shiftdir=pg.PIO_SHIFT_LEFT,  # sm_config_set_out_shift(&c, false, true, 16)
            autopull=True,
            pull_thresh=16,
            in_shiftdir=pg.PIO_SHIFT_LEFT,  # sm_config_set_in_shift(&c, false, true, 8)
            autopush=True,
            push_thresh=8,
        )
        # gpio_pull_up(scl), gpio_pull_up(sda): no counterpart on the chip (the board pulls the lines up).
        sm.set_pins_with_mask(both, both)  # both lines released (high on the pulled-up bus)
        sm.set_pindirs_with_mask(both, both)  # then the pins are PIO outputs, so they are released
        # pio_gpio_init: no-op. gpio_set_oeover INVERT on SDA, then SCL, in this order (i2c_program_init).
        self.chip.gpio_set_oeover(self.sda, True)
        self.chip.gpio_set_oeover(self.scl, True)
        sm.set_pins_with_mask(0, both)  # pio_sm_set_pins_with_mask(pio, sm, 0, both_pins)
        self.chip.irq_clear(1 << self.sm_index)  # pio_interrupt_clear: the error flag starts clear
        sm.active(1)

    # -- FIFO and status ----------------------------------------------------

    def _put16(self, data):
        """pio_i2c_put16: wait for room, then a 16-bit store, replicated to both halves of the word."""
        while self.sm.tx_fifo() >= pg.FIFO_DEPTH:
            pass
        self.sm.put(((data & 0xFFFF) << 16) | (data & 0xFFFF))

    def _check_error(self):
        """pio_i2c_check_error: the SM's IRQ flag (pio_interrupt_get)."""
        return bool(self.chip.irq() & (1 << self.sm_index))

    def _put_or_err(self, data):
        """pio_i2c_put_or_err: wait for room, unless an error is flagged, and then return without a push."""
        while self.sm.tx_fifo() >= pg.FIFO_DEPTH:
            if self._check_error():
                return
        if self._check_error():
            return
        self.sm.put(((data & 0xFFFF) << 16) | (data & 0xFFFF))

    def get(self):
        """pio_i2c_get: the RX byte (the low byte of the word; the autopush is a left shift of 8)."""
        return self.sm.get() & 0xFF

    def _rx_enable(self, en):
        self.sm.set_autopush(en)

    def _wait_idle(self):
        """pio_i2c_wait_idle: clear TXSTALL, then poll it, or an error."""
        bit = 1 << (FDEBUG_TXSTALL_LSB + self.sm_index)
        self.chip.write(0x010, [bit])  # FDEBUG write-1-to-clear (pio->fdebug = bit)
        while True:
            fdebug = self.chip.read(0x010)[0]
            if fdebug & bit or self._check_error():
                return

    def _resume_after_error(self):
        """pio_i2c_resume_after_error: drain the TX FIFO, jump to the wrap bottom, clear the flag.
        The drain is out null, 32 (0x6060), as pio_sm_drain_tx_fifo does when SHIFTCTRL.AUTOPULL is
        set: with autopull on, a PULL is a no-op while the OSR is full (engine.md R4). This SM always
        has autopull, so the drain never uses PULL noblock."""
        while self.sm.tx_fifo() > 0:
            self.sm.exec(0x6060)  # out null, 32: discards one TX word (via the OSR)
        # One more out null, 32. After the drain the OSR can still be full: autopull refilled it with the
        # last drained word (engine.md R5), and the entry's out x, 6 would read that word as a command.
        # If the OSR is empty this OUT stalls, and the JMP below replaces the latch (engine.md H7).
        self.sm.exec(0x6060)
        self.sm.exec(0x0000 | (self.prog.offset + self.prog.program.wrap_target))  # back to the entry point
        self.chip.irq_clear(1 << self.sm_index)

    # -- the bus conditions (pio_i2c.c) ------------------------------------

    def start(self):
        """pio_i2c_start: an escape word with a count of 2 (three instructions follow), SCL and SDA
        from idle to SDA low, SCL low, then clear the ISR counter."""
        self._put_or_err(2 << PIO_I2C_ICOUNT_LSB)
        self._put_or_err(I2C_SC1_SD0)
        self._put_or_err(I2C_SC0_SD0)
        self._put_or_err(MOV_ISR_NULL)

    def stop(self):
        """pio_i2c_stop: SDA low, SCL released, SDA released."""
        self._put_or_err(2 << PIO_I2C_ICOUNT_LSB)
        self._put_or_err(I2C_SC0_SD0)
        self._put_or_err(I2C_SC1_SD0)
        self._put_or_err(I2C_SC1_SD1)

    def repstart(self):
        """pio_i2c_repstart: a four-instruction escape: SDA released, SCL released, SDA low, SCL low."""
        self._put_or_err(4 << PIO_I2C_ICOUNT_LSB)
        self._put_or_err(I2C_SC0_SD1)
        self._put_or_err(I2C_SC1_SD1)
        self._put_or_err(I2C_SC1_SD0)
        self._put_or_err(I2C_SC0_SD0)
        self._put_or_err(MOV_ISR_NULL)

    def write_blocking(self, addr, data):
        """pio_i2c_write_blocking: returns 0, or -1 after an error (the flag is cleared and a stop sent).
        The header is the 7-bit address and a 0 for write, with NAK bit 1. Each byte carries the FINAL
        flag on the last one, so a NAK after it is expected."""
        err = 0
        data = list(data)
        self.start()
        self._rx_enable(False)
        self._put16((addr << 2) | 1)
        n = len(data)
        i = 0
        while n and not self._check_error():
            if self.sm.tx_fifo() < pg.FIFO_DEPTH:
                n -= 1
                last = 1 if n == 0 else 0
                self._put_or_err(((data[i] & 0xFF) << PIO_I2C_DATA_LSB) | (last << PIO_I2C_FINAL_LSB) | 1)
                i += 1
        self.stop()
        self._wait_idle()
        if self._check_error():
            err = -1
            self._resume_after_error()
            self.stop()
        return err

    def read_blocking(self, addr, n):
        """pio_i2c_read_blocking: returns (err, bytes). The first RX word is the address byte and is
        dropped. Each read byte is 0xFF out, and the last one is FINAL and NAK, which ends the read."""
        err = 0
        rx = []
        self.start()
        self._rx_enable(True)
        while self.sm.rx_fifo() > 0:
            self.get()  # drain
        self._put16((addr << 2) | 3)
        tx_remain = n
        length = n
        first = True
        while (tx_remain or length) and not self._check_error():
            if tx_remain and self.sm.tx_fifo() < pg.FIFO_DEPTH:
                tx_remain -= 1
                word = (0xFF << 1)
                if tx_remain == 0:
                    word |= (1 << PIO_I2C_FINAL_LSB) | (1 << PIO_I2C_NAK_LSB)
                self._put16(word)
            if self.sm.rx_fifo() > 0:
                if first:
                    self.get()  # the returned address byte
                    first = False
                else:
                    length -= 1
                    rx.append(self.get())
        self.stop()
        self._wait_idle()
        if self._check_error():
            err = -1
            self._resume_after_error()
            self.stop()
        return err, rx
