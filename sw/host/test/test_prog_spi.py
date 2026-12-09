"""programs/spi/host.py, against pgsim chip-serve, and the C helper loops against a FIFO stand-in.

The chip-serve tests run an SPI target in the test, cycle by cycle: each cycle the test reads SCK and
MOSI from the pads (run 1, pads) and drives MISO on ui_in[0] (ext). The target follows the SPI rules
for its mode (sample on the leading or trailing edge, change on the other) and nothing else. No host
call happens during the exchange, because a frame would advance the chip without the target.

Modes 0 and 1 have CPOL 0, so they need no PAD_INV. Modes 2 and 3 (CPOL 1) need PAD_INV: waiting for
the Model lane.
"""

import pytest

import polyglot as pg
from progtest import FakeFifoSM, host_module, make_chip, needs_pgsim, needs_v2, program_path

pytestmark = needs_pgsim
SPI = host_module("spi")

SCK_BIT = 0  # uo_out[0] = pad 8
MOSI_BIT = 1  # uo_out[1] = pad 9
MISO_BIT = 0  # ui_in[0] = pad 16


class SpiTarget(object):
    """An SPI peripheral in mode (cpol, cpha), MSB first, one byte per frame. It answers with `tx`."""

    def __init__(self, cpol, cpha, tx):
        self.cpol = cpol
        self.cpha = cpha
        self.bits = [(b >> (7 - i)) & 1 for b in tx for i in range(8)]
        self.miso = self.bits[0] if self.bits and cpha == 0 else 0
        self.prev = cpol  # SCK idles at CPOL
        self.edges_lead = 0
        self.edges_trail = 0
        self.mosi_bits = []  # what the target samples from MOSI, in order
        self.lead_cycles = []  # the cycle of each leading edge, for the clock period
        self.cycle = 0

    def step(self, sck, mosi):
        """One cycle: the SCK and MOSI levels the chip drives. Returns the MISO level for this cycle."""
        self.cycle += 1
        lead = self.prev == self.cpol and sck != self.cpol
        trail = self.prev != self.cpol and sck == self.cpol
        if lead:
            self.lead_cycles.append(self.cycle)
        if self.cpha == 0:
            if lead:
                self.mosi_bits.append(mosi)  # sample on the leading edge
            if trail:
                self.edges_trail += 1  # change MISO after the trailing edge
                n = self.edges_trail
                self.miso = self.bits[n] if n < len(self.bits) else 0
        else:
            if lead:
                n = self.edges_lead
                self.miso = self.bits[n] if n < len(self.bits) else 0  # change on the leading edge
                self.edges_lead += 1
            if trail:
                self.mosi_bits.append(mosi)  # sample on the trailing edge
        self.prev = sck
        return self.miso


def expected_bits(data):
    return [(b >> (7 - i)) & 1 for b in data for i in range(8)]


def exchange(t, spi, target, n_bytes, max_cycles):
    """Run until the target has sampled n_bytes of MOSI (or max_cycles pass)."""
    want = 8 * n_bytes
    t.ext(target.miso << MISO_BIT, 0)
    for _ in range(max_cycles):
        t.run(1)
        uo, _, _ = t.pads()
        sck = (uo >> SCK_BIT) & 1
        mosi = (uo >> MOSI_BIT) & 1
        miso = target.step(sck, mosi)
        t.ext(miso << MISO_BIT, 0)
        if len(target.mosi_bits) >= want:
            break
    return target


def run_mode(t, chip, mode, clkdiv_freq, tx_bytes, target_bytes):
    cpol, cpha = (mode >> 1) & 1, mode & 1
    spi = SPI.PioSpi(chip, sm=0, cpha=cpha, cpol=cpol, clkdiv_freq=clkdiv_freq, program_path=program_path("spi"))
    spi.sm.active(0)  # queue the bytes with the SM held, so nothing moves before the target is ready
    for b in tx_bytes:
        spi.sm.put(b * 0x01010101)
    target = SpiTarget(cpol, cpha, target_bytes)
    t.ext(target.miso << MISO_BIT, 0)
    spi.sm.active(1)
    period = int(round(60000000 / float(clkdiv_freq)))  # SCK period in cycles
    exchange(t, spi, target, len(tx_bytes), max_cycles=len(tx_bytes) * 8 * period + 4 * period)
    rx = [spi.sm.get() & 0xFF for _ in range(len(tx_bytes))]
    return spi, target, rx


@pytest.fixture
def chip_and_transport():
    t, chip = make_chip()
    try:
        yield t, chip
    finally:
        t.close()


TX = [0xA5, 0x3C]
TARGET = [0x5A, 0xC3]


@pytest.mark.parametrize("mode", [0, 1])
@pytest.mark.parametrize("freq", [1000000, 5000000])
def test_spi_modes_0_and_1_send_and_receive(chip_and_transport, mode, freq):
    t, chip = chip_and_transport
    spi, target, rx = run_mode(t, chip, mode, freq, TX, TARGET)
    assert target.mosi_bits == expected_bits(TX)  # the chip sent TX, MSB first
    assert rx == TARGET  # the chip received what the target sent
    # SCK period: 4 PIO ticks at divider 60 MHz / (4 f), so 60 MHz / f cycles (60 at 1 MHz, 12 at 5 MHz).
    # The first rising edge is not a period: the enable write is a host frame, and the SM runs during it, so
    # the target starts sampling after SCK has already gone high (chip-serve advances time in frames). Every
    # later edge is seen in full, so the period is measured from the second edge on.
    gaps = {b - a for a, b in zip(target.lead_cycles[1:], target.lead_cycles[2:])}
    assert gaps == {60000000 // freq}


def test_spi_init_sets_the_pins_and_the_fifo_format(chip_and_transport):
    t, chip = chip_and_transport
    spi = SPI.PioSpi(chip, sm=0, cpha=0, cpol=0, clkdiv_freq=1000000, program_path=program_path("spi"))
    regs = spi.sm.regs()
    # SIDESET 1 bit at pin 8, OUT 1 bit at pin 9, IN at pin 16, shifts left, thresholds 8, autopush and autopull.
    assert regs["pinctrl"] == 0x20182009
    assert regs["shiftctrl"] == 0x10830000
    assert regs["clkdiv"] == 15 << 16  # 60 MHz / (4 * 1 MHz)


@pytest.mark.parametrize("mode", [2, 3])
def test_spi_modes_2_and_3_need_pad_inv(chip_and_transport, mode):
    t, chip = chip_and_transport
    needs_v2(chip)
    spi, target, rx = run_mode(t, chip, mode, 1000000, TX, TARGET)
    assert target.mosi_bits == expected_bits(TX)
    assert rx == TARGET


# -- the C helper loops, against a FIFO stand-in (no PIO behind it) ----------------


def _helper_object(fake, n_bits=8):
    """A PioSpi without the chip: only the SM and the frame size, which the helper loops use."""
    obj = SPI.PioSpi.__new__(SPI.PioSpi)
    obj.sm = fake
    obj.n_bits = n_bits
    return obj


def test_write8_read8_loops_through_a_four_deep_fifo():
    fake = FakeFifoSM(depth=4)
    obj = _helper_object(fake)
    data = [1, 2, 3, 0x80, 0xFF, 0x42]
    rx = obj.write8_read8_blocking(data)
    assert rx == data  # the stand-in loops TX back to RX
    # Each byte is pushed as a replicated word (the 8-bit store of the C code, done by the host).
    assert fake.log == [b * 0x01010101 for b in data]


def test_read8_sends_zeros_and_returns_the_received_bytes():
    fake = FakeFifoSM(depth=4)
    obj = _helper_object(fake)
    assert obj.read8_blocking(3) == [0, 0, 0]
    assert fake.log == [0, 0, 0]


def test_write8_discards_what_comes_back():
    fake = FakeFifoSM(depth=4)
    obj = _helper_object(fake)
    obj.write8_blocking(b"\x11\x22")
    assert fake.log == [0x11111111, 0x22222222]
    assert fake.rx == []  # every RX word was popped
