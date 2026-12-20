# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: pico-extras sd_card.pio (sd_clk + sd_cmd_or_dat, three SMs: clock, CMD, DAT)
# driven by a host port of pico_sd_card/sd_card.c (tp_sd.py) against a card model written from the SD Physical Layer
# Simplified Specification (tp_sdcard.py: bitwise CRC7/CRC16, R1/R2/R3/R6/R7, R1b busy on DAT0, single block read). What
# happened on the wire is checked by tp_sd_check.py (own CRCs, own frame parser) and by sigrok's sdcard_sd decoder, neither of
# which shares code with the host or the card.
# Pins: CLK = uo_out[0] (chip pin 8), CMD = uio[0] (pin 0), DAT0 = uio[1] (pin 1); the card pulls the open-drain
# uio lines low (ext_uio) and the pads idle high (the C code enables pull-ups).
import cocotb

import tp_common as tp
from tp_common import PadLog, run_thread, runs, start, HZ, tp_test
from proto_common import ext_reset
import tp_sd
import tp_sd_check as chk
from tp_sd import SDHost
from tp_sdcard import SDCard, cid_bytes, crc16, to_bits, from_bits
from test_tp_pe import pe_program, rising

DAT_RXSTALL_BIT = 2  # FDEBUG RXSTALL flag of SM 2 (the DAT SM)
EXPECT_CMDS = [0, 8, 55, 41, 55, 41, 2, 3, 7, 55, 6]  # sd_init() order, one data pin, then sd_set_wide_bus(false)


async def _sd(dut, read_block=None, div_read=16, four=False, ncr=8, lat=0, init_div=50, probe=False):
    """probe: only CMD0 and CMD8 (the Ncr sweep). init_div: the SM clock divider from the start."""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0, uio=0xFF)
    log = PadLog(dut)
    card = SDCard(dut, log=log, ncr=ncr, lat=lat)
    card.start()

    def fn(be, sim):
        prog_cmd, p1 = pe_program("sd_card", "sd_cmd_or_dat", out_right=False, in_right=False, autopull=True,
                                  autopush=True, pull_thresh=0, push_thresh=0, origin=0)
        prog_clk, p2 = pe_program("sd_card", "sd_clk")
        h = SDHost(be, sim, four=four)
        h.init(prog_cmd, prog_clk, clkdiv=init_div)
        if probe:
            try:
                r = h.run_probe()
            except AssertionError as e:
                r = {"exc": str(e), "at": sim.cycle()}
            r["probe"] = True
            return r
        try:
            r = h.run_init()
        except AssertionError as e:
            return {"exc": str(e), "at": sim.cycle()}
        r["div50_end"] = sim.cycle()
        if read_block is not None:
            h.set_clock_divider(div_read)
            r["read_start"] = sim.cycle()
            try:
                r["data"], r["crc"] = h.read_block(read_block)
            except AssertionError as e:
                r["read_exc"] = str(e)
                r["data"], r["crc"] = bytes(512), 0
            r["fdebug"] = be.chip.read(0x010, 1)[0]
            r["read_end"] = sim.cycle()
        else:
            h.set_clock_divider(1)  # sd_init's last step: as fast as possible
            r["div1_at"] = sim.cycle()
            be.idle(400)
        r["pops"] = getattr(h, "pops", [])
        return r

    r, be, sim = await run_thread(dut, link, fn, max_cycles=(60000 if probe else 800000 if read_block is not None else 420000))
    card.stop()
    if probe:
        return r, card, log, be, sim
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
    assert card.errors == [], card.errors
    assert len(card.junk) <= 1 and all(j[4] <= 49 for j in card.junk), card.junk  # see wire_check: the start-up glitch
    print("SD card ignored frames:", card.junk)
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


def check_sigrok(sig, fr):
    """sigrok's sdcard_sd annotations against the wire decode: every host command appears in its Command list in order (by
    index) and its CRC7 field is the CRC7 that tp_sd_check.py computed for the same 40 bits."""
    import re
    if sig["field-cmd"] is None:
        return
    idxs = [int(m.group(1)) for x in sig["field-cmd"] for m in [re.search(r"\((\d+)\)$", x)] if m]
    want = [f["idx"] for f in fr if f["dir"] == "cmd"]
    it = iter(idxs)
    assert all(any(i == w for i in it) for w in want), (want, idxs)
    crcs = {int(x.split(": ")[1], 16) for x in sig["field-crc"] if x.startswith("CRC: ")}
    assert {f["crc"] for f in fr if f["dir"] == "cmd"} <= crcs, (sorted(crcs), [f["crc"] for f in fr if f["dir"] == "cmd"])


def wire_check(log, end, four=False, with_block=False):
    """Decode the pads (tp_sd_check.py) and check every frame's CRC7, framing, response types and the command order.
    Returns the decode, the rising clock edges and the samples."""
    rises = rising(log.pin(8))
    s_cmd = chk.sample(log.pin(0), rises)
    fr = chk.decode_cmd_line(s_cmd)
    cmds = [f for f in fr if f["dir"] == "cmd"]
    assert [f for f in fr if f["dir"] == "stray"] == [], [f for f in fr if f["dir"] == "stray"]
    # the one frame allowed to fail its CRC is the start-up one: the CMD pad is still low at the first rising clock edge
    # (CMD and CLK SM start in the same tick), which a card reads as a start bit followed by the 80 idle ones
    junk = [f for f in cmds if not (f["crc_ok"] and f["end_ok"])]
    assert len(junk) <= 1 and all(f["k"] <= 1 for f in junk), junk
    fr = [f for f in fr if f not in junk]
    cmds = [f for f in cmds if f not in junk]
    resp = [f for f in fr if f["dir"] == "resp"]
    assert all(not f.get("missing") for f in resp), [f for f in resp if f.get("missing")]
    assert all(f["tx_ok"] and f["end_ok"] and f["crc_ok"] for f in resp), [f for f in resp if not (f["tx_ok"] and f["end_ok"] and f["crc_ok"])]
    return fr, rises, s_cmd


def sigrok_sd(log, end, four=False):
    """sigrok's sdcard_sd decoder on CLK, CMD and DAT0..: the annotation lists by class (None without sigrok-cli)."""
    ch = {"clk": log.pin(8), "cmd": log.pin(0)}
    opts = "clk=clk:cmd=cmd"
    for k in range(4 if four else 1):
        ch["dat%d" % k] = log.pin(1 + k)
        opts += ":dat%d=dat%d" % (k, k)
    out = {}
    for cls in ("field-cmd", "field-arg", "field-crc", "field-end", "decoded-fields"):
        out[cls] = tp.sigrok_decode(ch, end, "sdcard_sd", opts, cls)
    return out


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
    # the wire, decoded by tp_sd_check.py: every command (index, argument) in the order sd_init() sends them
    fr, rises, s_cmd = wire_check(log, end)
    cmds = [(f["idx"], f["arg"]) for f in fr if f["dir"] == "cmd"]
    want = [(0, 0), (8, 0x1A5), (55, 0), (41, 0x40100000), (55, 0), (41, 0x40100000), (2, 0), (3, 0), (7, card.RCA << 16),
            (55, card.RCA << 16), (6, 0)]
    assert cmds[:len(want)] == want, cmds
    resp = [f for f in fr if f["dir"] == "resp"]
    assert [f["kind"] for f in resp][:10] == ["R1/6/7", "R1/6/7", "R3", "R1/6/7", "R3", "R2", "R1/6/7", "R1/6/7", "R1/6/7", "R1/6/7"], resp
    assert resp[4]["ocr"] == 0xC0FF8000 and resp[2]["ocr"] == 0x00FF8000, (hex(resp[2]["ocr"]), hex(resp[4]["ocr"]))
    assert resp[5]["cid"] == cid_bytes()[:15] and resp[0]["arg"] == 0x1A5, (resp[5], resp[0])
    print("SD wire: Ncr (clock cells from the command end bit to the response start bit):", [f["ncr"] for f in resp])
    sig = sigrok_sd(log, end)
    check_sigrok(sig, fr)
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
    # the wire: CMD17 and its R1, then DAT0 start bit, 4096 data bits, CRC16 (tp_sd_check.py's own CRC16), end bit
    fr, rises, s_cmd = wire_check(log, sim.cycle())
    k17 = next(f for f in fr if f["dir"] == "resp" and f["k"] > [c for c in fr if c["dir"] == "cmd" and c["idx"] == 17][0]["k"])
    blk_wire = chk.decode_block([chk.sample(log.pin(1), rises)], k17["k"] + 48, 1)
    assert blk_wire is not None and blk_wire[0] == card.BLOCK and blk_wire[1] == [True] and blk_wire[2], blk_wire[1:]
    sg = sigrok_sd(log, sim.cycle())
    check_sigrok(sg, fr)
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
    fr, rises, s_cmd = wire_check(log, sim.cycle(), four=True)
    k17 = next(f for f in fr if f["dir"] == "resp" and f["k"] > [c for c in fr if c["dir"] == "cmd" and c["idx"] == 17][0]["k"])
    blk_wire = chk.decode_block([chk.sample(log.pin(1 + i), rises) for i in range(4)], k17["k"] + 48, 4)
    assert blk_wire is not None and blk_wire[0] == card.BLOCK and blk_wire[1] == [True] * 4 and blk_wire[2], blk_wire[1:]
    sg = sigrok_sd(log, sim.cycle(), four=True)
    check_sigrok(sg, fr)
    log.stop()


# Ncr sweep. The card starts its response N rising clock edges after the one that samples the command's end bit; the wire
# measure m = (clock index of the response start bit) - (clock index of the command end bit) = N + 1. From the program text:
# after the end bit's `out pins` (tick T) the SM runs jmp x-- (T+1), out exec (T+2), the exec'd jmp (T+3), set pins (T+4),
# set pindirs (T+5), out exec (T+6), jmp (T+7), out x (T+8), set pindirs 0 (T+9), then `wait 1 pin` is first evaluated at
# T+10, five SD clocks after the end bit. If the response's start bit is already low there, `wait 1 pin` waits for the first
# 1 in the response and everything after is misaligned. Pin path (engine.md R1, the RP2040 datasheet 3.5.6): a pin driven by an
# instruction in tick k is on the pad at k+1, and a synchronised input is seen by an instruction 3 cycles after the pad
# changes: 4 cycles from an instruction's side-set to the instruction that can see the card's reaction to it. The clock edge
# that samples the end bit is the side-set at tick T+1; the card drives its start bit after edge e+N (2 ticks per SD clock), so
# the PIO can see it from tick T+1+2N+4/d (d cycles per tick). `wait 1 pin` at T+10 is aligned iff that is after T+10:
# 2N > 9 - 4/d. So N >= 5 for d >= 5 (d = 4 is the equality), N >= 4 at d = 2 (and 3), N >= 3 at d = 1.
# These are expectations from the program text and the documented pin timing, not measured from the chip.
NCR_CASES = {50: (4, 5), 2: (3, 4), 1: (2, 3)}


def ncr_expected(d, n):
    return 2 * n > 9 - 4.0 / d


@tp_test(ms=100)
async def test_tp_sd_ncr_sweep(dut):
    """CMD0 + CMD8 against the card model with Ncr N on both sides of the predicted minimum, at SM divider 50, 2 and 1 (card
    output latency 0). ok = the R7 came back aligned (index 8, check pattern 0xA5). The table is compared with the hand count
    above. The SD spec's Ncr range is 2 to 64 clocks (SECONDARY, recalled; the spec text is not in this checkout): if 2 is legal,
    the program's need for N >= 3 to 5 is a limit of the program, and the RP2040 is expected to behave the same by this count
    (same program, same documented pin timing); not checked on silicon (Pico 2 silicon-reference item)."""
    got, want = {}, {}
    for d, ns in NCR_CASES.items():
        for n in ns:
            r, card, log, be, sim = await _sd(dut, probe=True, ncr=n, lat=0, init_div=d)
            got[(d, n)] = bool(r.get("ok")) and "exc" not in r
            want[(d, n)] = ncr_expected(d, n)
            log.stop()
    print("SD Ncr sweep (divider, N) -> R7 aligned:", got)
    assert got == want, (got, want)


@tp_test(ms=200)
async def test_tp_sd_read_block_div1(dut):
    """The C code's SD clock (divider 1, 2 cycles per SD clock) for the 1-bit block read. CMD17 and its R1 come back correct
    on the wire; the data then arrives as one 32-bit word per 64 cycles, but the 4-deep RX FIFO is drained by the host link at
    one poll plus read per about 460 cycles (the C code uses DMA), so the DAT SM stalls on its autopush (RXSTALL) and the
    block is not received. Measured: the RX level at each poll, the RXSTALL flag, the first byte that differs."""
    blk = 0x00002A5B
    r, card, log, be, sim = await _sd(dut, read_block=blk, div_read=1)
    fd = r["fdebug"]
    pops = r["pops"]
    print("SD div1 read exception:", r.get("read_exc"))
    print("SD div1 FDEBUG %#x; RX polls (cycle, level, words so far): %s" % (fd, pops[:12]))
    bad = [i for i in range(512) if r["data"][i] != card.BLOCK[i]]
    print("SD div1 first differing byte:", bad[:1], "of", len(bad))
    assert card.cmds[-1][0] == 17
    assert fd & (1 << DAT_RXSTALL_BIT), hex(fd)
    assert bad, "read at divider 1 unexpectedly intact"
    log.stop()
