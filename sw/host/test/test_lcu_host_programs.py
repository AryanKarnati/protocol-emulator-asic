"""The LCU protocol programs through their host scripts, on `pgsim chip-serve --lcu --loop`.

Each pair (programs/lcu_manch_*, programs/lcu_usb_*) is run as the board would run it: the host
script loads the program, configures the SM and the LCU registers, pushes the FIFO words and
pops the results. chip-serve runs with `--loop`: the pads that the chip drives are fed back to
its own inputs inside the chip, so the TX output reaches the RX input without the host stepping
the bus. The host's `idle` hook only counts polls (Guard), so a wait that never ends fails
instead of hanging.

The loopback for each pair:
  Manchester: TX pin 11 (uo_out[3]) to RX pin 20 (ui_in[4]).
  USB LS: D+ pin 4 and D- pin 5 (uio[4], uio[5]), both driven by the TX; the RX reads pin 4.
  CAN 2.0A: TX pin 11 to RX pin 20, the same pads as the Manchester pair.

The pure FIFO helpers (frame_words, parse_words, count_word, parse_packet) are checked too.
"""

import importlib.util
import os

import pytest

import polyglot as pg

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
PGSIM = os.path.join(REPO, "_build", "default", "sw", "pgsim", "cli", "pgsim_cli.exe")
PROGRAMS = os.path.join(REPO, "programs")

pytestmark = pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")


def load_host(name):
    """Import programs/<name>/host.py as a module (it is not on the path)."""
    path = os.path.join(PROGRAMS, name, "host.py")
    spec = importlib.util.spec_from_file_location(name + "_host", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def program_json(name):
    return os.path.join(PROGRAMS, name, name + ".json")


class Guard(object):
    """The host's idle hook while it waits for FIFO room or a word. The chip runs in the register
    reads (a read is about a thousand cycles) and the pads loop back inside the chip (--loop), so
    the hook only counts: a wait that never ends fails here instead of hanging."""

    LIMIT = 20000

    def __init__(self):
        self.n = 0

    def __call__(self):
        self.n += 1
        if self.n > self.LIMIT:
            raise RuntimeError("host waited more than %d polls" % self.LIMIT)


@pytest.fixture
def chip_lcu():
    """The shipped chip: 3 SMs, a 64-word IMEM, the LCU with cuts 1 and 2 (HWCFG 0x3D400304)."""
    t = pg.SimTransport(pgsim=PGSIM, lcu=True, loop=True)
    c = pg.Chip(t)
    try:
        yield c, t
    finally:
        t.close()


@pytest.fixture
def chip_full():
    """The full LCU without the cuts (HWCFG 0x31400304): the Manchester receiver is present. The
    lcu_manch_rx tests need it, because the shipped chip has no LCU Manchester receiver."""
    t = pg.SimTransport(pgsim=PGSIM, lcu=True, full_lcu=True, loop=True)
    c = pg.Chip(t)
    try:
        yield c, t
    finally:
        t.close()


def test_manchester_frame_through_the_host_scripts(chip_full):
    chip, t = chip_full
    guard = Guard()
    mtx = load_host("lcu_manch_tx")
    mrx = load_host("lcu_manch_rx")
    payload = [0x12, 0x34, 0x56, 0x78]
    tx = mtx.ManchTx(chip, sm=0, path=program_json("lcu_manch_tx"), idle=guard)
    rx = mrx.ManchRx(chip, sm=1, path=program_json("lcu_manch_rx"), idle=guard)
    rx.start()
    tx.send_frame(payload)  # preloads 4 words, starts the TX, tops up the rest
    got, crc_ok = rx.read_frame(len(payload))
    assert got == payload
    assert crc_ok is True


@pytest.mark.parametrize(
    "payload",
    [[0xA5, 0x5A], [0xFF, 0xFF, 0x7F]],
    ids=["a5 5a", "ff ff 7f (stuffing: six 1s in a row)"],
)
def test_usb_packet_through_the_host_scripts(chip_lcu, payload):
    chip, t = chip_lcu
    guard = Guard()
    utx = load_host("lcu_usb_tx")
    urx = load_host("lcu_usb_rx")
    tx = utx.UsbTx(chip, sm=0, path=program_json("lcu_usb_tx"), idle=guard)
    rx = urx.UsbRx(chip, sm=1, path=program_json("lcu_usb_rx"), idle=guard)
    # The RX is armed first: the TX's bus is released (the pull-up holds J) until the first packet
    # bit, so the RX's wait for the first K is not released early. Then the packet is preloaded,
    # then the TX starts.
    rx.start()
    rx.expect(len(payload))  # the RX waits for the count before the packet
    tx.send_packet(payload)
    tx.start()
    pid, got, crc_ok, se0, err = rx.collect(len(payload))
    assert pid == utx.DATA0
    assert got == payload
    assert crc_ok is True
    assert se0 is True
    assert err is False
    # after the EOP the TX releases the bus: no output enables on D+ and D- (USB 2.0 7.1.7)
    t.run(2000)
    _, _, oe = t.pads()
    assert oe & 0x30 == 0


# ---- the pure FIFO helpers (no chip) ----


def test_manchester_frame_words_match_the_format():
    mtx = load_host("lcu_manch_tx")
    words = mtx.frame_words([0x01])
    assert words[0] == (8 * 8 - 1) | ((8 * 2 - 1) << 16)
    # the 8 raw bytes (7 x 0xAA, 0xD5), then the length 1 and the payload 0x01, packed 4 per word
    assert words[1:] == [0xAAAAAAAA, 0xD5AAAAAA, 0x0101]
    assert len(mtx.frame_words([0x01] * 4)) == 5  # header + 13 bytes in 4 words: 4 preloaded, 1 topped up


def test_manchester_parse_words():
    mrx = load_host("lcu_manch_rx")
    # n = 2: one flush word with the 2 partial bytes at the top ([23:16] and [31:24]), then the CRC
    assert mrx.parse_words([0x34120000, mrx.RESIDUE], 2) == ([0x12, 0x34], True)
    # n = 4: one full word (4 bytes, first in [7:0]), a stale flush word, then a bad CRC register
    assert mrx.parse_words([0x78563412, 0, 0x12345678], 4) == ([0x12, 0x34, 0x56, 0x78], False)
    with pytest.raises(ValueError):
        mrx.parse_words([], 2)


def test_usb_frame_words_and_pid_check():
    utx = load_host("lcu_usb_tx")
    # header (8n - 1) << 1, then the packed bytes: sync 0x80, PID, payload (LSB first)
    assert utx.frame_words([0xA5]) == [14, 0x00A5C380]
    assert utx.frame_words([0x00], pid=utx.DATA1) == [14, 0x00004B80]
    assert utx.frame_words(list(range(8)))[1] == 0x80 | 0xC3 << 8 | 0 << 16 | 1 << 24
    assert len(utx.frame_words(list(range(8)))) == 4  # header + 10 bytes in 3 words: fits the FIFO
    with pytest.raises(ValueError):
        utx.frame_words(list(range(9)))  # more than the 8-byte low-speed limit
    with pytest.raises(ValueError):
        utx.check_pid(0xFF)  # a run of eight 1s with the sync: not supported


def test_usb_parse_packet_flags():
    urx = load_host("lcu_usb_rx")
    # n = 1: the stream PID, A5, CRC lo, CRC hi is 4 bytes = one full word, then the flush (stale)
    words = [0x34 << 16 | 0xA5 << 8 | 0xC3, 0, 0x0000B001, 0x01000000]
    assert urx.parse_packet(words, 1) == (0xC3, [0xA5], True, True, False)
    bad = [0x34 << 16 | 0xA5 << 8 | 0xC3, 0, 0x0000B000, 0x05000000]
    assert urx.parse_packet(bad, 1) == (0xC3, [0xA5], False, True, True)
    # n = 2: 5 bytes (C3 56 34 12 1F): one full word, then the flush word with the last byte at
    # the top ([31:24], one partial byte)
    part = [0x123456C3, 0x1F000000, 0x0000B001, 0x01000000]
    assert urx.parse_packet(part, 2) == (0xC3, [0x56, 0x34], True, True, False)
    with pytest.raises(ValueError):
        urx.parse_packet(words[:3], 1)


# ---- CAN 2.0A (lcu_can_tx, lcu_can_rx) ----


@pytest.mark.parametrize(
    "ident, data",
    [(0x123, [0xA5]), (0x7FF, [0xFF, 0x00, 0xFF, 0x00, 0xFF, 0x00, 0xFF, 0x00]), (0x000, [])],
)
def test_can_frame_through_the_host_scripts(chip_lcu, ident, data):
    chip, t = chip_lcu
    guard = Guard()
    ctx = load_host("lcu_can_tx")
    crx = load_host("lcu_can_rx")
    tx = ctx.CanTx(chip, sm=0, path=program_json("lcu_can_tx"), idle=guard)
    rx = crx.CanRx(chip, sm=1, path=program_json("lcu_can_rx"), idle=guard)
    rx.start()
    tx.start()
    rx.expect(len(data))  # the RX takes the bit count before the frame
    tx.send_frame(ident, data)
    words = rx.collect(len(data))
    got_id, got, crc_ok, err = crx.parse_frame(words, len(data))
    assert got_id == ident
    assert got == data
    assert crc_ok is True
    assert err == 0


# ---- the CAN FIFO helpers (no chip) ----


def _can_bits(ident, data):
    """The reference bits of a frame, SOF to the CRC, unstuffed: the CRC-15 of the frame bits."""
    bits = [0] + [(ident >> i) & 1 for i in range(10, -1, -1)] + [0, 0, 0]
    bits += [(len(data) >> i) & 1 for i in range(3, -1, -1)]
    for b in data:
        bits += [(b >> i) & 1 for i in range(7, -1, -1)]
    crc = 0
    for b in bits:
        fb = ((crc >> 14) & 1) ^ b
        crc = (crc << 1) & 0x7FFF
        if fb:
            crc ^= 0x4599
    return bits + [(crc >> i) & 1 for i in range(14, -1, -1)]


def test_can_tx_words_are_the_header_and_the_packed_bits():
    ctx = load_host("lcu_can_tx")
    words = ctx.frame_words(0x123, [0xA5])
    assert words[0] == 27 - 1  # SOF to the last data bit: 19 + 8 bits, minus 1
    bits = _can_bits(0x123, [0xA5])[:27]
    for i, b in enumerate(bits):
        assert (words[1 + i // 32] >> (i % 32)) & 1 == b


def test_can_rx_parse_reads_the_packed_words():
    crx = load_host("lcu_can_rx")
    for ident, data in [(0x123, [0xA5]), (0x2AB, [0x12, 0x34, 0x56]), (0x000, [])]:
        n = len(data)
        bits = _can_bits(ident, data)
        nb = len(bits)
        q, k = divmod(nb, 32)
        words = []
        for j in range(q):
            words.append(sum(bits[32 * j + i] << i for i in range(32)))
        part = sum(bits[32 * q + i] << i for i in range(k))
        words.append(part << (32 - k))  # the partial word: right-aligned at the top
        words.append(0)  # the CRC register after the last bit: 0 for a good frame
        words.append(0)  # the pins: no ERR
        assert crx.parse_frame(words, n) == (ident, data, True, 0)
        bad = list(words)
        bad[q + 1] = 0x1234_0000  # a residue that is not zero
        assert crx.parse_frame(bad, n)[2] is False


# ---- bounded host waits and the Manchester TXSTALL check ----


def test_wait_for_raises_after_its_polls():
    polls = []
    with pytest.raises(pg.ChipError):
        pg.wait_for(lambda: False, lambda: polls.append(1), "test wait", polls=7)
    assert len(polls) == 7
    pg.wait_for(lambda: True, lambda: polls.append(1), "test wait", polls=7)
    assert len(polls) == 7


class _EmptyRxSM(object):
    def rx_fifo(self):
        return 0


def test_manchester_rx_read_raises_instead_of_hanging():
    mrx = load_host("lcu_manch_rx")
    rx = mrx.ManchRx.__new__(mrx.ManchRx)
    rx.sm = _EmptyRxSM()
    rx.idle = lambda: None
    with pytest.raises(pg.ChipError):
        rx.read_frame(4)


def _manch_with_top_up_gap(chip, t, gap, payload, drain=False):
    """A TX and RX pair; each top-up waits `gap` cycles before its put (the host's delay). With
    drain, the RX FIFO is popped at each top-up (the host's receive side)."""
    mtx = load_host("lcu_manch_tx")
    mrx = load_host("lcu_manch_rx")
    guard = Guard()
    tx = mtx.ManchTx(chip, sm=0, path=program_json("lcu_manch_tx"), idle=guard)
    rx = mrx.ManchRx(chip, sm=1, path=program_json("lcu_manch_rx"), idle=guard)
    orig = tx.sm.put

    def slow_put(w):
        t.run(gap)
        orig(w)

    tx.sm.put = slow_put
    rx.start()
    buf = []

    def rx_drain():
        while rx.sm.rx_fifo() > 0:
            buf.append(rx.sm.get())

    return tx, rx, mrx, guard, buf, (rx_drain if drain else None)


def _manch_collect(rx, mrx, guard, buf, n):
    total = mrx.rx_word_count(n)
    while len(buf) < total:
        pg.wait_for(lambda: rx.sm.rx_fifo() > 0, guard, "test RX collect")
        buf.append(rx.sm.get())
    return mrx.parse_words(buf, n)


def test_manchester_slow_top_up_raises_txstall(chip_full):
    chip, t = chip_full
    payload = list(range(24))
    tx, rx, _, _, _, _ = _manch_with_top_up_gap(chip, t, 2000, payload)
    with pytest.raises(pg.ChipError, match="TXSTALL"):
        tx.send_frame(payload)


def test_manchester_24_bytes_with_rx_drained_at_600_cycles_passes(chip_full):
    # 24 bytes is 8 RX words, more than the 4-deep RX FIFO: the host pops the RX during the top-ups.
    # With the drain (its own register reads) the largest passing gap is between 600 and 1000
    # cycles; 1700 raises TXSTALL (NOTES.md, Throughput).
    chip, t = chip_full
    payload = list(range(24))
    tx, rx, mrx, guard, buf, drain = _manch_with_top_up_gap(chip, t, 600, payload, drain=True)
    tx.send_frame(payload, rx_drain=drain)
    got, ok = _manch_collect(rx, mrx, guard, buf, len(payload))
    assert got == payload
    assert ok is True


def test_manchester_short_frame_within_the_gap_sends_the_frame(chip_full):
    # 8 bytes is 4 RX words: fits the RX FIFO, so no drain is needed
    chip, t = chip_full
    payload = list(range(8))
    tx, rx, mrx, guard, buf, _ = _manch_with_top_up_gap(chip, t, 1650, payload)
    tx.send_frame(payload)
    got, ok = _manch_collect(rx, mrx, guard, buf, len(payload))
    assert got == payload
    assert ok is True


def test_manchester_clear_txstall_clears_a_stall_from_an_earlier_frame(chip_full):
    # A finished frame leaves the TX at its next header pull, which sets TXSTALL (a real stall,
    # not a written flag). clear_txstall must clear it, and send_frame clears it before a send.
    chip, t = chip_full
    guard = Guard()
    mtx = load_host("lcu_manch_tx")
    mrx = load_host("lcu_manch_rx")
    tx = mtx.ManchTx(chip, sm=0, path=program_json("lcu_manch_tx"), idle=guard)
    rx = mrx.ManchRx(chip, sm=1, path=program_json("lcu_manch_rx"), idle=guard)
    payload = [0x42, 0x13]
    rx.start()
    tx.send_frame(payload)
    got, ok = rx.read_frame(len(payload))
    assert got == payload and ok is True
    assert tx.sm.txstall() is True  # the precondition: the end-of-frame stall set the flag
    tx.stop()  # a stalled SM re-sets the flag every cycle, so the flag is cleared with it halted
    tx.sm.clear_txstall()
    assert tx.sm.txstall() is False


@pytest.mark.parametrize("pid", [-1, 256])
def test_usb_pid_must_be_a_byte(pid):
    utx = load_host("lcu_usb_tx")
    with pytest.raises(ValueError):
        utx.check_pid(pid)


@pytest.mark.parametrize("pid", [0x00, 0xC3, 0xFF])
def test_usb_pid_check_nibble_must_complement(pid):
    utx = load_host("lcu_usb_tx")
    if (pid >> 4) == ((~pid) & 0xF):
        assert utx.check_pid(pid) == pid
    else:
        with pytest.raises(ValueError):
            utx.check_pid(pid)


def test_usb_pid_with_a_wrong_check_nibble_is_refused():
    utx = load_host("lcu_usb_tx")
    with pytest.raises(ValueError):
        utx.check_pid(0xC2)



# ---- USB host pure checks: parse_packet for every payload length, and the RX PERIOD ----


def _usb_rx_words(pid, payload, crc_reg, se0):
    """The RX words of a packet, built from the known bytes as the program pushes them: the full
    words hold 4 bytes each, first byte in [7:0]; the flush word holds the k = (n + 3) % 4
    trailing bytes at the top (bit 32 - 8k + 8j)."""
    stream = [pid] + list(payload) + [crc_reg & 0xFF, (crc_reg >> 8) & 0xFF]
    n = len(payload)
    full = len(stream) // 4
    words = []
    for i in range(full):
        w = 0
        for j in range(4):
            w |= stream[4 * i + j] << (8 * j)
        words.append(w)
    k = (n + 3) % 4
    flush = 0
    for j in range(k):
        flush |= stream[4 * full + j] << (32 - 8 * k + 8 * j)
    words.append(flush)
    words.append(crc_reg)
    urx = load_host("lcu_usb_rx")
    words.append((1 << urx.SE0_BIT) if se0 else 0)
    return words


@pytest.mark.parametrize("n", list(range(0, 9)))
def test_usb_parse_packet_known_bytes_every_length(n):
    urx = load_host("lcu_usb_rx")
    payload = [(0x11 * (i + 1)) & 0xFF for i in range(n)]
    words = _usb_rx_words(0xC3, payload, urx.RESIDUE, True)
    assert len(words) == urx.rx_word_count(n)
    assert urx.parse_packet(words, n) == (0xC3, payload, True, True, False)
    # a wrong CRC register is reported as a bad CRC, with the payload still parsed
    bad = _usb_rx_words(0xC3, payload, urx.RESIDUE ^ 0x0001, True)
    assert urx.parse_packet(bad, n) == (0xC3, payload, False, True, False)


def test_usb_rx_period_is_640_at_60_mhz():
    import json

    j = json.load(open(program_json("lcu_usb_rx")))

    def find(node):
        if isinstance(node, dict):
            if "LCU_RXCFG" in node:
                return node["LCU_RXCFG"]
            for v in node.values():
                r = find(v)
                if r is not None:
                    return r
        if isinstance(node, list):
            for v in node:
                r = find(v)
                if r is not None:
                    return r
        return None

    rxcfg = find(j)
    assert rxcfg is not None
    period = (rxcfg >> 8) & 0xFFFFF
    # PERIOD = clock / bitrate in 16.4: 16 * 60e6 / 1.5e6 cycles
    assert period == 16 * 60_000_000 // 1_500_000 == 640


# ---- the shipped chip's HWCFG and cuts (lcu.md section 9, ruling 19) ----

SHIPPED_HWCFG = 0x3D400304  # 3 SMs, 64 words, LCU, cut 1 (PERIOD 12.4), cut 2 (no Manchester RX)
FULL_LCU_HWCFG = 0x31400304  # the full LCU: what the simulator reports until the cut options land
NO_LCU_HWCFG = 0x30400304  # lcu = false


def _chip_with_hwcfg(v):
    """A Chip whose HWCFG register reads v. No transport: only the register read is replaced."""
    c = pg.Chip.__new__(pg.Chip)
    c._reg_read = lambda addr: v
    return c


def test_hwcfg_decodes_the_shipped_cuts():
    hw = _chip_with_hwcfg(SHIPPED_HWCFG).hwcfg()
    assert hw["version"] == 3
    assert hw["num_sms"] == 3
    assert hw["imem_depth"] == 64
    assert hw["fifo_depth"] == 4
    assert hw["lcu"] == 1
    assert hw["period12"] == 1  # bit 26: PERIOD in 12.4
    assert hw["manch_rx_absent"] == 1  # bit 27: no Manchester receiver


def test_hwcfg_full_lcu_and_no_lcu_have_no_cuts():
    full = _chip_with_hwcfg(FULL_LCU_HWCFG).hwcfg()
    assert (full["lcu"], full["period12"], full["manch_rx_absent"]) == (1, 0, 0)
    none = _chip_with_hwcfg(NO_LCU_HWCFG).hwcfg()
    assert (none["lcu"], none["period12"], none["manch_rx_absent"]) == (0, 0, 0)


def test_simulated_chip_defaults_to_the_shipped_cuts(chip_lcu):
    # chip-serve and SimTransport default to the shipped chip: cut 1 and cut 2 (lcu.md section 9)
    chip, _ = chip_lcu
    assert chip.hwcfg()["raw"] == SHIPPED_HWCFG


def test_simulated_chip_full_lcu_option_reports_the_full_lcu_hwcfg(chip_full):
    chip, _ = chip_full
    assert chip.hwcfg()["raw"] == FULL_LCU_HWCFG


def test_manchester_rx_config_refused_on_the_shipped_chip():
    chip = _chip_with_hwcfg(SHIPPED_HWCFG)
    mrx_regs = {"LCU_CFG": 2 << 9, "LCU_POLY": 0, "LCU_RXCFG": 60 << 8}  # RX_CODE 2
    with pytest.raises(pg.ChipError, match="RX_CODE 2"):
        chip.lcu_write_regs(1, mrx_regs)


def test_period_above_the_12_4_field_refused_on_the_shipped_chip():
    chip = _chip_with_hwcfg(SHIPPED_HWCFG)
    too_slow = {"LCU_CFG": 0, "LCU_POLY": 0, "LCU_RXCFG": 0x10000 << 8}  # PERIOD 4096.0 cycles
    with pytest.raises(pg.ChipError, match="12.4 field"):
        chip.lcu_write_regs(0, too_slow)


def test_every_lcu_program_period_fits_the_12_4_field():
    # Every LCU RX program's PERIOD (LCU_RXCFG [27:8], 16.4 value) must lie in 2.0 to 4095.9375
    # cycles: 32 <= PERIOD <= 0xFFFF.
    import json

    def rxcfg_of(name):
        j = json.load(open(program_json(name)))

        def find(node):
            if isinstance(node, dict):
                if "LCU_RXCFG" in node:
                    return node["LCU_RXCFG"]
                for v in node.values():
                    r = find(v)
                    if r is not None:
                        return r
            if isinstance(node, list):
                for v in node:
                    r = find(v)
                    if r is not None:
                        return r
            return None

        return find(j)

    for name in ["lcu_usb_rx", "lcu_can_rx", "lcu_manch_rx"]:
        rx = rxcfg_of(name)
        assert rx is not None, name
        period = (rx >> 8) & 0xFFFFF
        assert 32 <= period <= 0xFFFF, "%s PERIOD 0x%x outside 12.4" % (name, period)


# ---- the shipped chip's Manchester receiver: the pico-examples RX (programs/manchester_pico_rx) ----


@pytest.mark.parametrize(
    "payload,pad",
    [
        ([0x42, 0x13, 0x77], 0),  # 3 bytes: 128 bits, 4 RX words, all preloaded
        ([0x5A], 2),  # 1 byte with 2 extra preamble bytes: 128 bits
        (list(range(7)), 0),  # 7 bytes: 160 bits, 5 RX words, so the RX is drained in the top-up
    ],
    ids=["3 bytes", "1 byte, pad 2", "7 bytes, drained"],
)
def test_pico_rx_receives_frames_from_lcu_manch_tx(chip_lcu, payload, pad):
    chip, _ = chip_lcu
    guard = Guard()
    mtx = load_host("lcu_manch_tx")
    prx = load_host("manchester_pico_rx")
    tx = mtx.ManchTx(chip, sm=0, path=program_json("lcu_manch_tx"), idle=guard)
    rx = prx.PicoRx(chip, sm=1, idle=guard)
    rx.start()  # the RX is armed first, at its wait state
    tx.send_frame(payload, rx_drain=rx.drain, pad=pad)
    got, ok = rx.read_frame(prx.frame_bits(len(payload), pad))
    assert got == payload
    assert ok is True


def test_pico_frame_bits_are_whole_words_with_pad_for():
    prx = load_host("manchester_pico_rx")
    for n in range(1, 41):
        pad = prx.pad_for(n)
        assert prx.frame_bits(n, pad) % 32 == 0, n
        assert pad >= 0


def test_pico_decode_checks_the_crc_with_zlib():
    import binascii

    prx = load_host("manchester_pico_rx")
    payload = [0x42, 0x13, 0x77]
    n = len(payload)
    frame = [0xAA] * 7 + [0xD5, n] + payload
    crc = binascii.crc32(bytes([n] + payload)) & 0xFFFFFFFF
    frame += [(crc >> (8 * k)) & 0xFF for k in range(4)]  # the CRC, LSB first
    bits = [(b >> i) & 1 for b in frame for i in range(8)]
    assert prx.decode_bits(bits) == (payload, True)
    bad = list(bits)
    bad[8 * 9 + 3] ^= 1  # one payload bit flipped
    got, ok = prx.decode_bits(bad)
    assert ok is False
    assert got[0] == payload[0] ^ 0x08  # the flipped bit is in the payload, so it decodes changed
    with pytest.raises(ValueError):
        prx.decode_bits([0] * 64)  # no SFD
