# SPDX-License-Identifier: Apache-2.0
#
# Block 6 Tier 2 and block 7 bus checks that need no simulator (bus_models.py, can_node.py).
#
# Each model is checked two ways: by its own rules (the node against itself on a wired-AND bus,
# the target models against the standards' timings and frame formats), and by sigrok-cli's
# decoder for the protocol, run on the model's waveform (a VCD). Expected values come from the
# model's own traffic, not from the decoder's output. Where sigrok's decoder disagrees with the
# model, the test fails and the disagreement is reported (see DMX512 below).
#
# Run: cd test && python3 -m unittest test_bus_models   (sigrok-cli from SIGROK_CLI, the PATH or
# ~/.local/sigrok/sigrok-cli; without it the decode tests skip, and REQUIRE_SIGROK=1 makes a
# missing sigrok-cli a failure).

import itertools
import os
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import bus_models as bm  # noqa: E402
import can_node as cn  # noqa: E402
import sigrok_check as sc  # noqa: E402

REQUIRE = os.environ.get("REQUIRE_SIGROK") == "1"
CLI = sc.find_cli()
CAN_BIT_PS = 2_000_000  # 500 kbit/s


def _need_cli(test):
    if CLI is None:
        if REQUIRE:
            test.fail("sigrok-cli not found and REQUIRE_SIGROK=1")
        test.skipTest("sigrok-cli not found (set SIGROK_CLI)")


class SigrokCase(unittest.TestCase):
    """Writes a model's waveform to a VCD and checks sigrok's decode of it."""

    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="bus_"))
        self.addCleanup(shutil.rmtree, self.tmp, True)

    def decode_check(self, wave, end_ps, rename, check):
        _need_cli(self)
        vcd = self.tmp / "w.vcd"
        bm.write_vcd(vcd, wave, wave.t if end_ps is None else end_ps, rename=rename)
        names = sc.probe_names(check["options"])
        red = self.tmp / "r.vcd"
        self.assertTrue(sc.reduce_vcd(vcd, names, red), "no probe in the VCD")
        got = sc.decode(CLI, red, check)
        want = [sc.want_text(v) for v in check["expect"]]
        self.assertEqual(got, want, f"sigrok {check['decoder']}={check['annotation']}")


# ---------------------------------------------------------------------------
# CAN 2.0A (can_node.py): the node against itself, then sigrok's can decoder
# ---------------------------------------------------------------------------
class CanSelfCheck(SigrokCase):
    def test_arbitration_lower_identifier_wins(self):
        # 0x123 and 0x124 start together; they differ at ID bit 8 (of 11, MSB first), where 0x124
        # sends a recessive bit and reads the dominant 0 of 0x123: that node loses arbitration.
        a, b, c = cn.CanNode("A"), cn.CanNode("B"), cn.CanNode("C")
        a.queue.append(cn.Frame(0x124, [1], attempts=3))
        b.queue.append(cn.Frame(0x123, [2]))
        self.trace = cn.run_until_quiet([a, b, c])
        self.assertEqual(b.done, [(0x123, "ok")])
        self.assertEqual(a.done, [(0x124, "ok")], f"loser events {a.events}")
        self.assertEqual(a.events[0][1], "arb-lost")
        self.assertEqual(c.received, [(0x123, [2]), (0x124, [1])])

    def test_ack_from_receiver_and_no_ack(self):
        a, b = cn.CanNode("A"), cn.CanNode("B")
        a.queue.append(cn.Frame(0x7FF, [0xDE, 0xAD]))
        cn.run_until_quiet([a, b])
        self.assertEqual(a.done, [(0x7FF, "ok")])
        self.assertEqual(b.received, [(0x7FF, [0xDE, 0xAD])])
        solo = cn.CanNode("solo")
        solo.queue.append(cn.Frame(0x010, [0x01]))
        cn.run_until_quiet([solo])
        self.assertEqual(solo.done, [(0x010, "fail:ack-error")])

    def test_injected_faults(self):
        # a bad CRC: the receiver does not ACK, so the sender sees an ACK error
        a, b = cn.CanNode("A"), cn.CanNode("B")
        a.queue.append(cn.Frame(0x111, [9, 8], crc_flip=0b100))
        cn.run_until_quiet([a, b])
        self.assertEqual(b.received, [])
        self.assertEqual(a.done, [(0x111, "fail:ack-error")])
        # a stuff error: the receiver reports it
        a, b = cn.CanNode("A"), cn.CanNode("B")
        a.queue.append(cn.Frame(0x000, [0x00], inject="stuff"))
        cn.run_until_quiet([a, b])
        self.assertIn("stuff-error", [e for _, e in b.events])
        self.assertEqual(a.done, [(0x000, "fail:stuff-error")])
        # a form error: a dominant CRC delimiter
        a, b = cn.CanNode("A"), cn.CanNode("B")
        a.queue.append(cn.Frame(0x222, [0x55], inject="form"))
        cn.run_until_quiet([a, b])
        self.assertIn("form-error", [e for _, e in b.events])
        self.assertEqual(b.received, [])

    def test_crc_residue_and_stuffing_rule(self):
        # the CRC register over a frame and its CRC is 0 (the receivers' check); a wrong CRC is not
        body = cn.body_bits(0x321, [0x0F])
        self.assertEqual(cn.crc15(body), 0)
        self.assertNotEqual(cn.crc15(cn.body_bits(0x321, [0x0F], crc_flip=2)), 0)
        # no six equal bits on the wire of a good frame
        w = [t[0] for t in cn.wire(cn.Frame(0x000, [0x00]))]
        runs = max(len(list(g)) for _, g in itertools.groupby(w[:-10]))
        self.assertLessEqual(runs, 5)

    def test_sigrok_can_decodes_both_nodes_frames(self):
        # frames from A, ACKed by B, decoded by sigrok's can decoder (the ACK slot is dominant)
        frames = [(0x123, [0xA5]), (0x555, [0x12, 0x34])]
        a, b = cn.CanNode("A"), cn.CanNode("B")
        for ident, data in frames:
            a.queue.append(cn.Frame(ident, data))
        trace = cn.run_until_quiet([a, b])
        bit_changes = cn.bus_changes(trace, CAN_BIT_PS)
        wave = bm.Wave({"probe_can_bus": 1})
        for t, v in bit_changes:
            wave.at(t)
            wave.set("probe_can_bus", v)
        wave.end(len(trace) * CAN_BIT_PS)
        opts = "can_rx=probe_can_bus:nominal_bitrate=500000"
        ids = [f"Identifier: {i} (0x{i:x})" for i, _ in frames]
        dlcs = [f"Data length code: {len(d)}" for _, d in frames]
        datas = [f"Data byte {k}: 0x{v:02x}" for _, d in frames for k, v in enumerate(d)]
        crcs = [f"CRC-15 sequence: 0x{cn.crc15(cn.body_bits(i, d)[:-15]):04x}" for i, d in frames]
        self.assertEqual(a.done, [(0x123, "ok"), (0x555, "ok")])
        for ann, want in [("id", ids), ("dlc", dlcs), ("data", datas), ("crc-sequence", crcs),
                          ("ack-slot", ["ACK slot: ACK"] * 2), ("warnings", [])]:
            self.decode_check(wave, wave.t, {"probe_can_bus": "probe_can_bus"},
                              {"decoder": "can", "options": opts, "annotation": ann, "expect": want})


# ---------------------------------------------------------------------------
# 1-Wire (bus_models.OneWireSlave; the DS18B20 datasheet's standard-speed time slots)
# ---------------------------------------------------------------------------
class OneWireCheck(SigrokCase):
    def setUp(self):
        super().setUp()
        self.slave = bm.OneWireSlave()
        rom_bits = [(b >> i) & 1 for b in self.slave.rom for i in range(8)]
        ops = [("reset",), ("w8", 0x33)] + [("r",)] * 64
        ops += [("reset",), ("w8", 0x55)] + [("w", b) for b in rom_bits] + [("r",)] * 8
        # a final reset: sigrok reports a presence when the next reset starts (see the test below)
        ops += [("reset",)]
        self.wave, self.log = bm.ow_transaction(ops, self.slave)

    def test_rom_read_back_and_crc(self):
        rom = self.slave.rom
        read = self.log["bits_read"]
        got = [sum(read[8 * k + i] << i for i in range(8)) for k in range(8)]
        self.assertEqual(got, rom)
        self.assertEqual(bm.crc8_dallas(rom[:7]), rom[7], "ROM CRC byte")
        self.assertEqual(self.log["presence"], [True, True, True])
        self.assertEqual([sum(read[64 + 8 * 0 + i] << i for i in range(8))], [0xA5])

    def test_timings_are_standard_speed(self):
        # the presence pulse starts 15 to 60 us after the reset's rising edge and lasts 60 to 240 us
        rises = bm.edges(self.wave.changes["owr"], "r")
        falls = bm.edges(self.wave.changes["owr"], "f")
        self.assertEqual(rises[0], bm.OW_RESET_LOW)
        self.assertTrue(15 * bm.US <= falls[1] - rises[0] <= 60 * bm.US)
        self.assertTrue(60 * bm.US <= rises[1] - falls[1] <= 240 * bm.US)
        self.assertGreaterEqual(bm.OW_RESET_LOW, 480 * bm.US)
        self.assertTrue(60 * bm.US <= bm.OW_W0_LOW <= 120 * bm.US and bm.OW_W1_LOW <= 15 * bm.US)
        self.assertGreaterEqual(bm.OW_SLOT, 60 * bm.US)

    def test_sigrok_link_bits_and_presence(self):
        # bit annotations: the model's bits in order (writes and reads)
        want_bits = [f"Bit: {b}" for b in self.log["seq"]]
        opts = "owr=probe_owr:overdrive=no"
        self.decode_check(self.wave, self.wave.t, {"owr": "probe_owr"},
                          {"decoder": "onewire_link", "options": opts, "annotation": "bit", "expect": want_bits})
        # the presence of each reset is reported when the next reset starts, so the last one is
        # not in the trace's decode; the first two are checked
        self.decode_check(self.wave, self.wave.t, {"owr": "probe_owr"},
                          {"decoder": "onewire_link", "options": opts, "annotation": "presence",
                           "expect": ["Presence: true"] * (len(self.log["presence"]) - 1)})


# ---------------------------------------------------------------------------
# DMX512 (bus_models.dmx_packet_wave; ANSI E1.11 slot framing at 250 kbit/s)
# ---------------------------------------------------------------------------
class DmxCheck(SigrokCase):
    def test_receiver_measures_break_and_mab_and_slots(self):
        data = [0xA5, 0x5A, 0x01, 0x80, 0xFF, 0x00]
        w, slots = bm.dmx_packet_wave(data, 0x00)
        pk = bm.dmx_receive(w.changes["dmx"], w.t)
        self.assertEqual(len(pk), 1)
        self.assertGreaterEqual(pk[0]["break_us"], 88)
        self.assertGreaterEqual(pk[0]["mab_us"], 8)
        self.assertEqual(pk[0]["slots"], slots)

    def test_short_break_is_not_a_packet(self):
        w = bm.Wave({"dmx": 1})
        w.at(0)
        w.set("dmx", 0)
        w.at(80 * bm.US)
        w.set("dmx", 1)
        w.end(200 * bm.US)
        self.assertEqual(bm.dmx_receive(w.changes["dmx"], w.t), [])

    def test_sigrok_break_mab_startcode(self):
        w, _ = bm.dmx_packet_wave([0xA5, 0x5A], 0x00)
        for ann, want in [("break", ["Break"]), ("mab", ["MAB"]), ("startcode", ["Start code"])]:
            self.decode_check(w, w.t, {"dmx": "probe_dmx"},
                              {"decoder": "dmx512", "options": "dmx=probe_dmx", "annotation": ann, "expect": want})

    def test_slot_values_by_uart_decode(self):
        # The data slots are checked with sigrok's uart decoder, not dmx512: the dmx512 decoder
        # reports each slot one bit late on this traffic (test/README.md, DMX512). uart is run as
        # 250 kbit/s, 8 data bits, no parity, LSB first, idle high; the stop-bit option is 1 (the
        # decoder takes 0.0, 0.5, 1.0 or 1.5 and needs only the start-bit edge; 2 stops decode the
        # same). The model's own receiver must agree with the expected slots too.
        data = [0xA5, 0x5A, 0x01]
        w, slots = bm.dmx_packet_wave(data, 0x00)
        pk = bm.dmx_receive(w.changes["dmx"], w.t)
        self.assertEqual(pk[0]["slots"], slots)
        self.decode_check(w, w.t, {"dmx": "probe_dmx"},
                          {"decoder": "uart",
                           "options": "rx=probe_dmx:baudrate=250000:data_bits=8:parity=none:stop_bits=1.0:bit_order=lsb-first",
                           "annotation": "rx-data", "expect": slots})


# ---------------------------------------------------------------------------
# JTAG (bus_models.JtagTap; IEEE 1149.1 TAP, IDCODE and BYPASS)
# ---------------------------------------------------------------------------
class JtagCheck(SigrokCase):
    def setUp(self):
        super().setUp()
        self.tap = bm.JtagTap()
        self.wave, self.sampled = bm.jtag_wave(self.tap, bm.jtag_read_idcode_ops())

    def test_idcode_read_and_ir_capture(self):
        ops = bm.jtag_read_idcode_ops()
        # the IR capture (01 in the two LSBs, IEEE 1149.1 Capture-IR) and the IDCODE, LSB first
        ir_bits = self.sampled[5:9]
        self.assertEqual(ir_bits, [1, 0, 0, 0])
        dr = self.sampled[len(ops) - 2 - 32: len(ops) - 2]
        value = sum(b << i for i, b in enumerate(dr))
        self.assertEqual(value, bm.JtagTap.IDCODE)
        self.assertEqual(value & 1, 1, "IDCODE LSB is 1")
        self.assertEqual(self.tap.state, "RTI")

    def test_state_path_follows_table(self):
        # five TMS=1 cycles reach Test-Logic-Reset from any state (IEEE 1149.1, TAP state diagram)
        for start in bm.TAP_NEXT:
            st = start
            for _ in range(5):
                st = bm.tap_next(st, 1)
            self.assertEqual(st, "TLR", f"from {start}")
        s = "TLR"
        for tms in [0, 1, 1, 0, 0]:  # RTI, SelectDR, SelectIR, CaptureIR, ShiftIR
            s = bm.tap_next(s, tms)
        self.assertEqual(s, "SHIR")

    def test_bypass_is_one_bit_delay(self):
        # IR = BYPASS (1111), then three bits through the one-bit BYPASS register. The register
        # captures 0, so TDO reads 0, then the TDI bits one cycle late: 0, 1, 0.
        tap = bm.JtagTap()
        seq = [(0, 0), (1, 0), (1, 0), (0, 0), (0, 0)]
        seq += [(1 if i == 3 else 0, (bm.JtagTap.IR_BYPASS >> i) & 1) for i in range(4)]
        seq += [(1, 0), (0, 0)]                    # Exit1-IR, UpdateIR -> RTI
        seq += [(1, 0), (0, 0), (0, 0)]            # SelectDR, CaptureDR, ShiftDR
        seq += [(0, 1), (0, 0), (1, 1)]            # TDI 1, 0, 1 (exit on the last)
        tdo = bm.jtag_run(tap, seq)
        self.assertEqual(tdo[-3:], [0, 1, 0], f"TDO {tdo[-3:]}")

    def test_sigrok_jtag_idcode_bitstring(self):
        # sigrok prints the captured IR and the DR as bitstrings, MSB first; the expected text is
        # built from the TAP's capture value and IDCODE fields (ir 0001, IDCODE 0x11234157)
        opts = "tck=probe_tck:tms=probe_tms:tdi=probe_tdi:tdo=probe_tdo"
        rename = {"tck": "probe_tck", "tms": "probe_tms", "tdi": "probe_tdi", "tdo": "probe_tdo"}
        idc = bm.JtagTap.IDCODE
        want = [f"IR TDO: {1:04b} (0x1), 4 bits",
                f"DR TDO: {idc:032b} (0x{idc:08x}), 32 bits"]
        self.decode_check(self.wave, self.wave.t, rename,
                          {"decoder": "jtag", "options": opts, "annotation": "bitstring-tdo", "expect": want})


# ---------------------------------------------------------------------------
# SWD (bus_models.SwdTarget; ADIv5 SWD protocol)
# ---------------------------------------------------------------------------
class SwdCheck(SigrokCase):
    def test_dpidr_read_ok_and_parity(self):
        w, value, ack = bm.swd_read_wave(bm.SwdTarget(), 0, 0)
        self.assertEqual((value, ack), (0x2BA01477, "OK"))
        self.assertEqual(bm.swd_parity([0, 1, 0, 0]), 1)  # even parity over APnDP RnW A2 A3

    def test_wait_ack(self):
        w, value, ack = bm.swd_read_wave(bm.SwdTarget(wait_acks=["WAIT"]), 0, 4)
        self.assertEqual((value, ack), (None, "WAIT"))

    def test_sigrok_ack_and_data(self):
        w, value, ack = bm.swd_read_wave(bm.SwdTarget(), 0, 0)
        opts = "swclk=probe_swclk:swdio=probe_swdio"
        rename = {"swclk": "probe_swclk", "swdio": "probe_swdio"}
        self.decode_check(w, w.t, rename,
                          {"decoder": "swd", "options": opts, "annotation": "ack", "expect": ["OK"]})
        self.decode_check(w, w.t, rename,
                          {"decoder": "swd", "options": opts, "annotation": "data", "expect": ["0x2ba01477"]})
        w2, _, _ = bm.swd_read_wave(bm.SwdTarget(wait_acks=["WAIT"]), 0, 4)
        self.decode_check(w2, w2.t, rename,
                          {"decoder": "swd", "options": opts, "annotation": "ack", "expect": ["WAIT"]})


# ---------------------------------------------------------------------------
# PS/2 (bus_models: device frames, host request-to-send and command)
# ---------------------------------------------------------------------------
class Ps2Check(SigrokCase):
    def setUp(self):
        super().setUp()
        self.w = bm.Wave({"clk": 1, "dat": 1})
        t = 1000 * bm.US
        t = bm.ps2_device_frame(self.w, t, 0x1C)
        t = bm.ps2_device_frame(self.w, t + 100 * bm.US, 0xF0)
        # sigrok's ps2 decoder reports a frame once two more falling clock edges have come
        t = bm.ps2_tail_pulse(self.w, t + 100 * bm.US)
        t = bm.ps2_tail_pulse(self.w, t)
        self.w.end(t + 200 * bm.US)

    def test_device_frames_parity_and_stop(self):
        frames = bm.ps2_frames_from_wave(self.w.changes["clk"], self.w.changes["dat"], self.w.t)
        self.assertEqual([f[0] for f in frames[:2]], [0x1C, 0xF0])
        self.assertTrue(all(f[1] and f[2] for f in frames[:2]), "parity and stop")

    def test_host_command_read_on_device_rising_edges(self):
        # the host's command 0xF4: DATA changes while CLK is low; the device samples on the rising
        # edge. Eight data bits LSB first, odd parity, stop 1, then the device's ACK (0).
        w = bm.Wave({"clk": 1, "dat": 1})
        t = bm.ps2_host_command(w, 0, 0xF4)
        w.end(t + 100 * bm.US)
        dat = w.changes["dat"]
        # the first rising edge is the request-to-send release, before the first bit
        samples = [bm.level_at(dat, t) for t in bm.edges(w.changes["clk"], "r")[1:]]
        self.assertEqual(samples[:8], [(0xF4 >> i) & 1 for i in range(8)])
        self.assertEqual(samples[8], bm.ps2_odd_parity(0xF4))
        self.assertEqual(samples[9], 1, "stop bit")
        self.assertEqual(samples[10], 0, "device ACK")

    def test_host_inhibit_is_100us_low(self):
        # the host's request to send holds CLK low for at least 100 us; device lows are half periods
        clk = self.w.changes["clk"]
        lows = [clk[i + 1][0] - t for i, (t, v) in enumerate(clk[:-1]) if v == 0]
        self.assertEqual(max(lows), bm.PS2_HALF)  # the device frames only
        w = bm.Wave({"clk": 1, "dat": 1})
        bm.ps2_host_command(w, 0, 0xF4)
        fall = bm.edges(w.changes["clk"], "f")[0]
        rise = bm.edges(w.changes["clk"], "r")[0]
        self.assertGreaterEqual(rise - fall, bm.PS2_INHIBIT)

    def single_frame_wave(self, byte):
        w = bm.Wave({"clk": 1, "dat": 1})
        t = bm.ps2_device_frame(w, 1000 * bm.US, byte)
        t = bm.ps2_tail_pulse(w, t + 100 * bm.US)
        t = bm.ps2_tail_pulse(w, t)
        w.end(t + 200 * bm.US)
        return w

    def test_sigrok_bits_match_the_frames(self):
        # one frame per trace (see the back-to-back test below). Device frame 0x1C: start 0, data
        # LSB first 0 0 1 1 1 0 0 0, odd parity 0, stop 1. Frame 0xF0: data 0 0 0 0 1 1 1 1, odd
        # parity 1, stop 1.
        cases = [(0x1C, [0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1]), (0xF0, [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1])]
        for byte, want in cases:
            with self.subTest(byte=hex(byte)):
                self.decode_check(self.single_frame_wave(byte), None, {"clk": "probe_clk", "dat": "probe_dat"},
                                  {"decoder": "ps2", "options": "clk=probe_clk:data=probe_dat", "annotation": "bit",
                                   "expect": [str(b) for b in want]})

    def test_back_to_back_frames_per_slice(self):
        # sigrok's ps2 decoder does not read two frames in one run as two frames: on the capture
        # of two frames it loses the second start bit (test/README.md, PS/2). So each frame is
        # decoded from its own slice of the capture, cut in the idle gap after its flush pulses.
        # The model's receiver must read each slice the same way.
        w = bm.Wave({"clk": 1, "dat": 1})
        t = bm.ps2_device_frame(w, 1000 * bm.US, 0x1C)
        t = bm.ps2_tail_pulse(w, t + 100 * bm.US)
        t = bm.ps2_tail_pulse(w, t)
        cut = t + 200 * bm.US  # the idle gap between the slices
        t = bm.ps2_device_frame(w, cut + 100 * bm.US, 0xF0)
        t = bm.ps2_tail_pulse(w, t + 100 * bm.US)
        t = bm.ps2_tail_pulse(w, t)
        w.end(t + 200 * bm.US)
        slices = [(bm.cut_wave(w, 0, cut), 0x1C), (bm.cut_wave(w, cut, w.t), 0xF0)]
        for sl, byte in slices:
            with self.subTest(byte=hex(byte)):
                got = bm.ps2_frames_from_wave(sl.changes["clk"], sl.changes["dat"], sl.t)
                self.assertEqual(got, [(byte, True, True)])
                want = [0] + [(byte >> i) & 1 for i in range(8)] + [bm.ps2_odd_parity(byte), 1]
                self.decode_check(sl, None, {"clk": "probe_clk", "dat": "probe_dat"},
                                  {"decoder": "ps2", "options": "clk=probe_clk:data=probe_dat", "annotation": "bit",
                                   "expect": [str(b) for b in want]})

# ---------------------------------------------------------------------------
# Model rules from the standards (no sigrok): known answers and rule checks. Each value here is
# from the standard named in the comment; a model that differs fails with the value it gave.
# ---------------------------------------------------------------------------
class ModelRules(unittest.TestCase):
    def test_crc15_can_known_answer(self):
        # CRC-15/CAN (poly 0x4599, init 0, no reflection, no xor-out): check value for "123456789"
        # is 0x059E (the standard CRC catalogue's check value for CRC-15/CAN).
        bits = [(b >> (7 - i)) & 1 for b in b"123456789" for i in range(8)]
        self.assertEqual(cn.crc15(bits), 0x059E)

    def test_crc15_poly_is_the_can_polynomial(self):
        # x^15 + x^14 + x^10 + x^8 + x^7 + x^4 + x^3 + 1 (ISO 11898-1 CRC sequence)
        self.assertEqual(cn.CRC_POLY, 0x4599)

    def test_error_flag_delimiter_and_intermission_lengths(self):
        # ISO 11898-1 error frame: error flag 6 dominant bits, error delimiter 8 recessive bits,
        # intermission 3 recessive bits, then the bus is idle.
        node = cn.CanNode("e", ack=False)
        node._error("test")
        counts = {}
        for _ in range(64):
            p = node.phase
            if p == cn.IDLE:
                break
            d = node.drive()
            if p == cn.ERR_FLAG:
                self.assertEqual(d, 0, "error flag bits are dominant")
            node.sample(d)
            counts[p] = counts.get(p, 0) + 1
        self.assertEqual(counts.get(cn.ERR_FLAG), 6, "error flag length")
        self.assertEqual(counts.get(cn.ERR_DELIM), 8, "error delimiter length")
        self.assertEqual(counts.get(cn.INTER), 3, "intermission length")

    def _receive_bits(self, wire_bits):
        rx = cn.CanNode("rx", ack=False)
        for b in wire_bits:
            rx.drive()
            rx.sample(b)
        return rx

    def test_dlc_9_to_15_means_eight_data_bytes(self):
        # ISO 11898-1: a DLC of 9 to 15 is treated as 8 data bytes. The frame below has DLC 12
        # and 8 data bytes; its CRC is computed over those bits.
        data = [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF]
        head = [0] + cn._msb(0x123, 11) + [0, 0, 0] + cn._msb(12, 4)
        for b in data:
            head += cn._msb(b, 8)
        body = head + cn._msb(cn.crc15(head), 15)
        kinds = cn.field_kinds(8)
        wire = [t[0] for t in cn.stuff(body, kinds)] + [t[0] for t in cn.TAIL]
        rx = self._receive_bits(wire)
        self.assertEqual(rx.received, [(0x123, data)], f"events {rx.events}")

    def test_bad_crc_is_not_received_and_flagged(self):
        # the CRC check is the receiver's: a frame with a bad CRC is an error, not a message
        rx = cn.CanNode("rx", ack=True)
        body = cn.body_bits(0x321, [0x0F], crc_flip=0b10)
        wire = [t[0] for t in cn.stuff(body, cn.field_kinds(1))] + [t[0] for t in cn.TAIL]
        for b in wire:
            rx.drive()
            rx.sample(b)
        self.assertEqual(rx.received, [])
        self.assertIn("crc-error", [e for _, e in rx.events])

    def test_swd_request_known_answers(self):
        # ADIv5 request header, LSB first: DPIDR read (APnDP 0, RnW 1, A 0x0) is 0xA5 and CTRL/STAT
        # read (APnDP 0, RnW 1, A 0x4) is 0x8D.
        def byte(bits):
            return sum(b << i for i, b in enumerate(bits))
        self.assertEqual(byte(bm.swd_request_bits(0, 1, 0x0)), 0xA5)
        self.assertEqual(byte(bm.swd_request_bits(0, 1, 0x4)), 0x8D)

    def test_swd_request_field_positions_and_parity(self):
        # ADIv5 header order: start 1, APnDP, RnW, A[2], A[3], parity (even over the four fields),
        # stop 0, park 1.
        for apndp, rnw, addr in itertools.product((0, 1), (0, 1), (0x0, 0x4, 0x8, 0xC)):
            bits = bm.swd_request_bits(apndp, rnw, addr)
            self.assertEqual(bits[0], 1, "start")
            self.assertEqual(bits[1], apndp, "APnDP")
            self.assertEqual(bits[2], rnw, "RnW")
            self.assertEqual(bits[3], (addr >> 2) & 1, "A[2]")
            self.assertEqual(bits[4], (addr >> 3) & 1, "A[3]")
            self.assertEqual(sum(bits[1:6]) % 2, 0, "even parity over the fields and the parity bit")
            self.assertEqual(bits[6], 0, "stop")
            self.assertEqual(bits[7], 1, "park")

    def test_intermission_after_a_good_frame_is_three_bits(self):
        # ISO 11898-1: after the EOF of a frame that was received without error, the node has 3
        # intermission bits before it is idle (the error path is checked above; this is the frame path).
        rx = cn.CanNode("rx", ack=False)
        body = cn.body_bits(0x321, [0x0F])
        wire = [t[0] for t in cn.stuff(body, cn.field_kinds(1))] + [t[0] for t in cn.TAIL]
        for b in wire:
            rx.drive()
            rx.sample(b)
        self.assertEqual(rx.received, [(0x321, [0x0F])], "the frame is received")
        counts = {}
        for _ in range(64):
            p = rx.phase
            if p == cn.IDLE:
                break
            d = rx.drive()
            rx.sample(d)
            counts[p] = counts.get(p, 0) + 1
        self.assertEqual(rx.phase, cn.IDLE, "the node reaches idle")
        self.assertEqual(counts.get(cn.INTER), 3, "intermission length after a frame")

    def test_swd_host_request_parity_is_checked(self):
        # ADIv5: the request's parity bit is even over APnDP, RnW, A[2], A[3]. A request with the
        # parity bit flipped is a protocol error in the model (the chip's header is wrong).
        good = bm.SwdPhy()
        good._request(bm.swd_request_bits(0, 1, 0x4))
        self.assertEqual([e for e in good.errors if "bad request" in e], [], "good parity is no error")
        bad_bits = bm.swd_request_bits(0, 1, 0x4)
        bad_bits[5] ^= 1
        bad = bm.SwdPhy()
        bad._request(bad_bits)
        self.assertTrue(any("bad request" in e for e in bad.errors), "flipped parity is an error")

    def test_jtag_tap_table_matches_ieee_1149_1(self):
        # IEEE 1149.1 state diagram, the next state for TMS = 0 and TMS = 1 from each of the 16 states
        table = {
            "TLR": ("RTI", "TLR"), "RTI": ("RTI", "SDR"), "SDR": ("CDR", "SIR"),
            "CDR": ("SHDR", "EDR1"), "SHDR": ("SHDR", "EDR1"), "EDR1": ("PDR", "UDR"),
            "PDR": ("PDR", "EDR2"), "EDR2": ("SHDR", "UDR"), "UDR": ("RTI", "SDR"),
            "SIR": ("CIR", "TLR"), "CIR": ("SHIR", "EIR1"), "SHIR": ("SHIR", "EIR1"),
            "EIR1": ("PIR", "UIR"), "PIR": ("PIR", "EIR2"), "EIR2": ("SHIR", "UIR"),
            "UIR": ("RTI", "SDR"),
        }
        self.assertEqual(len(bm.TAP_NEXT), 16)
        for state, nxt in table.items():
            self.assertEqual(bm.tap_next(state, 0), nxt[0], f"{state} TMS=0")
            self.assertEqual(bm.tap_next(state, 1), nxt[1], f"{state} TMS=1")

    def test_ps2_host_inhibit_is_at_least_100_us(self):
        # Chapweske: the host inhibits by holding CLK low for at least 100 us
        self.assertGreaterEqual(bm.PS2_INHIBIT, 100 * bm.US)
        w = bm.Wave({"clk": 1, "dat": 1})
        bm.ps2_host_command(w, 0, 0xF4)
        fall = bm.edges(w.changes["clk"], "f")[0]
        rise = bm.edges(w.changes["clk"], "r")[0]
        self.assertGreaterEqual(rise - fall, 100 * bm.US)


if __name__ == "__main__":
    unittest.main()
