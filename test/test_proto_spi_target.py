# SPDX-License-Identifier: Apache-2.0
#
# spi_target (protocols.md sections 3 and 5): programs/spi_target, CPOL 0 with CPHA 0 and 1, 8-bit frames,
# MSB first. The target accepts both CPHA values at CPOL 0 by design (programs/spi_target/NOTES.md).
# The chip is the target on SCK 16 (ui_in[0]), MOSI 17 (ui_in[1]), CS_N 18 (ui_in[2]) and MISO 10
# (uo_out[2]). The far end is cocotbext-spi's SpiMaster (CPOL 0, CPHA 0, CS active low), a third-party
# controller, so no AI-written code is on both ends of the check (block 4 ruling 3).
#
# tb.v: while spit_en is 1, pins 16 to 18 come from the 1-bit regs spit_sck, spit_mosi and spit_cs_n,
# which SpiMaster drives as signal handles. MISO is the probe. Other tests keep ext_ui on those pins.
#
# Pass when, in every frame (both CPHA values), the target receives the bytes the master sent (RX words, bits 7:0),
# and the master reads the bytes pushed on TX (in order), then 0xFF once TX is empty (the filler,
# programs/spi_target/NOTES.md). The TX words are pushed before the frames start, so each one is
# in the FIFO before the byte that loads it (the prefetch rule of the NOTES: one byte ahead).
# Frames end on a byte boundary, so framing is correct (NOTES: partial bytes are not tested).

from cocotb.triggers import ClockCycles
from cocotbext.spi import SpiBus, SpiConfig, SpiMaster

from proto_common import (
    A_FLEVEL,
    A_FSTAT,
    past_budget,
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

# programs/spi_target/spi_target.pioasm.json (16 instructions, wrap 15 to 0, loaded at 0)
SPI_TARGET_PROG = [
    0xA0C3, 0xA02B, 0x8080, 0xA037, 0x00C4, 0xA001, 0xA02B, 0x6061,
    0x2090, 0x00C0, 0x4001, 0x8040, 0x2010, 0x6001, 0x80C0, 0x0008,
]
SPI_TARGET_CLKDIV = 0x0001_0000  # divider 1 (NOTES: one PIO tick per clock)
SPI_TARGET_PINCTRL = 0x0418_814A  # SET 1 at 10, OUT 1 at 10, IN at 17
SPI_TARGET_SHIFTCTRL = 0x1080_0000  # PULL 8, PUSH 8, left shifts, no autopush or autopull
SPI_TARGET_EXECCTRL = 0x1200_F000  # JMP_PIN 18, wrap 15 to 0
SET_PINDIRS_1 = 0xE081  # set pindirs, 1: MISO (pin 10) is an output

FILLER = 0xFF
RX_POLLS = 5_000  # bound on each RX wait: a missing word fails with a named assertion before the sim timeout


def _config(freq_hz, cpha):
    """CPOL 0, CPHA as given, MSB first, 8-bit words, CS active low: the target's SPI modes 0 and 1."""
    return SpiConfig(
        word_width=8,
        sclk_freq=freq_hz,
        cpol=False,
        cpha=cpha,
        msb_first=True,
        frame_spacing_ns=0,
        data_output_idle=0,
        cs_active_low=True,
    )


def _master(dut, freq_hz, cpha):
    bus = SpiBus(
        entity=dut,
        sclk_name="spit_sck",
        mosi_name="spit_mosi",
        miso_name="probe_spit_miso",
        cs_name="spit_cs_n",
    )
    return SpiMaster(bus, _config(freq_hz, cpha))


async def run_spi_target(dut, name, freq_hz, cpha=False, sigrok=False):
    try:
        await _run_spi_target(dut, name, freq_hz, cpha, sigrok)
    finally:
        # spit_en is a sim-wide reg: clear it so later tests (the logic analyser on pins 16 to 19)
        # see ext_ui again.
        dut.spit_en.value = 0


async def _run_spi_target(dut, name, freq_hz, cpha, sigrok):
    link = await start(dut)
    ext_reset(dut, ui=0, uio=0xFF)
    dut.spit_sck.value = 0
    dut.spit_mosi.value = 0
    dut.spit_cs_n.value = 1
    dut.spit_en.value = 1  # pins 16 to 18 now come from the spit regs (tb.v)
    await load_program(link, SPI_TARGET_PROG)
    await configure_sm(
        link,
        0,
        clkdiv=SPI_TARGET_CLKDIV,
        execctrl=SPI_TARGET_EXECCTRL,
        shiftctrl=SPI_TARGET_SHIFTCTRL,
        pinctrl=SPI_TARGET_PINCTRL,
    )
    await force(link, 0, SET_PINDIRS_1)
    # Four TX words before the SM starts: the first is loaded by sync at enable, the rest one byte
    # ahead (NOTES, TX loading). Byte values are in bits 31:24.
    tx_words = [0xA5, 0x3C, 0x7E, 0x81]
    for b in tx_words:
        await link.write(txf(0), b << 24)
    await enable(link, 1)

    master = _master(dut, freq_hz, cpha)

    async def frame(data):
        master.write_nowait(bytes(data), burst=True)
        await master.wait()
        got = list(master.read_nowait())
        await ClockCycles(dut.clk, 40)  # CS_N high between frames
        return got

    async def take_rx(n):
        rx = []
        for _ in range(RX_POLLS):
            if len(rx) >= n:
                return rx
            st = await link.status()
            if st & 1:
                _, (w,) = await link.read(rxf(0))
                rx.append(w & 0xFF)
            if past_budget():
                fstat = await link.reg(A_FSTAT)
                flevel = await link.reg(A_FLEVEL)
                raise AssertionError(
                    f"{name}: target returned {len(rx)} of {n} RX words (sim-time budget, STATUS={st:#x}, "
                    f"FSTAT={fstat:#x}, FLEVEL={flevel:#x})"
                )
        raise AssertionError(f"{name}: target returned {len(rx)} of {n} RX words")

    mosi_all = []
    miso_all = []
    # Frames 1 and 2 (four bytes): the four TX words go out in order.
    for data in ([0x5A, 0xC3], [0x12, 0x34]):
        miso_all += await frame(data)
        mosi_all += data
    # Read the four RX words before the next frame (RX is four deep).
    rx = await take_rx(4)
    if rx != [0x5A, 0xC3, 0x12, 0x34]:
        raise AssertionError(
            f"{name}: target RX {[hex(x) for x in rx]}, expected [0x5a, 0xc3, 0x12, 0x34]"
        )
    # Frame 3 (TX empty by now): the filler byte goes out.
    miso_all += await frame([0x56, 0x78])
    mosi_all += [0x56, 0x78]
    rx = await take_rx(2)
    if rx != [0x56, 0x78]:
        raise AssertionError(f"{name}: target RX {[hex(x) for x in rx]}, expected [0x56, 0x78]")

    want_miso = [0xA5, 0x3C, 0x7E, 0x81, FILLER, FILLER]
    if miso_all != want_miso:
        raise AssertionError(
            f"{name}: master read {[hex(x) for x in miso_all]}, expected {[hex(x) for x in want_miso]}"
        )
    if sigrok:
        opts = "clk=probe_spit_sck:mosi=probe_spit_mosi:miso=probe_spit_miso:cs=probe_spit_cs"
        record_sigrok(
            name,
            [
                {"decoder": "spi", "options": opts, "annotation": "mosi-data", "expect": mosi_all},
                {"decoder": "spi", "options": opts, "annotation": "miso-data", "expect": want_miso},
            ],
        )


@proto_test
async def test_spi_target_mode0_1mhz(dut):
    """spi_target, mode 0, 1 MHz: two frames take the four TX words, a third frame gets the
    filler. SpiMaster is the controller; decoded by sigrok-cli's spi decoder."""
    await run_spi_target(dut, "test_spi_target_mode0_1mhz", 1e6, sigrok=True)


@proto_test
async def test_spi_target_mode0_5mhz(dut):
    """spi_target, mode 0, 5 MHz: the same frames, with SpiMaster at 5 MHz."""
    await run_spi_target(dut, "test_spi_target_mode0_5mhz", 5e6)


@proto_test
async def test_spi_target_mode1_1mhz(dut):
    """spi_target, CPHA 1 (mode 1), 1 MHz: the same frames. The target accepts CPHA 0 and 1 at
    CPOL 0 by design (protocols.md 3; programs/spi_target/NOTES.md)."""
    await run_spi_target(dut, "test_spi_target_mode1_1mhz", 1e6, cpha=True)


@proto_test
async def test_spi_target_mode1_5mhz(dut):
    """spi_target, CPHA 1 (mode 1), 5 MHz: the same frames."""
    await run_spi_target(dut, "test_spi_target_mode1_5mhz", 5e6, cpha=True)
