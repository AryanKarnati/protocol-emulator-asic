"""programs/ps2: the PS/2 device link layer against an independent PC model (ps2_host_model.py).

The chip is stepped one cycle at a time. The pad_oe bits give what the device drives on the open-drain CLK and
DATA lines (a set bit pulls the line low); the PC model adds its own drive, and the wired-AND result is applied
to the chip's pads in the next cycle. Everything is judged at those true line levels, against Adam Chapweske's
"The PS/2 Mouse/Keyboard Protocol" (burtonsys.com/ps2_chapweske.htm):

- device to host: CLK high and low 30 to 50 us each, 10 to 16.7 kHz; DATA changes at least 5 us after CLK rises
  and 5 to 25 us before CLK falls (never while CLK is low); CLK high for at least 50 us before a frame; the ACK
  of a host command has DATA low while CLK is high;
- host inhibit (CLK low for 100 us or more) aborts the frame, which is sent again, whole, after the release;
  if the host also pulls DATA low (request to send) the command is received first;
- the host decides the answers: 0xFA to a command, 0xFE on a bad parity, 0xFA then 0xAA to 0xFF.

The host calls (dev.send, dev.service) cost 344 hidden cycles each; the timing tests make none in the middle
of a transmission, so every edge they judge is seen at its true cycle.
"""

import pytest

from progtest import host_module, make_chip, needs_pgsim
from ps2_host_model import CLK_BIT, DATA_BIT, US, Ps2Pc, byte_of, frame_of

PS2 = host_module("ps2")


def _stepper(t, pc):
    """run_clocks(cycles): steps the chip one cycle at a time between its pads and the PC model."""
    state = {"ext": None}

    def set_ext(clk, data):
        value = 0x3F | (clk << CLK_BIT) | (data << DATA_BIT)
        if value != state["ext"]:
            t.ext(0, value)
            state["ext"] = value

    set_ext(1, 1)

    def run_clocks(cycles):
        for _ in range(int(cycles)):
            t.run(1)
            _uo, _uio_out, uio_oe = t.pads()
            dev_clk = (uio_oe >> CLK_BIT) & 1
            dev_data = (uio_oe >> DATA_BIT) & 1
            pc.step(dev_clk, dev_data)
            # the line levels for the next cycle: the device's drive of this cycle with the host's of the next
            set_ext(0 if (dev_clk or pc.host_clk_low) else 1, 0 if (dev_data or pc.host_data_low) else 1)
    return run_clocks


class Session(object):
    def __init__(self, pc):
        self.pc = pc
        self.t, chip = make_chip(num_sms=3, imem_depth=64)
        self.run = _stepper(self.t, pc)
        self.dev = PS2.Ps2Device(chip, run_clocks=self.run)

    def until(self, cond, limit_us=20000, chunk=60):
        """Runs in chunks of `chunk` cycles until cond() holds. Fails if it takes more than limit_us."""
        for _ in range(int(limit_us * US / chunk)):
            if cond():
                return
            self.run(chunk)
        assert cond(), "condition not reached within %d us" % limit_us

    def close(self):
        self.t.close()


@pytest.fixture
def session():
    made = []

    def make(pc):
        s = Session(pc)
        made.append(s)
        return s
    yield make
    for s in made:
        s.close()


def _us(cycles):
    return cycles / float(US)


def _dev_edges(pc, lo=0, hi=None):
    """The CLK edges the device made (cycle, level) between cycles lo and hi."""
    return [(c, lvl) for c, lvl, who in pc.clk_edges if who == "dev" and c >= lo and (hi is None or c <= hi)]


def _check_frame_timing(pc, frame_start, frame_end):
    """Chapweske's device-to-host timing for the device's CLK and DATA between two cycles."""
    edges = _dev_edges(pc, frame_start - 1, frame_end + 1)
    assert len(edges) >= 20, edges
    # CLK high and low each 30 to 50 us; the high phase before the first falling edge is the idle time
    for (c0, l0), (c1, l1) in zip(edges[1:], edges[2:]):
        phase = _us(c1 - c0)
        assert 30.0 <= phase <= 50.0, ("CLK %s phase" % ("high" if l0 else "low"), phase)
    falls = [c for c, lvl in edges if lvl == 0]
    periods = [_us(b - a) for a, b in zip(falls, falls[1:])]
    assert all(1e3 / 16.7 <= p <= 1e3 / 10.0 for p in periods), periods  # 10 to 16.7 kHz
    # DATA changes made by the device, with the CLK level at the time
    rises = [c for c, lvl in edges if lvl == 1]
    for c, low, clk in pc.dev_data_changes:
        if not (frame_start <= c <= frame_end):
            continue
        assert clk == 1, "DATA changed while CLK is low at %.1f us" % _us(c)
        prev_rise = max([r for r in rises if r <= c], default=None)
        next_fall = min(f for f in falls if f > c)
        if prev_rise is not None and (c - prev_rise) < 40 * US:
            assert _us(c - prev_rise) >= 5.0, ("DATA change after CLK rise", _us(c - prev_rise))
        assert 5.0 <= _us(next_fall - c) <= 25.0, ("DATA change before CLK fall", _us(next_fall - c))


@needs_pgsim
def test_idle_and_host_inhibit_without_data_send_no_clock(session):
    pc = Ps2Pc(idle_inhibit_at_us=100, idle_inhibit_us=100)  # CLK low for 100 us, nothing queued
    s = session(pc)
    s.run(300 * US)
    s.run(300 * US)
    assert _dev_edges(pc) == []
    assert pc.frames == []


@needs_pgsim
@pytest.mark.parametrize("byte", [0x1C, 0xF0, 0x7F, 0x00])
def test_frame_is_valid_and_meets_chapweske_timing(session, byte):
    pc = Ps2Pc()
    s = session(pc)
    s.dev.send(byte)
    s.until(lambda: len(pc.frames) == 1)
    s.run(120 * US)
    assert pc.frames[0][1] == frame_of(byte)  # start, 8 data bits LSB first, odd parity, stop
    assert pc.bytes_read() == [byte]
    start = pc.dev_data_changes[0][0]
    _check_frame_timing(pc, start, pc.frames[0][0] + 80 * US)
    assert len(_dev_edges(pc)) == 22  # 11 clocks, nothing more


@needs_pgsim
def test_two_frames_back_to_back_have_50us_of_clk_high_between_them(session):
    pc = Ps2Pc()
    s = session(pc)
    s.dev.send(0x1C)
    s.dev.send(0xF0)
    s.until(lambda: len(pc.frames) == 2, limit_us=5000)
    assert pc.bytes_read() == [0x1C, 0xF0]
    # the frame's last rising edge to the next frame's first falling edge
    edges = _dev_edges(pc)
    rises = [c for c, lvl in edges if lvl == 1]
    falls = [c for c, lvl in edges if lvl == 0]
    gap = _us(falls[11] - rises[10])
    assert gap >= 50.0, gap


@needs_pgsim
@pytest.mark.parametrize("cmd,expect", [
    (0xED, [0xFA]),
    (0xF3, [0xFA]),
    (0xEE, [0xEE]),
    (0xF2, [0xFA, 0xAB, 0x83]),
    (0xFF, [0xFA, 0xAA]),
])
def test_command_while_idle_is_received_acked_and_answered_by_the_host(session, cmd, expect):
    """Chapweske, host to device: CLK low 100 us, DATA low, CLK released; the device clocks in the 8 data bits,
    the parity and the stop bit, then ACKs (DATA low). 0xFF: the keyboard answers 0xFA, then 0xAA (self test)."""
    pc = Ps2Pc(cmd=cmd, rts_at_us=300)
    s = session(pc)
    s.until(lambda: pc.cmd_done_cycle is not None)
    assert pc.cmd_falls == 11  # 10 clocks of the command, then the ACK clock
    assert pc.ack_data_low == 0  # the device pulled DATA low for the 11th clock
    got = s.dev.service()
    assert got == (cmd, True, True)  # the raw bits arrive, the host checks them
    s.until(lambda: len(pc.frames) == len(expect), limit_us=8000)
    assert pc.bytes_read() == expect


@needs_pgsim
def test_ack_has_data_low_while_clk_is_high_and_clock_timing_during_receive(session):
    pc = Ps2Pc(cmd=0xED, rts_at_us=200)
    s = session(pc)
    s.until(lambda: pc.cmd_done_cycle is not None)
    edges = _dev_edges(pc)
    assert len(edges) == 22
    falls = [c for c, lvl in edges if lvl == 0]
    # the device's DATA drive (the ACK): goes low while CLK is high, 5 to 25 us before the 11th falling edge
    acks = [(c, clk) for c, low, clk in pc.dev_data_changes if low == 1]
    assert len(acks) == 1 and acks[0][1] == 1, acks
    assert 5.0 <= _us(falls[10] - acks[0][0]) <= 25.0
    # both clock phases of every clock are 30 to 50 us; the period gives 10 to 16.7 kHz
    for (c0, l0), (c1, l1) in zip(edges[1:], edges[2:]):
        assert 30.0 <= _us(c1 - c0) <= 50.0, (l0, _us(c1 - c0))
    # DATA and CLK are released together at the end of the ACK clock
    assert pc.dev_data_changes[-1][1] == 0 and pc.dev_data_changes[-1][0] - edges[-1][0] <= 2 * 5 * US


@needs_pgsim
def test_bad_parity_command_gets_0xfe(session):
    pc = Ps2Pc(cmd=0xED, cmd_bad_parity=True, rts_at_us=200)
    s = session(pc)
    s.until(lambda: pc.cmd_done_cycle is not None)
    cmd = s.dev.service()
    assert cmd[0] == 0xED and cmd[1] is False  # the raw bits show the wrong parity
    s.until(lambda: len(pc.frames) == 1, limit_us=4000)
    assert pc.bytes_read() == [0xFE]  # resend


@needs_pgsim
@pytest.mark.parametrize("k", [0, 1, 2, 5, 8, 9, 10])
def test_inhibit_at_bit_position_aborts_and_retransmits_the_same_frame(session, k):
    """The host holds CLK low for 120 us after the k-th rising edge of the frame (k = 0: at the start bit). The device
    stops clocking, releases DATA, and after the release sends the whole frame again, 50 us or more later."""
    pc = Ps2Pc(inhibit_after_rise=k, inhibit_delay_us=8, inhibit_us=120)
    s = session(pc)
    s.dev.send(0x2B)
    s.until(lambda: len(pc.frames) == 1, limit_us=6000)
    s.run(300 * US)
    assert len(pc.partials) == 1 and len(pc.partials[0]) == k  # the aborted frame had k clocks
    assert pc.bytes_read() == [0x2B]  # exactly one complete frame, equal to the one queued
    release = pc.host_release_cycles[0]
    inhibit_start = release - 120 * US
    assert _dev_edges(pc, inhibit_start + 1, release) == []  # no device clock while inhibited
    first_fall_after = min(c for c, lvl in _dev_edges(pc, release) if lvl == 0)
    assert _us(first_fall_after - release) >= 50.0
    assert not [1 for c, low, clk in pc.dev_data_changes if inhibit_start + 2 * 5 * US < c < release and low]


@needs_pgsim
@pytest.mark.parametrize("k", [3, 9])
def test_inhibit_then_request_to_send_receives_the_command_first(session, k):
    """S4: the host inhibits a scancode, then holds DATA low (request to send) and releases CLK. The device receives the
    command first; only then does it send the scancode again, followed by the host's answer."""
    pc = Ps2Pc(cmd=0xED, inhibit_after_rise=k, inhibit_us=140, rts_after_inhibit=True)
    s = session(pc)
    s.dev.send(0x2B)
    s.until(lambda: pc.cmd_done_cycle is not None, limit_us=8000)
    assert pc.frames == []  # no complete frame before the command was received
    assert len(pc.partials) == 1 and len(pc.partials[0]) == k
    assert pc.ack_data_low == 0
    assert s.dev.service() == (0xED, True, True)  # queues the host's 0xFA behind the pending scancode
    s.until(lambda: len(pc.frames) == 2, limit_us=8000)
    assert pc.bytes_read() == [0x2B, 0xFA]  # the aborted frame first, then the answer
    ack_release = pc.cmd_done_cycle
    assert _us(pc.frames[0][0] - ack_release) >= 50.0  # CLK high for 50 us before the frame


@needs_pgsim
def test_scancode_queued_while_a_command_arrives_is_sent_after_the_command(session):
    pc = Ps2Pc(cmd=0xF3, rts_at_us=100, rts_hold_us=300)  # CLK low from 100 to 400 us, then the command
    s = session(pc)
    s.run(150 * US)
    assert pc.host_clk_low
    s.dev.send(0x1C)  # queued while the host holds CLK low
    s.until(lambda: pc.cmd_done_cycle is not None, limit_us=8000)
    assert pc.frames == []
    assert s.dev.service() == (0xF3, True, True)
    s.until(lambda: len(pc.frames) == 2, limit_us=8000)
    assert pc.bytes_read() == [0x1C, 0xFA]
    assert pc.frames[0][0] > pc.cmd_done_cycle


def test_host_helper_answers():
    """The host helper's decisions, without the chip (Chapweske's command set)."""
    dev = PS2.Ps2Device.__new__(PS2.Ps2Device)
    dev.last_sent = 0x1C
    dev.expect_argument = False
    assert dev.replies_for((0xFF, True, True)) == [0xFA, 0xAA]
    assert dev.replies_for((0xED, False, True)) == [0xFE]
    assert dev.replies_for((0xED, True, True)) == [0xFA]
    assert dev.expect_argument is True
    assert dev.replies_for((0x07, True, True)) == [0xFA]  # the argument is acknowledged too
    assert dev.replies_for((0xFE, True, True)) == [0x1C]
    assert dev.replies_for((0xEE, True, True)) == [0xEE]
    assert PS2.frame_bits(0x1C) == frame_of(0x1C)
    assert byte_of(PS2.frame_bits(0xA5)) == 0xA5
    # the TX word is the inverse of the frame bits, so it is never 0
    assert [(PS2.frame_word(0x1C) >> i) & 1 for i in range(11)] == [1 - b for b in frame_of(0x1C)]
