# uart_rx: host side for the Polyglot chip (MicroPython on the RP2350, or CPython on a PC).
#
# Mirrors pico-examples pio/uart_rx/uart_rx.pio (copied unmodified into this directory, program
# `uart_rx`) and the C init and helper in that file: uart_rx_program_init and uart_rx_program_getc.
# See NOTES.md, "Host script", for the FIFO word format and every deviation from the C code.
#
# Usage (MicroPython): copy polyglot.py, uart_rx.json and this file to the board, then
#     import polyglot as pg, host
#     chip = pg.Chip(transport)
#     rx = host.UartRx(chip, sm=0, pin=19, baud=115200)   # loads and starts the program
#     c = rx.getc()

import polyglot as pg

PROGRAM_FILE = "uart_rx.json"  # pgasm JSON of uart_rx.pio (both programs in the file)
PROGRAM_NAME = "uart_rx"  # the program the C code uses (uart_rx_mini is the other one)
PIN_RX = 19  # program pin 19 = ui_in[3] (protocols.md 3)
FRAMING_IRQ = 4  # `irq 4 rel`: a framing error or a break (uart_rx.pio)


def _read_program(path=None):
    with open(path or PROGRAM_FILE) as f:
        return f.read()


class UartRx(object):
    """uart_rx_program_init and uart_rx_program_getc, on one SM."""

    def __init__(self, chip, sm=0, pin=PIN_RX, baud=115200, program_path=None):
        self.chip = chip
        self.pin = pin
        self.baud = baud
        self.sm_index = sm
        self.sm = chip.sm(sm)
        self.prog = chip.load(pg.program(_read_program(program_path), name=PROGRAM_NAME))
        self.init(baud)

    def init(self, baud):
        """uart_rx_program_init. pio_sm_set_consecutive_pindirs(pin, 1, false) makes the pin an
        input. gpio_pull_up has no counterpart on the chip: the board or the testbench holds the
        line high (NOTES.md). The pin is IN base (for WAIT and IN) and the JMP pin (for `jmp pin`).
        The FIFO is joined for RX (8 deep). Autopush is off: the program pushes each byte itself."""
        sm = self.sm
        pin_mask = 1 << self.pin
        sm.set_pindirs_with_mask(0, pin_mask)  # pio_sm_set_consecutive_pindirs(pin, 1, false)
        sm.init(
            self.prog,
            freq=8 * baud,  # clk_sys / (8 * baud): one bit is 8 ticks
            in_base=self.pin,  # sm_config_set_in_pins
            jmp_pin=self.pin,  # sm_config_set_jmp_pin
            in_shiftdir=pg.PIO_SHIFT_RIGHT,  # sm_config_set_in_shift(&c, true, false, 32)
            autopush=False,
            push_thresh=32,
            fifo_join=pg.PIO_JOIN_RX,
        )
        sm.active(1)

    def getc(self):
        """uart_rx_program_getc: wait for a byte, return it. The C code reads the top byte of the RX
        word (byte lane 3 of a narrow read). The host reads the whole word and takes bits 31:24:
        the program pushes a left-justified byte (the data was shifted in from the top)."""
        while self.sm.rx_fifo() == 0:
            pass
        return (self.sm.get() >> 24) & 0xFF

    def framing_error(self, clear=True):
        """True if the program raised its framing-error IRQ (`irq 4 rel`) since the last clear.

        With REL, the flag is the IRQ index plus the SM number, so SM n raises flag 4 + n. The flag
        is not pushed: no byte is pushed for a bad frame (uart_rx.pio). The host clears it with
        IRQ write-1-to-clear.
        """
        flag = 1 << (FRAMING_IRQ + self.sm_index)
        hit = bool(self.chip.irq() & flag)
        if hit and clear:
            self.chip.irq_clear(flag)
        return hit
