# SPDX-License-Identifier: Apache-2.0
#
# USB low-speed host bus-functional model, pure Python (protocols block 6, tests lane B).
#
# Written from the USB 2.0 specification, chapters 7 (signalling, NRZI, bit stuffing, EOP,
# bus states) and 8 (packet formats, sync, PID, CRC5 and CRC16). The spec text was not
# available when this was written, so every section number here is UNVERIFIED and must be
# checked against the document before the tests are relied on.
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

PID_OUT, PID_IN, PID_SOF, PID_SETUP = 0x1, 0x9, 0x5, 0xD
PID_DATA0, PID_DATA1, PID_DATA2, PID_MDATA = 0x3, 0xB, 0x7, 0xF
PID_ACK, PID_NAK, PID_STALL, PID_NYET = 0x2, 0xA, 0xE, 0x6
PID_NAMES = {
    PID_OUT: "OUT", PID_IN: "IN", PID_SOF: "SOF", PID_SETUP: "SETUP",
    PID_DATA0: "DATA0", PID_DATA1: "DATA1", PID_DATA2: "DATA2", PID_MDATA: "MDATA",
    PID_ACK: "ACK", PID_NAK: "NAK", PID_STALL: "STALL", PID_NYET: "NYET",
}


def lsb_bits(value, n):
    """n bits of value, least significant first (USB sends bytes LSB first, 8.3)."""
    return [(value >> i) & 1 for i in range(n)]


def bits_to_int(bits):
    return sum(b << i for i, b in enumerate(bits))


def crc5_usb(bits):
    """CRC5 over the 11 token bits (8.3.5.2): x^5 + x^2 + 1, init ones, final complement.
    Normal (MSB-first) form. Returns the 5-bit value; token_bits sends it MSB first."""
    crc = 0x1F
    for b in bits:
        fb = ((crc >> 4) & 1) ^ b
        crc = (crc << 1) & 0x1F
        if fb:
            crc ^= 0x05
    return (~crc) & 0x1F


def crc16_usb(bits):
    """CRC16 over the data bits (8.3.5.1): x^16 + x^15 + x^2 + 1, init ones, final complement.
    Bit-serial, reflected form. Returns the value sent low byte first."""
    crc = 0xFFFF
    for b in bits:
        fb = (crc & 1) ^ b
        crc >>= 1
        if fb:
            crc ^= 0xA001
    return (~crc) & 0xFFFF


CRC16_RESIDUE = 0xB001  # register after payload and CRC bytes, no final XOR (8.3.5.3)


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
    """Bit stuffing (7.1.9): after six consecutive 1s a 0 is inserted. Applied from the first
    bit after the sync through the CRC; the sync itself is passed in unstuffed."""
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


SYNC_BITS = lsb_bits(0x80, 8)  # KJKJKJKK from J (8.3.1)


def pid_byte(pid):
    return (pid & 0xF) | (((~pid) & 0xF) << 4)


def token_bits(pid, addr, endp):
    """IN, OUT, SETUP or SOF token body bits (PID, addr, endp, CRC5), before stuffing."""
    data = lsb_bits(addr, 7) + lsb_bits(endp, 4)
    crc = crc5_usb(data)
    # CRC5 is sent MSB first in the normal form (8.3.5.2)
    return lsb_bits(pid_byte(pid), 8) + data + [(crc >> (4 - i)) & 1 for i in range(5)]


def data_bits(pid, payload):
    """DATA0 or DATA1 body bits (PID, payload, CRC16 low byte then high byte)."""
    body = []
    for byte in payload:
        body += lsb_bits(byte, 8)
    crc = crc16_usb(body)
    return lsb_bits(pid_byte(pid), 8) + body + lsb_bits(crc, 8) + lsb_bits(crc >> 8, 8)


def handshake_bits(pid):
    return lsb_bits(pid_byte(pid), 8)


def packet_symbols(bits, line=J):
    """Sync and stuffed body on the wire, from idle line `line`. No EOP."""
    return nrzi_encode(SYNC_BITS + stuff(bits), line)


def eop_symbols():
    """End of packet (7.1.13): SE0 for two bit times, then J for one bit time."""
    return [SE0, SE0, J]


def packet_with_eop(bits, line=J):
    return packet_symbols(bits, line) + eop_symbols()


# ---------------------------------------------------------------------------
# Decoder. Input: (D+, D-) symbols, one per bit time, sampled at the bit centre. It runs the
# reverse steps of the encoder above (NRZI, unstuff, field split, CRC check).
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
    """Drop the stuffed 0 after each run of six 1s. A seventh 1 is a stuffing error."""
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
    """Decode one packet from its symbols (sync through the last data bit; the EOP, starting
    at the first SE0, is ignored). Raises DecodeError on a bad sync, a bad PID check, a
    stuffing error, or a bad CRC. Returns a dict with the PID and its fields."""
    end = len(symbols)
    for i, s in enumerate(symbols):
        if s == SE0:
            end = i
            break
    syms = symbols[:end]
    start = find_sync(syms)
    if start is None:
        raise DecodeError("no sync")
    bits = unstuff(nrzi_decode(syms[start:], K))  # the sync's last symbol is K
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
        if bits_to_int(body[11:16][::-1]) != crc5_usb(body[0:11]):
            raise DecodeError("CRC5 wrong")
        out.update(addr=bits_to_int(body[0:7]), endp=bits_to_int(body[7:11]))
    elif pid in (PID_DATA0, PID_DATA1):
        if len(body) < 16 or len(body) % 8:
            raise DecodeError("data length %d" % len(body))
        payload_bits = body[:-16]
        crc_val = bits_to_int(body[-16:-8]) | (bits_to_int(body[-8:]) << 8)
        if crc_val != crc16_usb(payload_bits):
            raise DecodeError("CRC16 wrong")
        out["payload"] = bytes(bits_to_int(payload_bits[i:i + 8])
                               for i in range(0, len(payload_bits), 8))
    elif pid in (PID_ACK, PID_NAK, PID_STALL, PID_NYET):
        if body:
            raise DecodeError("handshake with data")
    else:
        raise DecodeError("unsupported PID 0x%X" % pid)
    return out


def residue_of(bits_after_pid):
    """Feed payload and CRC bits through the CRC16 register with no final XOR. A good packet
    leaves CRC16_RESIDUE (8.3.5.3). Used to cross-check the chip's CRC register."""
    crc = 0xFFFF
    for b in bits_after_pid:
        fb = (crc & 1) ^ b
        crc >>= 1
        if fb:
            crc ^= 0xA001
    return crc
