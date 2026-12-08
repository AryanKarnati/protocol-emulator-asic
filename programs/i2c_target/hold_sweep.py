#!/usr/bin/env python3
"""Hold sweep for i2c_target (NOTES.md, "Hold requirement").

Usage (from the repository root, after building pgsim):
    python3 programs/i2c_target/hold_sweep.py [--pgsim _build/default/sw/pgsim/cli/pgsim_cli.exe]

For each SCL half period H (sysclk cycles) and controller SDA hold after SCL falls, it runs the
write-then-STOP bus case on pgsim with i2c_target.config.json (divider 2) and prints one line:
"ok" if the SM ends at idle (PC 3 after the STOP), "FAIL" otherwise (a false START or STOP).
"""
import argparse
import os
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
PROG = os.path.join(HERE, 'i2c_target.json')
CONFIG = os.path.join(HERE, 'i2c_target.config.json')
PAD_SDA, PAD_SCL = 2, 3
IDLE_PC = 3                       # word 3 of the final idle loop after the STOP (see NOTES)
RATES = [('400 kHz', range(70, 80)), ('100 kHz', range(296, 306))]
HOLDS = [0, 1, 2, 4, 8]


class Bus(object):
    """Open-drain controller on pads 2 (SDA) and 3 (SCL). Levels: 1 = released, 0 = driven low."""

    def __init__(self, H, hold, t0=20):
        self.H = H
        self.hold = hold
        self.t = t0
        self.sda = 1
        self.scl = 1
        self.changes = []     # (cycle, sda, scl)
        self.pushes = []      # (cycle, word)

    def set(self, c, sda=None, scl=None):
        if sda is not None:
            self.sda = sda
        if scl is not None:
            self.scl = scl
        self.changes.append((c, self.sda, self.scl))

    def start(self):
        c = self.t
        self.set(c, sda=1, scl=1)
        self.set(c + 5, sda=0)
        self.set(c + self.H, scl=0)
        self.t = c + self.H

    def stop(self):
        c = self.t
        self.set(c + self.hold, sda=0, scl=0)
        self.set(c + self.H, scl=1)
        self.set(c + 2 * self.H, sda=1)
        self.t = c + 2 * self.H

    def write_byte(self, byte, push_word, push_delay=5):
        for i in range(8):
            b = (byte >> (7 - i)) & 1
            c = self.t
            self.set(c + self.hold, sda=b)
            self.set(c + self.H, scl=1)
            self.set(c + 2 * self.H, scl=0)
            self.t = c + 2 * self.H
        # ACK slot: the target drives the ACK and the host's word is pushed after the eighth bit
        c = self.t
        self.set(c + self.hold, sda=1)
        self.pushes.append((self.t + push_delay, push_word))
        self.set(c + self.H, scl=1)
        self.set(c + 2 * self.H, scl=0)
        self.t = c + 2 * self.H


def word(ack, pc, drive=0):
    """Host word: bit 31 ACK drive, bits 30:26 next PC, bits 25:18 drive bits."""
    return ((ack & 1) << 31) | ((pc & 31) << 26) | ((drive & 0xFF) << 18)


def pins_args(bus):
    """Converts the bus levels to --pins C:V arguments (ext word: bit 2 SDA, bit 3 SCL)."""
    args, cur = ['--pins', '0:0xc'], 0xc
    for c, sda, scl in sorted(bus.changes):
        v = (sda << PAD_SDA) | (scl << PAD_SCL)
        if v != cur:
            args += ['--pins', '%d:%#x' % (c, v)]
            cur = v
    for c, w in sorted(bus.pushes):
        args += ['--at', '%d:tx:0:%#x' % (c, w & 0xFFFFFFFF)]
    return args, max([c for c, _, _ in bus.changes] + [bus.t])


def run_case(pgsim, H, hold):
    bus = Bus(H, hold)
    bus.start()
    bus.write_byte(0x50, word(1, 9))   # address W 0x28, ACK, next PC = byte (9)
    bus.write_byte(0x12, word(1, 9))   # register pointer, ACK
    bus.write_byte(0xA5, word(1, 9))   # data, ACK
    bus.stop()
    args, end = pins_args(bus)
    cmd = [pgsim, '--program', PROG, '--config', CONFIG] + args + ['--cycles', str(end + 400), '--trace']
    out = subprocess.run(cmd, capture_output=True, text=True).stdout
    rows = [l.split() for l in out.splitlines() if l.startswith('sm0')]
    if not rows:
        return -1
    return int(rows[-1][1].split('=')[1])


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--pgsim', default='_build/default/sw/pgsim/cli/pgsim_cli.exe',
                    help='path to pgsim_cli.exe, relative to the repository root')
    args = ap.parse_args()
    fails = 0
    for rate, Hs in RATES:
        for H in Hs:
            for hold in HOLDS:
                pc = run_case(args.pgsim, H, hold)
                ok = pc == IDLE_PC
                fails += 0 if ok else 1
                print('%s %s H=%d hold=%d pc=%d' % ('ok  ' if ok else 'FAIL', rate, H, hold, pc), flush=True)
    print('failures: %d' % fails)


if __name__ == '__main__':
    main()
