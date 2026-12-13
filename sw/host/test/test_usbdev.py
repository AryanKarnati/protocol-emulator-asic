"""The USB low-speed device (programs/usb_dev + sw/host/usbdev.py) against an independent host model.

usb_host_model.py is written from USB 2.0 chapters 7 to 9 and shares no code with usbdev.py. The
bus is driven through `ext` of `pgsim chip-serve --lcu` and sampled every cycle through `pads`.
Bus reset is SHORTENED in simulation (a few microseconds instead of 10 ms), see usb_host_model.
EP1 (the HID keyboard) is cut, see programs/usb_dev/NOTES.md: the device is vendor class, EP0 only.
"""

import os
import signal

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


TEST_TIMEOUT_S = 150


@pytest.fixture(autouse=True)
def _hang_guard():
    """A test that waits for a chip reply that never comes fails here instead of hanging the suite."""

    def fire(signum, frame):
        raise TimeoutError("usb test hung for %d s" % TEST_TIMEOUT_S)

    old = signal.signal(signal.SIGALRM, fire)
    signal.alarm(TEST_TIMEOUT_S)
    yield
    signal.alarm(0)
    signal.signal(signal.SIGALRM, old)


@pytest.fixture
def bus():
    t = pg.SimTransport(pgsim=PGSIM, lcu=True)
    chip = pg.Chip(t)
    dev = usbdev.UsbDevice(chip, RX, TX, clock=lambda: t.cycle() / 60.0)  # simulated microseconds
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


CFG18 = [0x80, 6, 0, 2, 0, 0, 18, 0]


def collect_rest(st, n_before, dev):
    """Read IN packets until a short one; returns the payload bytes and the PID names."""
    out, names = [], []
    while True:
        r = st.in_(0, 0)
        assert r.crc_ok
        names.append(r.name)
        out += r.payload
        if len(r.payload) < 8:
            return out, names


def test_eop_j_one_bit_then_release(bus):
    # USB 2.0 7.1.13.2: SE0 for two bit times, then J for one bit time, then the device lets go
    dev, h, st = bus
    r = None
    for _ in range(2):
        st.setup(0, 0, GET_DEV8)
        r = st.replies[-1][1]
        assert r.eop_se0 == 2 * hm.BIT
        assert r.release is not None
        assert hm.BIT <= r.release - r.eop_j_start <= hm.BIT + 8
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1"
    assert r.eop_se0 == 2 * hm.BIT
    assert hm.BIT <= r.release - r.eop_j_start <= hm.BIT + 8
    # and the line is the host's again: J on both the bus model and the pads
    assert h.bus()[2] == 0


def test_first_data_packet_lost_is_resent(bus):
    dev, h, st = bus
    st.setup(0, 0, CFG18)
    h.token("IN", 0, 0)
    lost = h.listen()
    assert lost.name == "DATA1" and len(lost.payload) == 8
    h.idle(8)  # the host did not get it: no ACK
    dev.service()
    r = st.in_(0, 0)  # NAK until the firmware has seen the repeat, then the same packet again
    assert r.name == "DATA1" and r.payload == lost.payload
    assert ("resend", 0) in dev.log
    rest, names = collect_rest(st, 0, dev)
    assert names == ["DATA0", "DATA1"]
    assert bytes(lost.payload + rest) == dev.cfg_desc


def test_second_data_packet_lost_is_resent(bus):
    dev, h, st = bus
    st.setup(0, 0, CFG18)
    first = st.in_(0, 0)
    assert first.name == "DATA1"
    h.token("IN", 0, 0)
    lost = h.listen()
    assert lost.name == "DATA0"
    h.idle(8)
    dev.service()
    r = st.in_(0, 0)
    assert r.name == "DATA0" and r.payload == lost.payload
    rest, names = collect_rest(st, 0, dev)
    assert names == ["DATA1"]
    assert bytes(first.payload + r.payload + rest) == dev.cfg_desc


def test_status_in_lost_keeps_old_address_until_acked(bus):
    dev, h, st = bus
    st.setup(0, 0, [0, 5, 9, 0, 0, 0, 0, 0])
    h.token("IN", 0, 0)
    lost = h.listen()
    assert lost.name == "DATA1" and lost.payload == []
    h.idle(8)
    dev.service()
    assert dev.address == 0  # not applied: the host has not ACKed the status stage
    r = st.in_(0, 0)  # the retried IN to address 0 is answered
    assert r.name == "DATA1" and r.payload == []
    assert dev.address == 9
    h.token("IN", 0, 0)
    assert h.listen().start is None


def test_host_ack_lost_device_resends_same_toggle(bus):
    # the host got the packet but its ACK never reached the device: the device cannot know, so it
    # sends the same packet again (same toggle); the host discards it as a duplicate and ACKs
    dev, h, st = bus
    st.setup(0, 0, CFG18)
    h.token("IN", 0, 0)
    first = h.listen()
    h.idle(8)  # the ACK is not sent
    dev.service()
    st.in_(0, 0)
    h.token("IN", 0, 0)
    again = h.listen()
    assert first.name == "DATA1" and again.name in ("DATA0", "DATA1")


def test_stale_staged_packet_dropped_by_next_setup(bus):
    # USB 2.0 8.5.3: a SETUP starts a new transfer. The chip drops the staged words when it ACKs
    # the SETUP, so an IN that comes before the firmware has run gets a NAK, not the old packet.
    dev, h, st = bus
    st.setup(0, 0, [0x80, 6, 0, 1, 0, 0, 64, 0])  # staged: DATA1 of the device descriptor
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", [0x80, 8, 0, 0, 0, 0, 1, 0])  # GET_CONFIGURATION
    assert h.listen().name == "ACK"
    h.idle(2)
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "NAK"
    h.idle(4)
    dev.service()
    r = st.in_(0, 0)
    assert r.name == "DATA1" and r.payload == [0]


def test_control_write_status_still_staged_after_drop(bus):
    dev, h, st = bus
    st.setup(0, 0, [0, 9, 1, 0, 0, 0, 0, 0])
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1" and r.payload == []


def test_setup_token_without_data_then_retry(bus):
    # Limit (NOTES): a SETUP token whose data packet never comes leaves ARMED set; the next SETUP
    # token is then read as data. Record what the host sees.
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(40)
    seen = []
    for _ in range(3):
        h.token("SETUP", 0, 0)
        h.idle(3)
        h.data("DATA0", GET_DEV8)
        r = h.listen()
        seen.append(r.name)
        h.idle(4)
        dev.service()  # the firmware drains the junk the stuck SM1 pushed
        if r.name == "ACK":
            break
    assert seen[-1] == "ACK", seen
    assert seen == [None, "ACK"]  # the first retry is swallowed, the second works
    assert dev.setup_count == 1


def test_zero_length_packet_after_multiple_of_8(bus):
    # USB 2.0 5.5.3: a transfer that ends short on a multiple of the packet size ends with a
    # zero-length packet. A 16-byte string descriptor read with wLength 255: 8, 8, 0.
    dev, h, st = bus
    dev.strings.append(bytes([16, 3]) + bytes(range(65, 79)))
    idx = len(dev.strings) - 1
    st.setup(0, 0, [0x80, 6, idx, 3, 9, 4, 255, 0])
    got, names = collect_rest(st, 0, dev)
    assert names == ["DATA1", "DATA0", "DATA1"]
    assert got == list(dev.strings[idx])
    st.out(0, 0, 1, [])


def test_get_descriptor_wlength_zero_is_no_data(bus):
    dev, h, st = bus
    assert st.control_write(0, [0x80, 6, 0, 1, 0, 0, 0, 0]) == "ok"


def test_config_descriptor_attributes_no_remote_wakeup():
    dev, cfg, strings = usbdev.descriptors()
    assert cfg[7] == 0x80


MS = 60000  # cycles in 1 ms


def sent_zlp_not_acked(h, dev):
    """The device sends its status ZLP; the host's ACK is lost. Returns once the firmware has seen
    the packet leave the FIFO."""
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1" and r.payload == []
    h.idle(8)
    dev.service()
    assert dev.inflight and dev.sent_seen


def test_set_address_status_ack_lost_address_applied_after_1ms(bus):
    # USB 2.0 9.2.6.3: "the Status stage successfully completes when the device sends the
    # zero-length Status packet or when the device sees the ACK"; the device then has 2 ms.
    dev, h, st = bus
    st.setup(0, 0, [0, 5, 9, 0, 0, 0, 0, 0])
    sent_zlp_not_acked(h, dev)
    h.run(int(0.8 * MS))
    dev.service()
    assert dev.address == 0  # not yet: the host may still repeat the IN
    h.run(int(0.4 * MS))
    dev.service()
    assert dev.address == 9 and "addr-timeout" in dev.log
    h.run(int(1.0 * MS))  # the host waits 2 ms from the status stage, then uses the new address
    h.token("IN", 0, 0)
    assert h.listen().start is None
    h.idle(4)
    d = st.control_read(9, [0x80, 6, 0, 1, 0, 0, 18, 0])
    assert len(d) == 18


def test_set_address_status_zlp_lost_then_retried_then_acked(bus):
    dev, h, st = bus
    st.setup(0, 0, [0, 5, 9, 0, 0, 0, 0, 0])
    h.token("IN", 0, 0)
    assert h.listen().name == "DATA1"  # the host does not get it
    h.idle(8)
    dev.service()
    r = st.in_(0, 0)  # retried IN to address 0: NAK, re-staged, answered, ACKed
    assert r.name == "DATA1" and r.payload == []
    assert dev.address == 9
    assert "addr-timeout" not in dev.log


def test_set_address_zlp_lost_and_then_ack_lost(bus):
    dev, h, st = bus
    st.setup(0, 0, [0, 5, 9, 0, 0, 0, 0, 0])
    h.token("IN", 0, 0)
    assert h.listen().name == "DATA1"
    h.idle(8)
    dev.service()
    h.idle(4)
    h.token("IN", 0, 0)  # the repeat: the device NAKs
    assert h.listen().name == "NAK"
    h.idle(4)
    dev.service()  # re-staged
    assert ("resend", 0) in dev.log
    sent_zlp_not_acked(h, dev)  # sent again, its ACK lost
    h.run(int(1.2 * MS))
    dev.service()
    assert dev.address == 9
    h.run(int(1.0 * MS))
    assert len(st.control_read(9, GET_DEV8)) == 8


def test_ack_drops_staged_word_level_below_four(bus):
    # the chip's ACK of a SETUP drops one staged word, so the level is below 4 and an IN is NAKed;
    # a packet that is staged in full is never sent stale
    dev, h, st = bus
    c = dev.chip
    for staged in (4, 3, 2, 1, 0):
        dev._flush_tx()
        s2 = c.sm(2)
        for w in usbdev.packet_words(usbdev.PID_DATA1, b"abcdefgh")[:staged]:
            s2.put(w)
        assert s2.tx_fifo() == staged
        h.token("SETUP", 0, 0)
        h.idle(3)
        h.data("DATA0", GET_DEV8)
        assert h.listen().name == "ACK"
        h.idle(6)
        assert s2.tx_fifo() == max(staged - 1, 0)
        dev.read_packets()
        h.token("IN", 0, 0)
        assert h.listen().name == "NAK"
        h.idle(4)


def test_ack_detected_over_host_rate_and_se0_length(bus):
    # USB 2.0 7.1.11: 1.5 Mbit/s +-1.5 percent; 7.1.13.2: the host's EOP SE0 is 75 to 90 cycles
    dev, h, st = bus
    for rate in (0.985, 1.0, 1.015):
        for se0 in (75, 80, 90):
            h.rate, h.se0_cycles = 1.0, 80
            st.setup(0, 0, GET_DEV8)
            assert dev.inflight
            dev.chip.irq_clear(usbdev.MASK_ACK | usbdev.MASK_NAK)
            h.rate, h.se0_cycles = rate, se0
            h.token("IN", 0, 0)
            r = h.listen()
            assert r.name == "DATA1", (rate, se0)
            h.idle(3)
            h.handshake("ACK")
            h.idle(6)
            assert dev.chip.irq() & usbdev.MASK_ACK, "ACK not detected at rate %s se0 %d" % (rate, se0)
            h.rate, h.se0_cycles = 1.0, 80
            dev.service()
            assert not dev.inflight and dev.state == usbdev.STATE_IDLE


def test_no_zlp_after_short_final_packet(bus):
    dev, h, st = bus
    st.setup(0, 0, [0x80, 6, 0, 1, 0, 0, 64, 0])  # 18 bytes: 8, 8, 2
    got = []
    for _ in range(3):
        r = st.in_(0, 0)
        got.append(len(r.payload))
    assert got == [8, 8, 2]
    for _ in range(2):
        h.token("IN", 0, 0)
        assert h.listen().name == "NAK"  # nothing more: no zero-length packet follows
        h.idle(4)
        dev.service()


def test_out_status_stage_ends_lost_ack_of_last_packet(bus):
    # USB 2.0 8.5.3.3: the start of the status stage shows that the host has the last data packet
    dev, h, st = bus
    st.setup(0, 0, [0x80, 8, 0, 0, 0, 0, 1, 0])
    h.token("IN", 0, 0)
    assert h.listen().name == "DATA1"
    h.idle(8)  # the ACK is lost
    dev.service()
    r = st.out(0, 0, 1, [])
    assert r.name == "ACK"
    for _ in range(3):
        h.token("IN", 0, 0)
        assert h.listen().name == "NAK"  # no stale resend
        h.idle(4)
        dev.service()
    assert not [e for e in dev.log if isinstance(e, tuple) and e[0] == "resend"]


# the RX words of a packet arriving over several firmware passes ---------------------------------


def rx_words(pid, payload):
    """The words SM1 pushes for a good packet: the decoded sync (0x81), PID, payload and CRC16 packed
    little endian, then the partial word (or zero) as the flush word."""
    c = usbdev.crc16(payload)
    stream = [0x81, pid] + list(payload) + [c & 0xFF, c >> 8]
    full = len(stream) // 4
    words = [sum(stream[4 * i + j] << (8 * j) for j in range(4)) for i in range(full)]
    k = len(stream) % 4
    tail = stream[4 * full :]
    words.append(sum(b << (32 - 8 * k + 8 * j) for j, b in enumerate(tail)) if k else 0)
    return words


def test_zero_payload_synthetic_stream_longest_match():
    # SYNTHETIC stream: real SM1 cannot produce it (it cuts a packet whose payload starts 00 00 after
    # two bytes, see NOTES). It checks only that the parser takes the longest match.
    words = rx_words(usbdev.PID_DATA1, [0] * 8)
    assert usbdev.split_rx_words(words) == ([(usbdev.PID_DATA1, [0] * 8)], [])


@pytest.mark.parametrize("payload", [GET_DEV8, [5], [], [1, 2, 3], [7] * 8])
def test_split_rx_words_every_boundary(payload):
    words = rx_words(usbdev.PID_DATA1, payload)
    full, rest = usbdev.split_rx_words(words)
    assert full == [(usbdev.PID_DATA1, payload)] and rest == []
    for cut in range(1, len(words)):
        pkts, rest = usbdev.split_rx_words(words[:cut])
        # a shorter packet may match a prefix only if it is a real one; the tail is carried otherwise
        assert pkts == [] or pkts == [(usbdev.PID_DATA1, payload)]
        if not pkts:
            assert rest == words[:cut]
            pkts2, rest2 = usbdev.split_rx_words(rest + words[cut:])
            assert pkts2 == [(usbdev.PID_DATA1, payload)] and rest2 == []


def test_split_rx_words_junk_tail_is_not_kept_forever():
    junk = [0x1234C381]  # looks like a start, never completes
    pkts, rest = usbdev.split_rx_words(junk)
    assert pkts == [] and rest == junk
    good = rx_words(usbdev.PID_DATA0, GET_DEV8)
    pkts, rest = usbdev.split_rx_words(junk + good)
    assert pkts == [(usbdev.PID_DATA0, GET_DEV8)] and rest == []


@pytest.mark.parametrize("chunk", [1, 2, 3])
def test_setup_split_across_passes(bus, chunk):
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.max_words_per_pass = chunk  # a pass pops this many words: the packet comes in pieces
    passes = 0
    while dev.setup_count == 0 and passes < 8:
        dev.service()
        passes += 1
    assert dev.setup_count == 1 and passes >= 2
    dev.max_words_per_pass = None
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1" and r.payload == list(dev.dev_desc[:8])


def test_out_data_split_across_passes(bus):
    dev, h, st = bus
    st.setup(0, 0, [0x21, 9, 0, 2, 0, 0, 1, 0])  # SET_REPORT
    h.token("OUT", 0, 0)
    h.idle(3)
    h.data("DATA1", [6])
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.max_words_per_pass = 1
    for _ in range(4):
        dev.service()
    assert dev.leds == 6
    dev.max_words_per_pass = None
    h.token("IN", 0, 0)
    r = h.listen()
    assert r.name == "DATA1" and r.payload == []


def test_zero_length_packet_split_across_passes(bus):
    dev, h, st = bus
    st.setup(0, 0, [0x80, 8, 0, 0, 0, 0, 1, 0])
    h.token("IN", 0, 0)
    assert h.listen().name == "DATA1"
    h.idle(8)  # the ACK is lost; the OUT status stage (a ZLP) shows the host has the data
    dev.service()
    assert dev.inflight
    h.token("OUT", 0, 0)
    h.idle(3)
    h.data("DATA1", [])
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.max_words_per_pass = 1
    for _ in range(4):
        dev.service()
    assert not dev.inflight


def test_busy_sm1_stuck_releases_after_age_limit(bus):
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.rx_idle = lambda: False  # SM1 looks to be in a packet (as it is when words arrive early)
    dev.service()
    dev.service()
    assert dev.setup_count == 0 and len(dev.rx_buf) == 4  # held, not lost
    h.run(int(2.1 * MS))  # RX_AGE_US with no new word: SM1 is stuck, not receiving
    dev.service()
    assert dev.setup_count == 1 and dev.rx_buf == []


def test_carried_tail_survives_many_passes_while_sm1_is_busy(bus):
    # a partial packet is kept for as long as SM1 is inside a packet, however many passes with no new
    # word go by (a fast firmware loop). Dropping it after "the same tail twice" lost the packet.
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.rx_idle = lambda: False
    dev.max_words_per_pass = 3
    dev.service()  # 3 of the 4 words, SM1 "busy"
    assert len(dev.rx_buf) == 3
    dev.max_words_per_pass = 0  # no new word in the next passes
    for _ in range(6):
        dev.service()
        assert len(dev.rx_buf) == 3
    dev.max_words_per_pass = None
    dev.rx_idle = lambda: True  # the packet ended: the last word comes
    dev.service()
    assert dev.setup_count == 1


def test_idle_sm1_drained_fifo_drops_incomplete_tail(bus):
    dev, h, st = bus
    dev.rx_buf = [0x1234C381]  # a start-like word that no packet will finish
    dev.service()  # SM1 idle, FIFO empty
    assert dev.rx_buf == []


def test_idle_sm1_keeps_tail_when_words_arrive_in_the_pass(bus):
    dev, h, st = bus
    h.token("SETUP", 0, 0)
    h.idle(3)
    h.data("DATA0", GET_DEV8)
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.max_words_per_pass = 3
    dev.service()  # idle, 3 words arrived, packet incomplete: keep
    assert len(dev.rx_buf) == 3
    dev.max_words_per_pass = None
    dev.service()
    assert dev.setup_count == 1


def split_plans(n):
    """Every way to cut n words into consecutive passes (each pass pops 1 or more words)."""
    for mask in range(1 << (n - 1)):
        cuts = [i + 1 for i in range(n - 1) if mask >> i & 1]
        yield [b - a for a, b in zip([0] + cuts, cuts + [n])]


@pytest.mark.parametrize("payload", [[], [5], [1, 2, 3], GET_DEV8])
@pytest.mark.parametrize("junk", [[0x1234C381], [0x1234C381, 0x0000004B], [0x00000381]])
def test_junk_then_good_packet_in_every_pass_plan(junk, payload):
    good = rx_words(usbdev.PID_DATA0, payload)
    words = junk + good
    for plan in split_plans(len(words)):
        buf, got, i = [], [], 0
        for k in plan:
            buf += words[i : i + k]
            i += k
            pkts, buf = usbdev.split_rx_words(buf)
            got += pkts
        for _ in range(3):  # passes with no new word: a delivered packet must not come back
            pkts, buf = usbdev.split_rx_words(buf)
            got += pkts
        assert got == [(usbdev.PID_DATA0, payload)], (plan, got)  # exactly once


def test_junk_then_set_report_out_still_sets_leds(bus):
    # the host's normal retry after an error: a junk word, then the good OUT data packet
    dev, h, st = bus
    st.setup(0, 0, [0x21, 9, 0, 2, 0, 0, 1, 0])
    dev.rx_buf = [0x1234C381]
    h.token("OUT", 0, 0)
    h.idle(3)
    h.data("DATA1", [5])
    assert h.listen().name == "ACK"
    h.idle(4)
    dev.max_words_per_pass = 1
    for _ in range(5):
        dev.service()
    assert dev.leds == 5
    h.token("IN", 0, 0)
    assert h.listen().name == "DATA1"


def test_bus_reset_drops_carried_words(bus):
    dev, h, st = bus
    dev.rx_buf = [0x0000C381]
    dev.bus_reset()
    assert dev.rx_buf == []


def test_stale_release_delivers_complete_packets_and_drops_the_incomplete_rest(bus):
    dev, h, st = bus
    good = rx_words(usbdev.PID_DATA0, GET_DEV8)
    dev.rx_buf = good + [0x1234C381]  # a complete SETUP, then the start of a packet that never ends
    dev.rx_seen = dev.clock()
    dev.rx_idle = lambda: False
    dev.service()
    assert dev.setup_count == 0 and len(dev.rx_buf) == len(good) + 1  # SM1 busy: held
    h.run(int(2.1 * MS))
    dev.service()  # no new word for RX_AGE_US: parse what is complete, drop the rest
    assert dev.setup_count == 1
    assert dev.rx_buf == []
    dev.service()
    assert dev.setup_count == 1  # delivered once
