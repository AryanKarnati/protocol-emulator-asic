"""Ethernet II, IPv4 and UDP frames for programs/eth_udp_tx (MicroPython and CPython).

Pure functions: frame bytes, checksums, the TX FIFO words and the LCU_CRC preset. The send
function takes a chip state machine (polyglot.StateMachine) and a Chip, and streams the frame.
Nothing here needs typing or a package outside the standard library of each interpreter.

Frame format (NOTES.md in programs/eth_udp_tx has the wire and FIFO details):

- preamble and SFD: 7 x 0x55, 0xD5. Sent from the FIFO (tx_words adds them), not part of `frame()`.
- `frame(...)` returns the bytes from the destination MAC to the end of the payload, padded with
  zeros to the 60-byte minimum before the FCS (the FCS is added by the LCU, not here).
- broadcast destination MAC ff:ff:ff:ff:ff:ff, destination IP 255.255.255.255 (RFC 919).
"""

MASK32 = 0xFFFFFFFF
CRC_POLY_REFLECTED = 0xEDB88320  # CRC-32/ISO-HDLC in the LCU's reflected hardware form (lcu.md 10.2)
PREAMBLE = bytes([0x55] * 7 + [0xD5])  # the 8 bytes the program sends before the frame (802.3 clause 4)
MIN_FRAME_NO_FCS = 60  # 64-byte minimum frame less the 4-byte FCS (802.3 4.2.8)
BROADCAST_MAC = bytes([0xFF] * 6)
BROADCAST_IP = bytes([255, 255, 255, 255])
ETHERTYPE_IPV4 = 0x0800
IP_PROTO_UDP = 17


def _u16(b, i):
    return (b[i] << 8) | b[i + 1]


def ones_complement_sum16(data):
    """Internet checksum sum (RFC 1071), before the final inversion. data is bytes; odd length pads 0."""
    s = 0
    n = len(data)
    i = 0
    while i + 1 < n:
        s += (data[i] << 8) | data[i + 1]
        i += 2
    if i < n:
        s += data[i] << 8
    while s >> 16:
        s = (s & 0xFFFF) + (s >> 16)
    return s


def internet_checksum(data):
    """RFC 1071 checksum of data: the inverted one's-complement sum, 16 bits."""
    return (~ones_complement_sum16(data)) & 0xFFFF


def ipv4_header(total_length, src_ip, dst_ip, ident=0, ttl=64, proto=IP_PROTO_UDP):
    """A 20-byte IPv4 header with no options and no fragmentation, checksum filled in (RFC 791)."""
    h = bytearray(20)
    h[0] = 0x45  # version 4, IHL 5
    h[1] = 0  # DSCP and ECN
    h[2] = (total_length >> 8) & 0xFF
    h[3] = total_length & 0xFF
    h[4] = (ident >> 8) & 0xFF
    h[5] = ident & 0xFF
    h[6] = 0x00  # flags and fragment offset: don't fragment clear, no fragments
    h[7] = 0x00
    h[8] = ttl
    h[9] = proto
    h[10] = 0  # checksum, filled below
    h[11] = 0
    h[12:16] = bytes(src_ip)
    h[16:20] = bytes(dst_ip)
    c = internet_checksum(bytes(h))
    h[10] = (c >> 8) & 0xFF
    h[11] = c & 0xFF
    return bytes(h)


def udp_checksum(src_ip, dst_ip, udp_bytes):
    """UDP checksum over the pseudo header and the UDP header and data (RFC 768).

    udp_bytes is the UDP header (checksum field zero) plus the data. A computed 0 is sent as 0xFFFF,
    because 0 means "no checksum" in IPv4 UDP.
    """
    pseudo = bytes(src_ip) + bytes(dst_ip) + bytes([0, IP_PROTO_UDP, (len(udp_bytes) >> 8) & 0xFF, len(udp_bytes) & 0xFF])
    c = internet_checksum(pseudo + bytes(udp_bytes))
    return c if c != 0 else 0xFFFF


def udp_datagram(src_port, dst_port, payload, src_ip, dst_ip):
    """The UDP header and payload with the checksum filled in."""
    length = 8 + len(payload)
    h = bytearray(8)
    h[0] = (src_port >> 8) & 0xFF
    h[1] = src_port & 0xFF
    h[2] = (dst_port >> 8) & 0xFF
    h[3] = dst_port & 0xFF
    h[4] = (length >> 8) & 0xFF
    h[5] = length & 0xFF
    h[6] = 0
    h[7] = 0
    body = bytes(h) + bytes(payload)
    c = udp_checksum(src_ip, dst_ip, body)
    h[6] = (c >> 8) & 0xFF
    h[7] = c & 0xFF
    return bytes(h) + bytes(payload)


def frame(payload, src_mac, src_ip=(0, 0, 0, 0), src_port=68, dst_port=67, ident=0, ttl=64,
          dst_mac=BROADCAST_MAC, dst_ip=BROADCAST_IP, ethertype=ETHERTYPE_IPV4):
    """Ethernet II + IPv4 + UDP to the broadcast MAC and 255.255.255.255, padded to 60 bytes.

    Returns the bytes from the destination MAC to the end of the padding; the FCS is not included.
    Raises ValueError if the payload does not fit: the 1500-byte IP payload limit minus the 28
    bytes of IPv4 and UDP headers, so at most 1472 payload bytes (a 1518-byte frame with FCS).
    """
    if len(payload) > 1472:
        raise ValueError("payload does not fit a 1518-byte frame: 1472 bytes at most")
    udp = udp_datagram(src_port, dst_port, payload, src_ip, dst_ip)
    ip = ipv4_header(20 + len(udp), src_ip, dst_ip, ident=ident, ttl=ttl) + udp
    eth = bytes(dst_mac) + bytes(src_mac) + bytes([(ethertype >> 8) & 0xFF, ethertype & 0xFF]) + ip
    if len(eth) < MIN_FRAME_NO_FCS:
        eth = eth + bytes(MIN_FRAME_NO_FCS - len(eth))
    return eth


def stream(eth_bytes):
    """The bytes the program's CRC and line code see: preamble, SFD, then the frame (no FCS)."""
    return PREAMBLE + bytes(eth_bytes)


def tx_words(eth_bytes):
    """The TX FIFO words for one frame: the header, then the stream packed 4 bytes per word.

    Header = stream bits - 2 (the whole word; the program's last stream bit is straight-line code).
    The first byte of each word is in [7:0].

    When the stream is a whole number of words, one dummy word follows it. The program's last
    stream bit exhausts the OSR, and the autopull that comes with it takes the next FIFO word
    before `mov osr, ~crc` discards it. Without the dummy that word would be the next frame's
    header, and the next frame would lose its preamble. The dummy is consumed there and discarded.
    """
    s = stream(eth_bytes)
    words = [len(s) * 8 - 2]
    i = 0
    while i < len(s):
        w = 0
        for j in range(4):
            if i + j < len(s):
                w |= s[i + j] << (8 * j)
        words.append(w)
        i += 4
    if (len(s) * 8) % 32 == 0:
        words.append(0)  # the autopull dummy (see above)
    return words


def _crc_inverse_step(crc, d):
    fb = crc >> 31
    t = crc ^ (CRC_POLY_REFLECTED if fb else 0)
    return (((t << 1) & MASK32) | (fb ^ d)) & MASK32


def bits_lsb_first(data):
    out = []
    for b in data:
        for i in range(8):
            out.append((b >> i) & 1)
    return out


def crc_preset(stream_bits, init=MASK32):
    """The LCU_CRC value for which feeding stream_bits (transmit order) gives the CRC init.

    The reflected CRC step is a bijection on the 32-bit state for each data bit, so the preset is
    found by running the inverse steps backwards from init. The program's preamble and SFD bits
    then leave the CRC at its initial value, as if CRC_EN were off for them.
    """
    s = init
    for d in reversed(stream_bits):
        s = _crc_inverse_step(s, d)
    return s


PREAMBLE_CRC_PRESET = crc_preset(bits_lsb_first(PREAMBLE))


def _has_dummy(eth_bytes):
    """True when tx_words adds the autopull dummy after the stream (stream bits a multiple of 32)."""
    return (len(stream(eth_bytes)) * 8) % 32 == 0


def _await_previous_frame(chip, sm, idle, polls):
    """Make the LCU_CRC preset for the next frame safe, then write it.

    Flag 0 of the IRQ register is block-wide, so one eth SM per chip (NOTES.md). If this SM has a
    frame in flight, wait for the program's done IRQ (flag 0) of that frame. Then clear flag 0, so
    a flag left over from before (a REG_IRQ_FORCE, a reload) cannot release the next wait. The
    preset is written after this returns, so it never lands inside a frame. sm.init() resets
    frame_inflight (polyglot.StateMachine.init).
    """
    from polyglot import wait_for

    if getattr(sm, "frame_inflight", False):
        wait_for(lambda: chip.irq() & 1, idle or (lambda: None), "eth frame done IRQ", polls)
    chip.irq_clear(1)
    sm.frame_inflight = False


def _groups(words, dummy):
    """The words as push groups: each word alone, except that the last stream word and the dummy
    form one group, so they always go into the FIFO together."""
    g = [[w] for w in words]
    if dummy:
        g[-2:] = [[words[-2], words[-1]]]
    return g


def send(chip, sm, eth_bytes, depth=4, idle=None, polls=20000):
    """Stream one frame to the program on the state machine sm (a polyglot StateMachine).

    Waits for the previous frame's done IRQ, presets LCU_CRC for this frame, pushes the first
    `depth` words (4, or 8 with the TX FIFO joined), starts the SM, and tops up the FIFO one word at
    a time as the frame goes out. The last stream word and the autopull dummy go in as one group.
    Raises ChipError if the FIFO runs dry mid-frame (TXSTALL). idle is called between polls (a PC
    test uses it to run the chip). One word per put is a separate link transaction, which the link
    cannot sustain at 10 Mbit/s (programs/eth_udp_tx/NOTES.md); burst_send() is the faster path.
    Returns once the frame's words are pushed; the next send() waits for the frame to finish.
    """
    from polyglot import ChipError, wait_for

    words = tx_words(eth_bytes)
    dummy = _has_dummy(eth_bytes)
    _await_previous_frame(chip, sm, idle, polls)
    chip.lcu_write_crc(sm.n, PREAMBLE_CRC_PRESET)
    sm.clear_txstall()
    pushed = 0
    started = False
    for g in _groups(words, dummy):
        if not started and pushed + len(g) > depth:
            sm.active(1)  # the preload is full: start the SM, then top up
            started = True
        if started:
            wait_for(lambda: depth - sm.tx_fifo() >= len(g), idle or (lambda: None), "eth TX room", polls)
        for w in g:
            sm.put(w)
        pushed += len(g)
    if not started:
        sm.active(1)
    sm.frame_inflight = True
    if sm.txstall():
        raise ChipError("eth TX: FIFO ran dry mid-frame (TXSTALL)")


def burst_send(chip, sm, eth_bytes, depth=4, min_room=None, idle=None, polls=20000):
    """As send(), but each top-up is one burst write of the room the FIFO has (fixed address TXFn).

    The room comes from one level read (tx_fifo), so a burst never overfills the FIFO (a full FIFO
    drops words, TXOVER). A burst of k words costs one command and address (4 bytes) plus k words
    on the link, so the link carries more words per second than one put at a time. Measured in
    programs/eth_udp_tx/NOTES.md.

    The last stream word and the dummy are never split: a burst that would end between them is
    shortened by one word, and the final pair waits for room for both. So however the bursts fall,
    the dummy is in the FIFO with the last stream word.

    Keep min_room at its default (depth // 2). With depth 8 on the 15 MHz link, the default keeps
    at least 3 words in the FIFO (about 9.6 us of line time), and min_room=6 runs the FIFO dry
    (TXSTALL). Both were measured identically on the RTL and on `pgsim chip-serve`
    (test/test_eth_diff.py).
    """
    from polyglot import REG_TXF, ChipError, wait_for

    words = tx_words(eth_bytes)
    dummy = _has_dummy(eth_bytes)
    _await_previous_frame(chip, sm, idle, polls)
    chip.lcu_write_crc(sm.n, PREAMBLE_CRC_PRESET)
    addr = REG_TXF + 4 * sm.n

    def cut(rest, take):
        # Never leave the dummy alone behind the last stream word's burst.
        if dummy and take == len(rest) - 1:
            take -= 1
        return take

    take0 = cut(words, min(depth, len(words)))
    chip.write(addr, words[:take0], fixed=True)
    sm.clear_txstall()
    sm.active(1)
    rest = words[take0:]
    need = min_room if min_room is not None else max(1, depth // 2)
    while rest:
        # Wait for at least `need` free words (or the rest of the frame, if that is less): a burst
        # costs two link transactions (the level read and the write), so small bursts waste the link.
        want = min(need, len(rest))
        if dummy and len(rest) == 2:
            want = 2  # the last stream word and the dummy, together
        level = sm.tx_fifo()
        polled = 0
        while depth - level < want:
            if polled >= polls:
                raise ChipError("eth TX room: timed out")
            if idle is not None:
                idle()
            level = sm.tx_fifo()
            polled += 1
        room = depth - level
        take = cut(rest, min(room, len(rest)))
        chip.write(addr, rest[:take], fixed=True)
        rest = rest[take:]
    sm.frame_inflight = True
    if sm.txstall():
        raise ChipError("eth TX: FIFO ran dry mid-frame (TXSTALL)")
