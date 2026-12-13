"""The USB low-speed device (programs/usb_dev + sw/host/usbdev.py) against an independent host model.

usb_host_model.py is written from USB 2.0 chapters 7 to 9 and shares no code with usbdev.py. The
bus is driven through `ext` of `pgsim chip-serve --lcu` and sampled every cycle through `pads`.
Bus reset is SHORTENED in simulation (a few microseconds instead of 10 ms), see usb_host_model.
EP1 (the HID keyboard) is cut, see programs/usb_dev/NOTES.md: the device is vendor class, EP0 only.
"""

import os

import pytest

import polyglot as pg
import usbdev
import usb_host_model as hm

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
PGSIM = os.path.join(REPO, "_build", "default", "sw", "pgsim", "cli", "pgsim_cli.exe")
RX = os.path.join(REPO, "programs", "usb_dev", "usb_rx.json")
TX = os.path.join(REPO, "programs", "usb_dev", "usb_tx.json")

pytestmark = pytest.mark.skipif(not os.path.exists(PGSIM), reason="build pgsim first (dune build --root .)")

# response window, USB 2.0 7.1.18.1: 2 to 6.5 bit times after the SE0 to J of the host EOP
MIN_DELAY, MAX_DELAY = 2 * hm.BIT, 260
GET_DEV8 = [0x80, 6, 0, 1, 0, 0, 8, 0]


@pytest.fixture
def bus():
    t = pg.SimTransport(pgsim=PGSIM, lcu=True)
    chip = pg.Chip(t)
    dev = usbdev.UsbDevice(chip, RX, TX)
    dev.start()
    host = hm.Host(t)
    st = hm.Stack(host, dev.service)
    host.idle(20)
    yield dev, host, st
    t.close()


def in_window(r):
    assert r.start is not None, "no reply"
    assert MIN_DELAY <= r.delay <= MAX_DELAY, "reply after %d cycles" % r.delay


def expect_syms(r, bits):
    """The reply is exactly sync + bits, stuffed and NRZI coded, then SE0 for two bit times."""
    assert r.syms == hm.packet_symbols(bits)
    assert r.eop_se0 == 2 * hm.BIT
    assert r.stuff_ok


def test_math_vectors():
    # USB 2.0 8.3.5: a token field with its CRC5 leaves the residual 01100b; the device stack's
    # CRC16 sends the same bits as the host model's
    bits = hm.token_bits("SETUP", 0x15, 0xA)[8:]
    r = 0x1F
    for b in bits:
        top = (r >> 4) & 1
        r = (r << 1) & 0x1F
        if top ^ b:
            r ^= 0x05
    assert r == 0b01100
    c = usbdev.crc16([0x80, 6, 0, 1, 0, 0, 8, 0])
    assert hm.byte_bits([c & 0xFF, c >> 8]) == hm.crc16_bits(hm.byte_bits([0x80, 6, 0, 1, 0, 0, 8, 0]))


def test_setup_ack_bit_exact(bus):
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    r = h.listen()
    in_window(r)
    expect_syms(r, hm.handshake_bits("ACK"))
    assert r.name == "ACK"


def test_nak_when_nothing_staged(bus):
    dev, h, st = bus
    h.token("IN", 0, 0)
    r = h.listen()
    in_window(r)
    expect_syms(r, hm.handshake_bits("NAK"))


def test_in_data_bit_exact(bus):
    dev, h, st = bus
    st.setup(0, 0, GET_DEV8)
    h.token("IN", 0, 0)
    r = h.listen()
    in_window(r)
    exp = list(dev.dev_desc[:8])
    expect_syms(r, hm.data_bits("DATA1", exp))
    assert r.crc_ok and r.payload == exp


def test_response_time_all_replies(bus):
    dev, h, st = bus
    st.reset()
    d = st.control_read(0, [0x80, 6, 0, 1, 0, 0, 18, 0])
    assert len(d) == 18
    assert st.control_write(0, [0, 5, 9, 0, 0, 0, 0, 0]) == "ok"
    delays = [r.delay for w, r in st.replies if r.start is not None]
    assert len(delays) >= 7
    for d in delays:
        assert MIN_DELAY <= d <= MAX_DELAY
    # the host timeout of 7.1.19.1 is 16 to 18 bit times: far beyond
    assert max(delays) < 16 * hm.BIT


def test_enumeration_linux_like(bus):
    dev, h, st = bus
    st.reset()
    d8 = st.control_read(0, GET_DEV8)
    assert d8[:2] == [18, 1] and d8[7] == 8
    st.reset()
    assert st.control_write(0, [0, 5, 5, 0, 0, 0, 0, 0]) == "ok"
    assert dev.address == 5
    d18 = st.control_read(5, [0x80, 6, 0, 1, 0, 0, 18, 0])
    assert d18[8] | (d18[9] << 8) == usbdev.VID
    assert d18[10] | (d18[11] << 8) == usbdev.PID
    cfg = st.control_read(5, [0x80, 6, 0, 2, 0, 0, 9, 0])
    assert cfg[:2] == [9, 2]
    full = st.control_read(5, [0x80, 6, 0, 2, 0, 0, cfg[2] | (cfg[3] << 8), 0])
    assert bytes(full) == dev.cfg_desc
    for i in range(3):
        s = st.control_read(5, [0x80, 6, i, 3, 9, 4, 255, 0])
        assert s[1] == 3
    assert st.control_write(5, [0, 9, 1, 0, 0, 0, 0, 0]) == "ok"
    assert st.control_read(5, [0x80, 8, 0, 0, 0, 0, 1, 0]) == [1]
    assert st.control_read(5, [0x80, 0, 0, 0, 0, 0, 2, 0]) == [0, 0]


def test_old_address_ignored_after_set_address(bus):
    dev, h, st = bus
    assert st.control_write(0, [0, 5, 5, 0, 0, 0, 0, 0]) == "ok"
    # address 0 and a third address get no reply at all
    for a in (0, 6):
        h.token("SETUP", a, 0)
        h.idle(3)
        h.data("DATA0", GET_DEV8)
        assert h.listen().start is None
        h.idle(4)
        h.token("IN", a, 0)
        assert h.listen().start is None
        h.idle(4)


def test_wrong_endpoint_ignored(bus):
    dev, h, st = bus
    for tok in ("SETUP", "OUT"):
        h.token(tok, 0, 1)
        h.idle(3)
        h.data("DATA0", GET_DEV8)
        assert h.listen().start is None
        h.idle(4)
    h.token("IN", 0, 1)
    assert h.listen().start is None


def test_bad_crc16_no_reply_and_recovery(bus):
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8, bad_crc=True)
    assert h.listen().start is None
    h.idle(6)
    dev.service()
    assert dev.setup_count == 0
    # the device recovers: a good SETUP is acknowledged
    st.setup(0, 0, GET_DEV8)
    assert dev.setup_count == 1


def test_bad_crc5_ignored(bus):
    dev, h, st = bus
    h.token("SETUP", 0, 0, bad_crc=True)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    assert h.listen().start is None
    h.idle(6)
    dev.service()
    assert dev.setup_count == 0
    h.token("IN", 0, 0, bad_crc=True)
    assert h.listen().start is None


def test_keep_alive_eops_tolerated(bus):
    dev, h, st = bus
    for _ in range(3):
        h.eop()
        h.idle(30)
    st.setup(0, 0, GET_DEV8)
    h.eop()
    h.idle(10)
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1" and r.crc_ok


def test_nak_then_retry_with_data(bus):
    dev, h, st = bus
    st.setup(0, 0, [0x21, 9, 0, 2, 0, 0, 1, 0])  # SET_REPORT, OUT data stage follows
    h.token("OUT", 0, 0)
    h.idle(3)
    h.data("DATA1", [3])
    r = h.listen()
    assert r.name == "ACK"
    h.idle(4)
    dev.service()
    assert dev.leds == 3
    # status IN stage: NAK until the firmware stages it is not needed here (staged by service)
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1" and r.payload == []


def test_nak_before_firmware_stages(bus):
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    assert h.listen().name == "ACK"
    h.idle(4)
    # firmware has not run yet: IN gets NAK, as many times as the host asks
    for _ in range(3):
        h.token("IN", 0, 0)
        r = h.listen()
        assert r.name == "NAK"
        h.idle(4)
    dev.service()
    h.token("IN", 0, 0)
    assert h.listen().name == "DATA1"


def test_stall_for_unknown_request(bus):
    dev, h, st = bus
    assert st.control_read(0, [0x80, 99, 0, 0, 0, 0, 8, 0]) == "STALL"
    h.idle(4)
    r = st.replies[-1][1]
    expect_syms(r, hm.handshake_bits("STALL"))
    assert st.control_write(0, [0x40, 7, 0, 0, 0, 0, 0, 0]) == "STALL"


def test_set_report_led_byte(bus):
    dev, h, st = bus
    assert st.control_write(0, [0x21, 9, 0, 2, 0, 0, 1, 0], [0x05]) == "ok"
    assert dev.leds == 5
    assert st.control_write(0, [0x21, 0x0A, 0, 0, 0, 0, 0, 0]) == "ok"
    assert st.control_write(0, [0x21, 0x0B, 0, 0, 0, 0, 0, 0]) == "ok"


def test_data_toggle_sequence(bus):
    dev, h, st = bus
    d = st.control_read(0, [0x80, 6, 0, 2, 0, 0, 18, 0])  # config descriptor, 18 bytes: 3 packets
    assert len(d) == 18
    names = [r.name for w, r in st.replies if w == "in" and r.name and r.name.startswith("DATA")]
    assert names == ["DATA1", "DATA0", "DATA1"]


def test_device_own_traffic_not_seen_as_host(bus):
    dev, h, st = bus
    # back to back transactions with the minimum host gap: the device's own reply on the bus must
    # not be taken as a token or data
    st.GAP = 2
    for _ in range(4):
        st.setup(0, 0, GET_DEV8)
        r = st.in_(0, 0)
        assert r.name == "DATA1"
        st.out(0, 0, 1, [])
        dev.service()
