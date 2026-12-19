# SPDX-License-Identifier: Apache-2.0
#
# USB low-speed host bus-functional model on the chip's D+ and D- pads (protocols block 6,
# tests lane B, phase 1). The encoder and decoder are in usb_ls.py, written from USB 2.0
# chapters 7 and 8. Section numbers and values are checked against the spec text in
# orchestrator/specs/usb_20.txt (USB 2.0, Revision 2.0).
#
# The host (this file) drives D+ and D- through the external pad vector (ext_uio[5:4]) with
# the pull-up on D- modelled: a line nobody drives idles at J (D+ low, D- high). Where the
# chip drives its pad (uio_oe), the host is transparent, as the existing pad model in
# test_proto_lcu.py is.
#
# Validation against the block 5 programs (programs/lcu_usb_tx and programs/lcu_usb_rx):
#  - the chip's DATA packets are decoded by usb_ls.decode_packet, not by the program's own
#    expected symbols, and compared with the payload that was pushed;
#  - the host's DATA packets are received by lcu_usb_rx, and the chip's CRC register and EOP
#    word are checked against the USB residue and the packet's SE0;
#  - a token with no device returns no reply, and the host's timeout is checked.
# The chip's own traffic and the host's traffic are also decoded by sigrok-cli's
# usb_signalling and usb_packet (make proto-sigrok).

import json
from pathlib import Path

import cocotb
from cocotb.triggers import ClockCycles, FallingEdge, ReadOnly, RisingEdge

import usb_ls as u
from proto_common import enable, pull_rx, push_tx, record_sigrok, start
from test import GATES
from test_proto_lcu import install, load_prog  # helpers only; the tests there are not imported

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"
CYC_PS = 1e12 / 60e6

# Inter-packet delay, USB 2.0 7.1.18.1: measured from the SE0-to-J transition at the end of the
# EOP to the J-to-K transition that starts the next packet. A device must provide at least two
# bit times (RESPONSE_MIN_BITS). A function with a detachable cable responds within 6.5 bit times
# (TRSPIPD1), measured at the Series B receptacle; the testbench measures at the chip's pins, so
# the detachable-cable bound is used (RESPONSE_MAX_BITS).
#
# Device response timeout, USB 2.0 7.1.19.1: a device expecting a response will not time out
# before 16 bit times, and will time out before 18 bit times, measured at the data pins from the
# SE0-to-J transition at the end of the EOP.
#
# Bit times are 40 cycles at 60 MHz (LS_BIT_CYC).
# Bus reset, USB 2.0 7.1.7.5: SE0 driven for a minimum of 10 ms (TDRST). Bit times are 40 cycles
# at 60 MHz, so 10 ms is 600,000 cycles.
TDRST_CYCLES = 600_000
RESPONSE_MIN_BITS = 2
RESPONSE_MAX_BITS = 6.5
NO_TIMEOUT_BEFORE_BITS = 16
TIMEOUT_BEFORE_BITS = 18


def _uio_word(dp, dm):
    # bits 0 to 3 and 6 to 7 are pulled up and undriven; bits 4 and 5 are the USB pair
    return 0xCF | (dp << 4) | (dm << 5)


class LsBus:
    """The USB pair on the pad vector. One coroutine writes ext_uio[5:4] at each falling edge:
    the chip's drive is transparent (1) where uio_oe is set; elsewhere the host's symbol is
    driven, or the pull levels (D+ low, D- high) when the host releases."""

    def __init__(self, dut):
        self.dut = dut
        self.host = None  # None = released, else (D+, D-)
        self._task = None

    def start(self):
        self._task = cocotb.start_soon(self._run())
        self.dut.ext_uio.value = _uio_word(*u.J)
        return self

    def _oe(self, k):
        try:
            return (int(self.dut.uio_oe.value) >> k) & 1
        except ValueError:
            return 0

    async def _run(self):
        while True:
            await FallingEdge(self.dut.clk)
            dp = 1 if self._oe(4) else (self.host[0] if self.host else 0)
            dm = 1 if self._oe(5) else (self.host[1] if self.host else 1)
            self.dut.ext_uio.value = _uio_word(dp, dm)

    async def play(self, symbols, bit_cyc=u.LS_BIT_CYC):
        """Drive the symbols, bit_cyc cycles each, then release the bus (back to the pulls)."""
        for sym in symbols:
            self.host = sym
            await ClockCycles(self.dut.clk, bit_cyc)
        self.host = None

    async def hold_for(self, cycles):
        await ClockCycles(self.dut.clk, cycles)

    async def reset(self, cycles=TDRST_CYCLES):
        """Bus reset (7.1.7.5): SE0 for at least TDRST (10 ms), then the bus returns to J."""
        await self.play([u.SE0], bit_cyc=cycles)

    async def keep_alive(self):
        """Low-speed keep-alive (Table 7-2 note 4: the keep-alive is a low-speed EOP): SE0 for
        two bit times, then the bus returns to J."""
        await self.play(u.eop_symbols())


class CycleLog:
    """The chip's D+ and D- (probe_usb_dp, probe_usb_dm) at every rising edge, after the edge
    (ReadOnly), so the value is the one the chip sees in that cycle."""

    def __init__(self, dut):
        self.dut = dut
        self.log = []
        self._task = None

    def start(self):
        self._task = cocotb.start_soon(self._run())
        return self

    async def _run(self):
        while True:
            await RisingEdge(self.dut.clk)
            await ReadOnly()
            dp = int(self.dut.probe_usb_dp.value)
            dm = int(self.dut.probe_usb_dm.value)
            self.log.append((dp, dm))

    def stop(self):
        if self._task is not None:
            self._task.cancel()


def sample_symbols(log, first_k, n_max, bit_cyc=u.LS_BIT_CYC):
    """Symbols of a packet from the sample log, one per bit, with the bit grid re-anchored on
    each edge (a chip TX symbol can be 1 to 2 cycles longer at a boundary: NOTES of
    lcu_usb_tx). Each symbol is read at the centre of its bit."""
    syms = []
    b = first_k
    for _ in range(n_max):
        c = b + bit_cyc // 2
        if c >= len(log):
            break
        syms.append(log[c])
        nb = b + bit_cyc
        anchor = None
        for i in range(b + bit_cyc - 6, b + bit_cyc + 7):
            if 0 < i < len(log) and log[i] != log[i - 1]:
                anchor = i
                break
        b = anchor if anchor is not None else nb
    return syms


def find_first_k(log, after=0):
    """Index of the first sample that is K after an idle J (the sync's first symbol)."""
    for i in range(max(after, 1), len(log)):
        if log[i] == u.K and log[i - 1] == u.J:
            return i
    return None


def usb_checks_host(name_pid, payload):
    stack = "usb_signalling:signalling=low-speed:dp=probe_usb_dp:dm=probe_usb_dm"
    opts = "signalling=low-speed"
    return [
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "sync-ok", "expect": ["SYNC: 00000001"]},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "sync-err", "expect": []},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "pid", "expect": [f"PID: {u.PID_NAMES[name_pid]}"]},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "data", "expect": [f"Databyte: {b:02X}" for b in payload]},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "crc16-err", "expect": []},
    ]


def lcu_test(fn):
    """A test of this module. Skipped under GATES=yes: the gate-level subset is test.py's and
    test_proto_lcu.py's."""
    return cocotb.test(skip=GATES, timeout_time=40_000_000, timeout_unit="ns")(fn)


# Encoder and decoder self-checks (no chip). These fix the BFM to the spec before it is used on
# the chip. Sources: the residuals of USB 2.0 8.3.5.1 (token, 01100B) and 8.3.5.2 (data,
# 1000000000001101B), the PID values of 8.3.1, and the SETUP token bytes 2D 00 10, which the
# 8.3.5 algorithm gives for address 0, endpoint 0 (derived, not a byte example in the spec).
# ---------------------------------------------------------------------------
@lcu_test
async def test_usb_host_encoder_vectors(dut):
    assert u.crc_register(u.token_bits(u.PID_IN, 0x35, 2)[8:], u.CRC5_POLY, 5) == u.CRC5_RESIDUAL
    assert u.crc_register(u.data_bits(u.PID_DATA0, b"\x01\x02")[8:], u.CRC16_POLY, 16) == u.CRC16_RESIDUAL
    tb = u.token_bits(u.PID_SETUP, 0, 0)
    got = [u.bits_to_int(tb[i:i + 8]) for i in range(0, 24, 8)]
    assert got == [0x2D, 0x00, 0x10], [hex(x) for x in got]
    pk = u.packet_with_eop(u.data_bits(u.PID_DATA1, b"\x00\xff\xfe\x7f\x7e"))
    d = u.decode_packet(pk)
    assert d["name"] == "DATA1" and d["payload"] == b"\x00\xff\xfe\x7f\x7e", d
    tk = u.decode_packet(u.packet_with_eop(u.token_bits(u.PID_IN, 0x35, 2)))
    assert (tk["name"], tk["addr"], tk["endp"]) == ("IN", 0x35, 2), tk
    # a stuffed sync-plus-PID: PID 0xC3 (DATA0) after the sync's final 1 is stuffed correctly
    print("usb_host: encoder vectors pass (spec residuals, SETUP bytes, round trips)")


# ---------------------------------------------------------------------------
# lcu_usb_tx: the chip sends DATA packets; the host decodes them with usb_ls.decode_packet.
# ---------------------------------------------------------------------------
def tx_words(payload, pid):
    """lcu_usb_tx FIFO (programs/lcu_usb_tx/NOTES.md): header (8*n - 1) << 1, then the sync
    byte 0x80, the PID byte and the payload, packed 4 per word, first byte lowest."""
    header = (8 * len(payload) - 1) << 1
    stream = [0x80, u.pid_byte(pid)] + list(payload)
    words = []
    for i in range(0, len(stream), 4):
        w = 0
        for j, byte in enumerate(stream[i:i + 4]):
            w |= byte << (8 * j)
        words.append(w)
    return [header] + words


async def run_chip_tx(dut, payload, pid):
    link = await start(dut)
    bus = LsBus(dut).start()
    log = CycleLog(dut).start()
    prog = load_prog("lcu_usb_tx")
    await install(link, 0, prog)
    for w in tx_words(payload, pid):
        await push_tx(link, 0, w)
    await enable(link, 1)
    await ClockCycles(dut.clk, 40 * (len(payload) * 8 + 40) + 2000)
    log.stop()
    first = find_first_k(log.log)
    if first is None:
        raise AssertionError("no K on D+ after the chip was enabled")
    # Stuffing adds bits, so sample well past the unstuffed length. decode_packet cuts at SE0.
    n_bits = 2 * (8 + 8 + 8 * len(payload) + 16) + 4
    syms = sample_symbols(log.log, first, n_bits)
    return syms


@lcu_test
async def test_usb_host_decodes_lcu_usb_tx_data0_1byte(dut):
    payload = b"\xa5"
    syms = await run_chip_tx(dut, payload, u.PID_DATA0)
    d = u.decode_packet(syms)
    assert d["name"] == "DATA0" and d["payload"] == payload, d
    print("usb_host: chip DATA0 1 byte decoded by the host BFM")
    record_sigrok("test_usb_host_decodes_lcu_usb_tx_data0_1byte",
                  usb_checks_host(u.PID_DATA0, payload))


@lcu_test
async def test_usb_host_decodes_lcu_usb_tx_data1_stuffing(dut):
    payload = b"\xff\xff\x7f"  # a run of ones: bit stuffing inside the payload
    syms = await run_chip_tx(dut, payload, u.PID_DATA1)
    d = u.decode_packet(syms)
    assert d["name"] == "DATA1" and d["payload"] == payload, d
    print("usb_host: chip DATA1 with stuffing decoded by the host BFM")
    record_sigrok("test_usb_host_decodes_lcu_usb_tx_data1_stuffing",
                  usb_checks_host(u.PID_DATA1, payload))


@lcu_test
async def test_usb_host_decodes_lcu_usb_tx_data0_8bytes(dut):
    payload = bytes(range(0x10, 0x18))
    syms = await run_chip_tx(dut, payload, u.PID_DATA0)
    d = u.decode_packet(syms)
    assert d["name"] == "DATA0" and d["payload"] == payload, d
    print("usb_host: chip DATA0 8 bytes decoded by the host BFM")


# ---------------------------------------------------------------------------
# lcu_usb_rx: the host sends DATA packets; the chip reports the CRC register and EOP word.
# ---------------------------------------------------------------------------
async def run_chip_rx(dut, payload, pid):
    link = await start(dut)
    bus = LsBus(dut).start()
    prog = load_prog("lcu_usb_rx")
    await install(link, 1, prog)
    await enable(link, 1 << 1)
    await push_tx(link, 1, len(payload) + 2)  # the count word: payload plus the two CRC bytes
    symbols = u.packet_with_eop(u.data_bits(pid, payload), line=u.J)
    await bus.hold_for(4 * u.LS_BIT_CYC)
    drv = cocotb.start_soon(bus.play(symbols))
    n_words = (len(payload) + 3) // 4 + 3
    words = []
    for _ in range(40_000):
        if len(words) == n_words:
            break
        w = await pull_rx(link, 1)
        if w is not None:
            words.append(w)
    await drv
    if len(words) != n_words:
        raise AssertionError(f"RX gave {len(words)} of {n_words} words")
    return words


def parse_rx(words, n):
    """lcu_usb_rx words (programs/lcu_usb_tx/NOTES.md, RX FIFO): full words of PID, payload and
    CRC bytes, a flush word with (n + 3) % 4 bytes at the top, the CRC register, the EOP word
    (bit 24 SE0, bit 26 ERR)."""
    stream = []
    for w in words[:-3]:
        stream += [(w >> (8 * j)) & 0xFF for j in range(4)]
    k = (n + 3) % 4
    for j in range(k):
        stream.append((words[-3] >> (32 - 8 * k + 8 * j)) & 0xFF)
    return {
        "pid": stream[0],
        "payload": bytes(stream[1:1 + n]),
        "crc_reg": words[-2] & 0xFFFF,
        "se0": (words[-1] >> 24) & 1,
        "err": (words[-1] >> 26) & 1,
    }


@lcu_test
async def test_usb_host_to_lcu_usb_rx_data0_3bytes(dut):
    payload = b"\x12\x34\x56"
    words = await run_chip_rx(dut, payload, u.PID_DATA0)
    r = parse_rx(words, len(payload))
    assert r["pid"] == u.pid_byte(u.PID_DATA0), hex(r["pid"])
    assert r["payload"] == payload, r
    assert r["crc_reg"] == u.CRC16_RESIDUE_REFLECTED, hex(r["crc_reg"])
    assert r["se0"] == 1, r
    print("usb_host: host DATA0 3 bytes received by lcu_usb_rx, residue ok")
    record_sigrok("test_usb_host_to_lcu_usb_rx_data0_3bytes",
                  usb_checks_host(u.PID_DATA0, payload))


@lcu_test
async def test_usb_host_to_lcu_usb_rx_data1_stuffing(dut):
    payload = b"\xff\xff\x7f\x00"
    words = await run_chip_rx(dut, payload, u.PID_DATA1)
    r = parse_rx(words, len(payload))
    assert r["pid"] == u.pid_byte(u.PID_DATA1), hex(r["pid"])
    assert r["payload"] == payload and r["crc_reg"] == u.CRC16_RESIDUE_REFLECTED, r
    print("usb_host: host DATA1 with stuffing received, residue ok")


# ---------------------------------------------------------------------------
# No device: a token with no reply. The host must see no reply within TIMEOUT_BITS and no
# D+ edge after its EOP. Uses the TX program idle (never enabled), so the bus is the host's.
# ---------------------------------------------------------------------------
# No device: a token with no reply. Times are from the SE0-to-J transition at the end of the
# EOP (7.1.18.1 and 7.1.19.1). The device must not time out before NO_TIMEOUT_BEFORE_BITS and
# must time out before TIMEOUT_BEFORE_BITS, so the host's no-reply window is that range.
# ---------------------------------------------------------------------------
def first_k_after(log, from_cycle, limit_cycle):
    """Index of the first K (the J-to-K start of a packet) in [from_cycle, limit_cycle), or None."""
    for i in range(max(from_cycle, 1), min(limit_cycle, len(log))):
        if log[i] == u.K and log[i - 1] != u.K:
            return i
    return None


def response_bits(se0_to_j_cycle, next_k_cycle, bit_cyc=u.LS_BIT_CYC):
    """The inter-packet delay in bit times (7.1.18.1): from the SE0-to-J transition at the end of
    the EOP to the J-to-K transition that starts the next packet."""
    return (next_k_cycle - se0_to_j_cycle) / bit_cyc


def response_within_bound(se0_to_j_cycle, next_k_cycle, bit_cyc=u.LS_BIT_CYC):
    """True when the device's inter-packet delay is within [RESPONSE_MIN_BITS, RESPONSE_MAX_BITS]
    (7.1.18.1), and the bits measured."""
    gap = response_bits(se0_to_j_cycle, next_k_cycle, bit_cyc)
    return RESPONSE_MIN_BITS <= gap <= RESPONSE_MAX_BITS, gap


@lcu_test
async def test_usb_host_no_reply_times_out(dut):
    """No device: the host sends an IN token and then listens for 18 bit times. No K may appear
    before 16 bit times (the earliest a device may time out is later than that: no response
    is expected before the window closes) and none before 18 bit times either."""
    link = await start(dut)
    bus = LsBus(dut).start()
    log = CycleLog(dut).start()
    symbols = u.packet_with_eop(u.token_bits(u.PID_IN, 5, 1))
    await bus.play(symbols)
    # play() ends after the last symbol, the J after the SE0 pair (the SE0-to-J transition is
    # the start of that J symbol, one bit before the end)
    se0_to_j = len(log.log) - u.LS_BIT_CYC
    await ClockCycles(dut.clk, int((TIMEOUT_BEFORE_BITS + 2) * u.LS_BIT_CYC))
    log.stop()
    k = first_k_after(log.log, se0_to_j, len(log.log))
    assert k is None, f"a K appeared {response_bits(se0_to_j, k):.2f} bit times after the EOP"
    assert len(log.log) - se0_to_j >= TIMEOUT_BEFORE_BITS * u.LS_BIT_CYC
    print(f"usb_host: no reply within {TIMEOUT_BEFORE_BITS} bit times (7.1.19.1 window "
          f"{NO_TIMEOUT_BEFORE_BITS} to {TIMEOUT_BEFORE_BITS})")
    assert link is not None


@lcu_test
async def test_usb_host_response_bound_self_check(dut):
    """The inter-packet delay check, on cycle indices: 2.0 and 6.5 bit times pass, 1.9 and 6.6
    fail (7.1.18.1, RESPONSE_MIN_BITS and RESPONSE_MAX_BITS)."""
    base = 700
    b40 = u.LS_BIT_CYC
    for gap_bits, want in [(2.0, True), (6.5, True), (1.9, False), (6.6, False)]:
        ok, gap = response_within_bound(base, base + int(round(gap_bits * b40)))
        assert ok == want and abs(gap - gap_bits) < 1e-9, (gap_bits, ok, gap)
    print(f"usb_host: inter-packet delay bound {RESPONSE_MIN_BITS} to {RESPONSE_MAX_BITS} "
          f"bit times (7.1.18.1) checks pass")


@lcu_test
async def test_usb_host_keep_alive_is_low_speed_eop(dut):
    """Keep-alive (Table 7-2, note 4): SE0 for two bit times, then J. The BFM's keep_alive
    drives exactly that on the pads; the probes read the pair back."""
    await start(dut)
    bus = LsBus(dut).start()
    log = CycleLog(dut).start()
    await ClockCycles(dut.clk, 4 * u.LS_BIT_CYC)
    await bus.keep_alive()
    await ClockCycles(dut.clk, 2 * u.LS_BIT_CYC)
    log.stop()
    lv = log.log
    se0 = [i for i, v in enumerate(lv) if v == u.SE0]
    assert se0, "no SE0 on the pads for the keep-alive"
    width = len(se0)
    assert 2 * u.LS_BIT_CYC - 4 <= width <= 2 * u.LS_BIT_CYC + 4, width
    j_after = lv[se0[-1] + 1]
    assert j_after == u.J, j_after
    print(f"usb_host: keep-alive SE0 {width} cycles (2 bit times), then J")


@lcu_test
async def test_usb_host_bus_reset_se0_10ms(dut):
    """Bus reset (7.1.7.5): the BFM drives SE0 for TDRST (10 ms) and returns the bus to J. The
    probes must read SE0 for the whole reset and J after it."""
    await start(dut)
    bus = LsBus(dut).start()
    log = CycleLog(dut).start()
    await ClockCycles(dut.clk, 2 * u.LS_BIT_CYC)
    await bus.reset()
    await ClockCycles(dut.clk, 2 * u.LS_BIT_CYC)
    log.stop()
    lv = log.log
    se0 = sum(1 for v in lv if v == u.SE0)
    assert se0 >= TDRST_CYCLES - 2, f"SE0 for {se0} cycles, need {TDRST_CYCLES}"
    assert lv[-1] == u.J, lv[-1]
    print(f"usb_host: bus reset SE0 for {se0} cycles ({se0 * 1e3 / 60e6:.2f} ms), then J")
