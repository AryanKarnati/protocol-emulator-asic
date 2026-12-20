# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: pico-extras sd_card.pio (sd_clk + sd_cmd_or_dat, three SMs: clock, CMD, DAT)
# driven by a host port of pico_sd_card/sd_card.c (tp_sd.py) against a card model written from the SD Physical Layer
# Simplified Specification (tp_sd.py: bitwise CRC7/CRC16, R1/R2/R3/R6/R7, R1b busy on DAT0, single block read).
# Pins: CLK = uo_out[0] (chip pin 8), CMD = uio[0] (pin 0), DAT0 = uio[1] (pin 1); the card pulls the open-drain
# uio lines low (ext_uio) and the pads idle high (the C code enables pull-ups).
import cocotb

import tp_common as tp
from tp_common import PadLog, run_thread, runs, start, HZ, tp_test
from proto_common import ext_reset
import tp_sd
from tp_sd import SDCard, SDHost, crc16, to_bits, from_bits, cid_bytes
from test_tp_pe import pe_program, rising

EXPECT_CMDS = [0, 8, 55, 41, 55, 41, 2, 3, 7, 55, 6]  # sd_init() order, one data pin, then sd_set_wide_bus(false)


async def _sd(dut, read_block=None, div_read=16, four=False):
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0, uio=0xFF)
    card = SDCard(dut)
    card.start()
    log = PadLog(dut)

    def fn(be, sim):
        prog_cmd, p1 = pe_program("sd_card", "sd_cmd_or_dat", out_right=False, in_right=False, autopull=True,
                                  autopush=True, pull_thresh=0, push_thresh=0, origin=0)
        prog_clk, p2 = pe_program("sd_card", "sd_clk")
        h = SDHost(be, sim, four=four)
        h.init(prog_cmd, prog_clk, clkdiv=50)
        try:
            r = h.run_init()
        except AssertionError as e:
            return {"exc": str(e), "at": sim.cycle()}
        r["div50_end"] = sim.cycle()
        if read_block is not None:
            h.set_clock_divider(div_read)
            r["read_start"] = sim.cycle()
            r["data"], r["crc"] = h.read_block(read_block)
            r["read_end"] = sim.cycle()
        else:
            h.set_clock_divider(1)  # sd_init's last step: as fast as possible
            r["div1_at"] = sim.cycle()
            be.idle(400)
        r["pops"] = getattr(h, "pops", [])
        return r

    r, be, sim = await run_thread(dut, link, fn, max_cycles=(800000 if read_block is not None else 420000))
    card.stop()
    if "exc" in r:
        h0 = log.pin(0)
        print("SD debug: host failed at cycle", r["at"], ":", r["exc"])
        print("SD debug: cards cmds", card.cmds, card.errors)
        print("SD debug: CMD pad changes", [(int(c), v) for c, v in h0][:80])
        print("SD debug: clk rises", [int(c) for c in rising(log.pin(8))][:5], "...")
        raise AssertionError(r["exc"])
    return r, card, log, be, sim


def _check_init(r, card, log):
    assert [c[0] for c in card.cmds][:len(EXPECT_CMDS)] == EXPECT_CMDS, card.cmds
    assert all(c[2] and c[3] for c in card.cmds), [c for c in card.cmds if not (c[2] and c[3])]
    assert card.errors == [], card.errors
    assert card.high_before_cmd0 >= 74, card.high_before_cmd0
    args = {i: [] for i in set(c[0] for c in card.cmds)}
    for c in card.cmds:
        args[c[0]].append(c[1])
    assert args[8] == [0x1A5] and args[41] == [0x40100000, 0x40100000]
    assert args[7] == [(card.RCA << 16)] and args[55][1:] == [0, card.RCA << 16], args
    assert [c[5] for c in card.cmds if c[0] == 41] == [True, True]  # ACMD41 follows CMD55
    # host side: R7 echo, R3, CID, RCA
    assert r["r7"][4] == 0xA5 and r["r7"][3] == 0x01, r["r7"].hex()
    assert len(r["acmd41"]) == 2
    assert r["acmd41"][0][1] & 0x80 == 0 and r["acmd41"][1][1:5] == bytes([0xC0, 0xFF, 0x80, 0x00]), r["acmd41"]
    w = r["cid_words"]
    bits = [b for x in w for b in to_bits(x, 32)]
    cid = bits[7:135]
    from tp_sd import from_bits
    assert bytes(from_bits(cid[8 * i:8 * i + 8]) for i in range(16)) == cid_bytes(), (hex(w[0]), hex(w[1]))
    assert r["rca"] == card.RCA
    # R1b: the host waited for DAT0 (the card held it low for 40 clocks = 40 * 100 cycles at divider 50)
    assert card.busy_release_cycle is not None
    assert r["wait_done"] >= card.busy_release_cycle, (r["wait_done"], card.busy_release_cycle)
    assert r["wait_done"] - r["cmd7_end"] >= 3200, (r["wait_done"], r["cmd7_end"])
    # clock: 2 ticks per SD clock period at 50 cycles per tick
    ck = rising(log.pin(8))
    per = [b - a for a, b in zip(ck, ck[1:])]
    assert per[:50] == [100] * 50, per[:20]


@tp_test(ms=140)
async def test_tp_sd_init(dut):
    """sd_card.pio + sd_card.c sd_init() (1 data pin) against the card model: 80 dummy clocks (>= 74 with CMD high
    before CMD0), CMD0, CMD8 (arg 0x1A5, R7 echo, check pattern 0xA5), CMD55+ACMD41 (arg 0x40100000, R3: busy once
    then ready, OCR 0xC0FF8000), CMD2 (R2, 128-bit CID with its CRC7), CMD3 (R6, RCA 0xB6C1), CMD7 (R1b, DAT0 busy 40
    clocks, sd_wait through the DAT SM), CMD55+ACMD6 (1-bit). Every command frame the card saw has start 0,
    transmission 1, end 1 and a CRC7 that the card's own bitwise computation accepts; every response the host
    decoded was checked with this test's own CRC7 (not the C code's table). SM clock divider 50 (the C code's init
    value; 600 kHz SD clock = 100 cycles per clock period). The C code's last step, divider 1, is written
    and the clock pin is checked to toggle every cycle after it."""
    r, card, log, be, sim = await _sd(dut)
    assert be.chip._shadow[0x200] == (1 << 16), hex(be.chip._shadow[0x200])
    _check_init(r, card, log)
    end = sim.cycle()
    h = log.pin(8)
    t1 = r["div1_at"]
    late = [c for c, v in h if c > t1 + 60]
    assert len(late) >= 100 and all(b - a == 1 for a, b in zip(late[5:100], late[6:101])), late[:12]
    log.stop()


@tp_test(ms=160)
async def test_tp_sd_read_block(dut):
    """After sd_init: the 1-bit single block read of sd_readblocks_sync (CMD17, DAT SM receive_bits 4112, in null 16,
    jmp waiting_for_cmd). The SD clock is 1/16 of the PIO clock (divider 16, host choice for the card model's
    sake; the C code uses 1). The card sends start 0, 512 data bytes, CRC16 (bitwise from the spec), end 1 on DAT0;
    the 512 bytes the host received equal the card's block, and the CRC16 word the PIO shifted in equals both the
    card's CRC16 and this test's own CRC16 of the received data."""
    blk = 0x00002A5B
    r, card, log, be, sim = await _sd(dut, read_block=blk)
    _check_init(r, card, log)
    assert card.cmds[-1][0] == 17 and card.cmds[-1][1] == blk and card.cmds[-1][2], card.cmds[-1]
    assert r["data"] == card.BLOCK, "block data differs at byte %d" % next(i for i in range(512) if r["data"][i] != card.BLOCK[i])
    bits = sum((to_bits(x, 8) for x in r["data"]), [])
    assert r["crc"] == crc16(bits), (hex(r["crc"]), hex(crc16(bits)))
    log.stop()


@tp_test(ms=160)
async def test_tp_sd_read_block_4bit(dut):
    """sd_init_4pins + the 4-bit single block read: ACMD6 with argument 2, DAT SM with four data pins (uio[1..4]),
    receive_bits 1039 (4160 bits / 4 - 1), and the run-time wrap change of sd_readblocks (EXECCTRL wrap bottom 16,
    top 13, i.e. wrap_target above wrap: `wait 0 irq` is the last instruction before the PC returns to `in pins, 4`).
    SD clock 1/128 of the PIO clock (divider 64): at 4 bits per clock a 32-bit word arrives every 8 clocks and the
    host link needs about 460 cycles per FIFO poll and read, so a faster clock would overrun the 4-deep RX FIFO
    (the C code uses DMA). The card sends nibbles high first with one CRC16 per data line (each over that line's bits). Expected: the
    512 bytes of the card's block, and the 4 line CRC16 words the PIO shifted in equal the card's and this test's own."""
    blk = 0x00000123
    r, card, log, be, sim = await _sd(dut, read_block=blk, four=True, div_read=64)
    assert card.width4
    assert card.cmds[-1][0] == 17 and card.cmds[-1][2], card.cmds[-1]
    bad = [i for i in range(512) if r["data"][i] != card.BLOCK[i]]
    print("4BIT pops (cycle, rx level, words so far):", [p for p in r["pops"]][:14], "read_start", r["read_start"])
    print("4BIT bad bytes", len(bad), bad[:16], [(hex(r["data"][i]), hex(card.BLOCK[i])) for i in bad[:6]])
    assert r["data"] == card.BLOCK, "block data differs at byte %d" % bad[0]
    w0, w1 = r["crc"]
    nib = []
    for x in r["data"]:
        nib += [x >> 4, x & 15]
    own = [crc16([(n >> k) & 1 for n in nib]) for k in range(4)]
    bits = [b for x in (w0, w1) for b in to_bits(x, 32)]
    nibs = [from_bits(bits[4 * j:4 * j + 4]) for j in range(16)]
    got = [from_bits([(nibs[j] >> k) & 1 for j in range(16)]) for k in range(4)]
    assert got == own == card.line_crcs, (got, own, card.line_crcs)
    log.stop()
