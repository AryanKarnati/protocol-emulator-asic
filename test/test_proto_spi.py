# SPDX-License-Identifier: Apache-2.0
#
# spi controller (protocols.md sections 3 and 5): programs/spi, programs spi_cpha0 and
# spi_cpha1, on SCK 8 (uo_out[0], side-set), MOSI 9 (uo_out[1], OUT) and MISO 16 (ui_in[0], IN).
# CPOL = 1 (modes 2 and 3) is the inverted SCK output of PAD_INV (OUT_INV bit 8).
#
# The far end is a target built on cocotbext-spi's SpiSlaveBase (SpiFarEnd below). The base class
# gives the bus wiring and the SpiConfig; the bit loop is overridden, for two reasons. The program
# has no chip select, so the base class's CS framing is not used (tb.v's spic_cs_n is a dummy reg
# held active). And SpiSlaveBase._shift cannot express CPHA 0: it drives MISO one bit late and
# does not preload the first bit before the first leading edge. The override follows the mode:
# CPHA 0 samples on the leading edge and drives on the trailing edge, with the first bit preloaded;
# CPHA 1 drives on the leading edge and samples on the trailing edge.
#
# The rate is measured on the pin: the median SCK period is checked against 1 / f (2%), so a
# divider error fails the test instead of setting the far end's expectations.
#
# The host side follows programs/spi/host.py (the pio_spi.c helpers) with the FIFO words from
# programs/spi/NOTES.md: a TX byte is replicated into all four lanes, and an RX byte is in bits 7:0.

import statistics

from cocotb.triggers import ClockCycles, Event, FallingEdge
from cocotbext.spi import SpiBus, SpiConfig, SpiSlaveBase

from proto_common import (
    SET_PINS_0,
    EdgeLog,
    clkdiv_word,
    configure_sm,
    enable,
    force,
    load_program,
    proto_test,
    record_sigrok,
    rxf,
    start,
    txf,
)

A_PAD_INV = 0x03C
RATE_TOL = 0.02  # SCK period on the pin within 2% of 1 / f (protocols.md section 5)
HOST_POLLS = 20_000  # bound on the host loop: a stalled transfer fails, it does not hang
FAR_END_CYCLES = 200_000  # bound on the wait for the far end after the host finishes

# programs/spi/spi.pioasm.json, programs spi_cpha0 and spi_cpha1 (loaded at 0)
SPI_CPHA0_PROG = [0x6101, 0x5101]  # wrap 1, wrap target 0
SPI_CPHA1_PROG = [0x6021, 0xB101, 0x4001]  # wrap 2, wrap target 0

PINCTRL = 0x2818_2109  # programs/spi/NOTES.md: side-set 1 at 8, SET 2 at 8, OUT 1 at 9, IN at 16
SHIFTCTRL = 0x1083_0000  # left shifts, autopull and autopush at 8
SCK_PIN_OUT_INV = 1 << 8  # PAD_INV OUT_INV for program pin 8 (SCK), for CPOL = 1


class SpiFarEnd(SpiSlaveBase):
    """A target on the probe pins, built on cocotbext-spi's SpiSlaveBase: it samples MOSI, drives
    MISO from tx_bits (MSB first, 1s after the data), and records nbits MOSI bits in rx_bits."""

    def __init__(self, bus, cpol, cpha, tx_bits, nbits):
        self._config = SpiConfig(
            word_width=8,
            sclk_freq=1e6,  # not used: the clock is the controller's
            cpol=bool(cpol),
            cpha=bool(cpha),
            msb_first=True,
            frame_spacing_ns=0,
            data_output_idle=0,
            cs_active_low=True,
        )
        self._tx_bits = list(tx_bits)
        self._nbits = nbits
        self.rx_bits = []
        self.done = Event()
        super().__init__(bus)  # starts _run

    def _bit(self, i):
        return self._tx_bits[i] if i < len(self._tx_bits) else 1

    async def _transaction(self, frame_start, frame_end):
        raise NotImplementedError("no chip select on this controller: _run is overridden")

    async def _run(self):
        cpha = int(self._config.cpha)
        lead_level = 1 - int(self._config.cpol)  # the leading edge moves SCK away from idle
        # The frame starts when the test drives CS active (after configuration, before enable).
        await FallingEdge(self._cs)
        if not cpha:
            self._miso.value = self._bit(0)  # preload: the first bit is on MISO before the first edge
        n = 0
        while n < self._nbits:
            await self._sclk.value_change
            leading = int(self._sclk.value) == lead_level
            if leading == (not cpha):
                # the sample edge: CPHA 0 on the leading edge, CPHA 1 on the trailing edge
                self.rx_bits.append(int(self._mosi.value))
                n += 1
            else:
                # the drive edge: MISO changes only here, never on the edge the controller samples
                self._miso.value = self._bit(n)
        self.done.set()


def execctrl(cpha):
    """Wrap top from the pioasm JSON (1 for spi_cpha0, 2 for spi_cpha1), wrap bottom 0, and the
    side-set is not optional (SIDE_EN 0)."""
    return (1 if cpha == 0 else 2) << 12


def divider(f_sck_mhz):
    """60 MHz / (4 x f_SCK): 15 at 1 MHz, 3 at 5 MHz (protocols.md 3)."""
    return {1: 15, 5: 3}[f_sck_mhz]


def bits_of(byte_list):
    out = []
    for byte in byte_list:
        out += [(byte >> (7 - k)) & 1 for k in range(8)]
    return out


def bytes_of(bit_list):
    out = []
    for k in range(0, len(bit_list), 8):
        byte = 0
        for b in bit_list[k : k + 8]:
            byte = (byte << 1) | b
        out.append(byte)
    return out


def _check_rate(sck, f_sck_mhz, name, mode):
    """Median SCK period on the pin against 1 / f. The median ignores gaps between bytes."""
    rises = sck.rising_edges()
    periods = [b - a for a, b in zip(rises, rises[1:])]
    if len(periods) < 8:
        raise AssertionError(f"{name} ({mode}): only {len(periods)} SCK periods on the pin")
    nominal = 1e6 / f_sck_mhz  # ps
    med = statistics.median(periods)
    err = abs(med - nominal) / nominal
    if err > RATE_TOL:
        raise AssertionError(
            f"{name} ({mode}): SCK period on the pin {med / 1000:.1f} ns, nominal {nominal / 1000:.1f} ns "
            f"({err * 100:.2f}% off, limit {RATE_TOL * 100:.0f}%)"
        )


async def run_spi_controller(dut, name, cpha, cpol, f_sck_mhz, tx_bytes, miso_bytes, sigrok=False):
    link = await start(dut)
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
    bus = SpiBus(
        entity=dut,
        sclk_name="probe_spi_sck",
        mosi_name="probe_spi_mosi",
        miso_name="spic_miso",
        cs_name="spic_cs_n",
    )
    dut.spic_en.value = 1  # ui_in[0] now comes from spic_miso (tb.v)
    far = SpiFarEnd(bus, cpol, cpha, bits_of(miso_bytes), nbits)
    sck = EdgeLog(dut.probe_spi_sck).start()
    mode = f"mode {2 * cpol + cpha} at {f_sck_mhz} MHz"
    # Frame the transfer: CS active after the chip is configured (PINCTRL, PAD_INV, pin init) and
    # at least one SCK half period (6 clocks at 5 MHz) before the first edge. The PAD_INV setup edge on
    # SCK happens before this, so it is outside the frame. This is stimulus framing, not a chip
    # deviation: a real system frames with CS as well.
    dut.spic_cs_n.value = 0
    await ClockCycles(dut.clk, 100)
    await enable(link, 1)

    # The host loop of pio_spi_write8_read8_blocking: push while TX has room, pull while RX has a
    # word, so the SM never stalls on a full RX FIFO. Bounded: a stalled transfer fails.
    pushed = 0
    got = []
    for _ in range(HOST_POLLS):
        if len(got) >= len(tx_bytes):
            break
        st = await link.status()
        if pushed < len(tx_bytes) and (st & (1 << 4)):
            await link.write(txf(0), tx_bytes[pushed] * 0x01010101)
            pushed += 1
        if st & 1:
            _, (w,) = await link.read(rxf(0))
            got.append(w & 0xFF)
    if len(got) < len(tx_bytes):
        raise AssertionError(f"{name} ({mode}): controller returned {len(got)} of {len(tx_bytes)} bytes")

    waited = 0
    while not far.done.is_set() and waited < FAR_END_CYCLES:
        await ClockCycles(dut.clk, 16)
        waited += 16
    await ClockCycles(dut.clk, 40)  # the last edge and a half period
    dut.spic_cs_n.value = 1  # frame closed
    sck.stop()
    if not far.done.is_set():
        raise AssertionError(f"{name} ({mode}): far end saw {len(far.rx_bits)} of {nbits} bits")
    seen = bytes_of(far.rx_bits)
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
    _check_rate(sck, f_sck_mhz, name, mode)
    if sigrok:
        opts = (f"clk=probe_spi_sck:mosi=probe_spi_mosi:miso=probe_spi_miso"
                f":cs=probe_spic_cs:cs_polarity=active-low:cpol={cpol}:cpha={cpha}")
        record_sigrok(
            name,
            [
                {"decoder": "spi", "options": opts, "annotation": "mosi-data", "expect": list(tx_bytes)},
                {"decoder": "spi", "options": opts, "annotation": "miso-data", "expect": list(miso_bytes)},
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
    """spi_cpha1, CPOL 0 (mode 1), 1 MHz. Decoded by sigrok-cli's spi decoder."""
    await run_spi_controller(
        dut, "test_spi_controller_mode1_1mhz", 1, 0, 1, TX_BYTES, MISO_BYTES, sigrok=True
    )


@proto_test
async def test_spi_controller_mode1_5mhz(dut):
    """spi_cpha1, CPOL 0 (mode 1), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode1_5mhz", 1, 0, 5, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode2_1mhz(dut):
    """spi_cpha0 with CPOL 1 through PAD_INV on SCK (mode 2), 1 MHz. Decoded by sigrok-cli."""
    await run_spi_controller(
        dut, "test_spi_controller_mode2_1mhz", 0, 1, 1, TX_BYTES, MISO_BYTES, sigrok=True
    )


@proto_test
async def test_spi_controller_mode2_5mhz(dut):
    """spi_cpha0 with CPOL 1 through PAD_INV on SCK (mode 2), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode2_5mhz", 0, 1, 5, TX_BYTES, MISO_BYTES)


@proto_test
async def test_spi_controller_mode3_1mhz(dut):
    """spi_cpha1 with CPOL 1 through PAD_INV on SCK (mode 3), 1 MHz. Decoded by sigrok-cli."""
    await run_spi_controller(
        dut, "test_spi_controller_mode3_1mhz", 1, 1, 1, TX_BYTES, MISO_BYTES, sigrok=True
    )


@proto_test
async def test_spi_controller_mode3_5mhz(dut):
    """spi_cpha1 with CPOL 1 through PAD_INV on SCK (mode 3), 5 MHz."""
    await run_spi_controller(dut, "test_spi_controller_mode3_5mhz", 1, 1, 5, TX_BYTES, MISO_BYTES)
