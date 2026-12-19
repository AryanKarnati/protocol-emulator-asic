# SPDX-License-Identifier: Apache-2.0
#
# USB low-speed device (programs/usb_dev) on the chip, with the device firmware and the host
# library unmodified (block 6, tests lane B, phase 2). The device side is sw/host/usbdev.py on
# sw/host/polyglot.py, run in a bridge thread against the chip's SPI link (host_bridge.py). The
# host side is the BFM of test_proto_usb_host.py (LsBus, CycleLog), which drives D+ and D- on the
# pad vector. Packets are built and decoded with usb_ls.py, written from USB 2.0 chapters 7 and 8.
#
# What each test checks (USB 2.0 section numbers):
#   setup_data0_acked         SETUP token + DATA0 (8 bytes) to address 0 is ACKed; the reply is
#                             2 to 6.5 bit times after the EOP (7.1.18.1). Also sigrok-decoded.
#   in_returns_staged_data    after the SETUP, the firmware stages the descriptor; IN returns it.
#   in_nothing_staged_naks    IN with nothing staged gets a NAK.
#   out_zero_length_acked     OUT token + DATA1 zero-length (status stage) is ACKed.
#   other_address_no_reply    tokens and data to another address or endpoint get no reply.
#   bad_crc5_no_reply         a token with a bad CRC5 gets no reply.
#   bad_crc16_no_reply        DATA0 with a bad CRC16 after a good SETUP gets no ACK.
#   keep_alive_ignored        a keep-alive (low-speed EOP, 7.1.7.6) gets no reply; the device
#                             still answers an IN afterwards.
#   enumeration               GET_DESCRIPTOR (device, configuration), SET_ADDRESS, SET_CONFIGURATION
#                             through the firmware, every reply timed.
#
# Silence (no reply) is checked over 20 bit times after the EOP: a device that is not addressed
# never answers, and nothing may come before the 16 to 18 bit window of 7.1.19.1. The reply
# gap is measured from the SE0-to-J transition at the end of the host's EOP.
#
# Bus reset and keep-alive generation are in test_proto_usb_host.py; here the keep-alive is
# only a stimulus.

import cocotb
from cocotb.triggers import ClockCycles

from host_bridge import LinkTransport, run_on_host  # first: puts sw/host on sys.path

import usb_ls as u
import usbdev as ud
from proto_common import record_sigrok, start
from test import GATES
from test_proto_usb_host import (
    CycleLog,
    LsBus,
    RESPONSE_MAX_BITS,
    TIMEOUT_BEFORE_BITS,
    first_k_after,
    response_within_bound,
    sample_symbols,
)
from pathlib import Path

PROGRAMS = Path(__file__).resolve().parent.parent / "programs" / "usb_dev"
RX_PIO = str(PROGRAMS / "usb_rx.json")  # pgasm JSON: the form Chip.load takes
TX_PIO = str(PROGRAMS / "usb_tx.json")

BIT = u.LS_BIT_CYC
SILENCE_BITS = TIMEOUT_BEFORE_BITS + 2  # listen past the 7.1.19.1 window
REPLY_LISTEN_BITS = RESPONSE_MAX_BITS + 2 + 110  # a DATA reply of 8 bytes with stuffing
SAMPLE_N = 200  # symbols sampled for a reply; decode cuts at the EOP
MAX_NAK_RETRIES = 400


def usb_dev_test(fn):
    """A test of this module, 300 ms of sim time: enumeration runs the firmware through the bridge."""
    return cocotb.test(skip=GATES, timeout_time=300_000_000, timeout_unit="ns")(fn)


def setup_bytes(bm, req, wvalue, windex, wlength):
    return bytes([bm, req, wvalue & 0xFF, wvalue >> 8, windex & 0xFF, windex >> 8,
                  wlength & 0xFF, wlength >> 8])


GET_DEVICE = setup_bytes(0x80, 6, 0x0100, 0, 18)
GET_CONFIG = setup_bytes(0x80, 6, 0x0200, 0, 64)
SET_ADDRESS_5 = setup_bytes(0x00, 5, 5, 0, 0)
SET_CONFIG_1 = setup_bytes(0x00, 9, 1, 0, 0)


# ---------------------------------------------------------------------------
# The firmware, in a bridge thread
# ---------------------------------------------------------------------------
LAST = {"dev": None}  # the firmware object, for failure messages


def _firmware_state():
    dev = LAST["dev"]
    if dev is None:
        return "no firmware"
    return f"state={dev.state} address={dev.address} log_tail={dev.log[-6:]!r}"


def _device_main(transport, box):
    """Runs usbdev.py unmodified on polyglot.Chip, over the bridge. The firmware loop runs
    until box['stop'] is set; each pass is some SPI frames, so simulation time advances."""
    import polyglot as pg

    chip = pg.Chip(transport)
    dev = ud.UsbDevice(chip, RX_PIO, TX_PIO)
    dev.start()
    box["dev"] = dev
    LAST["dev"] = dev
    while not box["stop"]:
        dev.service()
    return dev.log


async def bring_up(dut, sck_half=2, cs_high=2):
    link = await start(dut, sck_half=sck_half, cs_high=cs_high)
    bus = Bus(dut)
    box = {"stop": False, "dev": None}
    task = cocotb.start_soon(run_on_host(_device_main, LinkTransport(link), box))
    for _ in range(5000):
        if box["dev"] is not None or task.done():
            break
        await ClockCycles(dut.clk, 500)
    if box["dev"] is None:
        raise AssertionError(f"the device did not start: {task.exception() if task.done() else 'timeout'}")
    return bus, box, task


async def tear_down(box, task):
    box["stop"] = True
    await task


async def wait_for_device(dut, box, cond, what, max_cycles=400_000):
    for _ in range(max_cycles // 200):
        if cond(box["dev"]):
            return
        await ClockCycles(dut.clk, 200)
    raise AssertionError(f"the device did not reach: {what}; {_firmware_state()}")


# ---------------------------------------------------------------------------
# The host side
# ---------------------------------------------------------------------------
class Bus:
    """The BFM: one LsBus driver and one CycleLog of D+ and D- for the whole test."""

    def __init__(self, dut):
        self.dut = dut
        self.bus = LsBus(dut).start()
        self.log = CycleLog(dut).start()

    async def send(self, symbols):
        """Play one packet (with its EOP). Returns the cycle of the SE0-to-J transition that ends
        the EOP, the reference for the device's reply gap."""
        await self.bus.play(symbols)
        return len(self.log.log) - BIT


async def reply_to(bus, se0, listen_bits=REPLY_LISTEN_BITS):
    """Listen after the host's EOP. Returns (decoded packet or None, within_bounds, gap in bits).
    A reply that does not decode is returned as name 'BAD' with its error."""
    await ClockCycles(bus.dut.clk, int(listen_bits * BIT))
    log = bus.log.log
    k = first_k_after(log, se0, len(log))
    if k is None:
        return None, None, None
    ok, gap = response_within_bound(se0, k)
    try:
        d = u.decode_packet(sample_symbols(log, k, SAMPLE_N))
    except u.DecodeError as e:
        d = {"name": "BAD", "error": str(e)}
    return d, ok, gap


def expect(d, ok, gap, name, what):
    assert d is not None, f"{what}: no reply, want {name}"
    assert d["name"] == name, f"{what}: reply {d}, want {name}"
    assert ok, f"{what}: {name} after {gap:.2f} bit times (7.1.18.1 needs 2 to 6.5)"
    print(f"usb_dev: {what}: {name} after {gap:.2f} bit times")


async def expect_silence(bus, se0, what):
    d, _, _ = await reply_to(bus, se0, listen_bits=SILENCE_BITS)
    assert d is None, f"{what}: unexpected reply {d}"
    print(f"usb_dev: {what}: no reply within {SILENCE_BITS} bit times (7.1.19.1 window "
          f"{TIMEOUT_BEFORE_BITS})")


async def setup_stage(bus, addr, setup):
    """SETUP token then DATA0 with the 8 setup bytes. Returns the EOP of the DATA0."""
    await bus.send(u.packet_with_eop(u.token_bits(u.PID_SETUP, addr, 0)))
    se0 = await bus.send(u.packet_with_eop(u.data_bits(u.PID_DATA0, setup)))
    d, ok, gap = await reply_to(bus, se0)
    expect(d, ok, gap, "ACK", f"SETUP {setup.hex()} to {addr}, DATA0")
    return se0


async def try_in(bus, addr, endp=0):
    se0 = await bus.send(u.packet_with_eop(u.token_bits(u.PID_IN, addr, endp)))
    return await reply_to(bus, se0)


async def control_in(bus, addr, wlength, names=None):
    """IN transactions until a short packet or wlength bytes. NAKs are retried: a NAK means the
    firmware has not staged the next packet yet. The data stage starts with DATA1 and the toggle
    flips after each ACKed packet (USB 2.0 8.5.3); each packet's PID is checked against it. names,
    if given, collects the PIDs in order."""
    got = b""
    toggle = "DATA1"
    for _ in range(MAX_NAK_RETRIES):
        d, ok, gap = await try_in(bus, addr)
        assert d is not None, "no reply to IN"
        if d["name"] == "NAK":
            continue
        expect(d, ok, gap, d["name"], f"IN to {addr}")
        assert d["name"] == toggle, f"IN to {addr}: {d['name']}, want {toggle} (data toggle, USB 2.0 8.5.3)"
        if names is not None:
            names.append(d["name"])
        toggle = "DATA0" if toggle == "DATA1" else "DATA1"
        payload = d.get("payload", b"")
        got += payload
        await bus.send(u.packet_with_eop(u.handshake_bits(u.PID_ACK)))
        if len(payload) < 8 or len(got) >= wlength:
            return got
    raise AssertionError(f"IN to {addr} NAKed {MAX_NAK_RETRIES} times; {_firmware_state()}")


async def out_status(bus, addr):
    """OUT token, DATA1 zero-length (the status stage of a read): ACK."""
    await bus.send(u.packet_with_eop(u.token_bits(u.PID_OUT, addr, 0)))
    se0 = await bus.send(u.packet_with_eop(u.data_bits(u.PID_DATA1, b"")))
    d, ok, gap = await reply_to(bus, se0)
    expect(d, ok, gap, "ACK", f"OUT status to {addr}, DATA1")


def usb_checks_setup_transaction(payload):
    """The sigrok expectation for a SETUP transaction on the host side of the device: the SETUP
    token, the DATA0 with the setup bytes, and the device's ACK handshake (USB 2.0 8.5.3). The
    decode is not filtered: three packets, three syncs, three PIDs, then the DATA0's data bytes."""
    stack = "usb_signalling:signalling=low-speed:dp=probe_usb_dp:dm=probe_usb_dm"
    opts = "signalling=low-speed"
    sync = "SYNC: 00000001"
    return [
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "sync-ok", "expect": [sync, sync, sync]},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "sync-err", "expect": []},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "pid", "expect": ["PID: SETUP", "PID: DATA0", "PID: ACK"]},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "data", "expect": [f"Databyte: {b:02X}" for b in payload]},
        {"decoder": "usb_packet", "options": opts, "stack": stack,
         "annotation": "crc16-err", "expect": []},
    ]


# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------
@usb_dev_test
async def test_usb_dev_setup_data0_acked(dut):
    """SETUP to address 0 with DATA0: ACK, 2 to 6.5 bit times after the EOP. The firmware then
    stages the descriptor (state IN). Also checked by sigrok: the host's DATA0 packet."""
    bus, box, task = await bring_up(dut)
    await setup_stage(bus, 0, GET_DEVICE)
    await wait_for_device(dut, box, lambda d: d.state == ud.STATE_IN, "STATE_IN after SETUP")
    await tear_down(box, task)
    record_sigrok("test_usb_dev_setup_data0_acked", usb_checks_setup_transaction(GET_DEVICE))


@usb_dev_test
async def test_usb_dev_in_returns_staged_data(dut):
    """After the SETUP, IN returns the first 8 bytes of the device descriptor as DATA."""
    bus, box, task = await bring_up(dut)
    await setup_stage(bus, 0, GET_DEVICE)
    await wait_for_device(dut, box, lambda d: d.state == ud.STATE_IN, "STATE_IN after SETUP")
    d, ok, gap = await try_in(bus, 0)
    assert d is not None and d["name"] == "DATA1", f"IN after staging: {d} (the data stage starts with DATA1)"
    expect(d, ok, gap, d["name"], "IN after staging")
    got = d["payload"]
    # The descriptor header from the bytes themselves (USB 2.0 Table 9-8): bLength 0x12,
    # bDescriptorType 1, bMaxPacketSize0 at offset 7 (8 for low speed).
    assert got[0] == 0x12 and got[1] == 0x01 and got[7] == 8, f"descriptor header {got[:8].hex()}"
    want = box["dev"].dev_desc[:8]  # the library's own descriptor, as a second check
    assert got == want, f"IN payload {got.hex()} != {want.hex()}"
    await bus.send(u.packet_with_eop(u.handshake_bits(u.PID_ACK)))
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_in_nothing_staged_naks(dut):
    """IN to address 0 with nothing staged: NAK, 2 to 6.5 bit times after the EOP."""
    bus, box, task = await bring_up(dut)
    d, ok, gap = await try_in(bus, 0)
    expect(d, ok, gap, "NAK", "IN with nothing staged")
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_out_zero_length_acked(dut):
    """OUT to address 0 with DATA1 zero-length (status stage): ACK."""
    bus, box, task = await bring_up(dut)
    await out_status(bus, 0)
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_other_address_and_endpoint_no_reply(dut):
    """Tokens for another address or endpoint, and a SETUP for another address with its DATA0,
    get no reply. The device's only address is 0 and it has EP0 only."""
    bus, box, task = await bring_up(dut)
    se0 = await bus.send(u.packet_with_eop(u.token_bits(u.PID_IN, 5, 0)))
    await expect_silence(bus, se0, "IN to address 5")
    se0 = await bus.send(u.packet_with_eop(u.token_bits(u.PID_IN, 0, 1)))
    await expect_silence(bus, se0, "IN to endpoint 1")
    await bus.send(u.packet_with_eop(u.token_bits(u.PID_SETUP, 5, 0)))
    se0 = await bus.send(u.packet_with_eop(u.data_bits(u.PID_DATA0, GET_DEVICE)))
    await expect_silence(bus, se0, "SETUP to address 5 and its DATA0")
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_bad_crc5_no_reply(dut):
    """A SETUP token to address 0 with a bad CRC5 (last bit flipped) gets no reply (7.1.19.1 window).
    Only the token is checked: whether a DATA packet after a bad token is answered is left to the
    device's robustness, not to the spec."""
    bus, box, task = await bring_up(dut)
    bits = u.token_bits(u.PID_SETUP, 0, 0)
    assert u.residual_ok(bits[8:], u.CRC5_POLY, 5, u.CRC5_RESIDUAL), "good token fails its CRC5"
    bad = bits[:-1] + [bits[-1] ^ 1]
    assert not u.residual_ok(bad[8:], u.CRC5_POLY, 5, u.CRC5_RESIDUAL)
    se0 = await bus.send(u.packet_with_eop(bad))
    await expect_silence(bus, se0, "SETUP token with a bad CRC5")
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_bad_crc16_no_reply(dut):
    """A good SETUP token, then a DATA0 whose CRC16 has its last bit flipped: no ACK."""
    bus, box, task = await bring_up(dut)
    await bus.send(u.packet_with_eop(u.token_bits(u.PID_SETUP, 0, 0)))
    bits = u.data_bits(u.PID_DATA0, GET_DEVICE)
    assert u.residual_ok(bits[8:], u.CRC16_POLY, 16, u.CRC16_RESIDUAL), "good data fails its CRC16"
    bad = bits[:-1] + [bits[-1] ^ 1]
    assert not u.residual_ok(bad[8:], u.CRC16_POLY, 16, u.CRC16_RESIDUAL)
    se0 = await bus.send(u.packet_with_eop(bad))
    await expect_silence(bus, se0, "DATA0 with a bad CRC16")
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_keep_alive_ignored(dut):
    """A keep-alive (7.1.7.6, a low-speed EOP) gets no reply; the device still answers an IN."""
    bus, box, task = await bring_up(dut)
    await bus.bus.play(u.eop_symbols())
    se0 = len(bus.log.log) - BIT
    await expect_silence(bus, se0, "keep-alive")
    d, ok, gap = await try_in(bus, 0)
    expect(d, ok, gap, "NAK", "IN after keep-alive")
    await tear_down(box, task)


@usb_dev_test
async def test_usb_dev_enumeration(dut):
    """GET_DESCRIPTOR (device), status, SET_ADDRESS 5, GET_DESCRIPTOR (configuration),
    SET_CONFIGURATION 1, all through the firmware. The host retries an IN that is NAKed."""
    bus, box, task = await bring_up(dut)
    devd, cfgd, _ = ud.descriptors()
    await setup_stage(bus, 0, GET_DEVICE)
    names = []
    got = await control_in(bus, 0, 18, names)
    # 18 bytes at maxpacket 8: three packets, DATA1 DATA0 DATA1 (USB 2.0 8.5.3)
    assert names == ["DATA1", "DATA0", "DATA1"], f"data stage PIDs {names}"
    assert len(got) == 18 and got[0] == 0x12 and got[1] == 0x01 and got[7] == 8, \
        f"device descriptor header {got[:8].hex()} (bLength 0x12, bDescriptorType 1, bMaxPacketSize0 8)"
    assert got == devd, f"device descriptor {got.hex()} != {devd.hex()}"
    await out_status(bus, 0)
    print(f"usb_dev: device descriptor read ({len(got)} bytes)")

    await setup_stage(bus, 0, SET_ADDRESS_5)
    await control_in(bus, 0, 0)  # status: zero-length DATA1
    await wait_for_device(dut, box, lambda d: d.address == 5, "address 5")
    print("usb_dev: SET_ADDRESS 5 done")
    se0 = await bus.send(u.packet_with_eop(u.token_bits(u.PID_IN, 0, 0)))
    await expect_silence(bus, se0, "IN to address 0 after SET_ADDRESS")

    await setup_stage(bus, 5, GET_CONFIG)
    got = await control_in(bus, 5, 64)
    assert got == cfgd, f"configuration descriptor {got.hex()} != {cfgd.hex()}"
    await out_status(bus, 5)
    print(f"usb_dev: configuration descriptor read ({len(got)} bytes)")

    await setup_stage(bus, 5, SET_CONFIG_1)
    await control_in(bus, 5, 0)
    await wait_for_device(dut, box, lambda d: d.configuration == 1, "configuration 1")
    print("usb_dev: SET_CONFIGURATION 1 done; enumeration complete")
    await tear_down(box, task)
