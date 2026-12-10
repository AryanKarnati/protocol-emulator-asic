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
    """The shipped chip with the LCU: 3 SMs and a 64-word IMEM, lcu = true."""
    t = pg.SimTransport(pgsim=PGSIM, lcu=True, loop=True)
    c = pg.Chip(t)
    try:
        yield c, t
    finally:
        t.close()


@pytest.mark.xfail(
    strict=True,
    reason="chip-level RX bits are off by one at the end of each byte (the pgsim loopback of the same "
    "program passes); not yet isolated, see lcu_manch_tx/NOTES.md",
)
def test_manchester_frame_through_the_host_scripts(chip_lcu):
    chip, t = chip_lcu
    guard = Guard()
    mtx = load_host("lcu_manch_tx")
    mrx = load_host("lcu_manch_rx")
    payload = [0x12, 0x34, 0x56, 0x78]
    tx = mtx.ManchTx(chip, sm=0, path=program_json("lcu_manch_tx"), idle=guard)
    rx = mrx.ManchRx(chip, sm=1, path=program_json("lcu_manch_rx"), idle=guard)
    rx.start()
    tx.start()
    tx.send_frame(payload)
    got, crc_ok = rx.read_frame(len(payload))
    assert got == payload
    assert crc_ok is True


@pytest.mark.xfail(
    strict=True,
    reason="chip-level RX reads a constant line through the uio pads (the pgsim loopback of the same "
    "program passes); not yet isolated, see lcu_usb_tx/NOTES.md",
)
def test_usb_packet_through_the_host_scripts(chip_lcu):
    chip, t = chip_lcu
    guard = Guard()
    utx = load_host("lcu_usb_tx")
    urx = load_host("lcu_usb_rx")
    payload = [0xA5, 0x5A]
    tx = utx.UsbTx(chip, sm=0, path=program_json("lcu_usb_tx"), idle=guard)
    rx = urx.UsbRx(chip, sm=1, path=program_json("lcu_usb_rx"), idle=guard)
    # The TX first: its program drives the idle J on D+ and D- at its start. Until then the pins
    # read the reset state (a K), which would release the RX's wait on the first K at once.
    tx.start()
    rx.start()
    rx.expect(len(payload))  # the RX waits for the count before the packet
    tx.send_packet(payload)
    words = rx.collect(len(payload))
    pid, got, crc_ok, se0, err = urx.parse_packet(words, len(payload))
    assert pid == utx.DATA0
    assert got == payload
    assert crc_ok is True
    assert se0 is True
    assert err is False


# ---- the pure FIFO helpers (no chip) ----


def test_manchester_frame_words_match_the_format():
    mtx = load_host("lcu_manch_tx")
    words = mtx.frame_words([0x01])
    assert words[0] == (8 * 8 - 1) | ((8 * 2 - 1) << 16)
    assert words[1:9] == [0x55] * 7 + [0xD5]
    assert words[9:] == [1, 0x01]


def test_manchester_parse_words():
    mrx = load_host("lcu_manch_rx")
    assert mrx.parse_words([0x12000000, 0x34000000, 1]) == ([0x12, 0x34], True)
    assert mrx.parse_words([0x12000000, 0]) == ([0x12], False)
    with pytest.raises(ValueError):
        mrx.parse_words([])


def test_usb_frame_words_and_pid_check():
    utx = load_host("lcu_usb_tx")
    assert utx.frame_words([0xA5]) == [(8 * 1 - 1) << 1, 0x80, 0xC3, 0xA5]
    assert utx.frame_words([0x00], pid=utx.DATA1) == [(8 * 1 - 1) << 1, 0x80, 0x4B, 0x00]
    with pytest.raises(ValueError):
        utx.check_pid(0xFF)  # a run of eight 1s with the sync: not supported


def test_usb_parse_packet_flags():
    urx = load_host("lcu_usb_rx")
    words = [0xC3000000, 0xA5000000, 0x80000000, 0xC4000000, 0x0000B001, 0x01000000]
    assert urx.parse_packet(words, 1) == (0xC3, [0xA5], True, True, False)
    bad = [0xC3000000, 0xA5000000, 0x80000000, 0xC4000000, 0x0000B000, 0x05000000]
    assert urx.parse_packet(bad, 1) == (0xC3, [0xA5], False, True, True)
    with pytest.raises(ValueError):
        urx.parse_packet(words[:3], 1)
