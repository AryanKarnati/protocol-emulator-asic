# SPDX-License-Identifier: Apache-2.0
#
# The SD card model for the third-party sd_card.pio tests (docs/third_party.md): written from the SD Physical Layer
# Simplified Specification (command/response framing, CRC7, CRC16, R1/R2/R3/R6/R7, busy on DAT0, a single block
# read), run as a cocotb coroutine on the pads. It shares no code with the host side (tp_sd.py, a port of sd_card.c) or
# with the checker (tp_sd_check.py); its CRCs are bitwise.
import cocotb
from cocotb.triggers import ClockCycles, Edge

from proto_common import ExtBit
import tp_common as tp

def crc7(bits):
    """CRC7, x^7 + x^3 + 1, MSB first, init 0 (SD spec 4.5)."""
    c = 0
    for b in bits:
        fb = ((c >> 6) & 1) ^ b
        c = (c << 1) & 0x7F
        if fb:
            c ^= 0x09
    return c


def crc16(bits):
    """CRC16-CCITT, x^16 + x^12 + x^5 + 1, MSB first, init 0 (SD spec 4.5)."""
    c = 0
    for b in bits:
        fb = ((c >> 15) & 1) ^ b
        c = (c << 1) & 0xFFFF
        if fb:
            c ^= 0x1021
    return c


def to_bits(v, n):
    return [(v >> (n - 1 - i)) & 1 for i in range(n)]


def from_bits(bits):
    v = 0
    for b in bits:
        v = (v << 1) | b
    return v


def r_frame(cmd, arg):
    """R1/R6/R7 style 48-bit response: start 0, transmission 0, index, 32 bits, CRC7, end 1."""
    body = to_bits(cmd, 6) + to_bits(arg, 32)
    return [0, 0] + body + to_bits(crc7([0, 0] + body), 7) + [1]


def r3_frame(ocr):
    return [0, 0] + [1] * 6 + to_bits(ocr, 32) + [1] * 7 + [1]


def cid_bytes():
    b = bytearray([0x03, 0x53, 0x44, 0x53, 0x44, 0x54, 0x53, 0x54, 0x10, 0x12, 0x34, 0x56, 0x78, 0x01, 0x5C])
    crc = crc7(sum((to_bits(x, 8) for x in b), []))
    return bytes(b) + bytes([(crc << 1) | 1])


def r2_frame():
    cid = cid_bytes()
    bits = sum((to_bits(x, 8) for x in cid), [])
    return [0, 0] + [1] * 6 + bits  # 127 bits + the register's own end bit = 128


class SDCard:
    """The card, from the spec. Reads CMD at the falling clock edge (the middle of the host's bit), acts at the rising
    edge, drives CMD and DAT0 right after the rising edge. Idle clocks with CMD high are counted before CMD0
    (the spec asks for 74)."""

    NCR = 8  # clocks from the command end bit to the response start bit (spec Ncr: 2 to 64; per-instance ncr overrides)
    RCA = 0xB6C1
    BLOCK = bytes(((i * 7 + 3) ^ (i >> 5)) & 0xFF for i in range(512))

    def __init__(self, dut, log=None, ncr=None, lat=3):
        """log: a tp_common.PadLog on the same pads (the card samples CMD from its history, the value just before each rising
        clock edge). ncr: clocks from the command end bit to the response start bit. lat: cycles from the rising clock edge to
        the card's output change (the spec's output delay is at most 14 ns, under one 60 MHz cycle: lat 0 means 'in the same
        time step as the edge'; 3 was the first version's choice)."""
        self.dut = dut
        self.log = log
        self.lat = lat
        if ncr is not None:
            self.NCR = ncr
        self.cmd = ExtBit(dut, "ext_uio", 0)
        self.dat = ExtBit(dut, "ext_uio", 1)
        self.dats = [ExtBit(dut, "ext_uio", 1 + k) for k in range(4)]  # DAT0..DAT3
        self.cmds = []          # (index, arg, crc_ok, framing_ok, clocks_since_power_up_high)
        self.errors = []
        self.junk = []          # frames ignored for a bad CRC7 or end bit: (index, arg, crc_ok, framing_ok, clock edge)
        self.state = "idle_pre"  # before CMD0
        self.acmd = False
        self.acmd41_calls = 0
        self.high_clocks = 0
        self.high_before_cmd0 = None
        self.selected = False
        self.busy_release_cycle = None
        self.data_start_cycle = None
        self.width4 = False
        self.clk_edges = 0
        self.task = None

    def start(self):
        from cocotb.utils import get_sim_time
        self.t0 = get_sim_time("ps")
        tp_now.t0 = self.t0
        self.task = cocotb.start_soon(self.run())

    async def _lat(self):
        if self.lat:
            await ClockCycles(self.dut.clk, self.lat)

    def cmd_before(self, t_ps):
        """CMD pad level just before t_ps (the value the card samples at a rising clock edge at t_ps)."""
        for r in reversed(self.log.rows):
            if r[0] < t_ps:
                return r[2] & 1
        return 1

    def stop(self):
        if self.task:
            self.task.cancel()

    async def run(self):
        dut = self.dut
        resp = []
        wait_clocks = 0
        data = []
        data_wait = 0
        busy_clocks = 0
        cmdbits = []
        collecting = False
        sampled = 1
        last = int(dut.uo_out.value) & 1
        while True:
            await Edge(dut.uo_out)
            clk = int(dut.uo_out.value) & 1
            if clk == last:
                continue
            last = clk
            if clk == 0:  # falling edge
                continue
            # rising edge: the card samples CMD here (the value just before the edge)
            from cocotb.utils import get_sim_time
            self.clk_edges += 1
            bit = self.cmd_before(get_sim_time("ps")) if self.log is not None else (int(dut.uio_in.value) & 1)
            transmitted = False
            if resp:  # we are transmitting; the host is waiting
                transmitted = True
                await self._lat()
                self.cmd.value = resp.pop(0)
                if not resp:
                    self.cmd.value = 1  # released after the end bit (next edge)
            elif wait_clocks > 0:
                wait_clocks -= 1
                if wait_clocks == 0:
                    resp = self.pending
                    transmitted = True
                    await self._lat()
                    self.cmd.value = resp.pop(0)
            else:
                self.cmd.value = 1
            # DAT0: busy, then data block
            if busy_clocks > 0:
                busy_clocks -= 1
                if busy_clocks == 0:
                    await self._lat()
                    self.dat.value = 1
                    self.busy_release_cycle = tp_now(dut)
            elif data_wait > 0:
                data_wait -= 1
                if data_wait == 0:
                    data = self.pending_data
                    self.data_start_cycle = tp_now(dut)
            elif data:
                await self._lat()
                v = data.pop(0)
                if self.width4:
                    for k in range(4):
                        self.dats[k].value = (v >> k) & 1
                else:
                    self.dat.value = v
                if not data:
                    self.dat_release = True
            else:
                self.dat.value = 1
                if self.width4:
                    for k in range(4):
                        self.dats[k].value = 1
            # command collector
            if transmitted:
                continue  # our own bits on the line are not commands
            if not collecting:
                if bit == 1 and not resp and wait_clocks == 0:
                    if self.state == "idle_pre":
                        self.high_clocks += 1
                elif bit == 0 and not resp and wait_clocks == 0:
                    collecting = True
                    cmdbits = [0]
                continue
            cmdbits.append(bit)
            if len(cmdbits) == 48:
                collecting = False
                ctl = self.handle(cmdbits)
                if ctl:
                    wait_clocks = ctl["wait"]
                    self.pending = ctl["resp"]
                    busy_clocks = ctl.get("busy", 0)
                    if busy_clocks:
                        self.dat.value = 0
                    if ctl.get("data"):
                        data_wait = ctl["data_wait"]
                        self.pending_data = ctl["data"]
                    # the response may not start before the command's end bit has been clocked
                    wait_clocks = max(wait_clocks, 2)

    # --- protocol -----------------------------------------------------------------------------
    def handle(self, bits):
        idx = from_bits(bits[2:8])
        arg = from_bits(bits[8:40])
        crc = from_bits(bits[40:47])
        framing = bits[0] == 0 and bits[1] == 1 and bits[47] == 1
        crc_ok = crc == crc7(bits[:40])
        if crc_ok and framing:
            self.cmds.append((idx, arg, crc_ok, framing, self.high_clocks, self.acmd))
        if not (crc_ok and framing):
            # a card ignores a command whose CRC7 or end bit is wrong; it is recorded, and the test decides if it is expected
            self.junk.append((idx, arg, crc_ok, framing, self.clk_edges))
            return None
        acmd = self.acmd
        self.acmd = False
        N = self.NCR
        if idx == 0:
            self.high_before_cmd0 = self.high_clocks
            self.state = "idle"
            return None
        if idx == 8:
            if arg & 0xFFF != 0x1A5 or (arg >> 8) & 0xF != 1:
                self.errors.append(("bad CMD8 arg", arg))
                return None
            return {"wait": N, "resp": r_frame(8, arg & 0xFFF)}
        if idx == 55:
            self.acmd = True
            st = (0x20) | (self.state_code() << 9) | (1 << 8)
            return {"wait": N, "resp": r_frame(55, st)}
        if idx == 41 and acmd:
            self.acmd41_calls += 1
            if arg & 0x40100000 != 0x40100000:
                self.errors.append(("ACMD41 arg", arg))
            ready = self.acmd41_calls >= 2
            if ready:
                self.state = "ready"
            return {"wait": N, "resp": r3_frame((0xC0FF8000 if ready else 0x00FF8000))}
        if idx == 2:
            self.state = "ident"
            return {"wait": N, "resp": r2_frame()}
        if idx == 3:
            self.state = "stby"
            return {"wait": N, "resp": r_frame(3, (self.RCA << 16) | (1 << 8) | (3 << 9))}
        if idx == 7:
            if arg >> 16 != self.RCA:
                self.errors.append(("CMD7 RCA", arg))
                return None
            self.state = "tran"
            self.selected = True
            return {"wait": N, "resp": r_frame(7, (4 << 9) | (1 << 8)), "busy": 40}
        if idx == 6 and acmd:
            self.width4 = bool(arg & 3 == 2)
            return {"wait": N, "resp": r_frame(6, (4 << 9) | (1 << 8) | 0x20 * 0)}
        if idx == 17:
            if self.state != "tran":
                self.errors.append(("CMD17 state", self.state))
            blk = self.BLOCK
            bitsd = sum((to_bits(x, 8) for x in blk), [])
            if self.width4:  # one nibble per clock, high nibble first; each line has its own CRC16 over its own bits
                nib = [x >> 4 for x in blk for _ in (0,)]
                nib = []
                for x in blk:
                    nib += [x >> 4, x & 15]
                lines = [[(n >> k) & 1 for n in nib] for k in range(4)]
                crcs = [to_bits(crc16(lines[k]), 16) for k in range(4)]
                data = [0] + nib + [sum(crcs[k][j] << k for k in range(4)) for j in range(16)] + [15]
                self.line_crcs = [crc16(lines[k]) for k in range(4)]
            else:
                data = [0] + bitsd + to_bits(crc16(bitsd), 16) + [1]
            self.last_block_arg = arg
            return {"wait": N, "resp": r_frame(17, (4 << 9) | (1 << 8)), "data": data, "data_wait": N + 48 + 4}  # Nac: data starts after the response
        self.errors.append(("unknown", idx, arg))
        return None

    def state_code(self):
        return {"idle_pre": 0, "idle": 0, "ready": 1, "ident": 2, "stby": 3, "tran": 4}[self.state]


def tp_now(dut):
    """Cycles since the card was started (tp_common's SimSide counts from the same instant)."""
    from cocotb.utils import get_sim_time
    return int((get_sim_time("ps") - tp_now.t0) / tp.CLK_PERIOD_PS)


tp_now.t0 = 0


