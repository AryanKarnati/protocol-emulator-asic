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

import importlib.util
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

import bus_models as bm
from host_bridge import LinkTransport, run_on_host  # puts sw/host on sys.path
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
        self.trace = []  # (oe, bit) at each SWCLK rising edge: the chip's SWDIO drive and its level
        self.rise_cycle = []  # the clk cycle of each rising edge (index as trace)
        self.fall_cycle = []  # the clk cycle of each falling edge (for the high time)
        self.oe_samples = []  # (cycle, oe) at each falling clk edge: SWDIO's drive between edges
        self.cycle = 0

    async def run(self):
        d = self.dut
        while not self.stop:
            await FallingEdge(d.clk)
            self.cycle += 1
            clk = _bit(d.uio_out, 4)
            oe = _bit(d.uio_oe, 5)
            self.oe_samples.append((self.cycle, oe))
            if not self.prev_clk and clk:
                self.rise_cycle.append(self.cycle)
                self.trace.append((oe, _bit(d.uio_out, 5)))
                self.phy.on_rising(oe, _bit(d.uio_out, 5))
            if self.prev_clk and not clk:
                self.fall_cycle.append(self.cycle)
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


SWD_HOST = Path(__file__).resolve().parent.parent / "programs" / "swd" / "host.py"
LINE_RESET = [1] * 32 + [1] * 24 + [0, 0]  # the host's line reset: 32 ones, then 24 ones and 2 zeros
SWITCH = [(bm.SWD_SWITCH_BITS >> i) & 1 for i in range(16)]  # JTAG-to-SWD, LSB first


def _load_swd_host():
    """programs/swd/host.py, the product's host library, loaded as a module (under its own name: 'host'
    is the PS/2 host module)."""
    spec = importlib.util.spec_from_file_location("swd_host_program", SWD_HOST)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def _host_swd(transport, script):
    """Runs in the bridge thread on the real host library (Swd; run_clocks is a no-op, so each register
    read in the library is a frame, which advances the simulation). script: ("switch",) the line
    resets and the switch, ("read", apndp, addr), ("write", apndp, addr, value)."""
    import polyglot as pg

    swdh = _load_swd_host()
    swd = swdh.Swd(pg.Chip(transport), run_clocks=lambda cycles: None)
    out = []
    for step in script:
        if step[0] == "switch":
            swd.line_reset()
            swd.jtag_to_swd()
            swd.line_reset()
        elif step[0] == "read":
            out.append(swd.read(step[1], step[2]))
        else:
            out.append(swd.write(step[1], step[2], step[3]))
    return out


def _request(apndp, rnw, addr):
    """The 8 request bits, start to park (ADIv5), as the host sends them."""
    return bm.swd_request_bits(apndp, rnw, addr)


def _data(value):
    """A data phase the host sends: 32 bits LSB first, then the even parity bit."""
    bits = [(value >> i) & 1 for i in range(32)]
    return ("data", bits + [bm.swd_parity(bits)])


def _expect(segments):
    """Segments are bit lists, ("hdr", bits) for a request header, or ("data", bits) for a host write's
    data phase (32 bits and parity). Returns the bits, the index of the last bit of each header, and the
    index of the last bit of each data phase."""
    bits, header_ends, data_ends = [], [], []
    for seg in segments:
        if isinstance(seg, tuple) and seg[0] == "hdr":
            bits += seg[1]
            header_ends.append(len(bits) - 1)
        elif isinstance(seg, tuple) and seg[0] == "data":
            bits += seg[1]
            data_ends.append(len(bits) - 1)
        else:
            bits += seg
    return bits, header_ends, data_ends


async def swd_host_up(dut, wait_acks=()):
    link = await start(dut)
    phy = bm.SwdPhy(wait_acks=list(wait_acks))
    bus = SwdBus(dut, phy)
    cocotb.start_soon(bus.run())
    await ClockCycles(dut.clk, 100)
    return link, phy, bus


def host_clkdiv():
    """The clock divider the host library requests by default (the rate the pins must show)."""
    import inspect
    return inspect.signature(_load_swd_host().Swd.__init__).parameters["clkdiv"].default


def check_clock(bus, clkdiv):
    """SWCLK on the pins against the host library's rate: one SWCLK period is 4 ticks of clkdiv cycles
    (NOTES: low 2 ticks, high 2 ticks), so 4 x clkdiv cycles between rising edges and 2 x clkdiv
    cycles high. Checked for every rising edge of the whole transfer (reads and writes alike): a period
    is either exactly that (an in-phase bit, whose high time must be 2 x clkdiv) or a gap between
    phases, which NOTES puts at 9 ticks or more after the rising edge, so at least twice the period;
    nothing in between (a bit clocked at 5 ticks is neither), and at least 80 percent of the periods
    are in-phase. Returns the number of in-phase periods."""
    per, high = 4 * clkdiv, 2 * clkdiv
    rise, fall = bus.rise_cycle, bus.fall_cycle
    inphase = 0
    for i in range(len(rise) - 1):
        period = rise[i + 1] - rise[i]
        if period == per:
            f = next((c for c in fall if rise[i] < c < rise[i + 1]), None)
            assert f is not None, f"no falling edge in period {i}"
            assert f - rise[i] == high, f"SWCLK high {f - rise[i]} cycles, want {high} (edge {i})"
            inphase += 1
        else:
            assert period >= 2 * per, (f"SWCLK period {period} cycles at edge {i}: want {per} (4 ticks, clkdiv "
                                       f"{clkdiv}) in a phase, or a gap of at least {2 * per}")
    total = len(rise) - 1
    assert total > 0 and inphase >= 0.8 * total, f"only {inphase} of {total} SWCLK periods are in-phase"
    return inphase


def check_wire(bus, want_bits, header_ends, data_ends=()):
    """The host's driven bits, from the first SWCLK edge, are exactly want_bits (no data phase after a
    NOK, no extra clock), and after each request header the next SWCLK edge is the turnaround with
    SWDIO released (chip oe 0), before the target's ACK."""
    host = [(i, b) for i, (oe, b) in enumerate(bus.trace) if oe == 1]
    got = [b for _, b in host]
    if got != want_bits:
        first = next((k for k, (a, b) in enumerate(zip(got, want_bits)) if a != b), min(len(got), len(want_bits)))
        raise AssertionError(f"host bits differ: {len(got)} driven, {len(want_bits)} expected; first "
                             f"difference at bit {first}")
    for k in header_ends:
        ti = host[k][0]  # the trace index of the header's last bit
        assert ti + 1 < len(bus.trace) and bus.trace[ti + 1][0] == 0, \
            f"SWDIO not released for the turnaround after the header ending at host bit {k}"
    for k in data_ends:
        # after a write's parity bit the chip releases SWDIO (the program's turnaround) before the next
        # SWCLK rising edge: some falling-edge sample in that gap must show oe 0
        ti = host[k][0]
        lo = bus.rise_cycle[ti]
        hi = bus.rise_cycle[ti + 1] if ti + 1 < len(bus.rise_cycle) else float("inf")
        gap = [oe for c, oe in bus.oe_samples if lo < c < hi]
        assert 0 in gap, f"SWDIO still driven after the write data's parity (host bit {k}); gap samples {gap}"


@swd_test
async def test_swd_wait_ack_has_no_data_phase(dut):
    """The target answers WAIT to the first read (ORUNDETECT clear). The library (Swd.read) does one
    turnaround and stops: the wire then carries the retry's request and nothing else. The retry is OK
    and returns DPIDR. From the pins: the host's driven bits from the first clock are the line resets,
    the switch, the read request, then the retry's request, exactly (no 33-bit data phase), and each
    request's turnaround is released."""
    link, phy, bus = await swd_host_up(dut, wait_acks=["WAIT"])
    try:
        res = await run_on_host(_host_swd, LinkTransport(link),
                                [("switch",), ("read", 0, 0), ("read", 0, 0)])
        assert res[0] == (WAIT, None), f"WAIT read: {res[0]}"
        assert res[1] == (OK, DPIDR), f"retry: {res[1]}"
        rd = _request(0, 1, 0)
        want, ends, dends = _expect([LINE_RESET, SWITCH, LINE_RESET, ("hdr", rd), ("hdr", rd)])
        check_wire(bus, want, ends, dends)
        check_phy(phy)
    finally:
        bus.stop = True


@swd_test
async def test_swd_fault_ack_and_write_not_stored(dut):
    """The target answers FAULT to the first transaction, a CTRL/STAT write. The library (Swd.write)
    reads the ACK and sends no data phase. A read-back through the library after the FAULT write gives
    0 (nothing stored); the retry is OK, and its read-back gives the value. From the pins: the host's
    bits are the resets, the switch, the FAULT write's request, the read's request, the retry's request,
    the retry's 33-bit data phase, and the final read's request. The FAULT write carries no data."""
    link, phy, bus = await swd_host_up(dut, wait_acks=["FAULT"])
    try:
        value = 0x50000000
        res = await run_on_host(_host_swd, LinkTransport(link),
                                [("switch",), ("write", 0, 4, value), ("read", 0, 4),
                                 ("write", 0, 4, value), ("read", 0, 4)])
        assert res[0] == FAULT, f"FAULT write: ACK {res[0]}"
        assert res[1] == (OK, 0), f"read after FAULT: {res[1]} (a FAULT write must store nothing)"
        assert res[2] == OK, f"retry: ACK {res[2]}"
        assert res[3] == (OK, value), f"read after the retry: {res[3]}"
        assert phy.ctrl == value, f"target CTRL/STAT {phy.ctrl:08x}"
        wr, rd = _request(0, 0, 4), _request(0, 1, 4)
        want, ends, dends = _expect([LINE_RESET, SWITCH, LINE_RESET, ("hdr", wr), ("hdr", rd), ("hdr", wr),
                              _data(value), ("hdr", rd)])
        check_wire(bus, want, ends, dends)
        check_phy(phy)
    finally:
        bus.stop = True


@swd_test
async def test_swd_dp_write_then_read_back(dut):
    """Write CTRL/STAT (APnDP 0, address 4) with CSYSPWRUPREQ (bit 30), ACK OK, then read it back, both
    through the library. From the pins: the write's request is followed by a released turnaround, then
    the data phase and parity; the read's request is followed by a released turnaround before the
    target drives its ACK. The target checks parity and stores the value."""
    link, phy, bus = await swd_host_up(dut)
    try:
        value = 0x50000000
        res = await run_on_host(_host_swd, LinkTransport(link),
                                [("switch",), ("write", 0, 4, value), ("read", 0, 4)])
        assert res[0] == OK, f"CTRL/STAT write: ACK {res[0]}"
        assert phy.ctrl == value, f"target CTRL/STAT {phy.ctrl:08x}"
        assert res[1] == (OK, value), f"CTRL/STAT read back {res[1]}"
        wr, rd = _request(0, 0, 4), _request(0, 1, 4)
        want, ends, dends = _expect([LINE_RESET, SWITCH, LINE_RESET, ("hdr", wr), _data(value), ("hdr", rd)])
        check_wire(bus, want, ends, dends)
        n = check_clock(bus, host_clkdiv())
        dut._log.info(f"SWCLK checked on {n} in-phase periods (write and read)")
        check_phy(phy)
    finally:
        bus.stop = True
