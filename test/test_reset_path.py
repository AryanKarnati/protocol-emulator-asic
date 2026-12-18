# SPDX-License-Identifier: Apache-2.0
#
# The rst_n path on the Verilog (chip.md 10: "cocotb checks the rst_n path on the Verilog"), with
# expectations from the contract, not from the RTL:
#
#   chip.md 10: rst_n asserts asynchronously and is released through two flops (top.ml, the block 1
#   reset synchroniser). Every register of chip.md 8 takes its reset value; the host link is idle
#   with its synchronisers at the idle values (6.1); the IMEM is not reset.
#   chip.md 6 (H-RST): CS_N high while rst_n is low, and for 4 cycles after it rises. A frame in
#   progress when reset is released is still defined by 6.1 and 6.2, but its bits are not the
#   host's (6.6).
#   chip.md 6.1: before reset release every flop of the host link holds its idle value (SCK 0,
#   MOSI 0, CS_N 1), so the link sees CS_N low only after the release.
#   chip.md 9.2 and 8.1: PAD_OD and PAD_INV reset to 0. The pads are
#     uio_out[i] = PAD_OD[i] ? 0 : lvl[i],   uio_oe[i] = oe[i] & ~(PAD_OD[i] & lvl[i]),
#     lvl[i] = pins_out[i] ^ PAD_INV[i],     oe[i] = pins_oe[i] (pins 0 to 7),
#   so with PAD_OE, PAD_OUT, PAD_OD and PAD_INV nonzero the pads show the configured levels, and
#   with all of them at reset they show 0 (engine.md R0).
#
# Tests (each runs on src/polyglot.v; the coordinator runs the netlist plants on the same names):
#   test_rst_pads_reset_on_the_falling_cycle PAD_OD and PAD_INV (and PAD_OE, PAD_OUT) nonzero, a frame
#                                         in progress, rst_n pulsed low: every pad is at its reset
#                                         value in the cycle rst_n falls; registers read 0 after.
#   rst_release_sck_edge_at_1..4          rst_n released with CS_N low (reset_in_frame); eight SCK
#                                         pulses start 1, 2, 3 or 4 cycles after the release; then
#                                         CS_N high and a clean SCRATCH write/read must work.

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge, ReadOnly

from proto_common import A_PAD_INV, start
from test import A_PAD_OD, A_PAD_OE, A_PAD_OUT, A_SCRATCH, GATES, check

RST_HOLD = 6  # cycles rst_n stays low
# chip.md 9.2: the pads follow pins_out and pins_oe of the engines, not PAD_OUT or PAD_OE. With no
# program running pins_out = pins_oe = 0, so lvl[i] = PAD_INV[i] and oe[i] = PAD_INV[16 + i].
# PAD_INV = 0x0F_00F0: lvl = 0xF0 on pins 4 to 7 and oe = 1 on pins 0 to 3. PAD_OD = 0x0F:
#   uio_out = PAD_OD ? 0 : lvl = 0xF0 (pins 0 to 3 are open-drain, low)
#   uio_oe  = oe & ~(PAD_OD & lvl) = 0x0F (pins 0 to 3: oe 1 and lvl 0, so the pin is driven low)
PAD_CFG = {"OD": 0x0F, "INV": 0x0F_00F0}
CONFIGURED = {"uio_out": 0xF0, "uio_oe": 0x0F}
RESET_PADS = {"uio_out": 0, "uio_oe": 0, "uo_out": 0}


def rst_test(fn):
    return cocotb.test(skip=GATES, timeout_time=20_000_000, timeout_unit="ns")(fn)


async def read_pads(dut):
    """The pad outputs in the ReadOnly phase of the current time step."""
    await ReadOnly()
    return {
        "uio_out": int(dut.uio_out.value),
        "uio_oe": int(dut.uio_oe.value),
        "uo_out": int(dut.uo_out.value),
    }


def expect_pads(what, got, want):
    for k, v in want.items():
        assert got[k] == v, f"{what}: {k} = {got[k]:#04x}, want {v:#04x}"


@rst_test
async def test_rst_pads_reset_on_the_falling_cycle(dut):
    """PAD_OD and PAD_INV nonzero, a frame in progress, rst_n pulsed low.
    Every pad is at its reset value in the cycle rst_n falls, through the reset, and after release
    the four registers read 0 and the pads stay at 0."""
    link = await start(dut, sck_half=2, cs_high=4)
    await link.write(A_PAD_OD, PAD_CFG["OD"])
    await link.write(A_PAD_INV, PAD_CFG["INV"])
    await ClockCycles(dut.clk, 4)
    expect_pads("configured", await read_pads(dut), CONFIGURED)
    await FallingEdge(dut.clk)

    # a frame in progress: CS_N low, SCK idle low, three SCK pulses with MOSI 1
    dut.spi_mosi.value = 1
    dut.spi_cs_n.value = 0
    for _ in range(3):
        await FallingEdge(dut.clk)
        dut.spi_sck.value = 1
        await FallingEdge(dut.clk)
        dut.spi_sck.value = 0
    await FallingEdge(dut.clk)

    # rst_n falls in this cycle; the pads are checked in the same time step
    dut.rst_n.value = 0
    expect_pads("the cycle rst_n falls", await read_pads(dut), RESET_PADS)
    for k in range(RST_HOLD):
        await FallingEdge(dut.clk)
        expect_pads(f"reset held, cycle {k}", await read_pads(dut), RESET_PADS)

    # release: CS_N goes high with rst_n (H-RST keeps it high while low and after it rises)
    await FallingEdge(dut.clk)
    dut.spi_cs_n.value = 1
    dut.spi_mosi.value = 0
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 8)
    for name, addr in (("PAD_OD", A_PAD_OD), ("PAD_INV", A_PAD_INV), ("PAD_OE", A_PAD_OE),
                       ("PAD_OUT", A_PAD_OUT)):
        check(link, f"{name} after rst_n", await link.reg(addr), 0)
    expect_pads("pads after release", await read_pads(dut), RESET_PADS)
    print("rst: PAD_OD, PAD_INV, PAD_OE, PAD_OUT read 0 after release; pads at reset value on the "
          "cycle rst_n fell and while it was held")


async def _disturbed_release(dut, offset):
    """rst_n released with CS_N held low; eight SCK pulses begin `offset` cycles after the release,
    so the link sees edges at that offset from the release (chip.md 6.1: the link is idle until
    the two-flop release)."""
    dut.spi_cs_n.value = 0
    dut.spi_sck.value = 0
    dut.spi_mosi.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, RST_HOLD)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1  # release, cycle R
    for _ in range(offset - 1):  # idle cycles after R, SCK low
        await FallingEdge(dut.clk)
    for bit in range(8):
        await FallingEdge(dut.clk)
        dut.spi_mosi.value = (0xA5 >> (7 - bit)) & 1
        dut.spi_sck.value = 1
        await FallingEdge(dut.clk)
        dut.spi_sck.value = 0
    await FallingEdge(dut.clk)
    dut.spi_cs_n.value = 1
    dut.spi_mosi.value = 0


async def _rst_sync_case(dut, offset):
    link = await start(dut, sck_half=2, cs_high=4)
    # MISO (uo_out[7]) is 0 while rst_n is low (chip.md 6: the reset value of the link's output)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 0
    dut.spi_cs_n.value = 0
    await ClockCycles(dut.clk, 2)
    assert int(dut.uo_out.value) >> 7 == 0, "MISO is not 0 during reset"
    await _disturbed_release(dut, offset)
    await ClockCycles(dut.clk, 4)  # CS_N high for at least 4 cycles (H-RST)
    pattern = 0x1234_0000 | offset
    await link.write(A_SCRATCH, pattern)
    got = await link.reg(A_SCRATCH)
    check(link, f"clean SCRATCH round trip after an edge at +{offset}", got, pattern)


@rst_test
async def test_rst_release_sck_edge_at_1(dut):
    """rst_n released with CS_N low; the first of eight SCK pulses starts 1 cycle after the release.
    A clean SCRATCH write and read after the disturbed frame must give the written value, and MISO
    stays 0 through reset."""
    await _rst_sync_case(dut, 1)


@rst_test
async def test_rst_release_sck_edge_at_2(dut):
    """As test_rst_release_sck_edge_at_1, the first SCK pulse 2 cycles after the release."""
    await _rst_sync_case(dut, 2)


@rst_test
async def test_rst_release_sck_edge_at_3(dut):
    """As test_rst_release_sck_edge_at_1, the first SCK pulse 3 cycles after the release."""
    await _rst_sync_case(dut, 3)


@rst_test
async def test_rst_release_sck_edge_at_4(dut):
    """As test_rst_release_sck_edge_at_1, the first SCK pulse 4 cycles after the release."""
    await _rst_sync_case(dut, 4)
