"""The Chip and StateMachine API, against the register-file fake (fakechip.py)."""

import pytest

import polyglot as pg
from fakechip import FakeChip, ID

IMEM_LO = 0x100
IMEM_HI = 0x100 + 4 * 64


class RecordingTransport(object):
    """Records each frame and returns queued replies (or zeros of the right length)."""

    def __init__(self, replies=None):
        self.sent = []
        self.replies = list(replies or [])

    def xfer(self, data):
        self.sent.append(bytes(data))
        if self.replies:
            return self.replies.pop(0)
        return bytes(len(data))


class FakeTransport(object):
    def __init__(self, fake):
        self.fake = fake
        self.sent = []

    def xfer(self, data):
        self.sent.append(bytes(data))
        return self.fake.xfer(data)


def make(fake=None):
    fake = fake or FakeChip()
    return fake, pg.Chip(FakeTransport(fake))


def sm_reg(n, off):
    return 0x200 + 0x40 * n + off


def simple_prog(name="p"):
    # set pins, 1 ; set pins, 0 ; jmp 0: a three-instruction loop.
    return pg.Program([0xE001, 0xE000, 0x0000], name=name)


def imem_writes(fake):
    return [w for w in fake.writes if IMEM_LO <= w[0] < IMEM_HI]


def test_id_and_hwcfg():
    fake, chip = make()
    assert chip.id() == ID
    cfg = chip.hwcfg()
    assert cfg["fifo_depth"] == 4
    assert cfg["num_sms"] == 3
    assert cfg["imem_depth"] == 64
    assert cfg["raw"] == 0x2040_0304  # the shipped chip: 3 SMs, 64 words, version 2 (chip.md 8.1)
    assert cfg["lcu"] == 0
    assert cfg["version"] == 2


def test_load_writes_relocated_words_to_imem():
    fake, chip = make()
    prog = pg.Program([0xE001, 0x0002, 0x0000], name="x")  # jmp 2 and jmp 0
    h = chip.load(prog, page=0, offset=5)
    assert h.offset == 5 and h.page == 0
    assert [fake.imem[i] for i in (5, 6, 7)] == [0xE001, 0x0002 + 5, 0x0000 + 5]


def test_load_page_one_adds_32():
    fake, chip = make(FakeChip(num_sms=4, imem_depth=64))  # page 1 exists on the 64-word chip
    h = chip.load(simple_prog(), page=1, offset=0)
    assert h.start == 32
    assert fake.imem[32] == 0xE001


def test_load_takes_the_highest_free_run_then_page_1():
    # pio_add_program works down from the top (pio.c find_offset_for_program, lines 66-82).
    fake, chip = make(FakeChip(num_sms=4, imem_depth=64))
    a = chip.load(pg.Program([0xE001] * 20, name="a"), page=0)
    b = chip.load(pg.Program([0xE001] * 12, name="b"), page=0)
    assert a.offset == 12  # highest run of 20 is at 12
    assert b.offset == 0  # the 12 words left are at 0
    with pytest.raises(MemoryError):
        chip.load(pg.Program([0xE001], name="c"), page=0)
    # Automatic placement falls back to page 1 when page 0 is full.
    assert chip.load(pg.Program([0xE001], name="d")).start == 63  # page 1, highest offset
    # Page 1 is still free for an explicit placement.
    assert chip.load(pg.Program([0xE001], name="e"), page=1, offset=0).start == 32


def test_load_rejects_overlap_and_overrun():
    fake, chip = make()
    chip.load(pg.Program([0xE001] * 5, name="e"), page=0, offset=0)
    with pytest.raises(ValueError):
        chip.load(pg.Program([0xE001] * 5, name="f"), page=0, offset=3)
    with pytest.raises(ValueError):
        chip.load(pg.Program([0xE001] * 5, name="g"), page=0, offset=30)


def test_load_page_one_is_refused_on_a_32_word_chip():
    # The 32-word build (imem_depth=32) has one page: page 1 is refused, and placement stays on 0.
    fake, chip = make(FakeChip(imem_depth=32, version=2))
    with pytest.raises(ValueError):
        chip.load(simple_prog(), page=1)
    assert chip.load(simple_prog(), page=0).start == 29
    # Automatic placement tries page 0 only: a 32-word program has no room there, and no page 1 exists.
    with pytest.raises(MemoryError):
        chip.load(pg.Program([0xE001] * 32, name="full"))


def test_hwcfg_is_read_once_and_sets_the_limits():
    # The SM count and IMEM depth come from HWCFG, read on first use and then kept.
    fake, chip = make()
    chip.sm(0)
    chip.sm(2)
    chip.load(simple_prog())
    chip.fifo_levels(1)
    hwcfg_reads = [f for f in chip._t.sent if f[:3] == bytes([0x80, 0x00, 0x04])]
    assert len(hwcfg_reads) == 1
    chip.reload()  # a reload reads it again, in case the design changed
    assert chip.num_sms == 3
    hwcfg_reads = [f for f in chip._t.sent if f[:3] == bytes([0x80, 0x00, 0x04])]
    assert len(hwcfg_reads) == 2


def test_shipped_chip_limits_are_3_sms_and_two_32_word_pages():
    fake, chip = make()
    assert chip.num_sms == 3
    assert chip.hwcfg()["imem_depth"] == 64
    for bad in (3, -1):
        with pytest.raises(ValueError):
            chip.sm(bad)
        with pytest.raises(ValueError):
            chip.fifo_levels(bad)
    assert chip.fifo_levels(2) == (0, 0)  # the last SM is readable
    # Two pages of 32 words. Page 1 is accepted, and a full page fills only that page.
    assert chip.load(pg.Program([0xE001] * 32, name="full1"), page=1).start == 32
    assert fake.imem[32] == 0xE001 and fake.imem[63] == 0xE001
    assert chip.load(pg.Program([0xE001] * 32, name="full0"), page=0).start == 0
    with pytest.raises(MemoryError):
        chip.load(pg.Program([0xE001], name="no room"))
    # A program is at most one page: a 33-word program is refused whatever the page.
    with pytest.raises(ValueError):
        chip.load(pg.Program([0xE001] * 33, name="too long"))
    with pytest.raises(ValueError):
        chip.load(pg.Program([0xE001] * 33, name="too long"), page=1)


def test_automatic_placement_uses_page_1_when_page_0_is_full():
    fake, chip = make()
    chip.load(pg.Program([0xE001] * 32, name="full0"), page=0)
    h = chip.load(simple_prog(), name="auto")
    assert h.page == 1 and h.offset == 29 and h.start == 61  # the highest free run of page 1
    assert fake.imem[61] == 0xE001


def test_absent_sm3_block_ignores_writes_and_reads_zero():
    fake, chip = make()
    chip.write(sm_reg(3, 0x00), [0x0003_0000])  # CLKDIV of SM3: absent, ignored
    assert chip.read(sm_reg(3, 0x00), 1) == [0]
    chip.write(0x038, [0x1234])
    assert chip.read(0x038, 1) == [0x1234]
    chip.write(0x040 + 4 * 3, [0x5555])  # TXF3: no FIFO, so the push is dropped
    assert fake.tx == []


def test_program_origin_is_used_as_offset():
    fake, chip = make()
    p = pg.Program([0xE001, 0x0000], name="o", origin=9)
    assert chip.load(p).offset == 9


def test_sm_init_sets_clkdiv_execctrl_shiftctrl_pinctrl_and_entry():
    fake, chip = make()
    prog = pg.Program(
        [0xE001, 0x0002, 0x0000],
        name="w",
        wrap_target=0,
        wrap=2,
        side_count=1,
        side_opt=False,
        shiftctrl=0x000C0000,
    )
    chip.load(prog, offset=4)
    chip.sm(1).init(prog, freq=60000000, in_base=24, out_base=23, set_base=22, sideset_base=21)
    base = sm_reg(1, 0)
    assert fake.regs[base + 0x00] == 0x00010000  # CLKDIV: freq equal to the chip clock
    ex = fake.regs[base + 0x04]
    assert (ex >> 12) & 0x1F == 2 + 4  # WRAP_TOP = wrap + offset
    assert (ex >> 7) & 0x1F == 0 + 4  # WRAP_BOTTOM = wrap_target + offset
    pc = fake.regs[base + 0x14]
    assert (pc >> 29) & 7 == 1  # SIDESET_COUNT
    assert (pc >> 10) & 0x1F == 21  # SIDESET_BASE
    assert (pc >> 15) & 0x1F == 24  # IN_BASE
    assert (pc >> 5) & 0x1F == 22  # SET_BASE
    assert (pc >> 26) & 7 == 0  # SET_COUNT: no init list, so 0 (pio_get_default_sm_config)
    assert pc & 0x1F == 23  # OUT_BASE
    assert (pc >> 20) & 0x3F == 0  # OUT_COUNT: no init list, so 0
    assert fake.regs[base + 0x18] == 0  # EXT: page 0
    assert (1, 0x0004) in fake.instr  # entry: forced JMP to the offset
    assert fake.regs[0x008] & 0xF == 0  # not enabled by init


def test_sm_init_clkdiv_from_freq_and_clkdiv():
    fake, chip = make()
    p = simple_prog()
    chip.sm(0).init(p, freq=30000000)
    assert fake.regs[sm_reg(0, 0)] == 0x00020000  # 60 MHz / 30 MHz = 2
    chip.sm(0).init(p, clkdiv=1.5)
    assert fake.regs[sm_reg(0, 0)] == 0x00018000  # 1 + 128/256


def test_sm_init_divider_ranges_follow_rp2_pio():
    fake, chip = make()
    # rp2_pio.c: freq < 0 is the default clkdiv 1, and freq == 0 writes a zero divider (lines 653-672).
    chip.sm(0).init(simple_prog(), freq=-1)
    assert fake.regs[sm_reg(0, 0)] == 0x00010000
    chip.sm(0).init(simple_prog(), freq=0)
    assert fake.regs[sm_reg(0, 0)] == 0
    with pytest.raises(ValueError):
        chip.sm(0).init(simple_prog(), freq=1)  # divider over 65536
    with pytest.raises(ValueError):
        chip.sm(0).init(simple_prog(), clkdiv=0.5)


def test_divisor_of_65536_writes_int_0():
    # rp2_pio.c accepts div = clock * 256 / freq up to 65536 * 256 and stores INT truncated to 16
    # bits, so a divisor of 65536 reads as INT 0. freq cannot give exactly that at 60 MHz in whole
    # Hz (60e6 * 256 / 65536 is 915.5), so the case is reached with clkdiv=65536.0.
    fake, chip = make()
    chip.sm(0).init(simple_prog(), clkdiv=65536.0)
    assert fake.regs[sm_reg(0, 0)] == 0
    with pytest.raises(ValueError):
        chip.sm(0).init(simple_prog(), freq=915)  # divisor 65536.9: over the limit, as rp2 rejects it


def test_shiftdir_and_thresholds_take_the_rp2_arg_shifted_and_masked():
    # rp2_pio.c asm_pio_override_shiftctrl: (arg << lsb) & bits. A value of 2 sets bit 19 (out shift
    # right) only through the mask, so a non-0/1 shiftdir has the same effect as rp2 gives.
    fake, chip = make()
    chip.sm(0).init(simple_prog(), out_shiftdir=1, pull_thresh=0x23)
    sc = fake.regs[sm_reg(0, 0x08)]
    assert (sc >> 19) & 1 == 1
    assert (sc >> 25) & 0x1F == 0x23 & 0x1F


def test_sm_init_fifo_join_flushes_and_sets_the_bit():
    fake, chip = make()
    chip.sm(2).init(simple_prog(), fifo_join=pg.PIO_JOIN_TX)
    sc = [v for (a, v) in fake.writes if a == sm_reg(2, 0x08)]
    # A flushing write (FJOIN_TX changed), then the final value with FJOIN_TX set.
    assert sc[-1] & (1 << 30)
    assert sc[-2] & (1 << 30) == 0


def test_sm_init_pin_levels_and_directions_use_forced_set():
    fake, chip = make()
    # rp2 encoding: value = (dir << 1) | level. OUT_HIGH = 3 and OUT_LOW = 2, on pins 5 and 6.
    prog = pg.Program([0xE001], name="pins", set_init=[3, 2])
    chip.sm(0).init(prog, set_base=5)
    # The jump to the entry (offset 0), then pins (5 high, 6 low), then directions (both out).
    # The program is one instruction, placed at the highest offset, 31: jmp 31 is the entry.
    assert [i for (sm, i) in fake.instr if sm == 0] == [0x001F, 0xE001, 0xE000, 0xE081, 0xE081]
    # Each forced SET runs with PINCTRL pointing at one pin, with SET_COUNT 1.
    seen = []
    for (a, v) in fake.writes:
        if a == sm_reg(0, 0x14) and (v >> 26) & 7 == 1 and (v >> 20) & 0x3F == 0:
            seen.append((v >> 5) & 0x1F)
    assert 5 in seen and 6 in seen


def test_sm_active_restart_exec_and_regs():
    fake, chip = make()
    sm = chip.sm(2)  # the last SM of the 3-SM chip
    sm.active(1)
    assert fake.regs[0x008] == 0x4
    assert sm.active() is True
    sm.restart()
    assert fake.regs[0x008] == 0x4  # the pulse is not kept, the enable bit is
    assert sm.active() is True
    sm.active(0)
    assert fake.regs[0x008] == 0
    sm.exec(0xE081)
    assert fake.instr[-1] == (2, 0xE081)
    regs = sm.regs()
    assert set(regs) >= {"clkdiv", "execctrl", "shiftctrl", "addr", "pinctrl", "ext", "x", "y", "isr", "osr"}


def test_sm_put_get_and_fifo_levels():
    fake, chip = make()
    # FLEVEL: TX n at 8n+3:8n, RX n at 8n+7:8n+4.
    fake.regs[0x014] = 3 | (1 << 4) | (2 << 8) | (4 << 12)
    sm0 = chip.sm(0)
    sm1 = chip.sm(1)
    assert sm0.tx_fifo() == 3 and sm0.rx_fifo() == 1
    assert sm1.tx_fifo() == 2 and sm1.rx_fifo() == 4
    sm0.put(0xAABBCCDD)
    assert fake.tx[-1] == (0, 0xAABBCCDD)
    fake.regs[0x050] = 0x12345678
    assert sm0.get() == 0x12345678


def test_check_reloads_after_deselection_and_passes_when_good():
    fake, chip = make()
    prog = simple_prog()
    chip.load(prog, offset=0)
    chip.sm(0).init(prog, freq=60000000, in_base=24, out_base=23, set_base=22, sideset_base=21)
    chip.sm(0).active(1)
    # The nonce went into SCRATCH with the first configuration, so the design is present.
    assert fake.regs[0x038] == chip._nonce
    assert chip.check() is True
    snap_imem = dict(fake.imem)
    snap_regs = dict(fake.regs)
    # Deselection: the chip loses everything. check() must put it all back.
    fake.reset()
    assert chip.check() is False
    assert fake.imem == snap_imem
    for addr in (sm_reg(0, 0), sm_reg(0, 4), sm_reg(0, 0x14), 0x038):
        assert fake.regs[addr] == snap_regs[addr]
    assert fake.regs[0x008] & 1 == 1  # enabled again, after the config
    assert chip.check() is True


def test_check_with_wrong_id_reloads():
    fake, chip = make()
    fake.regs[0x000] = 0x12345678
    assert chip.check() is False
    assert fake.regs[0x038] == chip._nonce


def test_dead_bus_is_flagged_on_first_use():
    # A bus with nothing on it reads all ones (or zeros): the first use raises, not a silent 0.
    for dead in (0xFFFF_FFFF, 0):
        fake, chip = make()
        fake.regs[0x000] = dead
        with pytest.raises(pg.ChipError, match="no chip on the bus"):
            chip.sm(0)
        with pytest.raises(pg.ChipError, match="no chip on the bus"):
            chip.load(simple_prog())


def test_wrong_id_and_bad_hwcfg_are_refused_on_first_use():
    fake, chip = make()
    fake.regs[0x000] = 0x1234_5678
    with pytest.raises(pg.ChipError, match="not a Polyglot chip"):
        chip.sm(0)
    fake, chip = make()
    fake.regs[0x004] = 0xFFFF_FFFF
    with pytest.raises(pg.ChipError, match="no chip on the bus"):
        chip.sm(0)
    fake, chip = make()
    fake.regs[0x004] = 3 | (3 << 8) | (32 << 16) | (1 << 28)  # FIFO depth 3: not this chip
    with pytest.raises(pg.ChipError, match="unexpected HWCFG"):
        chip.sm(0)


def test_lcu_and_sram_bits_are_accepted():
    # Block 5 chips set LCU (bit 24) and SRAM (bit 25): the first read still accepts them.
    fake, chip = make()
    fake.regs[0x004] = 0x1020_0304 | (1 << 24) | (1 << 25)
    hw = chip.hwcfg()
    assert hw["lcu"] == 1 and hw["sram"] == 1
    assert chip.num_sms == 3 and chip.sm(0) is chip.sm(0)


def test_check_on_a_dead_bus_raises():
    fake, chip = make()
    fake.regs[0x000] = 0xFFFF_FFFF
    fake.regs[0x004] = 0xFFFF_FFFF
    with pytest.raises(pg.ChipError, match="no chip on the bus"):
        chip.check()


def test_reload_onto_a_different_chip_raises_before_writing():
    # A program in page 1 of a 64-word chip, then the same board with a 32-word design.
    fake, chip = make(FakeChip(num_sms=4, imem_depth=64))
    chip.load(simple_prog(), page=1, offset=0)
    chip.sm(0).init(simple_prog(), freq=60000000)
    fake.regs[0x004] = 0x1020_0304  # 3 SMs, 32 words, FIFO depth 4
    writes_before = len(fake.writes)
    with pytest.raises(pg.ChipError, match="the chip changed"):
        chip.reload()
    assert len(fake.writes) == writes_before  # nothing was replayed


def test_reload_onto_the_same_chip_replays_the_configuration():
    fake, chip = make(FakeChip(num_sms=4, imem_depth=64))
    chip.load(simple_prog(), page=1, offset=0)
    fake.regs[0x038] = 0  # a deselection: SCRATCH is lost
    chip.reload()
    assert fake.regs[0x038] == chip._nonce
    assert fake.imem[32] == 0xE001  # the page 1 program is back in IMEM


def test_sm_index_range():
    # The shipped chip has SMs 0 to 2 (HWCFG num_sms = 3). SM3 is absent.
    fake, chip = make()
    with pytest.raises(ValueError):
        chip.sm(3)
    with pytest.raises(ValueError):
        chip.sm(-1)
    assert chip.sm(2) is chip.sm(2)
    fake4, chip4 = make(FakeChip(num_sms=4, imem_depth=64))
    assert chip4.sm(3) is chip4.sm(3)
    with pytest.raises(ValueError):
        chip4.sm(4)


def test_init_with_handle_or_same_object_does_not_load_again():
    fake, chip = make()
    prog = simple_prog()
    h = chip.load(prog)
    before = len(imem_writes(fake))
    chip.sm(0).init(h)
    chip.sm(1).init(prog)
    assert len(imem_writes(fake)) == before
