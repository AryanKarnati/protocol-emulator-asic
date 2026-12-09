# SPDX-License-Identifier: Apache-2.0
#
# spi_target (protocols.md sections 3 and 5): programs/spi_target, mode 0, 8-bit frames, MSB
# first. The chip is the target on SCK 16 (ui_in[0]), MOSI 17 (ui_in[1]), CS_N 18 (ui_in[2]) and
# MISO 10 (uo_out[2]). The far end is a mode 0 master (_Master below, on ExtBit adapters) that drives
# SCK, MOSI and CS_N and reads MISO from the probe. It replaces cocotbext-spi's SpiMaster, which needs
# real signal handles (see _Master).
#
# Pass when, in every frame, the target receives the bytes the master sent (RX words, bits 7:0),
# and the master reads the bytes pushed on TX (in order), then 0xFF once TX is empty (the filler,
# programs/spi_target/NOTES.md). The TX words are pushed before the frames start, so each one is
# in the FIFO before the byte that loads it (the prefetch rule of the NOTES: one byte ahead).
# Frames end on a byte boundary, so framing is correct (NOTES: partial bytes are not tested).

from cocotb.triggers import ClockCycles

from proto_common import (
    ExtBit,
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

SCK = 0  # ext_ui bit: pin 16
MOSI = 1  # ext_ui bit: pin 17
CS_N = 2  # ext_ui bit: pin 18
FILLER = 0xFF


class _Master:
    """A mode 0 (CPOL 0, CPHA 0) master on the target's pins. cocotbext-spi's SpiMaster is not used:
    its SCK is a cocotb Clock on a real signal and it awaits value_change on it, and ExtBit (a packed
    ext_ui bit) cannot provide either. This class keeps the same bit order (MSB first), the same edges
    (MOSI changes while SCK is low, MISO is sampled on the rising edge) and the same CS framing
    (CS_N low for the frame, SCK idle low). Half periods are in clocks of the 60 MHz CLK."""

    def __init__(self, dut, sck_half):
        self.dut = dut
        self.sck_half = sck_half
        self.sck = ExtBit(dut, "ext_ui", SCK)
        self.mosi = ExtBit(dut, "ext_ui", MOSI)
        self.cs = ExtBit(dut, "ext_ui", CS_N)

    async def frame(self, data):
        out = []
        self.cs.value = 0
        await ClockCycles(self.dut.clk, self.sck_half)
        for byte in data:
            rx = 0
            for k in range(7, -1, -1):
                self.mosi.value = (byte >> k) & 1  # SCK low: setup
                await ClockCycles(self.dut.clk, self.sck_half)
                self.sck.value = 1  # rising edge: the target samples MOSI, we sample MISO
                rx = (rx << 1) | int(self.dut.probe_spit_miso.value)
                await ClockCycles(self.dut.clk, self.sck_half)
                self.sck.value = 0
            out.append(rx)
        await ClockCycles(self.dut.clk, self.sck_half)
        self.cs.value = 1
        return out


def _master(dut, sck_half):
    return _Master(dut, sck_half)


async def run_spi_target(dut, name, f_sck_mhz, sigrok=False):
    sck_half = {1: 30, 5: 6}[f_sck_mhz]  # half period in clocks: 60 MHz / (2 x 30) = 1 MHz, / 12 = 5 MHz
    link = await start(dut)
    ext_reset(dut, ui=1 << CS_N, uio=0xFF)  # CS_N high, SCK and MOSI low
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

    master = _master(dut, sck_half)

    async def frame(data):
        got = await master.frame(data)
        await ClockCycles(dut.clk, 40)  # CS_N high between frames
        return got

    mosi_all = []
    miso_all = []
    # Frames 1 and 2 (four bytes): the four TX words go out in order.
    for data in ([0x5A, 0xC3], [0x12, 0x34]):
        got = await frame(data)
        mosi_all += data
        miso_all += got
    # Read the four RX words before the next frame (RX is four deep).
    rx = []
    while len(rx) < 4:
        st = await link.status()
        if st & 1:
            _, (w,) = await link.read(rxf(0))
            rx.append(w & 0xFF)
    if rx != [0x5A, 0xC3, 0x12, 0x34]:
        raise AssertionError(
            f"{name}: target RX {[hex(x) for x in rx]}, expected [0x5a, 0xc3, 0x12, 0x34]"
        )
    # Frame 3 (TX empty by now): the filler byte goes out.
    got = await frame([0x56, 0x78])
    mosi_all += [0x56, 0x78]
    miso_all += got
    rx = []
    while len(rx) < 2:
        st = await link.status()
        if st & 1:
            _, (w,) = await link.read(rxf(0))
            rx.append(w & 0xFF)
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
    filler. Decoded by sigrok-cli's spi decoder."""
    await run_spi_target(dut, "test_spi_target_mode0_1mhz", 1, sigrok=True)


@proto_test
async def test_spi_target_mode0_5mhz(dut):
    """spi_target, mode 0, 5 MHz: the same frames at the highest rate the NOTES allow."""
    await run_spi_target(dut, "test_spi_target_mode0_5mhz", 5)
