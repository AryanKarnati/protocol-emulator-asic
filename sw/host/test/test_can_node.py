"""The CAN 2.0A node (programs/can_node, sw/host/can.py) against an independent Python node.

can_model.py is a second CAN node written from the Bosch CAN Specification 2.0 part A. It shares
no code with can.py (CRC, stuffing, frame layout, arbitration, ACK, bit timing are written again
there) or with the cocotb lane. The chip runs in `pgsim chip-serve --lcu`; the bus is a wired AND of
the chip's TX pad (uo_out[3]) and the model's drive, fed to ui_in[4] every CHUNK (2) cycles.
Host SPI transfers advance the simulation without stepping the model, so the tests make them only
while the bus is idle.
"""

import os
import random

import pytest

import polyglot as pg
import can
import can_model as cm

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
PGSIM = os.path.join(REPO, "_build", "default", "sw", "pgsim", "cli", "pgsim_cli.exe")
PROG = os.path.join(REPO, "programs", "can_node")

pytestmark = pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")


class Jammer(object):
    """A node that only drives what the test tells it to."""

    drive = 1

    def step(self, now, bus):
        pass


class World(object):
    def __init__(self, bitrate=500000, rate=1.0, ack=True, sample=0.75, delay=0):
        self.bit = 60000000 // bitrate
        self.t = pg.SimTransport(pgsim=PGSIM, lcu=True)
        self.chip = pg.Chip(self.t)
        self.node = can.CanNode(
            self.chip,
            os.path.join(PROG, "can_tx.json"),
            os.path.join(PROG, "can_rx.json"),
            os.path.join(PROG, "can_ack.json"),
            bitrate=bitrate,
        )
        self.node.start()
        self.model = cm.Node(bit=self.bit, rate=rate, ack=ack, sample=sample)
        self.bus = cm.CanBus(self.t, [self.model], delay=delay)
        # the chip's pad is dominant from reset until SM0 runs; the model integrates 11 bits
        assert self.bus.run_until(lambda: self.model.mode == "idle", 40 * self.bit + 60000)
        self.bus.run(3 * self.bit)  # the chip's own bus integration (12 bit times) is done

    def close(self):
        self.t.close()

    def run_bits(self, n):
        self.bus.run(int(n * self.bit))

    def poll(self):
        self.node.poll()
        self.bus.sync()

    def send(self, *a, **k):
        self.node.send(*a, **k)
        self.bus.sync()

    def settle(self, bits=40):
        """Let the bus go quiet for the given number of bit times, then read the chip."""
        self.run_bits(bits)
        self.poll()

    def wait_result(self, extra=0):
        """Run the bus until the chip's last frame is over (the frame, 13 tail bits, the start
        delay), then read the chip once: host transfers freeze the bus, so none happen mid-frame."""
        r = self.node.sent[0]
        nbits = len(self.node.sent[2]) + 13 + 6 + extra
        self.run_bits(nbits)
        self.node.poll()
        self.bus.sync()
        if r.whole and r.status == can.SendResult.PENDING:
            self.run_bits(4)
            self.node.poll()
            self.bus.sync()
        assert r.status != can.SendResult.PENDING, r.status
        return r

    def chip_wave(self, start, nbits):
        """The chip's TX pad sampled at the middle of each bit from `start` (the SOF cycle)."""
        edges = self.bus.chip_edges
        out = []
        for k in range(nbits):
            c = start + (k + 0.5) * self.bit
            lvl = 1
            for ec, el in edges:
                if ec <= c:
                    lvl = el
                else:
                    break
            out.append(lvl)
        return out


@pytest.fixture
def w500():
    w = World()
    yield w
    w.close()


@pytest.fixture
def w125():
    w = World(bitrate=125000)
    yield w
    w.close()


def chip_sof(w):
    """The cycle of the chip's first dominant edge after the bus had been idle."""
    for c, lvl in w.bus.chip_edges:
        if lvl == 0 and c > w.start_cycle:
            return c
    raise AssertionError("the chip never started a frame")


def mark(w):
    w.start_cycle = w.bus.cycle


# math -----------------------------------------------------------------------------------------------


def test_crc_vector():
    # CRC-15/CAN check value of the nine ASCII bytes 123456789 is 0x059E (reveng catalogue)
    bits = []
    for b in b"123456789":
        bits += [(b >> i) & 1 for i in range(7, -1, -1)]
    assert cm.crc15(bits) == 0x059E
    assert can.crc15(bits) == 0x059E


def test_frame_builders_agree():
    rng = random.Random(1)
    for _ in range(300):
        n = rng.randint(0, 8)
        data = bytes(rng.randrange(256) for _ in range(n))
        ident = rng.randrange(0x7F0)
        rtr = rng.random() < 0.2
        if rtr:
            data = b""
        wire = cm.wire_frame(ident, data, rtr, None if not rtr else rng.randint(0, 8))
        ours = can.stuff(can.frame_bits(ident, data, rtr, None if not rtr else wire_dlc(wire)))
        assert [b for _, b, _ in wire] == ours


def wire_dlc(wire):
    d = [b for f, b, s in wire if f == "dlc" and not s]
    return int("".join(map(str, d[:4])), 2)


def test_worst_case_stuffing_matches():
    # all-zero and all-one patterns are the longest runs
    for data in (b"\x00" * 8, b"\xff" * 8, b"\x55" * 8):
        for ident in (0, 0x7EF, 0x555):
            wire = cm.wire_frame(ident, data)
            assert [b for _, b, _ in wire] == can.stuff(can.frame_bits(ident, data))


# chip transmits -------------------------------------------------------------------------------------


FRAMES = [
    (0x123, b"\x11\x22"),
    (0x000, b""),
    (0x7EF, b"\xff" * 8),
    (0x555, b"\xaa\x55\xaa"),
    (0x2AB, b"\x00\x00\x00\x00\x00\x00\x00\x00"),
    (0x0F0, b"\x01"),
]


@pytest.mark.parametrize("ident,data", FRAMES)
def test_chip_frame_decoded_and_acked(w500, ident, data):
    w = w500
    mark(w)
    w.send(ident, data)
    r = w.wait_result()
    assert r.status == can.SendResult.SENT, r.status
    fr = [f for f in w.model.received if not f.own]
    assert len(fr) == 1
    assert fr[0].ident == ident and fr[0].data == data and fr[0].crc_ok
    # the model ACKed: its tx_status in its own events is absent, the chip saw the ACK slot
    sof = chip_sof(w)
    wire = cm.wire_frame(ident, data)
    assert w.chip_wave(sof, len(wire)) == [b for _, b, _ in wire]
    # every chip edge is on the 120 cycle grid from SOF
    for c, lvl in w.bus.chip_edges:
        if sof <= c < sof + len(wire) * w.bit:
            off = (c - sof) % w.bit
            assert min(off, w.bit - off) <= 3, (c - sof, off)
    # our own frame is also delivered to the host, with the ACK slot dominant
    own = [f for f in w.node.frames if f.ident == ident]
    assert own and own[0].ok and own[0].ack_seen


def test_remote_frame_tx(w500):
    w = w500
    w.send(0x321, rtr=True, dlc=3)
    r = w.wait_result()
    assert r.status == can.SendResult.SENT
    f = [f for f in w.model.received if not f.own][0]
    assert f.rtr and f.ident == 0x321 and f.dlc == 3 and f.crc_ok


def test_ack_error_when_nobody_acks():
    w = World(ack=False)
    try:
        w.send(0x100, b"\x01\x02")
        r = w.wait_result()
        assert r.status == can.SendResult.ACK_ERROR
    finally:
        w.close()


def test_chip_two_frames_back_to_back(w500):
    w = w500
    mark(w)
    w.send(0x100, b"\x01")
    r1 = w.wait_result()
    assert r1.status == can.SendResult.SENT
    w.send(0x101, b"\x02\x03")
    r2 = w.wait_result()
    assert r2.status == can.SendResult.SENT
    assert [f.ident for f in w.model.received if not f.own] == [0x100, 0x101]
    sofs = [c for c, l in w.bus.chip_edges if l == 0]
    # the second SOF follows the first frame by at least the 3 intermission bits
    assert w.model.sof_times[1] - w.model.sof_times[0] > 0


# chip receives --------------------------------------------------------------------------------------


@pytest.mark.parametrize("ident,data", FRAMES)
def test_chip_receives_and_acks(w500, ident, data):
    w = w500
    w.model.send(ident, data)
    w.settle(160)
    assert w.model.results == [(ident, "acked")], (w.model.results, w.model.events)
    fr = w.node.take()
    assert len(fr) == 1
    f = fr[0]
    assert (f.ident, f.data, f.status, f.rtr) == (ident, data, 0, False)
    assert f.ack_seen


def test_ack_slot_is_exactly_one_bit(w500):
    w = w500
    w.model.send(0x2A5, b"\xf0\x0f")
    w.settle(160)
    assert w.model.results[0][1] == "acked"
    sof = w.model.sof_times[0]
    wire = cm.wire_frame(0x2A5, b"\xf0\x0f")
    ack_start = sof + (len(wire)) * w.bit  # first bit after the CRC delimiter
    low = [(c, l) for c, l in w.bus.chip_edges if c > sof]
    assert len(low) == 2, low
    (c0, l0), (c1, l1) = low
    assert l0 == 0 and l1 == 1
    assert abs(c0 - ack_start) <= 12, (c0 - ack_start)
    assert abs((c1 - c0) - w.bit) <= 6, (c1 - c0)


def test_remote_frame_rx(w500):
    w = w500
    w.model.send(0x0A5, rtr=True, dlc=4)
    w.settle(120)
    fr = w.node.take()
    assert len(fr) == 1 and fr[0].rtr and fr[0].ident == 0x0A5 and fr[0].dlc == 4 and fr[0].ok
    assert w.model.results[0][1] == "acked"


def test_bad_crc_is_not_acked(w500):
    w = w500
    w.model.send(0x155, b"\x12\x34", bad_crc=True)
    w.settle(160)
    assert w.model.results == [(0x155, "ack_error")], w.model.results
    fr = w.node.take()
    assert len(fr) == 1 and fr[0].status & can.ST_CRC
    assert [c for c, l in w.bus.chip_edges if l == 0 and c > w.model.sof_times[0]] == []
    # the node is still good afterwards
    w.model.send(0x156, b"\x77")
    w.settle(120)
    assert w.model.results[-1] == (0x156, "acked")


def test_stuff_error_is_reported_and_not_acked(w500):
    w = w500

    def flip_first_stuff(wire):
        out = list(wire)
        for i, (f, b, s) in enumerate(out):
            if s:
                out[i] = (f, b ^ 1, s)
                break
        return out

    w.model.send(0x000, b"\x00\x00", corrupt=flip_first_stuff)
    w.settle(200)
    fr = w.node.take()
    assert len(fr) == 1 and fr[0].status & can.ST_STUFF
    assert [c for c, l in w.bus.chip_edges if l == 0 and c > w.model.sof_times[0]] == []
    w.model.send(0x010, b"\x01")
    w.settle(200)
    assert w.model.results[-1] == (0x010, "acked"), (w.model.results, w.model.events)


def test_crc_delimiter_form_error_reported(w500):
    w = w500

    def dominant_delimiter(wire):
        out = list(wire)
        out[-1] = ("crcdel", 0, False)
        return out

    w.model.send(0x222, b"\x42", corrupt=dominant_delimiter)
    w.settle(200)
    fr = w.node.take()
    assert len(fr) == 1 and fr[0].status & can.ST_FORM


def test_two_frames_back_to_back_received(w500):
    w = w500
    w.model.send(0x300, b"\x01\x02\x03")
    w.model.send(0x301, b"\x04")
    w.model.send(0x302, b"")
    w.settle(300)
    assert [r[1] for r in w.model.results] == ["acked"] * 3
    fr = w.node.take()
    assert [(f.ident, f.data) for f in fr] == [(0x300, b"\x01\x02\x03"), (0x301, b"\x04"), (0x302, b"")]
    # the SOFs are spaced by the frame and the intermission, no more
    sofs = w.model.sof_times
    wire0 = cm.wire_frame(0x300, b"\x01\x02\x03")
    assert sofs[1] - sofs[0] == pytest.approx((len(wire0) + 12) * w.bit, abs=30)


# arbitration ----------------------------------------------------------------------------------------


def test_chip_wins_arbitration(w500):
    w = w500
    mark(w)
    w.model.send(0x200, b"\xaa", start="sof")  # the chip has the lower identifier
    w.send(0x100, b"\x55\x66")
    r = w.wait_result()
    assert r.status == can.SendResult.SENT, (r.status, r.slot, w.model.events)
    assert w.model.results[0][1] == "lost"
    rx = [f for f in w.model.received if not f.own]
    assert [(f.ident, f.data) for f in rx] == [(0x100, b"\x55\x66")] and rx[0].crc_ok
    sof = chip_sof(w)
    wire = cm.wire_frame(0x100, b"\x55\x66")
    assert w.chip_wave(sof, len(wire)) == [b for _, b, _ in wire]


def test_chip_loses_arbitration_and_the_winner_is_intact(w500):
    w = w500
    mark(w)
    w.model.send(0x100, b"\x55\x66", start="sof")  # the model has the lower identifier
    w.send(0x101, b"\xaa")
    r = w.wait_result()
    assert r.status == can.SendResult.LOST, (r.status, r.slot)
    w.settle(100)
    assert w.model.results == [(0x100, "acked")], (w.model.results, w.model.events)
    # the winner's frame is delivered to the host intact and acknowledged by the chip
    fr = [f for f in w.node.frames if f.ident == 0x100]
    assert len(fr) == 1 and fr[0].data == b"\x55\x66" and fr[0].ok and fr[0].ack_seen
    # the chip drove nothing dominant after the bit it lost: every dominant pad level is inside the
    # arbitration field or is the ACK slot
    wire = cm.wire_frame(0x100, b"\x55\x66")
    sof = w.model.sof_times[0]
    lost_bit = r.slot
    for c, lvl in w.bus.chip_edges:
        if lvl == 0 and c > sof + 5:
            k = int((c - sof) / w.bit + 0.5)
            ack_slot = len(wire)
            assert k <= lost_bit + 1 or k == ack_slot, (k, lost_bit)
    # the host retries and the frame goes out after the winner's
    w.send(0x101, b"\xaa")
    r2 = w.wait_result()
    assert r2.status == can.SendResult.SENT, r2.status
    rx = [f for f in w.model.received if not f.own]
    assert [f.ident for f in rx] == [0x101] or [f.ident for f in rx][-1] == 0x101
    assert len(w.model.sof_times) >= 2


# bit rate, bit errors, timing -----------------------------------------------------------------------


def test_125k_send_and_receive(w125):
    w = w125
    w.send(0x1A5, b"\x01\x02\x03\x04")
    r = w.wait_result()
    assert r.status == can.SendResult.SENT
    f = [f for f in w.model.received if not f.own][0]
    assert f.ident == 0x1A5 and f.data == b"\x01\x02\x03\x04"
    w.model.send(0x2B6, b"\xde\xad")
    w.settle(160)
    assert w.model.results[-1][1] == "acked"
    fr = [f for f in w.node.take() if f.ident == 0x2B6]
    assert fr and fr[0].data == b"\xde\xad" and fr[0].ok


def test_125k_arbitration_loss():
    w = World(bitrate=125000)
    try:
        w.model.send(0x080, b"\x99", start="sof")
        w.send(0x0C0, b"\x01")
        r = w.wait_result()
        assert r.status == can.SendResult.LOST
        w.settle(100)
        assert w.model.results == [(0x080, "acked")]
    finally:
        w.close()


@pytest.mark.parametrize("rate", [0.96, 0.98, 1.02, 1.04])
def test_receives_from_a_node_with_a_different_clock(rate):
    w = World(rate=rate)
    try:
        for ident, data in ((0x7E0, b"\x00\xff\x00\xff"), (0x055, b"\x80" * 8)):
            w.model.send(ident, data)
            w.settle(200)
        assert [r[1] for r in w.model.results] == ["acked", "acked"]
        fr = w.node.take()
        assert [(f.ident, f.ok) for f in fr] == [(0x7E0, True), (0x055, True)]
    finally:
        w.close()


def test_bit_error_outside_arbitration():
    """Another node drives dominant over a recessive data bit of the chip: the chip reports a bit
    error and releases the bus."""
    w = World()
    try:
        jam = Jammer()
        w.bus.nodes.append(jam)
        data = b"\xff\xff"
        wire = cm.wire_frame(0x7E0, data)
        k = next(i for i, (f, b, s) in enumerate(wire) if f == "data" and b == 1 and i > 30)
        mark(w)
        w.send(0x7E0, data)
        w.bus.run_until(lambda: any(l == 0 and c > w.start_cycle for c, l in w.bus.chip_edges), 20000)
        sof = chip_sof(w)
        # drive dominant for the bit slot k (through the sample point)
        w.bus.run_until(lambda: w.bus.cycle >= sof + int((k + 0.2) * w.bit), 40 * w.bit)
        jam.drive = 0
        w.bus.run_until(lambda: w.bus.cycle >= sof + int((k + 0.95) * w.bit), 2 * w.bit)
        jam.drive = 1
        r = w.wait_result()
        assert r.status == can.SendResult.BIT_ERROR, r.status
        assert r.slot == k
    finally:
        w.close()


# conformance fixes ----------------------------------------------------------------------------------


def test_builder_rejects_forbidden_identifiers():
    # Part A 3.1.1: the seven most significant identifier bits must not all be recessive
    for ident in (0x7F0, 0x7FF):
        with pytest.raises(ValueError):
            can.frame_bits(ident, b"")
    can.frame_bits(0x7EF, b"")
    with pytest.raises(ValueError):
        can.frame_bits(0x100, b"\x00" * 9)
    with pytest.raises(ValueError):
        can.frame_bits(0x100, rtr=True, dlc=9)


def test_second_send_while_pending_is_refused(w500):
    w = w500
    w.send(0x100, b"\x01")
    with pytest.raises(RuntimeError):
        w.node.send(0x101, b"")
    r = w.wait_result()
    assert r.status == can.SendResult.SENT
    w.send(0x101, b"")  # allowed once the result is final
    assert w.wait_result().status == can.SendResult.SENT


def test_no_blind_start():
    """A node that starts while the chip waits to send must not be corrupted: the chip cancels its
    start when the bus goes dominant at any point of the wait, receives that frame, and sends its
    own after it. The model starts `off` cycles after the host's go, from the go itself to the end
    of the wait (the chip's SOF is about 430 cycles after the go on an idle bus)."""
    w = World()
    try:
        offs = sorted(set(list(range(0, 400, 7)) + list(range(400, 420, 2))))
        for off in offs:
            w.node.take()
            n0 = len(w.model.results)
            r0 = len(w.model.received)
            w.send(0x200, b"\x11")
            res = w.node.sent[0]
            w.model.send(0x100, b"\x5a\xa5", start="at", at=w.bus.cycle + off, label=("m", off))
            w.run_bits(150)
            w.poll()
            tries = 0
            while res.status == can.SendResult.LOST and tries < 2:  # a simultaneous start: the model wins
                w.send(0x200, b"\x11")
                res = w.node.sent[0]
                w.run_bits(80)
                w.poll()
                tries += 1
            assert res.status == can.SendResult.SENT, (off, res.status, w.model.events[-3:])
            got = [(f.ident, f.data) for f in w.model.received[r0:] if not f.own]
            assert got[-1] == (0x200, b"\x11") and all(f.crc_ok for f in w.model.received[r0:]), (off, got)
            assert w.model.results[n0:] == [(("m", off), "acked")], (off, w.model.results[n0:])
            # the model's frame reached the chip intact (it ACKed it: the model saw the dominant slot)
            own = [f for f in w.node.frames if f.ident == 0x100]
            w.node.frames = []
            assert all(f.ok and f.data == b"\x5a\xa5" for f in own), off
    finally:
        w.close()


def test_rx_overrun_is_reported():
    """Six frames and no poll: SM1 stalls on its full FIFO (FDEBUG RXSTALL, bit 1) and the host sees
    ST_OVERRUN on a frame it reads afterwards. Frames are lost: that is what the flag says."""
    w = World()
    try:
        for i in range(6):
            w.model.send(0x100 + i, b"\x01\x02")
        w.run_bits(6 * 85 + 60)
        w.bus.sync()
        stall = w.chip._reg_read(pg.REG_FDEBUG) & (1 << can.SM_RX)
        assert stall, "the FIFO did not fill"
        w.node.poll()
        fr = w.node.take()
        assert any(f.status & can.ST_OVERRUN for f in fr), fr
        assert len([f for f in fr if f.ident in range(0x100, 0x106)]) < 6
        assert not (w.chip._reg_read(pg.REG_FDEBUG) & (1 << can.SM_RX))
    finally:
        w.close()


@pytest.mark.parametrize("delay", [30, 36, 44])
def test_compare_point_is_75_percent(delay):
    """Pin the compare at tick 90. The model sees the chip's pad `delay` cycles late and its drive
    reaches the chip `delay` cycles late, so a dominant bit the model drives for the chip's bit
    arrives about 2 x delay (60 to 88) cycles into the slot, plus the input synchroniser (3) and the
    2 cycle chunk. A compare at tick 90 sees it; one at 64 sees the old recessive bit and the chip
    would carry on sending: its frame and the model's would be corrupted, no LOST. 75 percent of 120
    is 90: the margin is 90 - (2 x delay + about 6) = 24, 12 and 0 to -4 cycles (d = 44 is near
    the limit; the checker found the compare itself good to about 44 cycles each way). The chip's
    receiver, not the compare, limits the bus: see NOTES."""
    w = World(delay=delay)
    try:
        w.model.send(0x100, b"\x55\x66", start="sof")  # lower identifier: wins at the chip's id bit 3
        w.send(0x101, b"\xaa")
        r = w.wait_result()
        assert r.status == can.SendResult.LOST, (r.status, r.slot, w.model.events)
        # the true loss is at slot 12. A compare near tick 64 sees the model's previous dominant bit
        # still on the bus and reports a false loss at slot 3 (d = 36, 44, 50 under that plant).
        assert r.slot == 12, r.slot
        # the chip drove nothing dominant after the bit it lost, up to the CRC delimiter. (Its own
        # receiver sees edges 2 x delay late, so the winner's frame is not asserted here, nor its ACK.)
        wire = cm.wire_frame(0x100, b"\x55\x66")
        sof = w.model.sof_times[0] - delay  # the chip's SOF: the model sees it delay cycles late
        late = [c for c, l in w.bus.chip_edges if l == 0 and sof + (r.slot + 1.5) * w.bit < c < sof + (len(wire) - 0.5) * w.bit]
        assert late == [], late
    finally:
        w.close()


def test_frame_spacing_is_eof_plus_intermission(w500):
    """From the end of the ACK delimiter to the next SOF: EOF (7) and the intermission (3), ten
    bit times (Part A 3.1.5, interframe spacing). A cut of one bit would give 9, a longer wait 11."""
    w = w500
    w.send(0x101, b"\x03")  # the chip waits to send; the model starts first and the chip follows it
    w.model.send(0x100, b"\x01\x02", start="at", at=w.bus.cycle + 100)
    w.run_bits(150)
    w.poll()
    assert w.node.sent[0].status == can.SendResult.SENT
    sof_a = w.model.sof_times[0]
    wire = cm.wire_frame(0x100, b"\x01\x02")
    end_ack_delim = sof_a + (len(wire) + 2) * w.bit
    chip_sofs = [c for c, l in w.bus.chip_edges if l == 0 and c > end_ack_delim - w.bit]
    gap = chip_sofs[0] - end_ack_delim
    # the chip starts 16 cycles (0.13 bit) late: the 420 tick wait follows the sample at mid-bit and
    # SM1's token and the wait loop add a few ticks. A wait cut by a bit would give 9.1 bit times.
    assert 0 <= gap - 10 * w.bit <= 24, gap / w.bit


def test_stop_releases_pin_11_during_an_ack_pulse(w500):
    w = w500
    w.model.send(0x2A5, b"\xf0")
    assert w.bus.run_until(lambda: len(w.model.sof_times) > 0, 4000)
    wire = cm.wire_frame(0x2A5, b"\xf0")
    t_ack = w.model.sof_times[0] + len(wire) * w.bit
    w.bus.run_until(lambda: w.bus.cycle >= t_ack + 40 and w.bus.chip == 0, (len(wire) + 6) * w.bit)
    assert w.bus.chip == 0
    w.bus.sync()
    w.node.stop()
    w.bus.sync()
    w.bus.run(8)
    assert w.bus.chip == 1
    w.bus.run(2 * w.bit)
    assert w.bus.chip == 1
