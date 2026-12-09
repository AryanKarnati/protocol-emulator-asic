# SPDX-License-Identifier: Apache-2.0
#
# spi controller (protocols.md sections 3 and 5): programs/spi, programs spi_cpha0 and
# spi_cpha1, on SCK 8 (uo_out[0], side-set), MOSI 9 (uo_out[1], OUT) and MISO 16 (ui_in[0], IN).
# CPOL = 1 (modes 2 and 3) is the inverted SCK output of PAD_INV (OUT_INV bit 8).
#
# The far end is an SPI target on the protocol pins: it samples MOSI and drives MISO on the
# edges of the probes, as a mode 0 or mode 1 device (CPOL taken from the pad level). It is not
# cocotbext-spi's SpiSlaveBase, which needs a chip-select line that this controller does not
# have. The host side follows programs/spi/host.py (the pio_spi.c helpers) with the FIFO words
# from programs/spi/NOTES.md: a TX byte is replicated into all four lanes, and an RX byte is in
# bits 7:0.

import cocotb
from cocotb.triggers import ClockCycles, Edge

from proto_common import (
    A_PAD_INV,
    CLK_HZ_NOMINAL,
    SET_PINS_0,
    ExtBit,
    clkdiv_word,
    configure_sm,
    enable,
    ext_reset,
    force,
    load_program,
    proto_test,
    record_sigrok,
    rxf,
    start,
    txf,
)

# programs/spi/spi.pioasm.json, programs spi_cpha0 and spi_cpha1 (loaded at 0)
SPI_CPHA0_PROG = [0x6101, 0x5101]  # wrap 1, wrap target 0
SPI_CPHA1_PROG = [0x6021, 0xB101, 0x4001]  # wrap 2, wrap target 0

PINCTRL = 0x2818_2109  # programs/spi/NOTES.md: side-set 1 at 8, SET 2 at 8, OUT 1 at 9, IN at 16
SHIFTCTRL = 0x1083_0000  # left shifts, autopull and autopush at 8
SCK_PIN_OUT_INV = 1 << 8  # PAD_INV OUT_INV for program pin 8 (SCK), for CPOL = 1
MISO_PIN = 0  # pin 16 = ui_in[0] = ext_ui[0]


def execctrl(cpha):
    """Wrap top from the pioasm JSON (1 for spi_cpha0, 2 for spi_cpha1), wrap bottom 0, and the
    side-set is not optional (SIDE_EN 0)."""
    return (1 if cpha == 0 else 2) << 12


def divider(f_sck_mhz):
    """60 MHz / (4 x f_SCK): 15 at 1 MHz, 3 at 5 MHz (protocols.md 3)."""
    return {1: 15, 5: 3}[f_sck_mhz]


async def spi_target(dut, cpol, cpha, miso_bytes, nbits):
    """A mode (cpol, cpha) target on the probes. Returns the MOSI bytes it sampled (nbits bits).

    The leading edge is the SCK transition away from the idle level cpol. CPHA 0 samples MOSI
    on the leading edge and drives MISO on the trailing edge. CPHA 1 drives MISO on the leading
    edge and samples MOSI on the trailing edge. MISO bit i is the i-th bit of miso_bytes (MSB
    first); after the data it sends 1s."""
    sck = dut.probe_spi_sck
    mosi = dut.probe_spi_mosi
    miso_drv = ExtBit(dut, "ext_ui", MISO_PIN)
    lead_level = 1 - cpol
    bits_all = []
    for byte in miso_bytes:
        bits_all += [(byte >> (7 - k)) & 1 for k in range(8)]

    def miso_bit(i):
        return bits_all[i] if i < len(bits_all) else 1

    sampled = []
    if cpha == 0:
        miso_drv.value = miso_bit(0)  # the first bit is on MISO before the first leading edge
    while len(sampled) < nbits:
        await Edge(sck)
        leading = int(sck.value) == lead_level
        if leading == (cpha == 0):
            # The sample edge: CPHA 0 on the leading edge, CPHA 1 on the trailing edge
            sampled.append(int(mosi.value))
        else:
            # The drive edge: MISO changes only here, never on the edge the controller samples
            miso_drv.value = miso_bit(len(sampled))
    out = []
    for k in range(0, len(sampled), 8):
        byte = 0
        for b in sampled[k : k + 8]:
            byte = (byte << 1) | b
        out.append(byte)
    return out


async def run_spi_controller(dut, name, cpha, cpol, f_sck_mhz, tx_bytes, miso_bytes, sigrok=False):
    link = await start(dut)
    ext_reset(dut, ui=0x00, uio=0xFF)
    await configure_sm(
        link,
        0,
        clkdiv=clkdiv_word(divider(f_sck_mhz)),
        execctrl=execctrl(cpha),
        shiftctrl=SHIFTCTRL,
        pinctrl=PINCTRL,
    )
    await load_program(link, SPI_CPHA0_PROG if cpha == 0 else SPI_CPHA1_PROG)
    # pio_spi_init: SCK and MOSI low, then outputs (SET count 2 at base 8 covers both)
    await force(link, 0, SET_PINS_0)
    await force(link, 0, 0xE083)  # SET PINDIRS 3
    if cpol:
        await link.write(A_PAD_INV, SCK_PIN_OUT_INV)

    nbits = 8 * len(tx_bytes)
    target = cocotb.start_soon(spi_target(dut, cpol, cpha, miso_bytes, nbits))
    await enable(link, 1)

    # The host loop of pio_spi_write8_read8_blocking: push while TX has room, pull while RX
    # has a word, so the SM never stalls on a full RX FIFO.
    pushed = 0
    got = []
    while len(got) < len(tx_bytes):
        st = await link.status()
        if pushed < len(tx_bytes) and (st & (1 << 4)):
            await link.write(txf(0), tx_bytes[pushed] * 0x01010101)
            pushed += 1
        if st & 1:
            _, (w,) = await link.read(rxf(0))
            got.append(w & 0xFF)

    seen = await target
    mode = f"mode {2 * cpol + cpha} at {f_sck_mhz} MHz"
    if seen != list(tx_bytes):
        raise AssertionError(
            f"{name} ({mode}): target received {[hex(x) for x in seen]}, "
            f"expected {[hex(x) for x in tx_bytes]}"
        )
    if got != list(miso_bytes):
        raise AssertionError(
            f"{name} ({mode}): controller read {[hex(x) for x in got]}, "
            f"expected {[hex(x) for x in miso_bytes]}"
        )
    if sigrok:
        record_sigrok(
            name,
            [
                {
                    "decoder": "spi",
                    "options": "clk=probe_spi_sck:mosi=probe_spi_mosi:miso=probe_spi_miso",
                    "annotation": "mosi-data",
                    "expect": list(tx_bytes),
                },
                {
                    "decoder": "spi",
                    "options": "clk=probe_spi_sck:mosi=probe_spi_mosi:miso=probe_spi_miso",
                    "annotation": "miso-data",
                    "expect": list(miso_bytes),
                },
            ],
        )


TX_BYTES = [0xA5, 0x3C, 0x00, 0xFF, 0x5A, 0x81, 0x0F, 0xF0]
MISO_BYTES = [0x96, 0x69, 0x01, 0xFE, 0x12, 0x34, 0x56, 0x78]


@proto_test
async def test_spi_controller_mode0_1mhz(dut):
    """spi_cpha0, CPOL 0 (mode 0), 1 MHz. Decoded by sigrok-cli's spi decoder."""
    await run_spi_controller(
        dut, "test_spi_controller_mode0_1mhz", 0, 0, 1, TX_BYTES, MISO_BYTES, sigrok=True
    )


@proto_test
async def test_spi_controller_mode0_5mhz(dut):
    """spi_cpha0, CPOL 0 (mode 0), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode0_5mhz", 0, 0, 5, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode1_1mhz(dut):
    """spi_cpha1, CPOL 0 (mode 1), 1 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode1_1mhz", 1, 0, 1, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode1_5mhz(dut):
    """spi_cpha1, CPOL 0 (mode 1), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode1_5mhz", 1, 0, 5, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode2_1mhz(dut):
    """spi_cpha0 with CPOL 1 through PAD_INV on SCK (mode 2), 1 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode2_1mhz", 0, 1, 1, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode2_5mhz(dut):
    """spi_cpha0 with CPOL 1 through PAD_INV on SCK (mode 2), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode2_5mhz", 0, 1, 5, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode3_1mhz(dut):
    """spi_cpha1 with CPOL 1 through PAD_INV on SCK (mode 3), 1 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode3_1mhz", 1, 1, 1, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode3_5mhz(dut):
    """spi_cpha1 with CPOL 1 through PAD_INV on SCK (mode 3), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode3_5mhz", 1, 1, 5, TX_BYTES, MISO_BYTES)
