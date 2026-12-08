# SPDX-License-Identifier: Apache-2.0
#
# uart_tx (protocols.md section 3 and 5): the program runs on SM 0 at TX pin 12 (uo_out[4]).
# The far end is cocotbext-uart's UartSink. The bytes it receives must equal the bytes pushed,
# at 115,200 and 1,000,000 baud. The VCD of each test is also decoded by sigrok-cli's uart
# decoder (test/sigrok_check.py).
#
# Program: programs/uart_tx/uart_tx.json (pico-examples uart_tx, unmodified). The host
# configuration is that of the C init: OUT and side-set on the TX pin, OUT shifting right, no
# autopull, clock divider 60 MHz / (8 x baud). Each TX word carries its byte in bits 7:0.

from cocotb.triggers import ClockCycles
from cocotbext.uart import UartSink

from proto_common import (
    CLK_HZ_NOMINAL,
    CLK_HZ_SIM,
    SET_PINDIRS_1,
    SET_PINS_1,
    UART_PAYLOAD,
    clkdiv_word,
    configure_sm,
    enable,
    force,
    load_program,
    pinctrl_with_bases,
    proto_test,
    push_tx,
    record_sigrok,
    start,
)

# programs/uart_tx/uart_tx.json, words 0 to 3
UART_TX_PROG = [0x9FA0, 0xF727, 0x6001, 0x0642]
UART_TX_PIN = 12  # uo_out[4]
UART_TX_PINCTRL = 0x44100000  # SIDESET_COUNT 2, SET_COUNT 1, OUT_COUNT 1 (uart_tx NOTES)
UART_TX_EXECCTRL = (1 << 30) | (3 << 12)  # SIDE_EN (side-set is "optional" in uart_tx.json), wrap top 3
UART_TX_SHIFTCTRL = 0x000C_0000  # reset: OUT shifts right, no autopull


async def run_uart_tx(dut, baud, name):
    link = await start(dut)
    div = CLK_HZ_NOMINAL / (8 * baud)
    cd = clkdiv_word(div)
    await load_program(link, UART_TX_PROG)
    await configure_sm(
        link,
        0,
        clkdiv=cd,
        execctrl=UART_TX_EXECCTRL,
        shiftctrl=UART_TX_SHIFTCTRL,
        pinctrl=pinctrl_with_bases(UART_TX_PINCTRL, UART_TX_PIN),
    )
    # The C init drives the line high, then makes it an output (uart_tx_program_init).
    await force(link, 0, SET_PINS_1)
    await force(link, 0, SET_PINDIRS_1)

    # Actual baud of the divider, as the simulated clock sees it. The far end must use it.
    div_actual = (cd >> 16) + ((cd >> 8) & 0xFF) / 256
    sim_baud = CLK_HZ_SIM / (8 * div_actual)
    # The 1-bit probe of uo_out[4] (tb.v): cocotb cannot edge-trigger on a packed bit-select.
    sink = UartSink(dut.probe_uart_tx, baud=round(sim_baud), bits=8)

    await enable(link, 1)
    for b in UART_PAYLOAD:
        await push_tx(link, 0, b)

    bit_cycles = 8 * div_actual
    frame_cycles = 10 * bit_cycles
    budget = int(len(UART_PAYLOAD) * frame_cycles * 2) + 1000
    waited = 0
    while sink.count() < len(UART_PAYLOAD) and waited < budget:
        await ClockCycles(dut.clk, 16)
        waited += 16
    # Two more bit times: no extra bytes may arrive.
    await ClockCycles(dut.clk, int(2 * bit_cycles))
    got = list(sink.read_nowait())
    if got != UART_PAYLOAD:
        raise AssertionError(
            f"{name}: far end received {[hex(x) for x in got]}, "
            f"expected {[hex(x) for x in UART_PAYLOAD]}"
        )
    record_sigrok(
        name,
        [
            {
                "decoder": "uart",
                "options": f"baudrate={round(sim_baud)}:rx=probe_uart_tx",
                "annotation": "rx-data",
                "expect": UART_PAYLOAD,
            }
        ],
    )


@proto_test
async def test_uart_tx_115200(dut):
    """uart_tx at 115,200 baud (divider 65 + 26/256), 12 bytes."""
    await run_uart_tx(dut, 115_200, "test_uart_tx_115200")


@proto_test
async def test_uart_tx_1000000(dut):
    """uart_tx at 1,000,000 baud (divider 7 + 128/256), 12 bytes."""
    await run_uart_tx(dut, 1_000_000, "test_uart_tx_1000000")
