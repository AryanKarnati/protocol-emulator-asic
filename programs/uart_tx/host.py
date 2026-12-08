# uart_tx: host side for the Polyglot chip (MicroPython on the RP2350, or CPython on a PC).
#
# Mirrors pico-examples pio/uart_tx/uart_tx.pio (copied unmodified into this directory) and the
# C init and helpers in that file: uart_tx_program_init, uart_tx_program_putc, uart_tx_program_puts.
# See NOTES.md, "Host script", for the FIFO word format and every deviation from the C code.
#
# Usage (MicroPython): copy polyglot.py, uart_tx.json and this file to the board, then
#     import polyglot as pg, host
#     chip = pg.Chip(transport)
#     tx = host.UartTx(chip, sm=0, pin=12, baud=115200)   # loads and starts the program
#     tx.puts("Hello\n")

import polyglot as pg

PROGRAM_FILE = "uart_tx.json"  # pgasm JSON of uart_tx.pio (uart_tx.json in this directory)
PROGRAM_NAME = "uart_tx"
PIN_TX = 12  # program pin 12 = uo_out[4] (protocols.md 3)


def _read_program(path=None):
    with open(path or PROGRAM_FILE) as f:
        return f.read()


class UartTx(object):
    """uart_tx_program_init and the putc/puts helpers, on one SM."""

    def __init__(self, chip, sm=0, pin=PIN_TX, baud=115200, program_path=None):
        self.chip = chip
        self.pin = pin
        self.baud = baud
        self.sm = chip.sm(sm)
        self.prog = chip.load(pg.program(_read_program(program_path), name=PROGRAM_NAME))
        self.init(baud)

    def init(self, baud):
        """uart_tx_program_init. The C code's order: pins high and output (before pio_sm_init), then the
        config, then enable. Here the pins are set after init, which has no effect on pin levels
        (the SM is disabled while both happen)."""
        sm = self.sm
        pin_mask = 1 << self.pin
        sm.init(
            self.prog,
            freq=8 * baud,  # clk_sys / (8 * baud): one bit is 8 ticks
            out_base=self.pin,
            out_count=1,
            out_shiftdir=pg.PIO_SHIFT_RIGHT,  # sm_config_set_out_shift(&c, true, false, 32)
            autopull=False,
            sideset_base=self.pin,
            fifo_join=pg.PIO_JOIN_TX,  # sm_config_set_fifo_join(&c, PIO_FIFO_JOIN_TX): 8 deep
        )
        sm.set_pins_with_mask(pin_mask, pin_mask)  # pio_sm_set_pins_with_mask64: line idles high
        sm.set_pindirs_with_mask(pin_mask, pin_mask)  # pio_sm_set_pindirs_with_mask64: output
        sm.active(1)

    def _room(self):
        # The TX FIFO is joined (8 entries). FLEVEL reads the level (chip.md 8.1).
        return self.sm.tx_fifo() < 2 * pg.FIFO_DEPTH

    def putc(self, c):
        """uart_tx_program_putc: one byte, blocking while the TX FIFO is full. The word is the byte
        in bits 7:0, as the C code's 32-bit put. OUT shifts right, so the LSB goes out first."""
        if isinstance(c, str):
            c = ord(c)
        while not self._room():
            pass
        self.sm.put(c & 0xFF)

    def puts(self, s):
        """uart_tx_program_puts: each byte of the string, in order."""
        for c in s:
            self.putc(c)
