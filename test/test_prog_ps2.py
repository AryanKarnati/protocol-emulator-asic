# SPDX-License-Identifier: Apache-2.0
#
# End-to-end PS/2 tests: the ps2 link layer (programs/ps2, CLK = pin 6 = uio[6], DATA = pin 7 =
# uio[7], open drain) on src/polyglot.v, against a PC model on the far end (ext_uio pulls).
#
# The rules are Adam Chapweske's "The PS/2 Mouse/Keyboard Protocol" (burtonsys.com/ps2_chapweske.htm):
# the device generates the clock, 10 to 16.7 kHz; DATA changes at least 5 us after the CLK rise and
# at least 5 us (at most 25 us) before the CLK fall; the host changes DATA only while CLK is low; the
# host inhibits by holding CLK low for at least 100 us, then requests to send by pulling DATA low and
# releasing CLK; the device acknowledges a host byte with DATA low during one more clock pulse; a
# host frame with bad parity gets an invalid-command answer. The keyboard command replies (0xFF
# self test then 0xAA, 0xEE echo, 0xFE resend) are the standard keyboard command set, not on that
# page; they are stated here as the expected values.
#
# The expected values here come from the spec above. programs/ps2/host.py is used only for the TX
# word packing (frame_word) and the RX word layout (decode_command), i.e. the host API.
#
# Each PC-side line change happens at a falling clk edge (ruling 14). The PC model reads the line
# every clk cycle: a line is low when the chip drives it (uio_oe, uio_out) or the PC holds it low.

import sys
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge

_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(_ROOT / "programs" / "ps2"))
sys.path.insert(0, str(_ROOT / "sw" / "host"))
import host as ps2h  # noqa: E402  (the host API: frame_word, decode_command, Ps2Device)
from host_bridge import LinkTransport, run_on_host  # noqa: E402  (puts sw/host on sys.path)

from prog_load import install  # noqa: E402
from proto_common import ExtBit, enable, push_tx, pull_rx, start  # noqa: E402
from test import GATES, GL_SUBSET  # noqa: F401

CYC_PS = 16666  # one clk cycle at 60 MHz, in ps
US = 1_000_000  # ps per us
CYC_US = CYC_PS / US
CLK_BIT, DATA_BIT = 6, 7
CLKDIV = 300  # the shipped clkdiv (tick = 5 us); the program's CLKDIV is 0x012C0000


def ps2_test(fn):
    """A test of this module. Under GATES=yes only the name in test.GL_SUBSET runs."""
    return cocotb.test(
        skip=GATES and fn.__name__ not in GL_SUBSET,
        timeout_time=200_000_000,
        timeout_unit="ns",
    )(fn)


def _bit(sig, i):
    try:
        return (int(sig.value) >> i) & 1
    except ValueError:
        return 1


def odd_parity(b):
    return 0 if bin(b & 0xFF).count("1") % 2 else 1


def host_bits(b, parity=None):
    """The 10 bits a PC sends after the request to send (the start bit is the request itself): 8 data
    bits LSB first, odd parity, stop 1. parity overrides the parity bit (for the bad-parity test)."""
    p = odd_parity(b) if parity is None else parity
    return [(b >> k) & 1 for k in range(8)] + [p, 1]


class Bus:
    """The two lines and the PC model's sampling. samples: (cycle, clk, data) per clk cycle."""

    def __init__(self, dut):
        self.dut = dut
        self.samples = []
        self.n = 0
        self.stop = False
        self.clk_pc = ExtBit(dut, "ext_uio", CLK_BIT)
        self.data_pc = ExtBit(dut, "ext_uio", DATA_BIT)

    def level(self, bit):
        chip_low = _bit(self.dut.uio_oe, bit) and not _bit(self.dut.uio_out, bit)
        pc = self.clk_pc if bit == CLK_BIT else self.data_pc
        return 0 if (chip_low or pc.value == 0) else 1

    def pc_clk(self, v):
        self.clk_pc.value = v

    def pc_data(self, v):
        self.data_pc.value = v

    async def sample(self):
        while not self.stop:
            await FallingEdge(self.dut.clk)
            self.n += 1
            chip_clk = _bit(self.dut.uio_oe, CLK_BIT) and not _bit(self.dut.uio_out, CLK_BIT)
            self.samples.append((self.n, self.level(CLK_BIT), self.level(DATA_BIT), chip_clk))

    async def wait_line(self, bit, level, limit=400_000):
        k = 0
        while self.level(bit) != level:
            await FallingEdge(self.dut.clk)
            k += 1
            if k > limit:
                raise AssertionError(f"line {bit} never reached {level}")


async def ps2_up(dut):
    link = await start(dut)
    await install(link, 0, "ps2", clkdiv=CLKDIV)
    bus = Bus(dut)
    bus.pc_clk(1)  # the PC releases both lines
    bus.pc_data(1)
    cocotb.start_soon(bus.sample())
    await enable(link, 1)
    await ClockCycles(dut.clk, 200)
    return link, bus


RTS_LOW_CYC = 6000  # 100 us at 60 MHz: the PC's inhibit (CLK held low) before a request to send
HOST_FALLS = 11  # a host-to-device frame after its request: 8 data bits, parity, stop, and the device's ACK clock
# (the start bit is the request itself, DATA low while CLK is released, and is not clocked; measured on
# the wire: 11 CLK falls from each request's release to the ACK's rising edge, see round2 logs)


class FrameScan:
    """Device-to-host bits from the samples after t_from, split by direction. The device generates
    CLK in both directions, so every CLK fall is a bit slot. A host request to send is CLK held low for
    at least 100 us, then released with DATA low; the 11 falls after that release are the host's frame
    (8 data bits, parity, stop, and the device's ACK), not device bits. Other falls are the
    device's bits, grouped into 11-bit frames (start 0, 8 data LSB first, odd parity, stop 1).
    Incremental: each update reads only the samples it has not seen."""

    def __init__(self, t_from):
        self.t_from = t_from
        self.k = 0  # samples consumed
        self.prev = None
        self.low_run = 0  # CLK low samples in a row
        self.host_left = 0  # falls still to be skipped as a host frame
        self.bits, self.edges = [], []
        self.i = 0  # first device bit not yet tried as a frame start
        self.out = []  # (byte, falling-edge index) of each good frame
        self.host_frames = []  # (release sample, falls skipped) of each host frame seen

    def update(self, samples):
        for n, clk, data, chip_clk in samples[self.k:]:
            if n <= self.t_from:
                self.prev = clk
                continue
            if clk == 0:
                self.low_run += 1  # length of the current CLK-low phase
            elif self.prev == 0:  # CLK released: the phase just ended
                if self.low_run >= RTS_LOW_CYC and data == 0:
                    self.host_left = HOST_FALLS  # a request to send
                    self.host_frames.append((n, HOST_FALLS))
                self.low_run = 0
            if self.prev == 1 and clk == 0:  # a CLK fall: one bit slot
                if self.host_left > 0:
                    self.host_left -= 1
                elif chip_clk:
                    self.bits.append(data)
                    self.edges.append(n)
            self.prev = clk
        self.k = len(samples)
        while self.i + 11 <= len(self.bits):
            byte, par_ok, st_ok, sp_ok = decode_frame(self.bits[self.i:self.i + 11])
            if par_ok and st_ok and sp_ok:
                self.out.append((byte, self.edges[self.i]))
                self.i += 11
            else:
                self.i += 1
        return self.out


def device_frames(samples, t_from):
    """Device-to-host bits after t_from (direction split, see FrameScan): the bit values in order and the
    (cycle, next-fall) index of each bit."""
    scan = FrameScan(t_from)
    scan.update(samples)
    return scan.bits, scan.edges


def decode_frame(bits):
    """(byte, parity_ok, start_ok, stop_ok) of 11 device bits."""
    start, data, par, stop = bits[0], bits[1:9], bits[9], bits[10]
    byte = sum(b << k for k, b in enumerate(data))
    return byte, par == odd_parity(byte), start == 0, stop == 1


def find_frames(samples, t_from):
    """Every 11-bit window of device bits after t_from that decodes as a good frame, with its
    falling-edge index. The device's frames are sent back to back, so the window is scanned."""
    scan = FrameScan(t_from)
    return list(scan.update(samples))


def check_windows(samples, t0, t1):
    """Chapweske device-to-host timing on the captured lines between cycles t0 and t1: the clock
    period (fall to fall) in 60 to 100 us, and every DATA change at least 5 us after the CLK rise and
    at least 5 us before the next CLK fall (and at most 25 us before it). Returns the violations and
    the measured ranges."""
    periods, bad = [], []
    rises, falls, changes = [], [], []
    prev_clk, prev_data = None, None
    for n, clk, data, _ in samples:
        if n < t0 or n > t1:
            prev_clk, prev_data = clk, data
            continue
        if prev_clk == 0 and clk == 1:
            rises.append(n)
        if prev_clk == 1 and clk == 0:
            falls.append(n)
        if prev_data is not None and data != prev_data and clk == 1:
            changes.append((n, data))
        prev_clk, prev_data = clk, data
    for a, b in zip(falls, falls[1:]):
        if (b - a) * CYC_US <= 100:  # longer gaps are the idle high between frames, not a period
            periods.append((b - a) * CYC_US)
    setup, hold, after_rise = [], [], []
    for t, _ in changes:
        r = max([x for x in rises if x <= t], default=None)
        f = min([x for x in falls if x > t], default=None)
        if r is not None and (t - r) * CYC_US <= 50:  # inside a frame (idle changes are not in the window)
            after_rise.append((t - r) * CYC_US)
            if (t - r) * CYC_US < 5:
                bad.append(f"DATA change {(t - r) * CYC_US:.1f} us after CLK rise (need 5)")
        if f is not None and (f - t) * CYC_US <= 50:
            hold.append((f - t) * CYC_US)
            if (f - t) * CYC_US < 5 or (f - t) * CYC_US > 25:
                bad.append(f"DATA change {(f - t) * CYC_US:.1f} us before CLK fall (need 5 to 25)")
    for p in periods:
        if not (60 <= p <= 100):
            bad.append(f"clock period {p:.1f} us (need 60 to 100)")
    rng = lambda xs: (round(min(xs), 2), round(max(xs), 2)) if xs else None  # noqa: E731
    stats = {"period_us": rng(periods), "after_rise_us": rng(after_rise), "before_fall_us": rng(hold)}
    return bad, stats


async def wait_cycles(dut, n):
    await ClockCycles(dut.clk, n)


async def pc_inhibit(dut, bus, us=120):
    """The PC inhibits: CLK held low for at least 100 us."""
    bus.pc_clk(0)
    await ClockCycles(dut.clk, int(us * US / CYC_PS))
    bus.pc_clk(1)


async def pc_request_to_send(dut, bus, byte, parity=None):
    """The PC's request to send and the 10 bits after it. The start bit is the DATA pull (the request),
    then the device clocks and the PC changes DATA only while CLK is low. The 11th clock is the
    device's ACK (DATA low while CLK high). Returns the device's ACK level sampled in that pulse."""
    await pc_inhibit(dut, bus, 120)
    bus.pc_data(0)  # the request to send: DATA low
    bus.pc_clk(1)  # release CLK: the device starts clocking
    bits = host_bits(byte, parity)
    await bus.wait_line(CLK_BIT, 1)
    for b in bits:
        await bus.wait_line(CLK_BIT, 0)  # the device's clock falls: change DATA now
        bus.pc_data(1 if b else 0)
        await bus.wait_line(CLK_BIT, 1)
    # the ACK: the device pulls DATA low in the high phase before the 11th falling edge (NOTES: 10 us
    # before it, CLK high; Chapweske: DATA low while CLK is high). Read at that falling edge.
    await bus.wait_line(CLK_BIT, 0)  # the 11th clock pulse's falling edge: DATA is read here
    ack = bus.level(DATA_BIT)
    bus.pc_data(1)  # release DATA in its low phase
    await bus.wait_line(CLK_BIT, 1)
    return ack


async def chip_command(dut, link, bus, byte, parity=None):
    """The PC sends a command; returns the ACK level and the command the chip received (byte,
    parity_ok, stop_ok) from the RX word (host API decode_command)."""
    ack = await pc_request_to_send(dut, bus, byte, parity)
    for _ in range(4000):
        v = await pull_rx(link, 0)
        if v is not None:
            return ack, ps2h.decode_command(v & 0xFFFFFFFF)
        await ClockCycles(dut.clk, 50)
    raise AssertionError("no command word from the link layer")


async def device_send(dut, link, byte):
    await push_tx(link, 0, ps2h.frame_word(byte))


async def wait_device_frames(dut, bus, want, t_from, limit_us=20_000):
    """Waits until the device has sent `want` good frames after t_from. Returns them. Each poll
    reads only the new samples (FrameScan), and the wait ends at limit_us of simulated time."""
    scan = FrameScan(t_from)
    got = []
    waited = 0
    while len(got) < want:
        await ClockCycles(dut.clk, 600)
        waited += 600 * CYC_PS / US
        got = list(scan.update(bus.samples))
        if len(got) >= want:
            break
        if waited > limit_us:
            raise AssertionError(f"device sent {len(got)} frames of {want}: {got}")
    return got


@ps2_test
async def test_ps2_device_frames_timing_and_parity(dut):
    """The device sends four bytes back to back. Each is an 11-bit frame with odd parity and stop 1.
    The clock period is 60 to 100 us, and every DATA change is 5 us or more after the CLK rise and
    5 to 25 us before the CLK fall (Chapweske). The timing is checked on the captured lines."""
    link, bus = await ps2_up(dut)
    try:
        t0 = bus.n
        bytes_out = [0x1C, 0xF0, 0xAA, 0x00]
        for b in bytes_out:
            await device_send(dut, link, b)
        got = await wait_device_frames(dut, bus, len(bytes_out), t0)
        assert [g[0] for g in got[:4]] == bytes_out, f"frames {[hex(g[0]) for g in got]}"
        t1 = got[len(bytes_out) - 1][1] + 300
        bad, stats = check_windows(bus.samples, t0, t1)
        dut._log.info(f"PS/2 device timing (us): {stats}")
        assert not bad, bad[:6]
    finally:
        bus.stop = True


async def wait_device_falls(dut, bus, n, t_from, limit_us=5_000):
    """Waits until the device has made n clock falls after t_from (its own falls only)."""
    waited = 0
    while True:
        _, edges = device_frames(bus.samples, t_from)
        if len(edges) >= n:
            return edges
        await ClockCycles(dut.clk, 60)
        waited += 60 * CYC_PS / US
        if waited > limit_us:
            raise AssertionError(f"device made {len(edges)} clock falls, want {n}")


@ps2_test
async def test_ps2_inhibit_during_frame_aborts_and_retransmits(dut):
    """The PC inhibits (CLK low for 150 us) after the device has made 3 clock falls of a 0x5A frame,
    before the 11th clock. Chapweske: the device must not clock while the host holds CLK low, and
    an interrupted frame is aborted and sent again in full. Asserted from the pads:
    (a) no device clock fall (chip-driven CLK going low) during the inhibit;
    (b) the device stops within 100 us of CLK being held low (the inhibit minimum), so no CLK
        transition from the device after that point;
    (c) no complete frame between the start and the release, and after the release the byte is sent
        again from its start bit: the first bit of the frame falls after the release, and the
        frame is 0x5A with good parity and stop."""
    link, bus = await ps2_up(dut)
    try:
        t0 = bus.n
        await device_send(dut, link, 0x5A)
        before = await wait_device_falls(dut, bus, 3, t0)
        assert len(before) == 3, before
        t_inh = bus.n
        await pc_inhibit(dut, bus, 150)
        t_rel = bus.n
        # (a) and (b): chip-driven CLK transitions in the inhibit
        rows = [r for r in bus.samples if t_inh <= r[0] <= t_rel]
        starts_low = [b[0] for a, b in zip(rows, rows[1:]) if (not a[3]) and b[3]]  # chip starts driving CLK low
        assert starts_low == [], f"device drove CLK low during the inhibit at cycles {starts_low[:6]}"
        late_tr = [a[0] for a, b in zip(rows, rows[1:]) if a[3] != b[3] and a[0] > t_inh + 100 * US / CYC_PS]
        assert late_tr == [], f"device still clocking 100 us into the inhibit at cycles {late_tr[:6]}"
        # (c) the interrupted frame is not completed; the release resends it from its start bit
        mid = find_frames(bus.samples, t0)
        assert not any(m[0] == 0x5A and m[1] < t_rel for m in mid), f"frame completed before the release: {mid}"
        got = await wait_device_frames(dut, bus, 1, t_rel)
        byte, start_edge = got[0]
        assert byte == 0x5A, f"after the release: frame {byte:#x}, want 0x5a"
        assert start_edge > t_rel, f"frame started at {start_edge}, before the release at {t_rel}"
        dut._log.info(f"PS/2 inhibit: 3 falls, inhibit {t_inh}..{t_rel}, frame 0x5A from start edge {start_edge}")
    finally:
        bus.stop = True


@ps2_test
async def test_ps2_host_command_request_to_send_and_ack(dut):
    """The PC inhibits, requests to send 0xF4 (enable scanning), and the device acknowledges: the
    chip receives the byte with parity and stop good, and the 11th clock carries the device's ACK
    (DATA low while CLK is high)."""
    link, bus = await ps2_up(dut)
    try:
        ack, (byte, par_ok, stop_ok) = await chip_command(dut, link, bus, 0xF4)
        assert byte == 0xF4 and par_ok and stop_ok, f"chip received {byte:#x} parity {par_ok} stop {stop_ok}"
        assert ack == 0, f"no device ACK (DATA high in the 11th clock): {ack}"
    finally:
        bus.stop = True


def _serve_one(dev, polls=3000):
    """Answer one PC command with the keyboard's own reply logic (host.py replies_for, then send)."""
    for _ in range(polls):
        cmd = dev.poll_command()
        if cmd is not None:
            for b in dev.replies_for(cmd):
                dev.send(b)
            return cmd
    raise AssertionError(f"no command from the PC after {polls} polls")


def _host_ps2(transport, script):
    """Runs in the bridge thread on the real host library: programs/ps2/host.py's Ps2Device (the
    program loaded and configured by it). script: ("send", byte) queues a device byte, ("serve",)
    answers one PC command. Returns the (byte, parity_ok, stop_ok) of each served command."""
    import polyglot as pg

    chip = pg.Chip(transport)
    dev = ps2h.Ps2Device(chip, run_clocks=lambda cycles: None)
    out = []
    for step in script:
        if step[0] == "send":
            dev.send(step[1])
        else:
            out.append(_serve_one(dev))
    return out


async def ps2_host_up(dut):
    """The link and the PC's lines and sampling, without the test-side program install: the keyboard
    program is loaded by the host library."""
    link = await start(dut)
    bus = Bus(dut)
    bus.pc_clk(1)
    bus.pc_data(1)
    cocotb.start_soon(bus.sample())
    await ClockCycles(dut.clk, 200)
    return link, bus


@ps2_test
async def test_ps2_replies_to_reset_echo_and_resend(dut):
    """The keyboard's replies come from programs/ps2/host.py (Ps2Device.replies_for, run through the
    bridge on the real host library). Spec (standard keyboard command set, as in Chapweske's list of
    host commands): 0xFF is answered 0xFA then 0xAA (self test passed); 0xEE is echoed (0xEE); 0xFE is
    answered by resending the last byte the device sent (0xEE here, the echo before it). The PC sends each command after
    the previous reply is on the wire; the device's 0x1C is sent first, before any command."""
    link, bus = await ps2_host_up(dut)
    try:
        t0 = bus.n
        task = cocotb.start_soon(run_on_host(_host_ps2, LinkTransport(link),
                                             [("send", 0x1C), ("serve",), ("serve",), ("serve",)]))
        got = await wait_device_frames(dut, bus, 1, t0)  # the queued 0x1C
        assert got[0][0] == 0x1C, f"first device byte {got[0][0]:#x}"
        ack = await pc_request_to_send(dut, bus, 0xFF)
        assert ack == 0, f"0xFF: no device ACK ({ack})"
        got = await wait_device_frames(dut, bus, 3, t0)
        assert [g[0] for g in got[1:3]] == [0xFA, 0xAA], f"0xFF replies {[hex(g[0]) for g in got]}"
        ack = await pc_request_to_send(dut, bus, 0xEE)
        assert ack == 0, f"0xEE: no device ACK ({ack})"
        got = await wait_device_frames(dut, bus, 4, t0)
        assert got[3][0] == 0xEE, f"0xEE echo {got[3][0]:#x}"
        ack = await pc_request_to_send(dut, bus, 0xFE)
        assert ack == 0, f"0xFE: no device ACK ({ack})"
        got = await wait_device_frames(dut, bus, 5, t0)
        dut._log.info(f"PS/2 device frames: {[hex(g[0]) for g in got]}")
        assert got[4][0] == 0xEE, f"0xFE resend {got[4][0]:#x}, want 0xee (the last byte the device sent)"
        served = await task
        assert served == [(0xFF, True, True), (0xEE, True, True), (0xFE, True, True)], served
    finally:
        bus.stop = True


@ps2_test
async def test_ps2_bad_parity_host_frame_gets_resend(dut):
    """A host frame with the wrong parity bit (odd parity of 0xF4 is 0; the frame carries 1). Spec
    (Chapweske): the keyboard answers an invalid command with 0xFE (resend). The good parity is
    computed here from the spec (odd parity), not from the host library; the reply is the library's
    replies_for, run on the bridge, and the chip's RX word shows the parity as bad."""
    link, bus = await ps2_host_up(dut)
    try:
        t0 = bus.n
        task = cocotb.start_soon(run_on_host(_host_ps2, LinkTransport(link), [("serve",)]))
        good = odd_parity(0xF4)
        ack = await pc_request_to_send(dut, bus, 0xF4, parity=1 - good)
        assert ack == 0, f"bad-parity frame: no device ACK ({ack})"
        got = await wait_device_frames(dut, bus, 1, t0)
        assert got[0][0] == 0xFE, f"bad-parity answer {got[0][0]:#x}, want 0xfe"
        served = await task
        assert served == [(0xF4, False, True)], f"served {served}, want (0xf4, parity bad, stop good)"
    finally:
        bus.stop = True
