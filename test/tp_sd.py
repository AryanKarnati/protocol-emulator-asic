# SPDX-License-Identifier: Apache-2.0
#
# Third-party programs, pico-extras sd_card.pio: (1) a host side ported from pico_sd_card/sd_card.c (sd_init,
# sd_command, sd_wait, sd_set_wide_bus, the 1-bit single block read), driving the chip through polyglot.py; the DMA
# transfers of the C code become FIFO accesses over the host link. (2) A card model written from the SD Physical Layer
# Simplified Specification (command/response framing, CRC7, CRC16, R1/R2/R3/R6/R7, busy on DAT0, a single block
# read), run as a cocotb coroutine on the pads. The model shares no code with sd_card.c: CRCs are bitwise.
import cocotb
from cocotb.triggers import ClockCycles, Edge

from proto_common import ExtBit
import tp_common as tp

# sd_cmd_or_dat public labels (pioasm: programs/third_party/generated/sd_card.pioasm.json)
WAIT_HIGH, WAITING, SEND_BITS, INLINE, RECEIVE_BITS = 0, 2, 3, 7, 9
CLK_SM, CMD_SM, DAT_SM = 0, 1, 2
CLK_PIN, CMD_PIN, DAT_PIN = 8, 0, 1  # chip pins: uo_out[0], uio[0], uio[1]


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

    NCR = 8  # clocks from the command end bit to the response start bit (spec Ncr: 2 to 64)
    RCA = 0xB6C1
    BLOCK = bytes(((i * 7 + 3) ^ (i >> 5)) & 0xFF for i in range(512))

    def __init__(self, dut, log=None):
        self.dut = dut
        self.cmd = ExtBit(dut, "ext_uio", 0)
        self.dat = ExtBit(dut, "ext_uio", 1)
        self.dats = [ExtBit(dut, "ext_uio", 1 + k) for k in range(4)]  # DAT0..DAT3
        self.cmds = []          # (index, arg, crc_ok, framing_ok, clocks_since_power_up_high)
        self.errors = []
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
            if clk == 0:  # falling edge: sample CMD (host bit k is stable from just after the previous rising edge)
                sampled = int(dut.uio_in.value) & 1
                continue
            # rising edge
            self.clk_edges += 1
            bit = sampled
            transmitted = False
            if resp:  # we are transmitting; the host is waiting
                transmitted = True
                await ClockCycles(dut.clk, 3)
                self.cmd.value = resp.pop(0)
                if not resp:
                    self.cmd.value = 1  # released after the end bit (next edge)
            elif wait_clocks > 0:
                wait_clocks -= 1
                if wait_clocks == 0:
                    resp = self.pending
                    transmitted = True
                    await ClockCycles(dut.clk, 3)
                    self.cmd.value = resp.pop(0)
            else:
                self.cmd.value = 1
            # DAT0: busy, then data block
            if busy_clocks > 0:
                busy_clocks -= 1
                if busy_clocks == 0:
                    await ClockCycles(dut.clk, 3)
                    self.dat.value = 1
                    self.busy_release_cycle = tp_now(dut)
            elif data_wait > 0:
                data_wait -= 1
                if data_wait == 0:
                    data = self.pending_data
                    self.data_start_cycle = tp_now(dut)
            elif data:
                await ClockCycles(dut.clk, 3)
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
        self.cmds.append((idx, arg, crc_ok, framing, self.high_clocks, self.acmd))
        if not (crc_ok and framing):
            self.errors.append(("bad frame/crc", idx, arg, crc_ok, framing))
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


# ------------------------------------------------------------------------------------------------------------------
# Host side, ported from sd_card.c
# ------------------------------------------------------------------------------------------------------------------
def pio_encode_jmp(a):
    return a


def pio_encode_in_null(n):
    return 0x4060 | (n & 31)


def pio_encode_set_pindirs(v):
    return 0xE080 | v


def pio_encode_wait_pin_high(p):
    return 0x20A0 | p


def sd_pio_cmd(cmd, param):
    return (pio_encode_jmp(cmd) << 16) | param


def bswap32(x):
    return int.from_bytes(x.to_bytes(4, "little"), "big")


def sd_make_command(cmd, b0, b1, b2, b3):
    """sd_make_command(): the packed 64 bits, here with the CRC7 from this file's own bitwise function, not crc7_table."""
    cmd |= 0x40
    bits = to_bits(cmd, 8) + to_bits(b0, 8) + to_bits(b1, 8) + to_bits(b2, 8) + to_bits(b3, 8)
    crc = crc7(bits)  # the 40 bits: start 0, transmission 1, index, argument
    rc = b3
    rc = (rc << 8) | crc << 1 | 1  # crc and stop bit
    rc = (rc << 16) | WAIT_HIGH
    rc = (rc << 8) | cmd
    rc = (rc << 8) | b0
    rc = (rc << 8) | b1
    rc = (rc << 8) | b2
    return rc


class SDHost:
    """sd_card.c on the chip. be is the ChipBackend of tp_common (bridge thread)."""

    def __init__(self, be, sim, four=False):
        self.four = four
        self.be = be
        self.chip = be.chip
        self.sim = sim
        self.rca = (0, 0)
        self.log = []   # (what, value)
        self.words_rx = 0

    # --- helpers -------------------------------------------------------------
    def put(self, sm, words):
        self.be._push_words(sm, words)

    def tx_empty(self, sm):
        return self.chip.fifo_levels(sm)[0] == 0

    def acquiesce(self, sm, limit=400):
        n = 0
        while not self.tx_empty(sm):
            self.be.check_budget()
            n += 1
            assert n < limit, "stuck: TX FIFO never empty"
        n = 0
        while True:
            self.be.check_budget()
            if self.chip.sm(sm).regs()["addr"] == WAITING:
                return
            n += 1
            assert n < limit, "stuck: SM %d not at the waiting_for_cmd state" % sm

    def pop_words(self, sm, count, limit=20000):
        out = []
        n = 0
        while len(out) < count:
            self.be.check_budget()
            lvl = self.chip.fifo_levels(sm)[1]
            if sm == DAT_SM:
                self.pops = getattr(self, "pops", [])
                self.pops.append((self.sim.cycle(), lvl, len(out)))
            if lvl:
                k = min(lvl, count - len(out))
                out += self.chip.read(0x050 + 4 * sm, k, fixed=True)
            else:
                n += 1
                assert n < limit, "stuck: RX FIFO of SM %d empty (%d of %d words)" % (sm, len(out), count)
        return out

    # --- sd_command ------------------------------------------------------------
    def command(self, packed, nbytes):
        """sd_command(): returns the received words (not fixed up) or None."""
        c = self.chip
        self.acquiesce(CMD_SM)
        c.sm(CMD_SM).active(0)
        self.put(CMD_SM, [sd_pio_cmd(SEND_BITS, 48 - 1), packed & 0xFFFFFFFF, packed >> 32])
        if not nbytes:
            c.sm(CMD_SM).active(1)
            return None
        bit_length = nbytes * 8
        self.put(CMD_SM, [sd_pio_cmd(RECEIVE_BITS, bit_length - 1)])
        c.sm(CMD_SM).active(1)
        if bit_length & 31:
            self.put(CMD_SM, [sd_pio_cmd(INLINE, pio_encode_in_null(32 - (bit_length & 31)))])
        self.put(CMD_SM, [sd_pio_cmd(INLINE, pio_encode_jmp(WAIT_HIGH))])
        words = self.pop_words(CMD_SM, (nbytes + 3) // 4)
        return words

    @staticmethod
    def fixup48(w):
        b0 = w[0]
        w1 = bswap32(((w[1] >> 1) | ((b0 & 1) << 31)) & 0xFFFFFFFF)
        w0 = bswap32(b0 >> 1)
        return w0.to_bytes(4, "little") + w1.to_bytes(4, "little")  # b[0..7] as the C byte view

    def check_r1(self, cmd, words):
        """The C code's check for ordinary responses, with the CRC7 from this file's bitwise function."""
        w0 = words[0] >> 1
        w1 = (words[1] >> 1) | (0x80000000 if words[0] & 1 else 0)
        assert cmd == w0 >> 24, "response index %02x != %02x" % (w0 >> 24, cmd)
        bits = to_bits(w0 >> 24, 8) + to_bits((w0 >> 16) & 255, 8) + to_bits((w0 >> 8) & 255, 8) + to_bits(w0 & 255, 8) \
            + to_bits(w1 >> 24, 8)
        crc = crc7(bits)
        assert ((crc << 1) | 1) == (w1 >> 16) & 255, "response CRC7 %02x != %02x" % ((crc << 1) | 1, (w1 >> 16) & 255)

    # --- sd_init (1 pin) ---------------------------------------------------------------
    def init(self, prog_cmd, prog_clk, clkdiv=50):
        import polyglot as pg
        c = self.chip
        h_cmd = c.load(prog_cmd)  # origin 0
        h_clk = c.load(prog_clk)
        c.sm(CLK_SM).init(h_clk, clkdiv=float(clkdiv), sideset_base=CLK_PIN)
        c.sm(CMD_SM).init(h_cmd, clkdiv=float(clkdiv), out_base=CMD_PIN, out_count=1, set_base=CMD_PIN, set_count=1,
                          in_base=CMD_PIN)
        nd = 4 if self.four else 1
        c.sm(DAT_SM).init(h_cmd, clkdiv=float(clkdiv), out_base=DAT_PIN, out_count=nd, set_base=DAT_PIN, set_count=nd,
                          in_base=DAT_PIN)
        self.handles = (h_clk, h_cmd)
        c.sm(CMD_SM).exec(pio_encode_jmp(WAIT_HIGH))
        c.sm(DAT_SM).exec(pio_encode_jmp(WAITING))
        dmask = 0xF if self.four else 1
        mask = (1 << CLK_PIN) | (1 << CMD_PIN) | (dmask << DAT_PIN)
        c.sm(CLK_SM).set_pindirs_with_mask(mask, mask)
        c.sm(DAT_SM).exec(0xE000 | dmask)  # set pins, dat_pin_mask
        self.put(CMD_SM, [sd_pio_cmd(SEND_BITS, 80 - 1), 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFF0000 | pio_encode_jmp(WAIT_HIGH)])
        self.enable_in_sync((1 << CMD_SM) | (1 << CLK_SM) | (1 << DAT_SM))

    def enable_in_sync(self, mask):
        c = self.chip
        c._ctrl_enable |= mask
        c._ctrl_write(pulses=mask << 8)  # CLKDIV_RESTART in the same write: pio_enable_sm_mask_in_sync

    def set_clock_divider(self, div):
        c = self.chip
        mask = 0
        for sm in (CLK_SM, CMD_SM, DAT_SM):
            # pio_sm_set_clkdiv_int_frac(div, 0)
            c.write(0x200 + 0x40 * sm, [div << 16])
            c._shadow[0x200 + 0x40 * sm] = div << 16
            mask |= 1 << sm
        c._ctrl_write(pulses=mask << 8)

    def sd_wait(self):
        self.acquiesce(DAT_SM)
        self.put(DAT_SM, [sd_pio_cmd(INLINE, pio_encode_set_pindirs(0)),
                          sd_pio_cmd(INLINE, pio_encode_wait_pin_high(0)),
                          sd_pio_cmd(INLINE, pio_encode_jmp(WAIT_HIGH))])
        self.acquiesce(DAT_SM)
        return self.sim.cycle()

    def run_init(self):
        r = {}
        self.command(sd_make_command(0, 0, 0, 0, 0), 0)
        w = self.command(sd_make_command(8, 0, 0, 1, 0xA5), 6)
        b = self.fixup48(w)
        r["r7"] = b
        assert b[4] == 0xA5, "R7 check pattern %02x, raw words %s, bytes %s" % (b[4], [hex(x) for x in w], b.hex())
        self.check_r1(8, w)
        r["acmd41"] = []
        while True:
            self.check_r1(55, self.command(sd_make_command(55, 0, 0, 0, 0), 6))
            w = self.command(sd_make_command(41, 0x40, 0x10, 0, 0), 6)
            b = self.fixup48(w)
            w0 = w[0] >> 1
            w1 = (w[1] >> 1) | (0x80000000 if w[0] & 1 else 0)
            assert (w0 & 0xFF1E0000) == 0x3F000000 and (w1 >> 16) == 0xFF, "bad ACMD41 response"
            assert b[0] == 0x3F
            r["acmd41"].append(bytes(b[:6]))
            if b[1] & 0x80:
                break
            assert len(r["acmd41"]) < 6
        w = self.command(sd_make_command(2, 0, 0, 0, 0), 17)
        r["cid_words"] = w
        w = self.command(sd_make_command(3, 0, 0, 0, 0), 6)
        self.check_r1(3, w)
        b = self.fixup48(w)
        self.rca = (b[1], b[2])
        r["rca"] = (b[1] << 8) | b[2]
        w = self.command(sd_make_command(7, self.rca[0], self.rca[1], 0, 0), 6)
        self.check_r1(7, w)
        r["cmd7_end"] = self.sim.cycle()
        r["wait_done"] = self.sd_wait()
        # sd_set_wide_bus(false)
        self.check_r1(55, self.command(sd_make_command(55, self.rca[0], self.rca[1], 0, 0), 6))
        self.check_r1(6, self.command(sd_make_command(6, 0, 0, 0, 2 if self.four else 0), 6))
        self.wide = self.four
        return r

    def set_wrap(self, sm, bottom, top):
        """pio_sm_set_wrap: EXECCTRL wrap bottom/top fields (chip: the RP2040 layout)."""
        import polyglot as pg
        a = 0x200 + 0x40 * sm + 0x04
        v = self.chip._shadow.get(a, 0)
        v = (v & ~((0x1F << 12) | (0x1F << 7))) | (top << 12) | (bottom << 7)
        self.chip.write(a, [v])
        self.chip._shadow[a] = v

    def read_block(self, block):
        """sd_readblocks_sync for one block, 1-bit bus: queue the DAT SM words, then CMD17; read 128 data words
        and the CRC word. Returns (data bytes, crc16 from the card)."""
        self.acquiesce(DAT_SM)
        wide = getattr(self, "wide", False)
        bit_length = 512 * 8 + (64 if wide else 16)
        if wide:
            self.set_wrap(DAT_SM, 16, 14 - 1)  # wrap_target_for_4bit_receive, wrap_for_4bit_receive - 1
            self.put(DAT_SM, [sd_pio_cmd(RECEIVE_BITS, bit_length // 4 - 1)])
        else:
            self.put(DAT_SM, [sd_pio_cmd(RECEIVE_BITS, bit_length - 1)])
        if bit_length & 31:  # 1-bit: 4112 & 31 = 16: pad with in null, 16
            self.put(DAT_SM, [sd_pio_cmd(INLINE, pio_encode_in_null(32 - (bit_length & 31)))])
        self.put(DAT_SM, [sd_pio_cmd(INLINE, pio_encode_jmp(WAITING))])
        w = self.command(sd_make_command(17, block >> 24, block >> 16 & 255, block >> 8 & 255, block & 255), 6)
        self.check_r1(17, w)
        words = self.pop_words(DAT_SM, 130 if wide else 129, limit=40000)
        data = b"".join(bswap32(x).to_bytes(4, "little") for x in words[:128])  # bswap: card order
        if wide:
            return data, words[128:130]
        return data, words[128] >> 16
