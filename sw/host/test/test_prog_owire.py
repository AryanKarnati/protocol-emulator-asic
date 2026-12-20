"""programs/owire: 1-Wire master timing (pgsim VCD) and its host script against an independent slave.

Timing: pgsim writes the pad output enable and sm0.pc per sysclk cycle (60 per microsecond). The
decoder below reads the bus low segments and the PC of named instructions, and checks them against
AN126's standard-speed values. Behaviour: the host library runs against the slave model in
owire_model.py (written from AN126), through `pgsim chip-serve`.
"""

import os
import subprocess
import tempfile

import pytest

from owire_model import SlaveModel, step_chip, vcd_signals
from progtest import PGSIM, host_module, make_chip, needs_pgsim, program_path

OW = host_module("owire")

CYC_PER_US = 60
PC_REC = {"w0": 2, "w1": 7, "rd": 11, "reset": 19}  # entry addresses (owire.json publicLabels)
PC_MOV_PRESENCE = 26  # reset: mov x, !pins (the presence sample)
PC_MOV_READ = 13  # rd: mov x, pins (the read sample)


def _run_pgsim(ops, cycles):
    """Run the program with one TX word per op (entry address), return the VCD signal dict."""
    fd, vcd = tempfile.mkstemp(suffix=".vcd", dir=os.environ.get("TMPDIR", None))
    os.close(fd)
    try:
        cmd = [PGSIM, "--program", program_path("owire"),
               "--config", os.path.join(os.path.dirname(program_path("owire")), "owire.config.json"),
               "--cycles", str(cycles), "--vcd", vcd]
        for op in ops:
            cmd += ["--tx", hex(PC_REC[op])]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return vcd_signals(vcd, ["pad_oe", "sm0.pc", "sm0.x"])
    finally:
        os.unlink(vcd)


def _low_segments(oe):
    """Bus low intervals (start, end) in cycles from the pad_oe bit 0 changes."""
    segs, start, cur = [], None, 0
    for t, v in oe:
        b = v & 1
        if b and start is None:
            start = t
        if not b and start is not None:
            segs.append((start, t))
            start = None
    return segs


def _first_pc_after(pcs, pc, t0):
    for t, v in pcs:
        if t >= t0 and v == pc:
            return t
    return None


@needs_pgsim
def test_slot_timing_against_an126():
    sig = _run_pgsim(["reset", "w1", "w0", "rd"], 60000 + 12000)
    segs = _low_segments(sig["pad_oe"])
    assert len(segs) == 4, segs
    rst, w1, w0, rd = segs
    # reset low: 480 us minimum, (482 us here)
    assert 480 * CYC_PER_US <= rst[1] - rst[0] <= 500 * CYC_PER_US, (rst[1] - rst[0]) / CYC_PER_US
    # write 1: low 6 us
    assert abs((w1[1] - w1[0]) / CYC_PER_US - 6) <= 0.01
    # write 0: low 60 us, and the next slot starts 70 us after this one
    assert abs((w0[1] - w0[0]) / CYC_PER_US - 60) <= 0.01
    # read: low 6 us, sample at 13 us after the start of the low
    assert abs((rd[1] - rd[0]) / CYC_PER_US - 6) <= 0.01
    # the sample writes X (mov x, pins): the first X change after the read's low start
    t_read = next((t for t, _ in sig["sm0.x"] if t > rd[0]), None)
    assert t_read is not None and abs((t_read - rd[0]) / CYC_PER_US - 13) <= 0.5, (t_read - rd[0]) / CYC_PER_US


@needs_pgsim
def test_write0_slot_period_is_70us():
    """Slot-to-slot period: write 1 (low 6 us, slot 70 us), then write 0 (low 60 us, slot 70 us)."""
    sig = _run_pgsim(["w1", "w0", "w1"], 4 * 4300)
    segs = _low_segments(sig["pad_oe"])
    assert len(segs) == 3, segs
    starts = [s for s, _ in segs]
    periods = [(b - a) / CYC_PER_US for a, b in zip(starts, starts[1:])]
    for p in periods:  # 70 us slot plus 3 us of dispatch (pull, out pc, jmp main)
        assert 70 <= p <= 75, periods


@needs_pgsim
def test_host_presence_and_write_bits():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    slave = SlaveModel()
    try:
        ow = OW.OneWire(chip, wait=lambda us: step_chip(t, slave, int(us * 2)))
        assert ow.reset() is True
        ow.write_byte(0x33)
        assert [b for _, b in slave.written] == [1, 1, 0, 0, 1, 1, 0, 0]  # LSB first
    finally:
        t.close()


@needs_pgsim
def test_read_rom_checks_crc():
    t, chip = make_chip(num_sms=3, imem_depth=64)
    rom_known = [0x02, 0x1C, 0xB8, 0x01, 0x00, 0x00, 0x00, 0xA2]  # CRC-8 check: crc8 == 0
    assert OW.crc8(rom_known) == 0
    slave = SlaveModel(rom=rom_known)
    try:
        ow = OW.OneWire(chip, wait=lambda us: step_chip(t, slave, int(us * 2)))
        assert ow.reset() is True
        ow.write_byte(0x33)
        bits = []
        for byte in rom_known:
            for k in range(8):
                bits.append((byte >> k) & 1)
        slave.read_queue = list(bits)
        got = [ow.read_byte() for _ in range(8)]
        assert got == rom_known
    finally:
        t.close()


@needs_pgsim
def test_crc8_tail_catches_a_flipped_bit():
    rom = [0x02, 0x1C, 0xB8, 0x01, 0x00, 0x00, 0x00, 0xA2]
    bad = list(rom)
    bad[3] ^= 0x10
    assert OW.crc8(bad) != 0


@needs_pgsim
@pytest.mark.parametrize("lo,hi,expect", [(40, 58, False), (62, 74, True), (80, 140, False)])
def test_presence_sampled_between_60_and_75_us(lo, hi, expect):
    """The presence window [lo, hi) us after release: the host sees a device only if the window
    covers the sample. The sample lies in AN126's 60 to 75 us window."""
    t, chip = make_chip(num_sms=3, imem_depth=64)
    slave = SlaveModel()
    slave.presence_window = (lo, hi)
    try:
        ow = OW.OneWire(chip, wait=lambda us: step_chip(t, slave, int(us * 2)))
        assert ow.reset() is expect
    finally:
        t.close()
