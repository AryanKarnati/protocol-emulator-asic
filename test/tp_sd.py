# SPDX-License-Identifier: Apache-2.0
#
# Third-party programs, pico-extras sd_card.pio: the host side, ported from pico_sd_card/sd_card.c (sd_init,
# sd_command, sd_wait, sd_set_wide_bus, the 1-bit and 4-bit single block read), driving the chip through polyglot.py; the DMA
# transfers of the C code become FIFO accesses over the host link. The card model is tp_sdcard.py; the checks of what
# happened on the wire are tp_sd_check.py (and sigrok's sdcard_sd decoder).
import cocotb
from cocotb.triggers import ClockCycles, Edge

from proto_common import ExtBit
import tp_common as tp

# sd_cmd_or_dat public labels (pioasm: programs/third_party/generated/sd_card.pioasm.json)
WAIT_HIGH, WAITING, SEND_BITS, INLINE, RECEIVE_BITS = 0, 2, 3, 7, 9
CLK_SM, CMD_SM, DAT_SM = 0, 1, 2
CLK_PIN, CMD_PIN, DAT_PIN = 8, 0, 1  # chip pins: uo_out[0], uio[0], uio[1]


# ------------------------------------------------------------------------------------------------------------------
# Host side, ported from sd_card.c
# ------------------------------------------------------------------------------------------------------------------
def _crc7_table():
    """The table form of CRC7 (x^7 + x^3 + 1) that sd_card.c uses (crc7_table), byte at a time, as the C code builds it."""
    t = []
    for b in range(256):
        c = b
        for _ in range(8):
            c = ((c << 1) ^ 0x12 << 0) & 0xFF if c & 0x80 else (c << 1) & 0xFF
        t.append(c)
    return t


_CRC7_T = _crc7_table()


def crc7_bytes(data):
    """CRC7 of a byte string, as `crc7_table` in sd_card.c: table over the byte, the polynomial held in the top 7 bits."""
    c = 0
    for b in data:
        c = _CRC7_T[c ^ b]
    return c >> 1


def to_bits(v, n):
    return [(v >> (n - 1 - i)) & 1 for i in range(n)]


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
    """sd_make_command(): the packed 64 bits, here with the CRC7 from this file's table function (like crc7_table)."""
    cmd |= 0x40
    crc = crc7_bytes(bytes([cmd, b0, b1, b2, b3]))  # the 40 bits: start 0, transmission 1, index, argument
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
        """What the C code checks of an ordinary response: the index. (The CRC7 of every response is checked from the wire by
        tp_sd_check.py, which shares no code with this file.)"""
        w0 = words[0] >> 1
        assert cmd == w0 >> 24, "response index %02x != %02x" % (w0 >> 24, cmd)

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

    def run_probe(self):
        """CMD0 then CMD8 only (the Ncr sweep): returns whether the R7 came back aligned."""
        r = {}
        self.command(sd_make_command(0, 0, 0, 0, 0), 0)
        w = self.command(sd_make_command(8, 0, 0, 1, 0xA5), 6)
        b = self.fixup48(w)
        r["r7"] = b
        r["ok"] = b[4] == 0xA5 and (w[0] >> 1) >> 24 == 8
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
