"""Host library: the LCU helpers (docs/lcu.md 2, 6; chip.md 8.1 offsets +0x1C to +0x28), the
.lcu and .page fields of a pgasm JSON, and the page a program is loaded into.

The chip is the register-file stand-in of fakechip.py, with the LCU bit (HWCFG bit 24) set.
"""

import os

import pytest

import polyglot as pg
from fakechip import FakeChip
from test_chip import FakeTransport

PGASM = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))), "_build", "default", "sw", "pgasm", "bin", "pgasm.exe")
needs_pgasm = pytest.mark.skipif(not os.path.exists(PGASM), reason="build pgasm first (dune build --root .)")

USB_LCU = {"LCU_CFG": 909505, "LCU_POLY": 40961, "LCU_RXCFG": 163842}
USB_PIO = """.program usbtx
.page 1
.lcu tx=nrzi nrzi_ones=0 stuff_n=6 stuff_same=0 crc_poly=0x8005 crc_width=16 crc_refin=1 crc_refout=1 crc_init=ones clock=60M bitrate=1500k rx_pin=2
    in lcu, 3
    set lcu, crc | rx
"""


def lcu_chip(num_sms=3, imem_depth=64):
    fake = FakeChip(num_sms=num_sms, imem_depth=imem_depth, version=3)
    fake.regs[0x004] |= 1 << 24  # HWCFG bit 24: the LCU is present
    return fake, pg.Chip(FakeTransport(fake))


def sm_base(n):
    return 0x200 + 0x40 * n


def json_prog(**extra):
    prog = {
        "name": "p",
        "pioVersion": 0,
        "wrapTarget": 0,
        "wrap": 1,
        "origin": -1,
        "instructions": [{"hex": "4083"}, {"hex": "E060"}],
        "sideset": None,
        "in": None,
        "out": None,
        "fifoConfig": None,
        "movStatus": None,
        "clockDiv": None,
    }
    prog.update(extra)
    return {"programs": [prog]}


# ---------- registers ----------


def test_hwcfg_version_3_is_accepted_and_lcu_is_reported():
    fake, chip = lcu_chip()
    assert chip.hwcfg()["version"] == 3
    assert chip.hwcfg()["lcu"] == 1
    assert chip.num_sms == 3


def test_write_regs_from_a_dict_and_read_back():
    fake, chip = lcu_chip()
    chip.lcu_write_regs(1, USB_LCU)
    b = sm_base(1)
    assert fake.regs[b + 0x1C] == 909505
    assert fake.regs[b + 0x20] == 40961
    assert fake.regs[b + 0x24] == 163842
    got = chip.lcu_read(1)
    assert got["cfg"] == 909505
    assert got["poly"] == 40961
    assert got["rxcfg"] == 163842
    assert got["crc_en"] == got["rx_en"] == 0


def test_read_back_enable_and_virtual_pin_bits():
    fake, chip = lcu_chip()
    # what the hardware would show: CRC_EN and RX_EN set, SE0 and IDLE set (bits 27:24, 31:28)
    fake.regs[sm_base(0) + 0x1C] = (1 << 24) | (1 << 27) | (1 << 28) | (1 << 31) | 0x123
    got = chip.lcu_read(0)
    assert got["cfg"] == 0x123
    assert (got["crc_en"], got["stuff_en"], got["txcode_en"], got["rx_en"]) == (1, 0, 0, 1)
    assert (got["se0"], got["bitrdy"], got["err"], got["idle"]) == (1, 0, 0, 1)


def test_lcu_cfg_refuses_read_only_bits():
    fake, chip = lcu_chip()
    with pytest.raises(ValueError):
        chip.lcu_write_cfg(0, 1 << 24)  # CRC_EN is set by set lcu only
    with pytest.raises(ValueError):
        chip.lcu_write_cfg(0, 1 << 28)  # virtual pin
    chip.lcu_write_cfg(0, 0x00FF_FFFF)


def test_lcu_rxcfg_write_mask():
    fake, chip = lcu_chip()
    chip.lcu_write_rxcfg(0, 0x0FFFFF1F)
    with pytest.raises(ValueError):
        chip.lcu_write_rxcfg(0, 0x20)  # bit 5 is not RX_PIN or PERIOD
    with pytest.raises(ValueError):
        chip.lcu_write_rxcfg(0, 0x1000_0000)


def test_poly_and_crc_are_32_bit():
    fake, chip = lcu_chip()
    chip.lcu_write_poly(0, 0xEDB8_8320)
    chip.lcu_write_crc(0, 0xFFFF_FFFF)
    with pytest.raises(ValueError):
        chip.lcu_write_poly(0, 1 << 32)
    with pytest.raises(ValueError):
        chip.lcu_write_crc(0, -1)
    assert fake.regs[sm_base(0) + 0x28] == 0xFFFF_FFFF


def test_set_enables_is_a_forced_set_lcu():
    fake, chip = lcu_chip()
    chip.lcu_set_enables(2, crc=True, rx=True)  # 1 | 8
    assert (2, 0xE069) in fake.instr
    chip.lcu_set_enables(2, clr=True)  # CLR and every enable off
    assert (2, 0xE070) in fake.instr
    chip.lcu_set_enables(0, crc=True, stuff=True, txcode=True, rx=True, clr=True)
    assert (0, 0xE07F) in fake.instr


def test_lcu_helpers_need_the_lcu_and_a_real_sm():
    fake = FakeChip(version=3)  # no LCU bit
    chip = pg.Chip(FakeTransport(fake))
    with pytest.raises(pg.ChipError):
        chip.lcu_read(0)
    fake2, chip2 = lcu_chip()
    with pytest.raises(ValueError):
        chip2.lcu_read(3)  # the shipped chip has 3 SMs


def test_reload_replays_lcu_config_and_enables():
    fake, chip = lcu_chip()
    chip.lcu_write_regs(0, USB_LCU)
    chip.lcu_set_enables(0, crc=True, rx=True)
    # a deselection: the chip forgets everything, and the same chip comes back
    fake.reset()
    fake.regs[0x004] |= 1 << 24
    assert chip.check() is False
    b = sm_base(0)
    assert fake.regs[b + 0x1C] == 909505
    assert fake.regs[b + 0x20] == 40961
    assert fake.regs[b + 0x24] == 163842
    assert (0, 0xE069) in fake.instr
    assert fake.instr[-1] == (0, 0xE069)


def test_lcu_crc_is_not_replayed():
    fake, chip = lcu_chip()
    chip.lcu_write_crc(0, 0xABCD)
    fake.reset()
    fake.regs[0x004] |= 1 << 24
    chip.check()
    assert fake.regs.get(sm_base(0) + 0x28, 0) == 0


# ---------- the JSON: .lcu and .page ----------


def test_json_lcu_and_page_are_read_into_the_program():
    prog = pg.programs_from_json(json_prog(page=1, lcu=dict(USB_LCU)))["p"]
    assert prog.page == 1
    assert prog.lcu == USB_LCU


def test_json_without_page_or_lcu_has_none():
    prog = pg.programs_from_json(json_prog())["p"]
    assert prog.page is None
    assert prog.lcu is None


def test_program_rejects_bad_page_and_lcu():
    with pytest.raises(ValueError):
        pg.Program([1], page=2)
    with pytest.raises(ValueError):
        pg.Program([1], lcu={"LCU_CFG": 1})


def test_load_puts_a_page_1_program_in_page_1():
    fake, chip = lcu_chip()
    prog = pg.programs_from_json(json_prog(page=1))["p"]
    h = chip.load(prog)
    assert h.page == 1
    assert h.start == 32 + h.offset


def test_load_honours_origin_inside_the_page():
    fake, chip = lcu_chip()
    prog = pg.programs_from_json(json_prog(page=1, origin=5))["p"]
    h = chip.load(prog)
    assert (h.page, h.offset, h.start) == (1, 5, 37)


def test_page_1_program_does_not_load_on_a_32_word_chip():
    fake, chip = lcu_chip(imem_depth=32)
    prog = pg.programs_from_json(json_prog(page=1))["p"]
    with pytest.raises(ValueError):
        chip.load(prog)


def test_write_regs_takes_a_program_with_lcu():
    fake, chip = lcu_chip()
    prog = pg.programs_from_json(json_prog(page=1, lcu=dict(USB_LCU)))["p"]
    chip.lcu_write_regs(2, prog)
    assert chip.lcu_read(2)["rxcfg"] == 163842
    plain = pg.programs_from_json(json_prog())["p"]
    with pytest.raises(ValueError):
        chip.lcu_write_regs(2, plain)


@needs_pgasm
def test_pgasm_output_carries_the_lcu_values(tmp_path):
    src = tmp_path / "usb.pio"
    src.write_text(USB_PIO)
    out = tmp_path / "usb.json"
    import subprocess

    subprocess.run([PGASM, "-o", "json", str(src), str(out)], check=True)
    prog = pg.programs_from_json(out.read_text())["usbtx"]
    assert prog.page == 1
    assert prog.lcu == USB_LCU
    assert prog.words[0] == 0x4083
    fake, chip = lcu_chip()
    chip.lcu_write_regs(0, prog)
    assert chip.lcu_read(0)["cfg"] == 909505


# ---------- boundary checks (checker's review of bb977e3) ----------

FIELDS = ("crc_en", "stuff_en", "txcode_en", "rx_en", "se0", "bitrdy", "err", "idle")


@pytest.mark.parametrize("bit", range(24, 32))
def test_lcu_read_one_hot_bits_24_to_31(bit):
    fake, chip = lcu_chip()
    fake.regs[sm_base(1) + 0x1C] = 1 << bit  # what the hardware shows for one flag
    got = chip.lcu_read(1)
    want = {name: 0 for name in FIELDS}
    want[FIELDS[bit - 24]] = 1
    assert tuple(got[name] for name in FIELDS) == tuple(want[name] for name in FIELDS)
    assert got["cfg"] == 0  # no configuration bit is set
    assert got["poly"] == 0 and got["rxcfg"] == 0 and got["crc"] == 0


def test_lcu_read_all_flags_at_once():
    fake, chip = lcu_chip()
    fake.regs[sm_base(0) + 0x1C] = 0xFF00_0000 | 0x00AB_CDEF
    got = chip.lcu_read(0)
    assert all(got[name] == 1 for name in FIELDS)
    assert got["cfg"] == 0x00AB_CDEF & 0x00FF_FFFF


def test_replay_keeps_only_the_last_set_lcu_with_its_clr():
    fake, chip = lcu_chip()
    chip.lcu_set_enables(0, crc=True)  # 0xE061
    chip.lcu_set_enables(0, rx=True, clr=True)  # 0xE078: the last one, replayed as is
    fake.reset()
    fake.regs[0x004] |= 1 << 24
    before = len(fake.instr)
    chip.check()
    replayed = [v for (sm, v) in fake.instr[before:] if sm == 0 and (v & 0xFFE0) == 0xE060]
    assert replayed == [0xE078]  # one entry: the last set lcu, with CLR (bit 4) kept


def test_reload_replays_clr_after_the_cfg_so_the_crc_loads_crc_init():
    # CRC_INIT_ONES is LCU_CFG bit 19. CLR loads the CRC from the registers, so the replayed
    # CLR must come after the restored LCU_CFG write (the CRC model is not in the fake chip,
    # so this checks the order and the restored bit).
    fake, chip = lcu_chip()
    chip.lcu_write_cfg(0, 1 << 19)
    chip.lcu_set_enables(0, crc=True, clr=True)  # 0xE071
    fake.reset()
    fake.regs[0x004] |= 1 << 24
    n_w = len(fake.writes)
    chip.check()
    replay = fake.writes[n_w:]
    cfg_at = [i for i, (a, v) in enumerate(replay) if a == sm_base(0) + pg.SM_LCU_CFG and (v >> 19) & 1]
    clr_at = [i for i, (a, v) in enumerate(replay) if a == sm_base(0) + pg.SM_INSTR and v == 0xE071]
    assert len(cfg_at) == 1 and len(clr_at) == 1
    assert cfg_at[0] < clr_at[0]
    assert (chip.lcu_read(0)["cfg"] >> 19) & 1 == 1


def test_replay_sets_clr_if_any_set_lcu_since_reset_had_it():
    # Ruling 14a: an earlier CLR is replayed with the last call, which keeps its own bits.
    fake, chip = lcu_chip()
    chip.lcu_write_cfg(0, 1 << 19)
    chip.lcu_set_enables(0, crc=True, clr=True)  # 0xE071: CLR, then a later call without it
    chip.lcu_set_enables(0, rx=True)  # 0xE068 on the wire; replayed as 0xE078
    fake.reset()
    fake.regs[0x004] |= 1 << 24
    before = len(fake.instr)
    chip.check()
    replayed = [v for (sm, v) in fake.instr[before:] if sm == 0 and (v & 0xFFE0) == 0xE060]
    assert replayed == [0xE078]
