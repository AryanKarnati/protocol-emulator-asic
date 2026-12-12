# SPDX-License-Identifier: Apache-2.0
#
# 10BASE-T receiver model on the chip's pins (protocols block 6, tests lane B, phase 1).
# The model is eth10.py: Manchester decode, SFD search, FCS by zlib.crc32, Ethernet II, IPv4
# (header checksum) and UDP. It is written from IEEE 802.3 clause 14 and clause 3, whose text
# was not available, so the section numbers and the polarity convention are unverified (see
# eth10.py).
#
# Validation on the chip: programs/lcu_manch_tx sends a frame on pin 11 at 1 Mbit/s (60 cycles
# per bit, IEEE 802.3 polarity). The receiver model decodes the pin and must recover the
# preamble, the SFD, the length byte, the payload and a good FCS. The chip has no 10 Mbit/s
# transmitter yet (the 10BASE-T showcase is phase 2), so this checks the decoder at the rate
# the chip can make now. TD- is not on a pin of that program; the differential is the pin and
# its complement (diff_levels), which is what a single-ended TD+ and an inverted TD- give.
#
# Pure self-checks (no chip): an Ethernet II + IPv4 + UDP broadcast frame is encoded at
# 60 samples per bit, decoded and parsed; a corrupted frame fails the FCS; a bad IPv4 checksum
# is caught; the link-pulse and idle measurements are run on a synthetic waveform.

import struct
import zlib

import cocotb
from cocotb.triggers import ClockCycles, ReadOnly, RisingEdge

import eth10 as e
from proto_common import enable, push_tx, start
from test import GATES
from test_proto_lcu import install, load_prog, manch_tx_words  # helpers only

CELL = 60  # samples per bit at 1 Mbit/s with the 60 MHz clock


def lcu_test(fn):
    return cocotb.test(skip=GATES, timeout_time=40_000_000, timeout_unit="ns")(fn)


def ip_header(total_len, proto, src, dst):
    h = bytearray([0x45, 0, total_len >> 8, total_len & 0xFF, 0, 0, 0, 0, 64, proto, 0, 0])
    h += bytes(src) + bytes(dst)
    c = e.ipv4_checksum(bytes(h))
    h[10], h[11] = c >> 8, c & 0xFF
    return bytes(h)


def broadcast_udp_frame(payload, sport=5000, dport=6000):
    """Ethernet II, IPv4 and UDP, all written here from RFC 791 and RFC 768 (not the programs)."""
    udp_len = 8 + len(payload)
    udp = struct.pack(">HHHH", sport, dport, udp_len, 0) + payload
    ip = ip_header(20 + udp_len, 17, [192, 168, 0, 1], [255, 255, 255, 255]) + udp
    eth = b"\xff" * 6 + bytes([0x02, 0x00, 0x00, 0x00, 0x00, 0x01]) + b"\x08\x00" + ip
    fcs = zlib.crc32(eth) & 0xFFFFFFFF
    return eth + fcs.to_bytes(4, "little")


def wire_levels(frame, cell=CELL):
    """Preamble (7 x 0x55), SFD, then the frame, as Manchester samples."""
    wire = bytes([0x55] * 7) + bytes([0xD5]) + frame
    return e.manchester_encode_bits(e.bytes_to_bits_lsb(wire), cell // 2)


@lcu_test
async def test_eth_model_round_trip_udp_broadcast(dut):
    payload = b"polyglot udp broadcast"
    frame = broadcast_udp_frame(payload)
    d = e.decode_frame(wire_levels(frame), CELL)
    assert d["fcs_ok"] and d["decode_errors"] == 0, d
    assert d["body"] == frame[:-4], "decoded body differs from the frame"
    p = e.parse_ethernet_ii(d["body"])
    assert p["ethertype"] == 0x0800 and p["dst"] == b"\xff" * 6, p
    ipd = e.parse_ipv4_udp(p["payload"])
    assert ipd["header_checksum_ok"] and ipd["proto"] == 17, ipd
    assert ipd["dst"] == b"\xff\xff\xff\xff" and ipd["dport"] == 6000, ipd
    assert ipd["data"] == payload and ipd["udp_len"] == 8 + len(payload), ipd
    print("eth10: UDP broadcast frame decoded, FCS, IPv4 and UDP checked")


@lcu_test
async def test_eth_model_rejects_bad_fcs_and_ip_checksum(dut):
    frame = bytearray(broadcast_udp_frame(b"abc"))
    bad = bytearray(frame)
    bad[20] ^= 0x04  # one bit in the payload area
    assert not e.decode_frame(wire_levels(bytes(bad)), CELL)["fcs_ok"], "bad FCS passed"
    # an IPv4 header with a wrong checksum but a correct FCS
    eth_hdr = bytes(frame[:14])
    ip = bytearray(frame[14:-4])
    ip[10] ^= 0x01
    good_fcs = (zlib.crc32(eth_hdr + bytes(ip)) & 0xFFFFFFFF).to_bytes(4, "little")
    d = e.decode_frame(wire_levels(eth_hdr + bytes(ip) + good_fcs), CELL)
    assert d["fcs_ok"], "FCS should pass when only the IP checksum is wrong"
    assert not e.parse_ipv4_udp(e.parse_ethernet_ii(d["body"])["payload"])["header_checksum_ok"]
    print("eth10: bad FCS and bad IPv4 checksum both caught")


@lcu_test
async def test_eth_model_link_pulse_and_idle_measurement(dut):
    """Synthetic waveform: 100 ns pulses (2 samples at 50 ns) every 2000 ns, and a 9.6 us idle
    between two frames. The measurement functions must return those widths and gaps."""
    sample_ns = 50
    lv = []
    for k in range(40):
        lv += [0] * 38 + [1] * 2  # one 100 ns pulse every 2 us
    widths, intervals = e.pulse_measure(lv, sample_ns)
    assert all(w == 100 for w in widths), widths[:5]
    assert all(i == 2000 for i in intervals), intervals[:5]
    gap_wave = [1, 0] * 20 + [1] * 192 + [0, 1] * 20  # 192 samples at 50 ns = 9.6 us
    gaps = e.gaps_between_frames(gap_wave, sample_ns, 9000)
    assert gaps == [9600], gaps
    print("eth10: link pulse width and interval, and a 9.6 us gap, measured on the synthetic wave")


async def sample_pin11(dut, log):
    while True:
        await RisingEdge(dut.clk)
        await ReadOnly()
        log.append(int(dut.probe_pin11.value))


@lcu_test
async def test_eth_model_decodes_lcu_manch_tx_on_chip(dut):
    """programs/lcu_manch_tx on pin 11: the receiver model recovers the frame (1 Mbit/s here)."""
    link = await start(dut)
    prog = load_prog("lcu_manch_tx")
    await install(link, 0, prog)
    log = []
    task = cocotb.start_soon(sample_pin11(dut, log))
    words = manch_tx_words([0x01, 0x02, 0x03, 0xFE])
    for w in words[:4]:
        await push_tx(link, 0, w)
    await enable(link, 1)
    for w in words[4:]:
        await push_tx(link, 0, w)
    await ClockCycles(dut.clk, 64 * CELL + 8 * 8 * CELL + 2000)
    task.cancel()
    d = e.decode_frame(log, CELL)  # the single-ended pin, see the module comment
    body = d["body"]
    assert d["fcs_ok"], f"FCS failed; {d['decode_errors']} undecodable cells"
    assert body == bytes([4, 0x01, 0x02, 0x03, 0xFE]), body.hex()
    print("eth10: lcu_manch_tx frame on pin 11 decoded, FCS ok")
