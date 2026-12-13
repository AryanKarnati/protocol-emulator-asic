"""An independent 10BASE-T wire decoder for the eth_udp_tx tests (this lane only).

Input: the TD+ and TD- levels, one pair per chip cycle at 60 MHz, as sampled from the pads of
`pgsim chip-serve`. Nothing here is shared with the library (sw/host/ethernet.py); the frame
parser below is written from the IPv4 and UDP field layouts (RFC 791, RFC 768), not from it.

Manchester per IEEE 802.3 (LCU convention MANCH_INV 0): a bit is one 6-cycle cell, 3 cycles per
half. A 1 is low then high (a low-to-high transition at mid-cell); a 0 is high then low. The
transmitted bits of each byte are LSB first (802.3 clause 3, octet bit order).
"""

import zlib

CELL = 6
HALF = 3


def first_rise(td_plus, start=0):
    """Index of the first 0 -> 1 transition of TD+ at or after start, or None."""
    for i in range(max(start, 1), len(td_plus)):
        if td_plus[i - 1] == 0 and td_plus[i] == 1:
            return i
    return None


def check_differential(td_plus, td_minus, lo, hi):
    """Every cycle in [lo, hi) must have TD- = NOT TD+ (DIFF) when the pair is driven."""
    for i in range(lo, hi):
        if td_plus[i] == td_minus[i]:
            return i
    return None


def decode_bits(td_plus, first_bit_start, n_bits):
    """Decode n_bits Manchester cells from the cell that starts at first_bit_start.

    Returns the list of bits, or raises ValueError at the first cell without a mid-cell transition.
    """
    bits = []
    for k in range(n_bits):
        s = first_bit_start + CELL * k
        a = td_plus[s + 1]  # first half, sampled one cycle after the cell start
        b = td_plus[s + HALF + 1]  # second half
        if a == 0 and b == 1:
            bits.append(1)
        elif a == 1 and b == 0:
            bits.append(0)
        else:
            raise ValueError("no mid-cell transition at cycle %d (cell %d)" % (s, k))
    return bits


def bits_to_bytes_lsb(bits):
    out = bytearray()
    for i in range(0, len(bits) - len(bits) % 8, 8):
        b = 0
        for j in range(8):
            b |= bits[i + j] << j
        out.append(b)
    return bytes(out)


def find_frame(td_plus, td_minus=None):
    """Locate the preamble and SFD and return (first_cell_cycle, frame_bytes_with_fcs, end_cycle).

    The line idles low, so the preamble's first bit (1, low then high) gives the first 0 -> 1
    transition at its mid-cell, three cycles after the cell start. The SFD is the byte 0xD5 after at
    least 6 preamble bytes of 0x55 (the decoder checks the 0x55 run and the SFD, then the frame
    bytes follow).
    """
    rise = first_rise(td_plus)
    if rise is None:
        raise ValueError("no frame: TD+ never rises")
    start = rise - HALF
    # Decode all cells up to the end of the run of cells that have a mid-cell transition.
    bits = []
    k = 0
    end = start
    while True:
        s = start + CELL * k
        if s + HALF + 1 >= len(td_plus):
            break
        a, b = td_plus[s + 1], td_plus[s + HALF + 1]
        if a == 0 and b == 1:
            bits.append(1)
        elif a == 1 and b == 0:
            bits.append(0)
        else:
            break
        k += 1
        end = s + CELL
    data = bits_to_bytes_lsb(bits)
    sfd = data.find(b"\xd5")
    if sfd < 7 or data[:7] != b"\x55" * 7:
        raise ValueError("preamble is not 7 x 0x55 then 0xD5")
    eth = data[sfd + 1 :]
    # Keep only whole bytes; the last cell before idle ends the frame.
    return start, eth, end


def ipv4_checksum_ok(header):
    s = 0
    for i in range(0, len(header), 2):
        s += (header[i] << 8) | header[i + 1]
    while s >> 16:
        s = (s & 0xFFFF) + (s >> 16)
    return s == 0xFFFF


def udp_checksum_ok(src_ip, dst_ip, udp):
    pseudo = bytes(src_ip) + bytes(dst_ip) + bytes([0, 17, (len(udp) >> 8) & 0xFF, len(udp) & 0xFF])
    data = pseudo + bytes(udp)
    if len(data) % 2:
        data += b"\x00"
    s = 0
    for i in range(0, len(data), 2):
        s += (data[i] << 8) | data[i + 1]
    while s >> 16:
        s = (s & 0xFFFF) + (s >> 16)
    return s == 0xFFFF


def parse_frame(eth_with_fcs):
    """Split a frame that still has its 4-byte FCS. Checks the FCS with zlib.crc32 and parses the
    Ethernet, IPv4 and UDP headers by their field offsets.

    Returns a dict. Raises ValueError on a short frame or a bad FCS.
    """
    if len(eth_with_fcs) < 64:
        raise ValueError("frame shorter than 64 bytes including FCS: %d" % len(eth_with_fcs))
    body, fcs = eth_with_fcs[:-4], eth_with_fcs[-4:]
    crc_ok = zlib.crc32(body) & 0xFFFFFFFF == int.from_bytes(fcs, "little")
    dst = body[0:6]
    src = body[6:12]
    ethertype = (body[12] << 8) | body[13]
    ip = body[14:]
    total_len = (ip[2] << 8) | ip[3]
    ihl = (ip[0] & 0x0F) * 4
    ip_hdr = ip[:ihl]
    src_ip = ip[12:16]
    dst_ip = ip[16:20]
    udp = ip[ihl:total_len]
    src_port = (udp[0] << 8) | udp[1]
    dst_port = (udp[2] << 8) | udp[3]
    udp_len = (udp[4] << 8) | udp[5]
    payload = udp[8:udp_len]
    return {
        "fcs_ok": crc_ok,
        "dst_mac": dst,
        "src_mac": src,
        "ethertype": ethertype,
        "ip_version": ip[0] >> 4,
        "ip_ihl": ihl,
        "ip_total_length": total_len,
        "ip_proto": ip[9],
        "ip_checksum_ok": ipv4_checksum_ok(ip_hdr),
        "ip_src": src_ip,
        "ip_dst": dst_ip,
        "udp_src_port": src_port,
        "udp_dst_port": dst_port,
        "udp_length": udp_len,
        "udp_checksum_ok": udp_checksum_ok(src_ip, dst_ip, udp[:udp_len]),
        "payload": payload,
        "body_len": len(body),
        "fcs": fcs,
    }


def link_pulses(td_plus, td_minus, lo, hi):
    """Start cycles of TD+ high runs (NLP) in [lo, hi) with TD- low, and their widths."""
    out = []
    i = lo
    while i < hi:
        if td_plus[i] == 1:
            j = i
            while j < hi and td_plus[j] == 1:
                j += 1
            out.append((i, j - i, td_minus[i]))
            i = j
        else:
            i += 1
    return out
