# SPDX-License-Identifier: Apache-2.0
#
# End-to-end SWD tests: the swd program (programs/swd) on SWCLK = pin 4 (uio[4]) and SWDIO = pin 5
# (uio[5]) of src/polyglot.v, against an ADIv5 serial-wire target (bus_models.SwdPhy). The target
# samples SWDIO on each SWCLK rising edge while the chip drives it, and drives SWDIO on each falling
# edge while the chip releases it (uio_oe 0). The target checks the chip's direction for every bit
# and records any mismatch in phy.errors. The target drives ext_uio[5] only at falling clk edges
# (ruling 14): 1 is the pull-up (released), 0 drives the bus low.
#
# The host side mirrors the program's phase sequence (its NOTES.md): line reset, the JTAG-to-SWD
# switch, a request (8 bits), the turnaround and ACK, then data and parity. The expected values come
# from the target model and the ADIv5 request and ACK encodings, not from the program or its host.py.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

import bus_models as bm
from prog_load import install
from proto_common import ExtBit, enable, force, pull_rx, push_tx, start  # noqa: F401
from test import GATES, GL_SUBSET  # noqa: F401

DPIDR = 0x2BA01477
OK, WAIT, FAULT = 1, 2, 4  # the ACK values the host reads (LSB first on the wire)


def check_phy(phy):
    """No protocol error and no clock where the chip and the target both drove SWDIO (the target
    holds its last bit through the turnaround clock: silicon does, see bus_models.SwdPhy)."""
    assert not phy.errors, phy.errors
    assert not phy.overlap, f"clocks with both sides driving SWDIO: {phy.overlap}"


def swd_test(fn):
    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=60_000_000,
        timeout_unit="ns",
    )(fn)


def _bit(sig, i):
    try:
        return (int(sig.value) >> i) & 1
    except ValueError:  # X before reset
        return 1


class SwdBus:
    """The target on the pins. Calls the phy at each SWCLK edge: on_rising(oe, bit) with the host's
    bit (the chip drives it), on_falling(oe) for the target's next bit (the chip releases it)."""

    def __init__(self, dut, phy):
        self.dut = dut
        self.phy = phy
        self.prev_clk = 0
        self.stop = False

    async def run(self):
        d = self.dut
        while not self.stop:
            await FallingEdge(d.clk)
            clk = _bit(d.uio_out, 4)
            oe = _bit(d.uio_oe, 5)
            if not self.prev_clk and clk:
                self.phy.on_rising(oe, _bit(d.uio_out, 5))
            if self.prev_clk and not clk:
                v = self.phy.on_falling(oe)
                drive = 0 if (oe == 0 and v == 0) else 1
                pad = ExtBit(d, "ext_uio", 5)
                if pad.value != drive:
                    pad.value = drive
            self.prev_clk = clk


async def rx_word(dut, link):
    for _ in range(400):
        v = await pull_rx(link, 0)
        if v is not None:
            return v
        await ClockCycles(dut.clk, 8)
    raise AssertionError("no RX word from the program")


async def phase_write(dut, link, n, value):
    """A host-driven phase of n bits (the SM is off while its words are pushed, as the host does)."""
    await enable(link, 0)
    await push_tx(link, 0, (n - 1) | (1 << 5))
    await push_tx(link, 0, value & (0xFFFFFFFF if n >= 32 else (1 << n) - 1))
    await enable(link, 1)
    await ClockCycles(dut.clk, 8 * n + 40)  # 8 clk cycles per SWCLK period (clkdiv 2)


async def phase_read(dut, link, n):
    """A target-driven phase of n bits; returns the bits, the first at bit 0."""
    await enable(link, 0)
    await push_tx(link, 0, n - 1)
    await enable(link, 1)
    await ClockCycles(dut.clk, 8 * n + 40)
    v = await rx_word(dut, link)
    return v if n >= 32 else (v >> (32 - n)) & ((1 << n) - 1)


async def line_reset(dut, link):
    await phase_write(dut, link, 32, 0xFFFFFFFF)
    await phase_write(dut, link, 26, 0x00FFFFFF)  # 56 ones and 2 zeros


async def jtag_to_swd(dut, link):
    await phase_write(dut, link, 16, bm.SWD_SWITCH_BITS)


def request_value(apndp, rnw, addr):
    return sum(b << i for i, b in enumerate(bm.swd_request_bits(apndp, rnw, addr)))


async def swd_read(dut, link, apndp, addr):
    """Returns (ack, data or None, parity bit or None) as the host reads them."""
    await phase_write(dut, link, 8, request_value(apndp, 1, addr))
    await phase_read(dut, link, 1)  # turnaround
    ack = await phase_read(dut, link, 3)
    if ack != OK:
        await phase_write(dut, link, 1, 0)  # the host turns the bus back, no data phase
        return ack, None, None
    data = await phase_read(dut, link, 32)
    par = await phase_read(dut, link, 1)
    await phase_write(dut, link, 1, 0)
    return ack, data, par


async def swd_write(dut, link, apndp, addr, value):
    """Returns the ACK. The data phase is sent whatever the ACK (the target ignores it unless OK)."""
    await phase_write(dut, link, 8, request_value(apndp, 0, addr))
    await phase_read(dut, link, 1)
    ack = await phase_read(dut, link, 3)
    await phase_write(dut, link, 1, 0)  # turnaround
    await phase_write(dut, link, 32, value)
    await phase_write(dut, link, 1, bm.swd_parity([(value >> i) & 1 for i in range(32)]))
    return ack


async def swd_write_nok(dut, link, apndp, addr, idle=8):
    """A write the host ends after a NOK ACK: the request, the ACK, the turnaround, then only idle
    clocks (SWDIO low). No data phase is sent (ADIv5: the data phase is sent after OK, or after
    FAULT/WAIT only when ORUNDETECT is set; this target has ORUNDETECT clear). Returns the ACK."""
    await phase_write(dut, link, 8, request_value(apndp, 0, addr))
    await phase_read(dut, link, 1)
    ack = await phase_read(dut, link, 3)
    await phase_write(dut, link, 1, 0)  # turnaround
    await phase_write(dut, link, idle, 0)  # idle clocks, low
    return ack


async def swd_up(dut, wait_acks=()):
    link = await start(dut)
    await install(link, 0, "swd")
    phy = bm.SwdPhy(wait_acks=list(wait_acks))
    bus = SwdBus(dut, phy)
    cocotb.start_soon(bus.run())
    await enable(link, 1)
    await ClockCycles(dut.clk, 100)
    return link, phy, bus


@swd_test
async def test_swd_line_reset_and_switch(dut):
    """Line reset (50 or more ones), the JTAG-to-SWD switch 0xE79E (LSB first), and a line reset
    again: the target switches to SWD, and the chip drives and releases SWDIO as the phases need."""
    link, phy, bus = await swd_up(dut)
    try:
        await line_reset(dut, link)
        await jtag_to_swd(dut, link)
        await line_reset(dut, link)
        ack, _, _ = await swd_read(dut, link, 0, 0)
        assert phy.switched, "the target did not see the JTAG-to-SWD switch"
        assert ack == OK, f"DPIDR read after the switch: ACK {ack}"
        check_phy(phy)
    finally:
        bus.stop = True


@swd_test
async def test_swd_dpidr_read_with_parity(dut):
    """Read DPIDR (APnDP 0, address 0): ACK OK, the 32-bit value 0x2BA01477, and the parity bit the
    chip reads back equals the parity of the value (even)."""
    link, phy, bus = await swd_up(dut)
    try:
        await line_reset(dut, link)
        await jtag_to_swd(dut, link)
        await line_reset(dut, link)
        ack, data, par = await swd_read(dut, link, 0, 0)
        assert ack == OK, f"ACK {ack}"
        assert data == DPIDR, f"DPIDR {data:08x}, want {DPIDR:08x}"
        assert par == bm.swd_parity([(DPIDR >> i) & 1 for i in range(32)]), f"parity {par}"
        assert phy.log[-1]["data"] == DPIDR and phy.errors == [], (phy.log, phy.errors)
    finally:
        bus.stop = True


@swd_test
async def test_swd_dp_write_then_read_back(dut):
    """Write CTRL/STAT (APnDP 0, address 4) with CSYSPWRUPREQ (bit 30), ACK OK and the data phase and
    parity the target checks. Reading it back returns the value written."""
    link, phy, bus = await swd_up(dut)
    try:
        await line_reset(dut, link)
        await jtag_to_swd(dut, link)
        await line_reset(dut, link)
        value = 0x50000000
        ack = await swd_write(dut, link, 0, 4, value)
        assert ack == OK, f"CTRL/STAT write: ACK {ack}"
        assert phy.ctrl == value, f"target CTRL/STAT {phy.ctrl:08x}"
        ack, data, _ = await swd_read(dut, link, 0, 4)
        assert ack == OK and data == value, f"CTRL/STAT read back {data:08x} (ACK {ack})"
        assert phy.log[-2]["parity_ok"] is True, phy.log[-2]
        check_phy(phy)
    finally:
        bus.stop = True


@swd_test
async def test_swd_wait_ack_has_no_data_phase(dut):
    """The target's first transaction answers WAIT. The host reads ACK 2 and no data phase (it turns
    the bus back); the next read is OK and returns DPIDR."""
    link, phy, bus = await swd_up(dut, wait_acks=["WAIT"])
    try:
        await line_reset(dut, link)
        await jtag_to_swd(dut, link)
        await line_reset(dut, link)
        ack, data, par = await swd_read(dut, link, 0, 0)
        assert ack == WAIT and data is None and par is None, f"WAIT read: ACK {ack}, data {data}"
        ack, data, _ = await swd_read(dut, link, 0, 0)
        assert ack == OK and data == DPIDR, f"retry: ACK {ack}, data {data}"
        check_phy(phy)
    finally:
        bus.stop = True


@swd_test
async def test_swd_fault_ack_and_write_not_stored(dut):
    """The target answers FAULT to the first transaction, a CTRL/STAT write. The host reads ACK 4 and
    sends no data phase (only idle clocks); the target stores nothing. The retry is OK and stores
    the value. check_phy asserts from the captured SWDIO bits that no data phase was sent after the
    FAULT: the first 1 after the turnaround starts a valid header."""
    link, phy, bus = await swd_up(dut, wait_acks=["FAULT"])
    try:
        await line_reset(dut, link)
        await jtag_to_swd(dut, link)
        await line_reset(dut, link)
        value = 0x50000000
        # the FAULT write: the value sent later would be 0x00000001 (its low bits cannot parse as a
        # header), but the host sends no data phase here, so the value never reaches the bus
        ack = await swd_write_nok(dut, link, 0, 4)
        assert ack == FAULT, f"FAULT write: ACK {ack}"
        assert phy.ctrl == 0, f"a FAULT write was stored: {phy.ctrl:08x}"
        ack = await swd_write(dut, link, 0, 4, value)
        assert ack == OK and phy.ctrl == value, f"retry: ACK {ack}, CTRL {phy.ctrl:08x}"
        check_phy(phy)
    finally:
        bus.stop = True
