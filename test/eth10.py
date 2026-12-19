# SPDX-License-Identifier: Apache-2.0
#
# 10BASE-T receiver model, pure Python (protocols block 6, tests lane B).
#
# Written from IEEE 802.3 (10BASE-T and the frame format). The standard is not available
# offline: no subclause numbers are cited, and every 10BASE-T number here is UNVERIFIED. The Manchester polarity used here is the one that IEEE 802.3 is
# quoted as using (Wikipedia, "Manchester code", "Conventions for representation of data"):
# a logic 1 is a low-to-high transition at the middle of the bit cell, a logic 0 is a
# high-to-low transition. This is stated in the docstring of manchester_decode and is the
# first thing to check against the standard when the text is available.
#
# Nothing here reads the programs, pgsim or the RTL. The FCS is checked with zlib.crc32, and
# the IPv4 and UDP parsers are written from RFC 791 and RFC 768.
#
# Samples: a list of logic levels (0 or 1) at a fixed rate, one per sample. For the chip tests
# the sample is one clock cycle (60 MHz). For a differential pair, the caller passes the
# levels of TD+ and TD- separately and the decoder uses their difference (see diff_levels).

import zlib

PREAMBLE_BYTE = 0xAA  # 7 of these, then the SFD (IEEE 802.3 frame format; unverified against the standard)
SFD_BYTE = 0xD5


def diff_levels(td_plus, td_minus):
    """Differential level from TD+ and TD-: +1 when TD+ is high and TD- is low, -1 the reverse,
    0 when they are equal (the two-wire 10BASE-T drive). Returns a list of -1, 0, 1."""
    return [(p - m) for p, m in zip(td_plus, td_minus)]


def manchester_encode_bits(bits, half_samples):
    """Bits to a level sequence, `half_samples` samples per half-bit. A 1 is low then high; a 0
    is high then low (the 802.3 convention given in the module comment)."""
    out = []
    for b in bits:
        first, second = (0, 1) if b else (1, 0)
        out += [first] * half_samples + [second] * half_samples
    return out


def bytes_to_bits_lsb(data):
    bits = []
    for byte in data:
        bits += [(byte >> i) & 1 for i in range(8)]
    return bits


def manchester_decode(levels, cell_samples, start=None):
    """Decode a Manchester sample stream to bits. `cell_samples` is the bit-cell length in
    samples. The first transition of `start` (or of the stream) is the cell boundary of the
    first cell. Each cell's bit is found from the sample at 1/4 and 3/4 of the cell: low then
    high is 1, high then low is 0. A cell with no transition at mid-cell is a decode error
    (returned as None in the list, so the caller can count them).

    Returns (bits, errors) where errors is the number of cells with no mid-cell transition.
    """
    n = len(levels)
    if start is None:
        # Every Manchester cell has a transition at its middle, so the first transition is
        # at a cell boundary or at a mid-cell. Its phase modulo the cell length gives the grid.
        first = None
        for i in range(1, n):
            if levels[i] != levels[i - 1]:
                first = i
                break
        if first is None:
            start = 0
        else:
            # The first transition is at a boundary or at a mid-cell: try both grids and keep
            # the one with fewer cells that have no mid-cell transition.
            cands = [first % cell_samples, (first - cell_samples // 2) % cell_samples]
            start = min(cands, key=lambda s: manchester_decode(levels, cell_samples, s)[1])
    bits = []
    errors = 0
    cell = 0
    while True:
        a = start + cell * cell_samples + cell_samples // 4
        b = start + cell * cell_samples + (3 * cell_samples) // 4
        if b >= n:
            break
        la, lb = levels[a], levels[b]
        if la == 0 and lb == 1:
            bits.append(1)
        elif la == 1 and lb == 0:
            bits.append(0)
        else:
            errors += 1
            bits.append(None)
        cell += 1
    return bits, errors


def find_frame_start(bits):
    """Index of the first bit after the SFD, or None. The SFD is the byte 0xD5 sent LSB first,
    after at least one 0xAA byte (the preamble, IEEE 802.3 frame format; unverified against the standard)."""
    sfd = bytes_to_bits_lsb([SFD_BYTE])
    n = len(bits)
    for i in range(0, n - 8 + 1):
        if bits[i:i + 8] == sfd:
            # the byte before the SFD must be a preamble byte: alternating bits (0xAA or 0x55,
            # which the chip programs send in either form)
            if i >= 8 and any(b is None for b in bits[i - 8:i]):
                continue
            if i >= 8 and any(bits[j] == bits[j + 1] for j in range(i - 8, i - 1)):
                continue
            return i + 8
    return None


def bits_to_bytes_lsb(bits):
    if any(b is None for b in bits):
        raise ValueError("undecodable cell in frame")
    out = bytearray()
    for i in range(0, len(bits) - len(bits) % 8, 8):
        out.append(sum(bits[i + j] << j for j in range(8)))
    return bytes(out)


def check_fcs(frame_bytes):
    """frame_bytes = everything from the first byte after the SFD to the end of the FCS.
    The last 4 bytes are the FCS, sent LSB first, equal to zlib.crc32 of the covered bytes
    (IEEE 802.3 FCS: CRC-32, the zlib definition). Returns (ok, body)."""
    if len(frame_bytes) < 4:
        return False, b""
    body, fcs = frame_bytes[:-4], frame_bytes[-4:]
    want = zlib.crc32(body) & 0xFFFFFFFF
    got = int.from_bytes(fcs, "little")
    return want == got, body


def ipv4_checksum(header):
    """One's complement sum of 16-bit words over the header (RFC 791). A valid header with its
    checksum field included sums to 0xFFFF, so the function returns 0 when the header is good."""
    if len(header) % 2:
        header = header + b"\x00"
    s = 0
    for i in range(0, len(header), 2):
        s += (header[i] << 8) | header[i + 1]
    while s >> 16:
        s = (s & 0xFFFF) + (s >> 16)
    return (~s) & 0xFFFF


def parse_ethernet_ii(body):
    """Ethernet II header (IEEE 802.3 frame format and the Ethernet II (DIX) header): destination, source (6 each),
    EtherType (2, big endian). Returns a dict."""
    if len(body) < 14:
        raise ValueError("frame shorter than an Ethernet II header")
    return {
        "dst": body[0:6],
        "src": body[6:12],
        "ethertype": (body[12] << 8) | body[13],
        "payload": body[14:],
    }


def parse_ipv4_udp(payload):
    """IPv4 (RFC 791) then UDP (RFC 768). Checks the IPv4 header checksum. The UDP checksum is
    returned as found, and checked when it is non-zero (RFC 768 pseudo-header)."""
    if len(payload) < 20:
        raise ValueError("IPv4 header too short")
    ver_ihl = payload[0]
    if ver_ihl >> 4 != 4:
        raise ValueError("not IPv4")
    ihl = (ver_ihl & 0xF) * 4
    if ihl < 20 or len(payload) < ihl:
        raise ValueError("bad IPv4 header length")
    total_len = (payload[2] << 8) | payload[3]
    proto = payload[9]
    hdr_ok = ipv4_checksum(payload[:ihl]) == 0
    src = payload[12:16]
    dst = payload[16:20]
    out = {
        "ihl": ihl,
        "total_len": total_len,
        "proto": proto,
        "src": src,
        "dst": dst,
        "header_checksum_ok": hdr_ok,
    }
    if proto == 17:
        seg = payload[ihl:total_len]
        if len(seg) < 8:
            raise ValueError("UDP header too short")
        udp_len = (seg[4] << 8) | seg[5]
        udp_sum = (seg[6] << 8) | seg[7]
        out.update(
            sport=(seg[0] << 8) | seg[1],
            dport=(seg[2] << 8) | seg[3],
            udp_len=udp_len,
            udp_checksum=udp_sum,
            data=seg[8:udp_len],
        )
        if udp_sum:
            pseudo = src + dst + bytes([0, 17]) + bytes([seg[4], seg[5]])
            out["udp_checksum_ok"] = ipv4_checksum(pseudo + seg[:udp_len]) == 0
    return out


def decode_frame(levels, cell_samples):
    """A whole frame from a level stream: Manchester decode, SFD search, FCS check.
    Returns a dict with the frame body (after the SFD, minus the FCS), the FCS result and the
    decode error count. Raises ValueError when there is no SFD."""
    bits, errors = manchester_decode(levels, cell_samples)
    start = find_frame_start(bits)
    if start is None:
        raise ValueError("no SFD")
    body_bits = bits[start:]
    # The frame ends at the first cell with no mid-cell transition (the idle line). Cells after
    # it are idle, not errors.
    if None in body_bits:
        cut = body_bits.index(None)
        errors = 0
        body_bits = body_bits[:cut]
    body_bits = body_bits[: len(body_bits) - len(body_bits) % 8]
    raw = bits_to_bytes_lsb(body_bits)
    ok, body = check_fcs(raw)
    return {"fcs_ok": ok, "body": body, "decode_errors": errors, "raw_len": len(raw)}


# ---------------------------------------------------------------------------
# Link test pulses (IEEE 802.3 10BASE-T normal link pulse, unverified numbers): one NLP is a
# positive pulse of about 100 ns, repeated about every 16 ms. Measured here from a level
# stream of `sample_ns` nanoseconds per sample.
# ---------------------------------------------------------------------------
def pulse_measure(levels, sample_ns):
    """Returns (widths_ns, intervals_ns): each high pulse's width, and the time between the
    starts of consecutive high pulses."""
    widths, starts = [], []
    i = 0
    n = len(levels)
    while i < n:
        if levels[i]:
            j = i
            while j < n and levels[j]:
                j += 1
            widths.append((j - i) * sample_ns)
            starts.append(i * sample_ns)
            i = j
        else:
            i += 1
    intervals = [b - a for a, b in zip(starts, starts[1:])]
    return widths, intervals


def gaps_between_frames(levels, sample_ns, min_idle_ns):
    """Idle gaps (ns) of at least min_idle_ns with no transition: the inter-frame gap and TP_IDL
    style idles (IEEE 802.3 interpacket gap of 9.6 us, unverified). Returns the list."""
    gaps = []
    last = None
    for i in range(1, len(levels)):
        if levels[i] != levels[i - 1]:
            if last is not None and (i - last) * sample_ns >= min_idle_ns:
                gaps.append((i - last) * sample_ns)
            last = i
    return gaps
