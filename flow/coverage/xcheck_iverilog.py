#!/usr/bin/env python3
"""Cross-check a Verilator replay against Icarus Verilog on the same stimulus, cycle by cycle.

Usage:
  xcheck_iverilog.py --vcd VCD --model {polyglot,pio_block} --work WORK --dump DUMPDIR [--vclock clock|clk]

Runs vcd2stim.py (the same conversion replay.py uses, including the reset prepend for chip
lockstep VCDs), builds an Icarus testbench from src/polyglot.v, and compares every output port
of every cycle with the Verilator output dump WORK/../DUMPDIR/<name>.out.bin that replay.py
--dump wrote. Exit 0 when every word matches.
"""
import argparse
import os
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(REPO, 'src', 'polyglot.v')
IVERILOG = os.path.expanduser('~/.local/oss-cad-suite/bin/iverilog')
VVP = os.path.expanduser('~/.local/oss-cad-suite/bin/vvp')
MODEL = {'polyglot': 'clk', 'pio_block': 'clock'}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--vcd', required=True)
    ap.add_argument('--model', required=True, choices=list(MODEL))
    ap.add_argument('--vclock', default=None)
    ap.add_argument('--work', required=True)
    ap.add_argument('--dump', required=True)
    a = ap.parse_args()

    name = os.path.splitext(os.path.basename(a.vcd))[0]
    work = os.path.abspath(a.work)
    run = os.path.join(work, 'xcheck', name)
    os.makedirs(run, exist_ok=True)
    mclock = MODEL[a.model]
    vclocks = [a.vclock] if a.vclock else ['clock', 'clk']
    conv = None
    for vclock in vclocks:
        cmd = [sys.executable, os.path.join(HERE, 'vcd2stim.py'), '--verilog', SRC, '--module', a.model,
               '--vcd', a.vcd, '--clock', vclock, '--mclock', mclock, '--ignore', 'ena',
               '--out', os.path.join(run, 'stim'), '--text']
        if a.model == 'polyglot' and vclock == 'clock':
            cmd += ['--reset-cycles', '4']
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode == 0:
            conv = r.stdout.strip()
            break
    if conv is None:
        sys.exit('conversion failed: ' + r.stdout + r.stderr)
    cycles = int(conv.split('cycles=')[1].split()[0])

    tb = os.path.join(run, 'tb.v')
    subprocess.run([sys.executable, os.path.join(HERE, 'gen_harness.py'), '--verilog', SRC, '--module', a.model,
                    '--clock', mclock, '--tb', tb, '--cycles', str(cycles),
                    '--stim', os.path.join(run, 'stim.txt'), '--outfile', os.path.join(run, 'out_iverilog.txt')],
                   check=True, capture_output=True)
    vvp = os.path.join(run, 'sim.vvp')
    r = subprocess.run([IVERILOG, '-g2012', '-o', vvp, tb, SRC], capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit('iverilog failed: ' + r.stderr[-800:])
    r = subprocess.run([VVP, '-n', vvp], capture_output=True, text=True, cwd=run)
    if r.returncode != 0:
        sys.exit('vvp failed: ' + r.stderr[-800:])

    # output ports: from the generated driver's port order (same declaration order as the testbench)
    ports = [l.split() for l in open(os.path.join(work, f'ports_{a.model}.txt')) if l.startswith('out ')]
    nout = len(ports)
    with open(os.path.join(run, 'out_iverilog.txt')) as f:
        words = f.read().split()
    # Icarus prints X/Z digits for bits no reset or IMEM write has defined yet. Compare the known
    # bits only and count the unknown ones; Verilator starts those bits at 0 (IMEM is not reset).
    iv, xmask = [], []
    for w in words:
        mask = 0
        val = 0
        for ch in w.lower():
            mask <<= 4
            val <<= 4
            if ch in 'xz':
                mask |= 0xF
            else:
                val |= int(ch, 16)
        iv.append(val)
        xmask.append(mask)
    dump = os.path.join(os.path.abspath(a.dump), name + '.out.bin')
    raw = open(dump, 'rb').read()
    vl = list(struct.unpack('<%dI' % (len(raw) // 4), raw))
    if len(iv) != cycles * nout or len(vl) != cycles * nout:
        sys.exit(f'length mismatch: iverilog {len(iv)} verilator {len(vl)} expected {cycles * nout}')
    xcycles = sorted({i // nout for i in range(len(iv)) if xmask[i]})
    bad = [i for i in range(len(iv)) if (iv[i] ^ vl[i]) & ~xmask[i] & 0xFFFFFFFF]
    if bad:
        i = bad[0]
        print(f'MISMATCH {name}: {len(bad)} words differ on known bits; first at cycle {i // nout} '
              f'port {ports[i % nout][1]} iverilog={words[i]} verilator={vl[i]:08x}')
        sys.exit(1)
    xs = f' X-bit cycles={len(xcycles)} first={xcycles[0] if xcycles else "-"}'
    print(f'MATCH {name} model={a.model} cycles={cycles} outputs={nout} words={len(iv)}{xs}')


if __name__ == '__main__':
    main()
