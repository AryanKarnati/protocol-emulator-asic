# spi: host side for the Polyglot chip (MicroPython on the RP2350, or CPython on a PC).
#
# Mirrors pico-examples pio/spi/spi.pio (copied unmodified into this directory; programs spi_cpha0
# and spi_cpha1) and pio/spi/pio_spi.c and pio_spi.h: pio_spi_init, pio_spi_write8_blocking,
# pio_spi_read8_blocking and pio_spi_write8_read8_blocking. See NOTES.md, "Host script".
#
# CPOL = 1 is the output inversion of SCK (gpio_set_outover INVERT): on the chip it is PAD_INV's OUT_INV
# bit for pin SCK (protocols.md 2.2), which needs HWCFG version 2. Modes 2 and 3 need it.
#
# Usage (MicroPython): copy polyglot.py, spi.json and this file to the board, then
#     import polyglot as pg, host
#     chip = pg.Chip(transport)
#     spi = host.PioSpi(chip, sm=0, cpha=0, cpol=0, clkdiv_freq=1_000_000)
#     rx = spi.write8_read8(b"\xa5\x3c")

import polyglot as pg

PROGRAM_FILE = "spi.json"  # pgasm JSON of spi.pio (all four programs in the file)
PIN_SCK = 8  # program pin 8 = uo_out[0]
PIN_MOSI = 9  # program pin 9 = uo_out[1]
PIN_MISO = 16  # program pin 16 = ui_in[0]


def _read_program(path=None):
    with open(path or PROGRAM_FILE) as f:
        return f.read()


class PioSpi(object):
    """pio_spi_init and the 8-bit blocking helpers, on one SM. The frame size is 8 bits, MSB first.

    `freq` is the SCK frequency. The C code passes clkdiv = clk_sys / (4 * f_SCK), one SPI bit is four
    ticks (spi.pio). Here `clkdiv_freq` is f_SCK and the SM tick rate is 4 * f_SCK, as the other host
    scripts pass their rates to init."""

    def __init__(self, chip, sm=0, cpha=0, cpol=0, clkdiv_freq=1000000, n_bits=8,
                 pin_sck=PIN_SCK, pin_mosi=PIN_MOSI, pin_miso=PIN_MISO, program_path=None):
        self.chip = chip
        self.sm_index = sm
        self.sm = chip.sm(sm)
        self.n_bits = n_bits
        self.pin_sck = pin_sck
        self.pin_mosi = pin_mosi
        self.pin_miso = pin_miso
        name = "spi_cpha1" if cpha else "spi_cpha0"
        self.prog = chip.load(pg.program(_read_program(program_path), name=name))
        self.init(clkdiv_freq, cpha, cpol)

    def init(self, clkdiv_freq, cpha, cpol):
        """pio_spi_init. The C order: pins (levels, then directions, the MISO input only), the pin
        functions (no-op here), the CPOL output inversion, the input synchroniser bypass for MISO, then
        pio_sm_init and enable."""
        sm = self.sm
        sck, mosi, miso = 1 << self.pin_sck, 1 << self.pin_mosi, 1 << self.pin_miso
        sm.init(
            self.prog,
            freq=4 * clkdiv_freq,  # clk_sys / (4 * f_SCK): a bit is 4 ticks
            out_base=self.pin_mosi,  # sm_config_set_out_pins(&c, pin_mosi, 1)
            out_count=1,
            in_base=self.pin_miso,  # sm_config_set_in_pins
            sideset_base=self.pin_sck,  # sm_config_set_sideset_pins
            out_shiftdir=pg.PIO_SHIFT_LEFT,  # sm_config_set_out_shift(&c, false, true, n_bits)
            in_shiftdir=pg.PIO_SHIFT_LEFT,  # sm_config_set_in_shift(&c, false, true, n_bits)
            autopush=True,
            autopull=True,
            push_thresh=self.n_bits,
            pull_thresh=self.n_bits,
        )
        sm.set_pins_with_mask(0, sck | mosi)  # MOSI and SCK low
        sm.set_pindirs_with_mask(sck | mosi, sck | mosi | miso)  # MOSI and SCK out, MISO in
        self.chip.gpio_set_outover(self.pin_sck, bool(cpol))  # GPIO_OVERRIDE_INVERT for CPOL = 1
        self.chip.input_sync_bypass(miso, miso)  # pio_set_input_sync_bypass_with_mask (MISO)
        sm.active(1)

    def _xfer8(self, src, n):
        """The loop shared by the three C helpers: push a replicated byte whenever the TX FIFO has room
        and pop an RX word whenever one is there, until n bytes have gone each way. src is None
        for read8 (TX zeros), and the RX bytes are returned (write8 discards them)."""
        sm = self.sm
        rx = []
        tx_i = 0
        tx_remain = n
        rx_remain = n
        while tx_remain or rx_remain:
            if tx_remain and sm.tx_fifo() < pg.FIFO_DEPTH:
                b = 0 if src is None else src[tx_i]
                # The C code does an 8-bit store, which the bus replicates into all four lanes. The chip
                # link writes whole words, so the host writes the replication itself: the top byte is
                # the byte, as the left-shifting autopull reads it (NOTES.md).
                sm.put((b & 0xFF) * 0x01010101)
                tx_i += 1
                tx_remain -= 1
            if rx_remain and sm.rx_fifo() > 0:
                rx.append(sm.get() & 0xFF)  # the narrow read takes byte lane 0 (the autopush is left shift)
                rx_remain -= 1
        return rx

    def write8_blocking(self, src):
        """pio_spi_write8_blocking: send the bytes, discard what comes back."""
        self._xfer8(bytes(src), len(src))

    def read8_blocking(self, n):
        """pio_spi_read8_blocking: send n zero bytes, return the n bytes that come back."""
        return self._xfer8(None, n)

    def write8_read8_blocking(self, src):
        """pio_spi_write8_read8_blocking: send the bytes and return the bytes that come back."""
        return self._xfer8(bytes(src), len(src))
