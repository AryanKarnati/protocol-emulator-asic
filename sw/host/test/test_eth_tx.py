"""The 10BASE-T UDP transmitter (programs/eth_udp_tx): frame builder checks and wire checks.

Wire checks run the TD+/TD- pair of the program in pgsim (sw/pgsim/test/eth_tx_wire.exe, built by
`dune build`), cycle by cycle, and decode it with sw/host/test/eth_wire.py. The decoder shares no
code with sw/host/ethernet.py: it parses the frame from the field layouts, and checks the FCS with
zlib.crc32. The frame builder is checked by the decoder, and by its own vectors.
"""

import os
import subprocess
import sys
import zlib

import pytest

HERE = os.path.dirname(os.path.abspath(__file__))
HOST = os.path.dirname(HERE)
REPO = os.path.dirname(os.path.dirname(HOST))
sys.path.insert(0, HERE)
sys.path.insert(0, HOST)

import eth_wire as ew  # noqa: E402
import ethernet as eth  # noqa: E402

WIRE = os.path.join(REPO, "_build", "default", "sw", "pgsim", "test", "eth_tx_wire.exe")
PGSIM_DIR = os.path.join(REPO, "sw", "pgsim", "test")  # the tool reads ../../../programs from here

pytestmark = pytest.mark.skipif(not os.path.exists(WIRE), reason="build the wire tool first (dune build --root .)")

SRC_MAC = bytes([0x02, 0x00, 0x00, 0x00, 0x00, 0x01])
SRC_IP = bytes([192, 168, 1, 10])


# ---- frame builder: vectors that do not depend on the wire -------------------------------------

def test_rfc1071_example_checksum():
    # RFC 1071 section 3: the words 0001 f203 f4f5 f6f7 sum to ddf2 (one's complement), so the
    # checksum, which is the complement, is 220d.
    data = bytes([0x00, 0x01, 0xF2, 0x03, 0xF4, 0xF5, 0xF6, 0xF7])
    assert eth.ones_complement_sum16(data) == 0xDDF2
    assert eth.internet_checksum(data) == 0x220D


def test_ipv4_header_checksum_is_valid_and_known_value():
    # A common worked example (RFC 791 header, 20 bytes): 4500 0073 0000 4000 4011 0000 c0a8 0001
    # c0a8 00c7 has checksum b861 when the checksum field is zero.
    # The 20-byte header with its checksum field zeroed (RFC 1071 example, checksum 0xB861).
    h = bytes.fromhex("450000730000400040110000c0a80001c0a800c7")
    assert eth.internet_checksum(h) == 0xB861
    full = eth.ipv4_header(0x73, bytes([192, 168, 0, 1]), bytes([192, 168, 0, 199]), ident=0, ttl=64)
    assert len(full) == 20
    assert eth.ones_complement_sum16(full) == 0xFFFF


def test_udp_checksum_zero_is_sent_as_ffff():
    # RFC 768: a computed checksum of 0 is sent as 0xFFFF, because 0 means "no checksum". Find a
    # two-byte payload whose raw checksum is 0 (about one in 65536 is), then check the mapping.
    src, dst = bytes([0, 0, 0, 0]), bytes([255, 255, 255, 255])
    hit = None
    for n in range(65536):
        udp = bytes(8) + bytes([n >> 8, n & 0xFF])
        raw_pseudo = bytes(src) + bytes(dst) + bytes([0, 17, 0, len(udp)])
        if eth.internet_checksum(raw_pseudo + udp) == 0:
            hit = udp
            break
    assert hit is not None
    assert eth.udp_checksum(src, dst, hit) == 0xFFFF


def test_broadcast_frame_layout_and_padding():
    fr = eth.frame(b"hi", src_mac=SRC_MAC, src_ip=SRC_IP)
    assert len(fr) == 60  # 14 + 20 + 8 + 2 = 44, padded to the 60-byte minimum without FCS
    assert fr[0:6] == bytes([0xFF] * 6)
    assert fr[6:12] == SRC_MAC
    assert fr[12:14] == bytes([0x08, 0x00])
    assert fr[14] == 0x45
    assert fr[30:34] == bytes([255, 255, 255, 255])  # IPv4 destination
    total = (fr[16] << 8) | fr[17]
    assert total == 20 + 8 + 2
    udp_len = (fr[38] << 8) | fr[39]
    assert udp_len == 8 + 2


def test_frame_rejects_oversize_payload():
    with pytest.raises(ValueError):
        eth.frame(bytes(1473), src_mac=SRC_MAC)
    assert len(eth.frame(bytes(1472), src_mac=SRC_MAC)) == 1514


def test_tx_words_header_and_packing():
    fr = eth.frame(b"abcdefgh", src_mac=SRC_MAC)
    words = eth.tx_words(fr)
    stream = eth.PREAMBLE + fr
    assert words[0] == len(stream) * 8 - 2  # the program's last stream bit is straight-line code
    assert words[1] == 0x55555555
    assert words[2] == 0xD5555555
    assert words[3] == (stream[8] | (stream[9] << 8) | (stream[10] << 16) | (stream[11] << 24))


def test_crc_preset_puts_the_preamble_back_to_init():
    # Own forward CRC (reflected, CRC-32), fed the preamble bits from the preset: the result is the
    # initial value (all ones), so the preamble leaves the CRC at its start.
    bits = eth.bits_lsb_first(eth.PREAMBLE)
    state = eth.PREAMBLE_CRC_PRESET
    for d in bits:
        fb = d ^ (state & 1)
        state = ((state >> 1) ^ (eth.CRC_POLY_REFLECTED if fb else 0)) & 0xFFFFFFFF
    assert state == 0xFFFFFFFF


# ---- wire: the pgsim pair, decoded by the independent decoder ----------------------------------

def _run_wire(tmp_path, frames, cycles):
    """Run the wire tool on the frames (bytes lists), return (tp, tm, pushes, changes)."""
    path = tmp_path / "frames.txt"
    lines = ["%d" % cycles]
    for f in frames:
        lines.append(" ".join("%08x" % w for w in eth.tx_words(f)))
    path.write_text("\n".join(lines) + "\n")
    out = subprocess.run([WIRE, str(path)], cwd=PGSIM_DIR, capture_output=True, text=True, timeout=600)
    assert out.returncode == 0, out.stderr
    tp = [0] * cycles
    tm = [0] * cycles
    pushes = []
    changes = []
    for line in out.stdout.splitlines():
        p = line.split()
        if p[0] == "P":
            pushes.append((int(p[1]), int(p[2])))
        elif p[0] == "C":
            changes.append((int(p[1]), int(p[2]), int(p[3])))
    cur = (0, 0)
    ci = 0
    for c in range(cycles):
        while ci < len(changes) and changes[ci][0] == c:
            cur = (changes[ci][1], changes[ci][2])
            ci += 1
        tp[c], tm[c] = cur
    return tp, tm, pushes


def _decode_frames(tp, tm):
    """Find every frame on the wire, in order. Returns [(start, end, eth_with_fcs)]."""
    out = []
    off = 0
    while True:
        try:
            start, body, end = ew.find_frame(tp[off:], tm[off:])
        except ValueError:
            # A rise that is not a frame (a link pulse) has no SFD: skip to the next rise.
            nxt = ew.first_rise(tp, off + ew.HALF + 1)  # at least one cycle of progress
            if nxt is None:
                break
            off = nxt - ew.HALF
            continue
        out.append((off + start, off + end, body))
        nxt = ew.first_rise(tp, off + end)
        if nxt is None:
            break
        off = nxt - ew.HALF
    return out


def _check_frame_on_wire(body):
    info = ew.parse_frame(body)
    assert info["fcs_ok"], "FCS does not match zlib.crc32"
    assert info["ip_checksum_ok"]
    assert info["udp_checksum_ok"]
    assert info["ethertype"] == 0x0800
    assert info["ip_dst"] == bytes([255, 255, 255, 255])
    assert info["dst_mac"] == bytes([0xFF] * 6)
    return info


def _budget(frames):
    """Cycles for the wire tool to send these frames: a poll block (about 34k cycles) to start each
    frame from idle, plus its stream and FCS at 6 cycles a bit, and some slack."""
    return sum(40000 + (len(eth.stream(f)) + 4) * 8 * 6 for f in frames) + 40000


def test_min_frame_on_the_wire(tmp_path):
    payload = b"min"  # 14 + 20 + 8 + 3 = 45 bytes, padded to 60, plus the 4-byte FCS = 64 on the wire
    fr = eth.frame(payload, src_mac=SRC_MAC, src_ip=SRC_IP, src_port=68, dst_port=67)
    tp, tm, pushes = _run_wire(tmp_path, [fr], _budget([fr]))
    frames = _decode_frames(tp, tm)
    assert len(frames) == 1
    start, end, body = frames[0]
    assert len(body) == 64  # 60 bytes + FCS, the 802.3 minimum
    info = _check_frame_on_wire(body)
    assert info["payload"][: len(payload)] == payload
    assert info["udp_dst_port"] == 67 and info["udp_src_port"] == 68
    # The frame occupies (8 + 64) bytes at 6 cycles a bit: 576 bits, 3456 cycles, from the first cell.
    assert end - start == (8 + 64) * 8 * 6


def test_max_frame_on_the_wire(tmp_path):
    payload = bytes((i * 37 + 11) & 0xFF for i in range(1472))
    fr = eth.frame(payload, src_mac=SRC_MAC, src_ip=SRC_IP)
    assert len(fr) == 1514
    tp, tm, _ = _run_wire(tmp_path, [fr], _budget([fr]))
    frames = _decode_frames(tp, tm)
    assert len(frames) == 1
    _, _, body = frames[0]
    assert len(body) == 1518
    info = _check_frame_on_wire(body)
    assert info["payload"] == payload


def test_queued_frame_starts_within_one_poll_block(tmp_path):
    # Queued while the program is counting down: it must start at the next poll, not after a
    # full link-pulse interval (the poll is every 33 x 1024 cycles, about 0.56 ms).
    fr = eth.frame(b"poll", src_mac=SRC_MAC, src_ip=SRC_IP)
    tp, tm, pushes = _run_wire(tmp_path, [fr], _budget([fr]))
    frames = _decode_frames(tp, tm)
    assert len(frames) == 1
    assert pushes[0][0] == 0
    assert frames[0][0] <= 36000, frames[0][0]


def test_next_frame_queued_early_decodes_both_frames(tmp_path):
    # Frames of 60, 61, 100 and 60 bytes, all queued before the first is out. 60, 100 and 60 are
    # word-aligned streams (the autopull dummy case); 61 is not. Every frame must decode.
    sizes = [18, 19, 58, 18]  # payloads: frames of 60, 61, 100 and 60 bytes
    frames_in = [eth.frame(bytes(range(n)), src_mac=SRC_MAC, src_ip=SRC_IP) for n in sizes]
    tp, tm, pushes = _run_wire(tmp_path, frames_in, _budget(frames_in))
    decoded = _decode_frames(tp, tm)
    assert len(decoded) == len(frames_in), [d[2][:8].hex() for d in decoded]
    for (start, end, body), n in zip(decoded, sizes):
        info = _check_frame_on_wire(body)
        assert info["payload"][:n] == bytes(range(n))


def test_back_to_back_frames_keep_the_interframe_gap(tmp_path):
    a = eth.frame(b"first", src_mac=SRC_MAC, src_ip=SRC_IP)
    b = eth.frame(b"second, back to back", src_mac=SRC_MAC, src_ip=SRC_IP)
    tp, tm, pushes = _run_wire(tmp_path, [a, b], _budget([a, b]))
    frames = _decode_frames(tp, tm)
    assert len(frames) == 2
    for _, _, body in frames:
        _check_frame_on_wire(body)
    gap = frames[1][0] - frames[0][1]
    # The program idles for its 9.6 us gap, then polls for the next header. The gap between two
    # frames is the poll latency, so it is 9.6 us or more and about one poll block.
    assert gap >= 576, gap
    assert gap <= 40000, gap


def test_tp_idle_end_pulse_and_link_pulses(tmp_path):
    fr = eth.frame(b"pulses", src_mac=SRC_MAC, src_ip=SRC_IP)
    cycles = 2100000
    tp, tm, _ = _run_wire(tmp_path, [fr], cycles)
    frames = _decode_frames(tp, tm)
    assert len(frames) == 1
    _, end, _ = frames[0]
    # End of packet: TD+ positive for 18 cycles (300 ns after the last cell), TD- low. The
    # secondary sources give 250 to 350 ns; the clause text is not in the repo.
    assert all(tp[i] == 1 and tm[i] == 0 for i in range(end, end + 18))
    # Then TP_IDL (both pair halves low) until the first normal link pulse.
    runs = ew.link_pulses(tp, tm, end + 18, cycles)
    assert runs, "no link pulse after the frame"
    first = runs[0][0]
    assert all(tp[i] == 0 and tm[i] == 0 for i in range(end + 18, first))
    # The first link pulse is at least 9.6 us (576 cycles) after the end of the packet.
    assert first - (end + 18) >= 576, first - end
    # Pulse width: TD+ high, TD- low, 6 cycles = 100 ns (IEEE 802.3 clause 14, normal link pulse).
    widths = [w for (_, w, mneg) in runs if mneg == 0]
    assert widths and all(w == 6 for w in widths[:3]), runs[:3]
    # Interval between pulses: 16 ms nominal, +-8 ms (clause 14). The program gives about 16.9 ms.
    starts = [s for (s, _, _) in runs]
    interval = starts[1] - starts[0]
    ms = interval / 60e6 * 1e3
    assert 8.0 <= ms <= 24.0, ms


def test_manchester_cells_and_differential_pair(tmp_path):
    fr = eth.frame(b"cells", src_mac=SRC_MAC, src_ip=SRC_IP)
    tp, tm, _ = _run_wire(tmp_path, [fr], _budget([fr]))
    frames = _decode_frames(tp, tm)
    start, end, _ = frames[0]
    # Every half-cell is exactly 3 cycles: every transition of TD+ lies on one 3-cycle grid. The
    # grid's phase is fixed by the sampling (pgsim's pins are read after the cycle's step, so a
    # transition shows one cycle after its write): all transitions share one phase mod 3.
    grid = [i for i in range(start, end) if tp[i] != tp[i - 1]]
    assert grid
    phases = {(i - start) % 3 for i in grid}
    assert len(phases) == 1, phases
    # The pair is differential while the frame is sent: TD- is the complement of TD+ (TX_DIFF).
    assert all(tp[i] != tm[i] for i in range(start + 2, end - 2))


# ---- host link: can the link keep the TX FIFO fed at 10 Mbit/s? (measured on pgsim chip-serve) ----

PGSIM = os.path.join(REPO, "_build", "default", "sw", "pgsim", "cli", "pgsim_cli.exe")
PROG_JSON = os.path.join(REPO, "programs", "eth_udp_tx", "eth_udp_tx.json")


def _link_run(sck_half, join, mode, payload_len, cs_gap=4):
    import polyglot as pg

    t = pg.SimTransport(pgsim=PGSIM, lcu=True, loop=False, sck_half=sck_half, cs_gap=cs_gap)
    try:
        chip = pg.Chip(t)
        loaded = chip.load(open(PROG_JSON).read(), page=0, offset=0)
        sm = chip.sm(0)
        sm.init(prog=loaded, clkdiv=1.0, out_base=6, out_count=1, set_base=6, set_count=2,
                out_shiftdir=1, pull_thresh=32, autopull=True,
                fifo_join=(pg.PIO_JOIN_TX if join else None))
        chip.lcu_write_regs(0, loaded.program)
        fr = eth.frame(b"x" * payload_len, src_mac=SRC_MAC, src_ip=SRC_IP)
        depth = 8 if join else 4
        try:
            if mode == "put":
                eth.send(chip, sm, fr, depth=depth)
            else:
                eth.burst_send(chip, sm, fr, depth=depth)
            return False
        except pg.ChipError:
            return True
    finally:
        t.close()


@pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")
def test_link_sustains_10mbit_for_a_max_frame_at_15mhz_with_a_joined_fifo():
    # SCK at 15 MHz (4 cycles a period, the fastest the 60 MHz chip accepts): burst top-ups into an
    # 8-word joined TX FIFO keep up with 6 cycles a bit for a 1518-byte frame. TXSTALL stays clear.
    assert _link_run(sck_half=2, join=True, mode="burst", payload_len=1472) is False


@pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")
def test_link_cannot_sustain_10mbit_at_10mhz():
    # The documented limit: at 10 MHz SCK the link is slower than the wire for every frame size.
    assert _link_run(sck_half=3, join=True, mode="burst", payload_len=1472) is True


@pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")
def test_one_word_per_put_cannot_sustain_10mbit_even_at_15mhz():
    assert _link_run(sck_half=2, join=True, mode="put", payload_len=18) is True


@pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")
def test_burst_margin_at_1514_bytes_is_cs_gap_18():
    # The measured margin of the 15 MHz, 8-word joined, burst path at a full frame: the chip-select
    # gap between link transactions may grow to 18 cycles without an underrun, and 19 underruns.
    assert _link_run(sck_half=2, join=True, mode="burst", payload_len=1472, cs_gap=18) is False
    assert _link_run(sck_half=2, join=True, mode="burst", payload_len=1472, cs_gap=19) is True


class _FakeSm(object):
    """A state machine stand-in: the TX FIFO is always empty, so every top-up is ready at once."""

    def __init__(self, events):
        self.n = 0
        self.events = events  # the chip's log, so puts and bursts are in order

    def put(self, w):
        self.events.append(("put", w))

    def tx_fifo(self):
        return 0

    def clear_txstall(self):
        pass

    def txstall(self):
        return False

    def active(self, v):
        self.events.append(("active", v))


class _FakeChip(object):
    """Records the host's writes. The done IRQ reads 0 for the first `busy` polls, then 1."""

    def __init__(self, busy):
        self.busy = busy
        self.polls = 0
        self.events = []

    def lcu_write_crc(self, n, v):
        self.events.append(("preset", v))

    def write(self, addr, words, fixed=False):
        self.events.append(("burst", list(words)))

    def irq(self):
        self.polls += 1
        return 1 if self.polls > self.busy else 0

    def irq_clear(self, mask):
        self.events.append(("irq_clear", mask))


@pytest.mark.parametrize("mode", ["put", "burst"])
def test_next_preset_waits_for_the_done_irq(mode):
    # The second frame's LCU_CRC preset must come after the first frame's done IRQ has been seen
    # and cleared, so it can never land inside the first frame's CRC.
    import polyglot as pg  # noqa: F401  (send and burst_send import it)

    chip = _FakeChip(busy=3)
    sm = _FakeSm(chip.events)
    f1 = eth.frame(b"one", src_mac=SRC_MAC, src_ip=SRC_IP)
    f2 = eth.frame(b"two", src_mac=SRC_MAC, src_ip=SRC_IP)
    send = eth.send if mode == "put" else eth.burst_send
    send(chip, sm, f1)
    assert [e for e in chip.events if e[0] == "preset"] == [("preset", eth.PREAMBLE_CRC_PRESET)]
    assert chip.polls == 0  # nothing to wait for before the first frame
    send(chip, sm, f2)
    kinds = [e[0] for e in chip.events]
    presets = [i for i, k in enumerate(kinds) if k == "preset"]
    # the clear just before the second preset (the first send also clears, before its preset)
    irq_clear = max(i for i, k in enumerate(kinds[: presets[1]]) if k == "irq_clear")
    # Every write of the first frame comes before the second frame's preset; the IRQ is cleared
    # after the first frame's last write and before the second preset.
    f1_writes = [i for i, k in enumerate(kinds[: presets[1]]) if k in ("put", "burst")]
    assert f1_writes and max(f1_writes) < irq_clear < presets[1]
    assert chip.polls > 3  # the second send polled the IRQ until it was set


def test_host_loader_applies_mov_status_of_the_program():
    # The host loader sets EXECCTRL STATUS_SEL and STATUS_N from the program's movStatus. The
    # program's poll (`mov x, status`) depends on it: STATUS_N 1 with TX level selects "FIFO empty".
    import json

    import polyglot as pg

    prog = pg.program_from_pgasm_json(json.load(open(PROG_JSON))["programs"][0])
    assert prog.status_sel == 0  # TX level
    assert prog.status_n == 1  # less than 1 word


def test_tx_words_adds_the_autopull_dummy_only_for_word_aligned_streams():
    # Stream bits a multiple of 32 (a whole number of words) get one dummy word after the stream;
    # the program's last bit autopulls it. Other lengths get none.
    aligned = eth.frame(b"x" * 18, src_mac=SRC_MAC, src_ip=SRC_IP)  # 60 bytes: 68-byte stream
    unaligned = eth.frame(b"x" * 19, src_mac=SRC_MAC, src_ip=SRC_IP)  # 61 bytes: 69-byte stream
    assert (len(eth.stream(aligned)) * 8) % 32 == 0
    assert (len(eth.stream(unaligned)) * 8) % 32 != 0
    wa = eth.tx_words(aligned)
    wu = eth.tx_words(unaligned)
    assert wa[-1] == 0
    assert len(wa) == 1 + (len(eth.stream(aligned)) + 3) // 4 + 1
    assert len(wu) == 1 + (len(eth.stream(unaligned)) + 3) // 4


class _FlagChip(_FakeChip):
    """The done IRQ flag, with a value that can be left set from before the first frame."""

    def __init__(self, flag):
        super(_FlagChip, self).__init__(busy=0)
        self.flag = flag

    def irq(self):
        self.polls += 1
        return self.flag & 1

    def irq_clear(self, mask):
        self.flag &= ~mask
        self.events.append(("irq_clear", mask))


@pytest.mark.parametrize("mode", ["put", "burst"])
def test_flag_zero_left_set_before_the_first_send_is_cleared(mode):
    # IRQ flag 0 is block-wide. If it is already set (REG_IRQ_FORCE, or a reload), the first send
    # must clear it before the preset: otherwise the next frame's wait would return at once.
    chip = _FlagChip(flag=1)
    sm = _FakeSm(chip.events)
    f1 = eth.frame(b"one", src_mac=SRC_MAC, src_ip=SRC_IP)
    (eth.send if mode == "put" else eth.burst_send)(chip, sm, f1)
    kinds = [e[0] for e in chip.events]
    assert kinds.index("irq_clear") < kinds.index("preset")
    assert chip.flag == 0
    assert chip.polls == 0  # the first frame does not wait for a frame that is not there


class _LevelSm(_FakeSm):
    """A TX FIFO that alternates between 3 words (room 1 at depth 4) and 0 (room 4), and logs each
    level read, so a test can see whether a put or a burst waited in between."""

    def __init__(self, events):
        super(_LevelSm, self).__init__(events)
        self.calls = 0

    def tx_fifo(self):
        self.calls += 1
        self.events.append(("level",))
        return 3 if self.calls % 2 else 0


@pytest.mark.parametrize("depth", [4, 18])
def test_burst_split_never_separates_the_dummy_from_the_last_stream_word(depth):
    # min_room 1 makes the bursts as small as they get. depth 18 makes the preload end exactly one
    # word before the dummy, which the split must not leave alone.
    fr = eth.frame(bytes(range(18)), src_mac=SRC_MAC, src_ip=SRC_IP)  # 60 bytes: word-aligned
    words = eth.tx_words(fr)
    assert words[-1] == 0 and len(words) == 19
    chip = _FakeChip(busy=0)
    sm = _LevelSm(chip.events)
    eth.burst_send(chip, sm, fr, depth=depth, min_room=1)
    writes = [e[1] for e in chip.events if e[0] == "burst"]
    assert [x for ws in writes for x in ws] == words  # every word, once, in order
    assert len(writes) >= 2, "the split must actually happen"
    holder = [ws for ws in writes if words[-2] in ws]
    assert len(holder) == 1 and holder[0][-1] == 0, writes


@pytest.mark.parametrize("depth", [4, 8])
def test_put_path_pushes_the_dummy_straight_after_the_last_stream_word(depth):
    fr = eth.frame(bytes(range(18)), src_mac=SRC_MAC, src_ip=SRC_IP)
    words = eth.tx_words(fr)
    chip = _FakeChip(busy=0)
    sm = _LevelSm(chip.events)
    eth.send(chip, sm, fr, depth=depth)
    puts = [i for i, e in enumerate(chip.events) if e[0] == "put"]
    assert [chip.events[i][1] for i in puts] == words
    # No level read between the last stream word and the dummy: they went in as one group.
    last_stream, dummy = puts[-2], puts[-1]
    assert not any(e[0] == "level" for e in chip.events[last_stream:dummy])


def test_reinit_between_frames_forgets_the_frame_in_flight():
    # After a frame's done IRQ has been seen and cleared, a sm.init() (a reload) must leave no
    # frame in flight: the next send must not wait for an IRQ that will not come.
    import polyglot as pg

    # 15 MHz SCK with the 8-word joined FIFO and bursts: the link keeps up at 1514 bytes.
    t = pg.SimTransport(pgsim=PGSIM, lcu=True, loop=False, sck_half=2)
    try:
        chip = pg.Chip(t)
        loaded = chip.load(open(PROG_JSON).read(), page=0, offset=0)
        sm = chip.sm(0)

        def init():
            sm.init(prog=loaded, clkdiv=1.0, out_base=6, out_count=1, set_base=6, set_count=2,
                    out_shiftdir=1, pull_thresh=32, autopull=True, fifo_join=pg.PIO_JOIN_TX)

        init()
        chip.lcu_write_regs(0, loaded.program)
        run = lambda: t.run(2000)
        fr = eth.frame(b"reinit", src_mac=SRC_MAC, src_ip=SRC_IP)
        eth.burst_send(chip, sm, fr, depth=8)
        pg.wait_for(lambda: chip.irq() & 1, run, "frame 1 done", 40000)
        chip.irq_clear(1)  # the flag is consumed, so no later wait can return on it
        init()  # re-init between frames
        eth.burst_send(chip, sm, fr, depth=8)  # must not wait for the flag
        pg.wait_for(lambda: chip.irq() & 1, run, "frame 2 done", 40000)
    finally:
        t.close()
