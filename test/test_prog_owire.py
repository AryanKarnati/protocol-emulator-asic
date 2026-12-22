# SPDX-License-Identifier: Apache-2.0
#
# End-to-end 1-Wire tests: the owire program (programs/owire) on DQ = pin 0 (uio[0]) of src/polyglot.v,
# against a slave model (bus_models.OneWireSlave) on the testbench's open-drain pad. The model
# drives ext_uio[0] only at falling clk edges (ruling 14): 1 is the pull-up (released), 0 pulls the
# bus low. The slave answers the presence pulse, Read ROM, Skip ROM, and its SLAVE_BYTE read.
#
# The chip's slots are issued as the program's TX words (its public entry labels). Expected values
# come from the slave model and bus_models.crc8_dallas, not from the program or its host.py.
#
# Timing limits. The reset (480 to 500 us low), the write-1 and write-0 lows (6 and 60 us), the
# read low (6 us) and the slot period (70 to 80 us) are the program's documented timing (its
# NOTES.md), which cites Analog Devices / Maxim AN126 for the standard-speed slots. AN126 could not
# be opened in this lane, so these numbers are the program's, and the test/README.md lists them as
# unverified against AN126.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

import bus_models as bm
from prog_load import install
from proto_common import ExtBit, enable, pull_rx, push_tx, start
from test import GATES, GL_SUBSET  # noqa: F401

CYC = 60  # clk cycles per microsecond (60 MHz)
PRESENCE_DELAY_US = 30  # the slave answers this long after the master releases the reset
PRESENCE_LOW_US = 120
READ_HOLD_US = 45  # the slave holds a 0 this long after the master's read slot starts
WRITE_1_MAX_US = 15  # a low shorter than this is a 1 (the slot's low is 6 us)


def ow_test(fn):
    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=120_000_000,
        timeout_unit="ns",
    )(fn)


def _bit(sig, i):
    try:
        return (int(sig.value) >> i) & 1
    except ValueError:  # X before reset: released
        return 1


class OwBus:
    """The slave on the pad. Reads the chip's own drive (uio_oe, uio_out) for the master's lows, and
    the wired bus (uio_in) for nothing else. self.kind is the slot the test issued ('reset', 'r' or
    'w'); the slave acts on it at the release of each low."""

    def __init__(self, dut, slave, present=True, hold_us=READ_HOLD_US, pres_delay_us=PRESENCE_DELAY_US,
                 pres_low_us=PRESENCE_LOW_US):
        self.dut = dut
        self.slave = slave
        self.present = present
        self.hold_us = hold_us  # how long the slave holds a 0 after the master's read slot starts
        self.pres_delay_us = pres_delay_us  # presence pulse: starts this long after the release
        self.pres_low_us = pres_low_us  # and lasts this long
        self.kind = None
        self.log = []  # (kind, start cycle, low cycles) for each low the chip drives
        self.n = 0
        self.prev_chip = 0
        self.chip_start = None
        self.pres = None  # (start, end) cycles of the presence pulse
        self.rbit = None  # the bit the slave sends in the read slot now
        self.hold_until = None  # the slave holds a 0 until this cycle
        self.stop = False

    @staticmethod
    def _peek(slave):
        """The bit read_bit() would return, without consuming it (read_bit sets SLAVE_BYTE up the
        same way)."""
        if not slave.out and slave.selected:
            slave.out = [(slave.SLAVE_BYTE >> i) & 1 for i in range(8)]
        return slave.out[0] if slave.out else 1

    async def run(self):
        d = self.dut
        while not self.stop:
            await FallingEdge(d.clk)
            self.n += 1
            chip_low = _bit(d.uio_oe, 0) and not _bit(d.uio_out, 0)
            if not self.prev_chip and chip_low:
                self.chip_start = self.n
                if self.kind == "r":
                    self.rbit = self._peek(self.slave)
                    if self.rbit == 0:
                        self.hold_until = self.n + int(self.hold_us * CYC)
            if self.prev_chip and not chip_low and self.chip_start is not None:
                low = self.n - self.chip_start
                self.log.append((self.kind, self.chip_start, low))
                if self.kind == "reset":
                    if low >= 400 * CYC and self.present:
                        self.pres = (self.n + int(self.pres_delay_us * CYC),
                                     self.n + int((self.pres_delay_us + self.pres_low_us) * CYC))
                elif self.kind == "r":
                    self.slave.read_bit()  # the slot's bit leaves the slave
                    self.rbit = None
                elif self.kind == "w":
                    self.slave.write_bit(1 if low < WRITE_1_MAX_US * CYC else 0)
            self.prev_chip = int(chip_low)
            low_now = False
            if self.pres and self.pres[0] <= self.n < self.pres[1]:
                low_now = True
            if self.hold_until is not None and self.n < self.hold_until:
                low_now = True
            pad = ExtBit(d, "ext_uio", 0)
            if pad.value != (0 if low_now else 1):
                pad.value = 0 if low_now else 1


async def op(dut, link, bus, kind, word, wait_us, read=False):
    """One slot: the slot kind for the bus, the entry as a TX word, then wait for the slot. A read
    returns the program's RX word (its bit 0 is the bit read, or presence for a reset)."""
    bus.kind = kind
    await push_tx(link, 0, word)
    await ClockCycles(dut.clk, wait_us * CYC)
    rx = None
    if read:
        for _ in range(400):
            rx = await pull_rx(link, 0)
            if rx is not None:
                break
            await ClockCycles(dut.clk, CYC)
        if rx is None:
            raise AssertionError(f"no RX word from the program for slot {kind} (entry {word})")
    bus.kind = None
    return rx


async def bus_up(dut, slave=None, present=True, **variant):
    link = await start(dut)
    labels = await install(link, 0, "owire")
    bus = OwBus(dut, slave or bm.OneWireSlave(), present=present, **variant)
    cocotb.start_soon(bus.run())
    await enable(link, 1)
    await ClockCycles(dut.clk, 200)
    return link, labels, bus


async def reset_slot(dut, link, bus, labels):
    rx = await op(dut, link, bus, "reset", labels["reset"], 1000, read=True)
    return bool(rx & 1)


async def write_byte(dut, link, bus, labels, value):
    for k in range(8):
        entry = labels["w1"] if (value >> k) & 1 else labels["w0"]
        await op(dut, link, bus, "w", entry, 80)


async def read_byte(dut, link, bus, labels):
    v = 0
    for k in range(8):
        rx = await op(dut, link, bus, "r", labels["rd"], 80, read=True)
        v |= (rx & 1) << k
    return v


@ow_test
async def test_owire_presence_detected_and_absent(dut):
    """A reset gets a presence pulse from the slave; with no slave the program reads no presence.
    The chip's reset low is 480 to 500 us (the program's documented timing)."""
    link, labels, bus = await bus_up(dut)
    try:
        assert await reset_slot(dut, link, bus, labels), "no presence with a slave on the bus"
        resets = [low for kind, _, low in bus.log if kind == "reset"]
        assert len(resets) == 1, bus.log
        assert 480 * CYC <= resets[0] <= 500 * CYC, f"reset low {resets[0] / CYC} us"
        bus.present = False
        assert not await reset_slot(dut, link, bus, labels), "presence with no slave"
    finally:
        bus.stop = True


@ow_test
async def test_owire_read_rom_crc(dut):
    """Read ROM (0x33) on the slave's ROM: the eight bytes equal the slave's ROM, and the CRC-8
    (Dallas, x^8 + x^5 + x^4 + 1, reflected 0x8C) over all eight bytes is 0."""
    link, labels, bus = await bus_up(dut)
    try:
        assert await reset_slot(dut, link, bus, labels)
        await write_byte(dut, link, bus, labels, 0x33)
        rom = [await read_byte(dut, link, bus, labels) for _ in range(8)]
        assert rom == bus.slave.rom, [hex(b) for b in rom]
        assert bm.crc8_dallas(rom) == 0, "ROM CRC-8 does not check"
    finally:
        bus.stop = True


@ow_test
async def test_owire_skip_rom_write_and_read(dut):
    """Skip ROM (0xCC) then a read returns the slave's SLAVE_BYTE. Skip ROM, a write of a command
    the slave does not know (0x44, convert T), then a read: the slave is deselected and reads 0xFF."""
    link, labels, bus = await bus_up(dut)
    try:
        assert await reset_slot(dut, link, bus, labels)
        await write_byte(dut, link, bus, labels, 0xCC)
        got = await read_byte(dut, link, bus, labels)
        assert got == bm.OneWireSlave.SLAVE_BYTE, f"skip then read: {got:02x}"
        bus.slave = bm.OneWireSlave()
        assert await reset_slot(dut, link, bus, labels)
        await write_byte(dut, link, bus, labels, 0xCC)
        await write_byte(dut, link, bus, labels, 0x44)
        got = await read_byte(dut, link, bus, labels)
        assert got == 0xFF, f"unselected slave read {got:02x}"
    finally:
        bus.stop = True


@ow_test
async def test_owire_slot_timing(dut):
    """The chip's slots: a write-1 low is 6 us, a write-0 low 60 us, a read low 6 us (the program's
    documented timing). Back-to-back write slots start 70 to 80 us apart. The AN126 limits the program
    cites (from memory: a standard-speed slot is at least 60 us, a write-1 low under 15 us, a
    write-0 low at least 60 us) are checked too."""
    link, labels, bus = await bus_up(dut)
    try:
        assert await reset_slot(dut, link, bus, labels)
        bus.log.clear()
        bus.kind = "w"
        for entry in (labels["w1"], labels["w0"], labels["w1"], labels["w1"]):
            await push_tx(link, 0, entry)
        await ClockCycles(dut.clk, 400 * CYC)
        bus.kind = None
        writes = [(s, low) for kind, s, low in bus.log if kind == "w"]
        assert len(writes) == 4, bus.log
        lows = [low / CYC for _, low in writes]
        want = [6, 60, 6, 6]
        for got, w in zip(lows, want):
            assert abs(got - w) <= 0.5, f"write lows {lows} us, want {want}"
        starts = [s for s, _ in writes]
        periods = [(b - a) / CYC for a, b in zip(starts, starts[1:])]
        for p in periods:
            assert 70 <= p <= 80, f"slot periods {periods} us"
            assert p >= 60, "slot shorter than 60 us (AN126 minimum, from memory)"
        assert all(low / CYC < WRITE_1_MAX_US for (_, low), e in zip(writes, [1, 0, 1, 1]) if e)
        bus.log.clear()
        rx = await op(dut, link, bus, "r", labels["rd"], 80, read=True)
        reads = [low / CYC for kind, _, low in bus.log if kind == "r"]
        assert len(reads) == 1 and abs(reads[0] - 6) <= 0.5, f"read low {reads}"
        assert rx is not None
    finally:
        bus.stop = True


@ow_test
async def test_owire_read_sampled_before_the_slave_releases_a_zero(dut):
    """A slave that holds a 0 only until 15 us after the master's read slot starts (AN126 and DS18B20:
    a slave's read answer is valid to 15 us, and the master samples within that window; the 0 is
    released after it). The slave's byte is 0xA5 (zeros and ones). The master must read 0xA5: a
    master that samples after 15 us reads the 0 bits as 1."""
    slave = bm.OneWireSlave()
    link, labels, bus = await bus_up(dut, slave, hold_us=15)
    try:
        assert await reset_slot(dut, link, bus, labels)
        await write_byte(dut, link, bus, labels, 0xCC)  # skip ROM: the slave is selected
        got = await read_byte(dut, link, bus, labels)
        assert got == bm.OneWireSlave.SLAVE_BYTE, f"read {got:#04x}, slave sent {bm.OneWireSlave.SLAVE_BYTE:#04x}"
    finally:
        bus.stop = True


@ow_test
async def test_owire_presence_pulse_15us_after_release_lasting_60us(dut):
    """Datasheet extreme (DS18B20: the presence pulse starts 15 to 60 us after the release and lasts
    60 to 240 us): a pulse that starts 15 us after the release and lasts 60 us (15 to 75 us). The master
    samples presence at 60 to 75 us (programs/owire NOTES); the pulse must be seen."""
    link, labels, bus = await bus_up(dut, pres_delay_us=15, pres_low_us=60)
    try:
        assert await reset_slot(dut, link, bus, labels), "presence pulse 15 to 75 us after release not seen"
    finally:
        bus.stop = True


@ow_test
async def test_owire_presence_pulse_60us_after_release_lasting_240us(dut):
    """Datasheet extreme: a pulse that starts 60 us after the release and lasts 240 us (60 to 300 us).
    The master samples presence at 60 to 75 us, inside the pulse: it must be seen."""
    link, labels, bus = await bus_up(dut, pres_delay_us=60, pres_low_us=240)
    try:
        assert await reset_slot(dut, link, bus, labels), "presence pulse 60 to 300 us after release not seen"
    finally:
        bus.stop = True
