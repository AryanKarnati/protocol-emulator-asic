"""programs/uart_tx/host.py and programs/uart_rx/host.py, against pgsim chip-serve (the whole-chip model).

The waveform is read per cycle (run, then pads), and decoded with the 8n1 rules in progtest.py. The
bytes sent by the chip and received by it are the bytes the test expects; nothing comes from pgsim.
"""

import pytest

import polyglot as pg
from progtest import decode_uart, host_module, make_chip, needs_pgsim, program_path

pytestmark = needs_pgsim

SYS_HZ = 60000000  # the chip clock: PIO ticks are 8 per bit


def bit_cycles(baud):
    return SYS_HZ / float(baud)


# -- uart_tx -------------------------------------------------------------------


@pytest.mark.parametrize("baud", [115200, 1000000])
def test_uart_tx_sends_the_bytes_pushed(baud):
    mod = host_module("uart_tx")
    t, chip = make_chip()
    try:
        tx = mod.UartTx(chip, sm=0, pin=12, baud=baud, program_path=program_path("uart_tx"))
        tx.sm.active(0)  # hold the SM while both bytes are queued, so the first start bit is in the window
        tx.puts(bytes([0xA5, 0x5A]))
        tx.sm.active(1)
        step = 4
        cycles = int(2 * 10 * bit_cycles(baud)) + 2 * int(bit_cycles(baud))
        levels = []
        for _ in range(cycles // step):
            t.run(step)
            levels.append((t.pads()[0] >> 4) & 1)  # uo_out[4] = pad 12 (protocols.md 3)
        assert decode_uart(levels, bit_cycles(baud), step) == [0xA5, 0x5A]
    finally:
        t.close()


def test_uart_tx_line_idles_high_after_init():
    mod = host_module("uart_tx")
    t, chip = make_chip()
    try:
        mod.UartTx(chip, sm=0, pin=12, baud=115200, program_path=program_path("uart_tx"))
        t.run(50)
        uo, _, _ = t.pads()
        assert (uo >> 4) & 1 == 1
    finally:
        t.close()


def test_uart_tx_putc_takes_the_low_byte_and_accepts_str():
    mod = host_module("uart_tx")
    t, chip = make_chip()
    try:
        tx = mod.UartTx(chip, sm=0, pin=12, baud=1000000, program_path=program_path("uart_tx"))
        tx.sm.active(0)
        tx.putc("A")
        tx.putc(0x15A)  # the word is the byte: bits 7:0 only
        assert tx.sm.tx_fifo() == 2
        tx.sm.active(1)
    finally:
        t.close()


# -- uart_rx -------------------------------------------------------------------


def frame_levels(byte, stop=1):
    """One 8n1 frame as bit levels: start (0), eight data bits LSB first, stop."""
    return [0] + [(byte >> i) & 1 for i in range(8)] + [stop]


def drive_bits(t, levels, bit):
    """Hold each level on ui_in[3] (pad 19) for `bit` cycles. Other ui_in bits stay 0."""
    for lvl in levels:
        t.ext(0x08 if lvl else 0x00, 0)
        t.run(bit)


@pytest.mark.parametrize("baud", [115200, 1000000])
def test_uart_rx_receives_bytes_and_flags_a_framing_error(baud):
    mod = host_module("uart_rx")
    t, chip = make_chip()
    try:
        t.ext(0x08, 0)  # pad 19 idles high before the program starts
        rx = mod.UartRx(chip, sm=0, pin=19, baud=baud, program_path=program_path("uart_rx"))
        bit = int(round(bit_cycles(baud)))
        idle = [1, 1]
        seq = idle + frame_levels(0xA5) + idle + frame_levels(0x3C, stop=0) + idle + frame_levels(0xC3) + idle
        drive_bits(t, seq, bit)
        assert rx.getc() == 0xA5
        assert rx.getc() == 0xC3  # the bad frame is not pushed
        assert rx.framing_error() is True  # the program's irq 4 (rel, SM 0)
        assert rx.framing_error() is False  # cleared by the call above
    finally:
        t.close()


def test_uart_rx_byte_lane_is_the_top_byte_of_the_word():
    mod = host_module("uart_rx")
    t, chip = make_chip()
    try:
        t.ext(0x08, 0)  # pad 19 idles high before the program starts
        rx = mod.UartRx(chip, sm=0, pin=19, baud=1000000, program_path=program_path("uart_rx"))
        bit = int(round(bit_cycles(1000000)))
        drive_bits(t, [1, 1] + frame_levels(0x96) + [1, 1], bit)
        word = rx.sm.get()
        assert (word >> 24) & 0xFF == 0x96  # the byte is left-justified, as the C narrow read expects
    finally:
        t.close()
