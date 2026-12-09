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
    EdgeLog,
    record_sigrok,
    start,
)

# programs/uart_tx/uart_tx.json, words 0 to 3
UART_TX_PROG = [0x9FA0, 0xF727, 0x6001, 0x0642]
UART_TX_PIN = 12  # uo_out[4]
UART_TX_PINCTRL = 0x44100000  # SIDESET_COUNT 2, SET_COUNT 1, OUT_COUNT 1 (uart_tx NOTES)
UART_TX_EXECCTRL = (1 << 30) | (3 << 12)  # SIDE_EN (side-set is "optional" in uart_tx.json), wrap top 3
UART_TX_SHIFTCTRL = 0x000C_0000  # reset: OUT shifts right, no autopull


# The bit time on the pin must be within 2% of nominal (protocols.md section 5). The frame-grid check
# below is the binding limit in practice: it is stricter than 2%. The checker measured a 1.5% bit
# time error failing at the stop bit of byte 1; the 2% rate check alone would have passed it.
RATE_TOL = 0.02


def _check_rate(tx, baud, name):
    """The bit time on the pin, from the widths of single-bit low runs (a start bit of a byte whose
    bit 0 is 1, or a data bit between highs). The divider cannot change this check: it is the pin."""
    bit_ps = 1e12 / baud
    widths = [w for _, w in tx.low_pulses() if 0.7 * bit_ps <= w <= 1.3 * bit_ps]
    if len(widths) < 8:
        raise AssertionError(f"{name}: only {len(widths)} single-bit low runs on the pin at {baud} baud")
    mean = sum(widths) / len(widths)
    err = abs(mean - bit_ps) / bit_ps
    if err > RATE_TOL:
        raise AssertionError(
            f"{name}: bit time on the pin {mean / 1000:.1f} ns, nominal {bit_ps / 1000:.1f} ns "
            f"({err * 100:.2f}% off, limit {RATE_TOL * 100:.0f}%)"
        )


def _check_frames(tx, payload, baud, name):
    """Every bit of every frame on the pin, from the first start edge on the nominal grid. Stop bits
    are sampled at a quarter and three quarters of the bit, so a stop bit shorter than one bit time
    (the next start edge comes early) fails. Data and start bits are sampled at mid-bit."""
    bit_ps = 1e12 / baud
    t0 = next(t for t, v in tx.changes if v == 0)
    for i, byte in enumerate(payload):
        bits = [0] + [(byte >> k) & 1 for k in range(8)] + [1]  # start, data LSB first, stop
        for j, want in enumerate(bits):
            base = t0 + (10 * i + j) * bit_ps
            points = (0.25, 0.75) if j == 9 else (0.5,)
            for frac in points:
                got = tx.level_at(base + frac * bit_ps)
                if got != want:
                    raise AssertionError(
                        f"{name}: byte {i} (0x{byte:02X}) bit {j} ({'stop' if j == 9 else 'start' if j == 0 else 'data'}) "
                        f"at {frac} of the bit is {got}, expected {want}"
                    )


async def run_uart_tx(dut, baud, name):
    link = await start(dut)
    cd = clkdiv_word(CLK_HZ_NOMINAL / (8 * baud))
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

    # The far end runs at the nominal baud, not at the rate the divider gives: a divider error must
    # show up as a wrong rate on the pin (checked below), not be followed by the sink.
    sink = UartSink(dut.probe_uart_tx, baud=baud, bits=8)
    tx = EdgeLog(dut.probe_uart_tx).start()

    # Fill the 4-deep TX FIFO before the SM runs, so it never waits for the host between frames
    # (a wait would stretch the frame gap, and the grid check below is exact).
    for b in UART_PAYLOAD[:4]:
        await push_tx(link, 0, b)
    await enable(link, 1)
    for b in UART_PAYLOAD[4:]:
        await push_tx(link, 0, b)

    div_actual = (cd >> 16) + ((cd >> 8) & 0xFF) / 256
    bit_cycles = 8 * div_actual
    frame_cycles = 10 * bit_cycles
    budget = int(len(UART_PAYLOAD) * frame_cycles * 2) + 1000
    waited = 0
    while sink.count() < len(UART_PAYLOAD) and waited < budget:
        await ClockCycles(dut.clk, 16)
        waited += 16
    # Two more bit times: no extra bytes may arrive.
    await ClockCycles(dut.clk, int(2 * bit_cycles))
    tx.stop()
    got = list(sink.read_nowait())
    if got != UART_PAYLOAD:
        raise AssertionError(
            f"{name}: far end received {[hex(x) for x in got]}, "
            f"expected {[hex(x) for x in UART_PAYLOAD]}"
        )
    _check_rate(tx, baud, name)
    _check_frames(tx, UART_PAYLOAD, baud, name)
    record_sigrok(
        name,
        [
            {
                "decoder": "uart",
                "options": f"baudrate={baud}:rx=probe_uart_tx",
                "annotation": "rx-data",
                "expect": UART_PAYLOAD,
            },
            {
                # No frame error: sigrok reports one as an rx-warnings annotation.
                "decoder": "uart",
                "options": f"baudrate={baud}:rx=probe_uart_tx",
                "annotation": "rx-warnings",
                "expect": [],
            },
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
