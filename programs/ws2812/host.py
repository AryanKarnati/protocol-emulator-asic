# ws2812: host side for the Polyglot chip (MicroPython on the RP2350, or CPython on a PC).
#
# Mirrors pico-examples pio/ws2812/ws2812.pio (copied unmodified into this directory, program
# `ws2812`, the first of its two programs) and the C code in pio/ws2812/ws2812.c:
# ws2812_program_init and put_pixel. See NOTES.md, "Host script".
#
# Usage (MicroPython): copy polyglot.py, ws2812.json and this file to the board, then
#     import polyglot as pg, host
#     chip = pg.Chip(transport)
#     led = host.Ws2812(chip, sm=0, pin=13)
#     led.put_pixel(host.urgb_u32(0xff, 0, 0))   # red

import polyglot as pg

PROGRAM_FILE = "ws2812.json"  # pgasm JSON of ws2812.pio (both programs in the file)
PROGRAM_NAME = "ws2812"
PIN_DATA = 13  # program pin 13 = uo_out[5] (protocols.md 3)
CYCLES_PER_BIT = 10  # T1 + T2 + T3 = 3 + 3 + 4 (ws2812.pio)


def urgb_u32(r, g, b):
    """ws2812.c urgb_u32: the pixel as 0x00RRGGBB in host order, shifted to GRB by put_pixel."""
    return ((r & 0xFF) << 8) | ((g & 0xFF) << 16) | (b & 0xFF)


def urgbw_u32(r, g, b, w):
    return urgb_u32(r, g, b) | ((w & 0xFF) << 24)


def _read_program(path=None):
    with open(path or PROGRAM_FILE) as f:
        return f.read()


class Ws2812(object):
    """ws2812_program_init and put_pixel, on one SM. The chip has no pad pull-up or open-drain
    needs here: the data pin is push-pull."""

    def __init__(self, chip, sm=0, pin=PIN_DATA, freq=800000, rgbw=False, program_path=None):
        self.chip = chip
        self.pin = pin
        self.rgbw = rgbw
        self.sm = chip.sm(sm)
        self.prog = chip.load(pg.program(_read_program(program_path), name=PROGRAM_NAME))
        self.init(freq)

    def init(self, freq):
        """ws2812_program_init. The C divider is clk_sys / (freq * 10): the SM tick is 10 per bit, so
        the SM tick rate passed to init is freq * 10 (7.5 at 60 MHz and 800 kHz)."""
        sm = self.sm
        pin_mask = 1 << self.pin
        sm.init(
            self.prog,
            freq=freq * CYCLES_PER_BIT,
            sideset_base=self.pin,  # sm_config_set_sideset_pins
            out_shiftdir=pg.PIO_SHIFT_LEFT,  # sm_config_set_out_shift(&c, false, true, 24 or 32)
            autopull=True,
            pull_thresh=32 if self.rgbw else 24,
            fifo_join=pg.PIO_JOIN_TX,  # 8 deep
        )
        sm.set_pindirs_with_mask(pin_mask, pin_mask)  # pio_sm_set_consecutive_pindirs(pin, 1, true)
        sm.active(1)

    def put_pixel(self, pixel_grb):
        """put_pixel: the 24-bit (or 32-bit) GRB word in bits 31:8, as `pixel_grb << 8u` in the C code.
        Blocks while the TX FIFO is full."""
        while self.sm.tx_fifo() >= 2 * pg.FIFO_DEPTH:
            pass
        self.sm.put((pixel_grb << 8) & 0xFFFFFFFF)
