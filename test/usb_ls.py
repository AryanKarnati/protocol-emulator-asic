# SPDX-License-Identifier: Apache-2.0
#
# USB low-speed host bus-functional model, pure Python (protocols block 6, tests lane B).
#
# Written from the USB 2.0 specification (Revision 2.0), read from the text in
# orchestrator/specs/usb_20.txt. Section numbers below are checked against that text:
#   7.1.7.1  signalling levels: J is differential "0" at low speed (D+ low, D- high); K is
#            differential "1"; the idle state is J; SE0 is D+ and D- both low (Table 7-2)
#   7.1.8    NRZI: a 1 is no change in level, a 0 is a change (Figure 7-31)
#   7.1.9    bit stuffing: a 0 after six consecutive 1s, enabled from the sync pattern; the
#            final 1 of the sync counts as the first 1 of the run; stuffing applies even just
#            before an EOP
#   7.1.13.2.1 low-speed EOP: SE0 about 2 bit times (the J after it is the bus returning to idle)
#   7.1.18.1 inter-packet delay (see test_proto_usb_host.py)
#   7.1.19.1 device response timeout window (see test_proto_usb_host.py)
#   8.2      SYNC: 8 bits at low speed, marker is the last two bits (sync byte 0x80 LSB first)
#   8.3.1    PID: 4-bit type, then the 4-bit complement; the type values are in the table there
#   8.3.5    CRC: seeded with ones, each bit shifted in MSb first, the CRC inverted and sent
#            MSb first; the residual is the value left after the CRC bits are shifted through
#   8.3.5.1  token CRC5, G(X) = X^5 + X^2 + 1 (00101B); residual 01100B
#   8.3.5.2  data CRC16, G(X) = X^16 + X^15 + X^2 + 1 (1000000000000101B); residual 1000000000001101B
#
# No cocotb and no simulator dependency. The encoder produces symbol lists, the decoder reads
# symbol lists, and the bus driver (test_proto_usb_host.py) plays them on the pins.
#
# Symbols are (D+, D-) pairs. J is (0, 1) and K is (1, 0) at low speed (an undriven bus idles
# at J, because the pull-up is on D-). SE0 is (0, 0).

J = (0, 1)
K = (1, 0)
SE0 = (0, 0)

LS_BIT_CYC = 40  # 60 MHz / 1.5 Mbit/s

# PID type values, 8.3.1 table
PID_OUT, PID_IN, PID_SOF, PID_SETUP = 0x1, 0x9, 0x5, 0xD
PID_DATA0, PID_DATA1, PID_DATA2, PID_MDATA = 0x3, 0xB, 0x7, 0xF
PID_ACK, PID_NAK, PID_STALL, PID_NYET = 0x2, 0xA, 0xE, 0x6
PID_NAMES = {
    PID_OUT: "OUT", PID_IN: "IN", PID_SOF: "SOF", PID_SETUP: "SETUP",
    PID_DATA0: "DATA0", PID_DATA1: "DATA1", PID_DATA2: "DATA2", PID_MDATA: "MDATA",
    PID_ACK: "ACK", PID_NAK: "NAK", PID_STALL: "STALL", PID_NYET: "NYET",
}

# Generator polynomials without the x^n term (8.3.5.1, 8.3.5.2)
CRC5_POLY = 0x05        # 00101B
CRC16_POLY = 0x8005     # 1000000000000101B
CRC5_RESIDUAL = 0x0C    # 01100B
CRC16_RESIDUAL = 0x800D  # 1000000000001101B
# The lcu_usb_rx CRC register holds this value: the bit reverse of CRC16_RESIDUAL (the
# reflected form in programs/lcu_usb_tx/NOTES.md). usb_ls checks the two are reverses.
CRC16_RESIDUE_REFLECTED = 0xB001

SYNC_BITS = [0, 0, 0, 0, 0, 0, 0, 1]  # 8.2: the sync byte 0x80, sent LSB first


def lsb_bits(value, n):
    """n bits of value, least significant first (the byte order of 8.3)."""
    return [(value >> i) & 1 for i in range(n)]


def bits_to_int(bits):
    """Inverse of lsb_bits: bits[0] is the least significant bit."""
    return sum(b << i for i, b in enumerate(bits))


def crc_register(bits, poly, width):
    """The shift register of 8.3.5: seeded with ones; for each bit the high-order bit is XORed
    with the data bit, the register shifts left with a zero in, and if the XOR was 1 the
    register is XORed with the polynomial. Returns the register, not inverted."""
    mask = (1 << width) - 1
    reg = mask
    top = 1 << (width - 1)
    for b in bits:
        fb = (1 if reg & top else 0) ^ b
        reg = (reg << 1) & mask
        if fb:
            reg ^= poly
    return reg


def crc5_bits(data_bits_):
    """The 5 CRC bits to send after the 11 token bits: the inverted register, MSb first."""
    inv = crc_register(data_bits_, CRC5_POLY, 5) ^ 0x1F
    return [(inv >> (4 - i)) & 1 for i in range(5)]


def crc16_bits(data_bits_):
    """The 16 CRC bits to send after the data bits: the inverted register, MSb first."""
    inv = crc_register(data_bits_, CRC16_POLY, 16) ^ 0xFFFF
    return [(inv >> (15 - i)) & 1 for i in range(16)]


def residual_ok(bits_with_crc, poly, width, residual):
    """Shifting the data and the CRC bits through the register leaves the residual (8.3.5)."""
    return crc_register(bits_with_crc, poly, width) == residual


def nrzi_encode(bits, line=J):
    """NRZI (7.1.8): a 0 toggles the line, a 1 keeps it. `line` is the level before the first
    bit (the packet starts from the idle J)."""
    out = []
    cur = line
    for b in bits:
        if b == 0:
            cur = K if cur == J else J
        out.append(cur)
    return out


def stuff(bits):
    """Bit stuffing (7.1.9): after six consecutive 1s a 0 is inserted. The sync's final 1 is
    the first 1 of the count, so the caller passes SYNC_BITS + body in one list."""
    out = []
    ones = 0
    for b in bits:
        out.append(b)
        if b:
            ones += 1
            if ones == 6:
                out.append(0)
                ones = 0
        else:
            ones = 0
    return out


def pid_byte(pid):
    """8.3.1: the 4-bit type in bits 3..0 and its complement in bits 7..4 (sent LSB first)."""
    return (pid & 0xF) | (((~pid) & 0xF) << 4)


def token_bits(pid, addr, endp):
    """IN, OUT, SETUP or SOF token bits after the sync: PID, ADDR, ENDP, CRC5 (8.4.1)."""
    data = lsb_bits(addr, 7) + lsb_bits(endp, 4)
    return lsb_bits(pid_byte(pid), 8) + data + crc5_bits(data)


def data_bits(pid, payload):
    """DATA0 or DATA1 bits after the sync: PID, the payload, CRC16 (8.4.4)."""
    body = []
    for byte in payload:
        body += lsb_bits(byte, 8)
    return lsb_bits(pid_byte(pid), 8) + body + crc16_bits(body)


def handshake_bits(pid):
    return lsb_bits(pid_byte(pid), 8)


def packet_symbols(bits, line=J):
    """Sync, then the body, stuffed from the sync on, NRZI encoded from idle `line`. No EOP."""
    return nrzi_encode(stuff(SYNC_BITS + list(bits)), line)


def eop_symbols():
    """End of packet (7.1.13.2.1): SE0 for about two bit times, then the bus returns to J."""
    return [SE0, SE0, J]


def packet_with_eop(bits, line=J):
    return packet_symbols(bits, line) + eop_symbols()


# ---------------------------------------------------------------------------
# Decoder. Input: (D+, D-) symbols, one per bit time, sampled at the bit centre. It runs the
# reverse steps of the encoder (NRZI, unstuff from the sync on, sync check, field split, CRC).
# ---------------------------------------------------------------------------
class DecodeError(Exception):
    pass


def find_sync(symbols):
    """Index of the first symbol after a sync (KJKJKJKK from idle J), or None."""
    want = [K, J, K, J, K, J, K, K]
    for i in range(len(symbols) - len(want) + 1):
        if symbols[i:i + len(want)] == want:
            return i + len(want)
    return None


def nrzi_decode(symbols, prev):
    """One bit per symbol: 1 when the line is unchanged from the previous symbol, else 0."""
    bits = []
    for s in symbols:
        bits.append(1 if s == prev else 0)
        prev = s
    return bits


def unstuff(bits):
    """Drop the stuffed 0 after each run of six 1s (7.1.9). A seventh 1 is a stuffing error."""
    out = []
    ones = 0
    i = 0
    while i < len(bits):
        b = bits[i]
        if ones == 6:
            if b != 0:
                raise DecodeError("bit stuffing error (seven 1s)")
            ones = 0
            i += 1
            continue
        out.append(b)
        ones = ones + 1 if b else 0
        i += 1
    return out


def decode_packet(symbols):
    """Decode one packet from its symbols (from J before the sync through the last data bit;
    the EOP, starting at the first SE0, is ignored). Raises DecodeError on a bad sync, a bad
    PID check, a stuffing error, or a bad CRC (the residual of 8.3.5 is checked)."""
    end = len(symbols)
    for i, s in enumerate(symbols):
        if s == SE0:
            end = i
            break
    syms = symbols[:end]
    start = find_sync(syms)
    if start is None:
        raise DecodeError("no sync")
    first = start - len(SYNC_BITS)  # the sync's first symbol
    bits = unstuff(nrzi_decode(syms[first:], J))  # the sync starts from the idle J
    if bits[:8] != SYNC_BITS:
        raise DecodeError("sync bits %s" % bits[:8])
    bits = bits[8:]
    if len(bits) < 8:
        raise DecodeError("packet shorter than a PID")
    pid_raw = bits_to_int(bits[:8])
    pid = pid_raw & 0xF
    if (pid_raw >> 4) != (~pid & 0xF):
        raise DecodeError("PID check bits wrong")
    out = {"pid": pid, "name": PID_NAMES.get(pid, "?")}
    body = bits[8:]
    if pid in (PID_OUT, PID_IN, PID_SETUP, PID_SOF):
        if len(body) != 16:
            raise DecodeError("token length %d" % len(body))
        if not residual_ok(body, CRC5_POLY, 5, CRC5_RESIDUAL):
            raise DecodeError("CRC5 residual wrong")
        out.update(addr=bits_to_int(body[0:7]), endp=bits_to_int(body[7:11]))
    elif pid in (PID_DATA0, PID_DATA1):
        if len(body) < 16 or len(body) % 8:
            raise DecodeError("data length %d" % len(body))
        if not residual_ok(body, CRC16_POLY, 16, CRC16_RESIDUAL):
            raise DecodeError("CRC16 residual wrong")
        payload_bits = body[:-16]
        out["payload"] = bytes(bits_to_int(payload_bits[i:i + 8])
                               for i in range(0, len(payload_bits), 8))
    elif pid in (PID_ACK, PID_NAK, PID_STALL, PID_NYET):
        if body:
            raise DecodeError("handshake with data")
    else:
        raise DecodeError("unsupported PID 0x%X" % pid)
    return out
