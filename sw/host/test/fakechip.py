"""A register-file stand-in for the chip, driven only by bytes on the link.

It decodes frames by chip.md section 6.3 on its own (it does not use polyglot's frame
functions), keeps every register value as written, and models just enough for the library's
tests: IMEM, the SM registers, TX pushes and INSTR writes are logged. Reads of unknown
addresses return 0. It is not the chip model (that is pgsim); it checks the byte layout.
"""

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))

ID = 0x504C4754
IMEM_BASE = 0x100


class FakeChip(object):
    """The shipped chip by default: 3 SMs and a 64-word IMEM in two pages (chip.md 3). Pass
    imem_depth=32 for the 32-word build, and num_sms=4 for the 4-SM chip."""

    def __init__(self, num_sms=3, imem_depth=64, version=2):
        self.num_sms = num_sms
        self.imem_depth = imem_depth
        self.version = version  # HWCFG version: 1 (block 3) has no DBG_CTRL or PAD_INV
        self.reset()

    def reset(self):
        """Power-on state: what a deselection leaves behind (SCRATCH 0, no config)."""
        hwcfg = 4 | (self.num_sms << 8) | (self.imem_depth << 16) | (self.version << 28)
        self.regs = {0x000: ID, 0x004: hwcfg}
        self.dbg_cnt = {}  # SM -> (delay, stall reason) that DBG_CNT reads
        self.step_script = {}  # SM -> list of (delay, stall) that each STEP pulse yields, in order
        self.steps = []  # (SM, count) for each STEP pulse that reached an SM
        self.dbg_writes = []  # DBG_CTRL values in arrival order
        self.imem = {}
        self.writes = []  # (addr, value) in arrival order, for every word written
        self.tx = []
        self.instr = []  # (sm, instr) for each INSTR write
        self.frames = 0
        self.status_byte = 0

    def xfer(self, data):
        self.frames += 1
        data = bytes(data)
        if len(data) == 1:
            return bytes([self.status_byte])
        cmd = data[0]
        addr = (data[1] << 8) | data[2]
        if cmd & 0x80:
            n = (len(data) - 4) // 4
            reply = bytearray(len(data))
            for m in range(n):
                a = addr if (cmd & 0x40) else addr + 4 * m
                v = self.read(a)
                o = 4 + 4 * m
                reply[o:o + 4] = v.to_bytes(4, "big")
            return bytes(reply)
        body = data[3:]
        if len(body) % 4:
            raise ValueError("write body is not whole words")
        for m in range(len(body) // 4):
            a = addr if (cmd & 0x40) else addr + 4 * m
            v = int.from_bytes(body[4 * m:4 * m + 4], "big")
            self.write(a, v)
        return bytes(len(data))

    def read(self, a):
        if a >= 0x200 and ((a - 0x200) & 0x3F) == 0x3C and ((a - 0x200) >> 6) < self.num_sms:
            delay, stall = self.dbg_cnt.get((a - 0x200) >> 6, (0, 0))
            return ((delay & 0x1F) << 16) | ((stall & 0xF) << 24)
        return self.regs.get(a, 0)

    def write(self, a, v):
        self.writes.append((a, v))
        if IMEM_BASE <= a < IMEM_BASE + 4 * self.imem_depth:
            self.imem[(a - IMEM_BASE) // 4] = v & 0xFFFF
            return
        if 0x040 <= a < 0x050:
            if (a - 0x040) // 4 < self.num_sms:
                self.tx.append(((a - 0x040) // 4, v))
            return
        if 0x200 <= a < 0x300 and ((a - 0x200) >> 6) >= self.num_sms:
            return  # an absent SM's block ignores writes (chip.md 8.1)
        if a >= 0x200 and ((a - 0x200) & 0x3F) == 0x10:
            self.instr.append(((a - 0x200) >> 6, v & 0xFFFF))
            return
        if a >= 0x200 and ((a - 0x200) & 0x3F) == 0x18:
            # EXT: PAGE is bit 0 with a 64-word IMEM only (chip.md 8.1).
            self.regs[a] = (v & 1) if self.imem_depth == 64 else 0
            return
        if a == 0x008:
            # CTRL: the SM_ENABLE bits of the present SMs are stored; the restart and
            # clkdiv-restart pulses are not.
            self.regs[a] = v & ((1 << self.num_sms) - 1)
            return
        if a in (0x010, 0x018, 0x01C):
            return
        if a == 0x060:
            # DBG_CTRL: HALT (bits 3:0) is a level, STEP (bits 7:4) a pulse that reads 0 (chip.md 8.1).
            self.dbg_writes.append(v)
            for n in range(4):
                if (v >> (4 + n)) & 1 and (v >> n) & 1 and n < self.num_sms:
                    self.steps.append(n)
                    script = self.step_script.get(n, [])
                    if script:
                        self.dbg_cnt[n] = script.pop(0)
            self.regs[a] = v & 0x0F
            return
        if a == 0x03C:
            self.regs[a] = v & 0x00FF7FFF
            return
        self.regs[a] = v
