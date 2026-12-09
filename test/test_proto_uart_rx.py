# SPDX-License-Identifier: Apache-2.0
#
# uart_rx (protocols.md sections 3 and 5): programs/uart_rx, program `uart_rx`, on RX pin 19
# (ui_in[3]). The far end is cocotbext-uart's UartSource, which drives the pin through ext_ui.
#
# A framing error is sent as a 9-bit frame whose ninth bit is 0, in the stop-bit position: the
# program samples a low stop bit and raises IRQ flag 4 (`irq 4 rel`), pushes no byte, and waits
# for the line to go high. cocotbext-uart's UartSource cannot send a low stop bit by itself, so
# the frame is the same UartSource with bits=9.
#
# The FIFO word has the byte in bits 31:24 (programs/uart_rx/NOTES.md). The bytes read from
# the RX FIFO must equal the good bytes sent, in order, and the framing error must set and then
# clear flag 4.

from cocotb.triggers import ClockCycles
from cocotbext.uart import UartSource

from proto_common import (
    A_IRQ,
    CLK_HZ_NOMINAL,
    CLK_HZ_SIM,
    SET_PINDIRS_0,
    ExtBit,
    clkdiv_word,
    configure_sm,
    enable,
    ext_reset,
    force,
    O_ADDR,
    load_program,
    proto_test,
    pull_rx,
    record_sigrok,
    sm,
    start,
)

# programs/uart_rx/uart_rx.pioasm.json, program uart_rx (wrap 8, wrap target 0)
UART_RX_PROG = [0x2020, 0xEA27, 0x4001, 0x0642, 0x00C8, 0xC014, 0x20A0, 0x0000, 0x8020]
UART_RX_PINCTRL = 0x0409_8260  # SET 1 at 19, IN at 19 (programs/uart_rx/uart_rx.config.json)
UART_RX_EXECCTRL = 0x1300_8000  # JMP_PIN 19, wrap top 8
UART_RX_SHIFTCTRL = 0x800C_0000  # FJOIN_RX, IN shifts right, no autopush
IRQ_FRAMING = 1 << 4  # IRQ flag 4 (irq 4 rel from SM 0)
GOOD_BYTES_A = [0xA5]
GOOD_BYTES_B = [0xC3, 0x00, 0xFF, 0x5A, 0x81, 0x7E]
BAD_BYTE = 0x3C  # sent with its stop bit low


async def run_uart_rx(dut, baud, name):
    link = await start(dut)
    ext_reset(dut, ui=1 << 3, uio=0xFF)  # RX pin 19 pulled up on the far end
    div = CLK_HZ_NOMINAL / (8 * baud)
    cd = clkdiv_word(div)
    await load_program(link, UART_RX_PROG)
    await configure_sm(
        link,
        0,
        clkdiv=cd,
        execctrl=UART_RX_EXECCTRL,
        shiftctrl=UART_RX_SHIFTCTRL,
        pinctrl=UART_RX_PINCTRL,
    )
    await force(link, 0, SET_PINDIRS_0)  # pin 19 is an input (pio_sm_set_consecutive_pindirs)

    div_actual = (cd >> 16) + ((cd >> 8) & 0xFF) / 256
    # The far end sends at the nominal baud: a divider error on the chip must make reception fail,
    # so the baud is not taken from the divider.
    sim_baud = baud
    bit_cycles = 8 * div_actual
    good = UartSource(ExtBit(dut, "ext_ui", 3), baud=sim_baud, bits=8)
    bad = UartSource(ExtBit(dut, "ext_ui", 3), baud=sim_baud, bits=9)

    await enable(link, 1)
    await ClockCycles(dut.clk, int(2 * bit_cycles))

    async def frame(src, byte):
        await src.write(bytes([byte]))
        await src.wait()
        await ClockCycles(dut.clk, int(2 * bit_cycles))  # the program samples the stop bit mid-bit

    await frame(good, GOOD_BYTES_A[0])
    await frame(bad, BAD_BYTE)

    irq = await link.reg(A_IRQ)
    if not (irq & IRQ_FRAMING):
        st = await link.status()
        addr = await link.reg(sm(0, O_ADDR))
        raise AssertionError(
            f"{name}: framing error did not set IRQ flag 4 (IRQ = {irq:#x}; STATUS = {st:#x}, "
            f"SM0 ADDR = {addr}, pad 19 = {(int(dut.ui_in.value) >> 3) & 1})"
        )
    await link.write(A_IRQ, IRQ_FRAMING)  # write 1 to clear
    irq = await link.reg(A_IRQ)
    if irq & IRQ_FRAMING:
        raise AssertionError(f"{name}: IRQ flag 4 did not clear (IRQ = {irq:#x})")

    for b in GOOD_BYTES_B:
        await frame(good, b)

    await ClockCycles(dut.clk, int(2 * bit_cycles))
    got = []
    while True:
        w = await pull_rx(link, 0)
        if w is None:
            break
        got.append((w >> 24) & 0xFF)
    want = GOOD_BYTES_A + GOOD_BYTES_B
    if got != want:
        raise AssertionError(
            f"{name}: RX FIFO bytes {[hex(x) for x in got]}, expected {[hex(x) for x in want]} "
            f"(the framing error byte {BAD_BYTE:#x} must not be pushed)"
        )
    # sigrok's uart decoder reports the data bits of the framing-error frame as rx-data (in its
    # place in the stream) and flags the low stop bit as a frame error, separately. The RX FIFO
    # does not get that byte; the sigrok decode does, by design of the decoder.
    record_sigrok(
        name,
        [
            {
                "decoder": "uart",
                "options": f"baudrate={sim_baud}:rx=probe_uart_rx",
                "annotation": "rx-data",
                "expect": GOOD_BYTES_A + [BAD_BYTE] + GOOD_BYTES_B,
            }
        ],
    )


@proto_test
async def test_uart_rx_115200(dut):
    """uart_rx at 115,200 baud, with one framing-error byte between good bytes."""
    await run_uart_rx(dut, 115_200, "test_uart_rx_115200")


@proto_test
async def test_uart_rx_1000000(dut):
    """uart_rx at 1,000,000 baud, with one framing-error byte between good bytes."""
    await run_uart_rx(dut, 1_000_000, "test_uart_rx_1000000")
