#!/usr/bin/env python3
"""Replay input VCDs through a Verilator build of src/polyglot.v and merge line and toggle coverage.

Usage (from the repo root, under the memory cap):
  flow/coverage/replay.py --vcd-dir DIR [--work DIR] [--dump DIR] [--only polyglot|pio_block]
                          [--skip-build] [--converter PATH] [--reset-cycles N]

  DIR          directory of .vcd files (lockstep export and/or test/cov_vcd)
  --work       scratch directory (default flow/coverage/build; keep the VCD corpus outside the repo)
  --dump       also write each run's output ports to DIR/<name>.out.bin
  --converter  the VCD converter (default flow/coverage/vcd2stim.py). Only the fault-injection
               plants use another one.

A VCD is replayed through the chip model (module polyglot, clock port clk, the VCD's clock named
"clock" or "clk") when its signal set is the chip's inputs, and through the pio_block model (clock
port "clock") when its signal set is pio_block's inputs. A VCD whose signal set matches neither is
skipped and listed, not replayed.

Checks on every replayed VCD (a failure marks the run FAIL and makes the exit status 1):
  1. Reset: the first replayed cycle has rst_n = 0 (after the prepend for chip lockstep VCDs).
  2. Cycle count: the driver applied as many cycles as the VCD has rising edges of its clock, plus
     the prepended reset cycles. The edge count comes from a separate scan of the VCD, not from
     vcd2stim.
  3. Outputs: when the VCD carries every output port of the module (the output format is in
     vcd2stim.py), the replayed outputs are compared with them cycle by cycle, from the first
     non-prepended cycle. The first mismatch fails the VCD and names the port and the cycle.

Outputs in WORK:
  replay_polyglot, replay_pio_block    Verilator binaries (line and toggle coverage, per instance)
  cov/<name>.dat                       per-VCD coverage
  merged_polyglot.dat, merged_pio_block.dat   merged per model (verilator_coverage)
  replay_summary.txt                   per-VCD status and cycle counts
"""
import argparse
import glob
import os
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
VERILATOR = os.path.expanduser('~/.local/oss-cad-suite/bin/verilator')
VCOV = os.path.expanduser('~/.local/oss-cad-suite/bin/verilator_coverage')
SRC = os.path.join(REPO, 'src', 'polyglot.v')
CONVERTER = os.path.join(HERE, 'vcd2stim.py')

# Lockstep chip VCDs start at rst_n=1 (the harness applies the reset, not the file), so the replay
# prepends this many rst_n=0 cycles. Cocotb VCDs already start with rst_n=0 and get no prepend.
RESET_CYCLES = 4

# name: (module, module clock port). The VCD clock name is tried as "clock" then "clk".
MODELS = {
    'polyglot': ('polyglot', 'clk'),
    'pio_block': ('pio_block', 'clock'),
}


def build_model(work, module, mclock, keep_startup=False):
    drv = os.path.join(work, 'driver_%s.cpp' % module)
    subprocess.run([sys.executable, os.path.join(HERE, 'gen_harness.py'), '--verilog', SRC,
                    '--module', module, '--clock', mclock, '--cpp', drv,
                    '--tb', os.path.join(work, 'tb_%s.v' % module), '--cycles', '1', '--stim', 'unused.txt',
                    '--ports-out', os.path.join(work, 'ports_%s.txt' % module)]
                   + (['--keep-startup'] if keep_startup else []), check=True)
    cmd = [VERILATOR, '--cc', '--exe', '--build', '-j', '2', '--coverage-line', '--coverage-toggle',
           '--coverage-per-instance', '--top-module', module, '-Mdir', os.path.join(work, 'obj_' + module),
           '-o', os.path.join(work, 'replay_' + module), '-Wno-fatal', '-Wno-lint', '-Wno-style',
           '--x-initial', '0', '--x-assign', '0', SRC, drv]
    log_path = os.path.join(work, 'build_%s.log' % module)
    with open(log_path, 'w') as log:
        rc = subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT, cwd=work).returncode
    return rc, log_path


def count_rising_edges(path, clock):
    """Independent scan of a VCD: number of 0 to 1 transitions of the named clock."""
    ident = None
    with open(path) as f:
        for line in f:
            if line.startswith('$var'):
                parts = line.split()
                if parts[4] == clock:
                    ident = parts[3]
            elif line.startswith('$enddefinitions'):
                break
    if ident is None:
        return None
    edges = 0
    prev = None
    with open(path) as f:
        past = False
        for line in f:
            if not past:
                if line.startswith('$enddefinitions'):
                    past = True
                continue
            if len(line) >= 2 and line[1:].strip() == ident and line[0] in '01':
                v = int(line[0])
                if prev == 0 and v == 1:
                    edges += 1
                prev = v
    return edges


def read_ports(stem):
    """Parse STEM.ports: (prepended, [(name, width)] inputs, [(name, width)] outputs)."""
    prepended, ins, outs = 0, [], []
    with open(stem + '.ports') as f:
        for line in f:
            p = line.split()
            if not p:
                continue
            if p[0] == 'prepended':
                prepended = int(p[1])
            elif p[0] == 'in':
                ins.append((p[1], int(p[2])))
            elif p[0] == 'out':
                outs.append((p[1], int(p[2])))
    return prepended, ins, outs


def read_words(path):
    """A converter file: uint32 ncycles, then the words."""
    raw = open(path, 'rb').read()
    n = struct.unpack('<I', raw[:4])[0]
    return n, list(struct.unpack('<%dI' % (len(raw) // 4 - 1), raw[4:]))


def read_raw(path):
    """A driver dump: uint32 words, no header."""
    raw = open(path, 'rb').read()
    return list(struct.unpack('<%dI' % (len(raw) // 4), raw))


# Reset values from the contract, not from the recording. engine.md R0: pins_out and pins_oe reset to 0,
# input registers 0. chip.md 9.2 with PAD_OD and PAD_INV reset to 0 (chip.md 8.1 table) and HOSTIRQ_EN 0
# gives uio_out = 0, uio_oe = 0 and uo_out = 0 (uo_out[6] = lvl[14] = 0). chip.md 10 and 6.5: MISO (uo_out[7]) is
# cleared by reset.
CONTRACT_RESET = {'uo_out': 0, 'uio_out': 0, 'uio_oe': 0}


def compare_outputs(stem, dump, prepended, outs, ins):
    """Compare the replayed outputs with the recorded ones.

    Returns (message or None, number of rst_n-0 cycles checked against the reset state, number of
    reset windows whose reference was checked against CONTRACT_RESET).

    The golden file has one row per replayed cycle; the driver's dump has the same rows with no
    header. Cycles with rst_n = 0 are compared with the reset state, not the recorded value of
    that cycle: the recording shows the pre-reset value on the last rst_n-0 cycle of a window
    (chip.md 10: rst_n is asynchronous), and the reset state is the recorded value on the first
    rst_n-1 cycle after the window. On those cycles uo_out[7] (MISO) must also be 0. Windows that
    run to the end of the file use the last recorded row."""
    _, golden = read_words(stem + '.golden.bin')
    _, stim = read_words(stem + '.bin')
    got = read_raw(dump)
    nout = len(outs)
    nin = len(ins)
    rows = len(golden) // nout
    if len(got) != len(golden):
        return f'length: replay {len(got) // nout} rows, recorded {len(golden) // nout} rows', 0, 0
    names = [n for n, _ in ins]
    rst_idx = names.index('rst_n') if 'rst_n' in names else None
    onames = [n for n, _ in outs]
    uo = onames.index('uo_out') if 'uo_out' in onames else None
    # The reset-state rule covers the chip's pad outputs only (the Tiny Tapeout top: uo_out, uio_out,
    # uio_oe). pio_block has no pads, and its status registers change in the first cycle after release
    # (for example FSTAT after a host push), so its reset cycles are compared as ordinary cycles.
    pad_rule = onames == ['uo_out', 'uio_out', 'uio_oe']
    in_reset = [pad_rule and rst_idx is not None and stim[c * nin + rst_idx] == 0 for c in range(rows)]
    nreset = 0
    nwin = 0
    for c in range(prepended, rows):
        if in_reset[c]:
            nreset += 1
            r = c
            while r < rows and in_reset[r]:
                r += 1
            ref = min(r, rows - 1)
            if c == prepended or not in_reset[c - 1]:
                nwin += 1
                for k, (name, width) in enumerate(outs):
                    if name in CONTRACT_RESET and golden[ref * nout + k] != CONTRACT_RESET[name]:
                        return (f'reset window at VCD cycle {c - prepended}: recorded reference '
                                f'(cycle {ref - prepended}) {name} = {golden[ref * nout + k]:#x}, contract '
                                f'reset value {CONTRACT_RESET[name]:#x}'), nreset, nwin
            for k, (name, width) in enumerate(outs):
                want = golden[ref * nout + k]
                have = got[c * nout + k]
                mask = (1 << width) - 1
                if want != have:
                    return (f'reset cycle {c - prepended} (replay cycle {c}), port {name}: '
                            f'reset state (recorded cycle {ref - prepended}) {want & mask:#x} '
                            f'replayed {have & mask:#x}'), nreset, nwin
            if uo is not None and (got[c * nout + uo] >> 7) & 1:
                return (f'reset cycle {c - prepended} (replay cycle {c}), uo_out[7] (MISO) is 1 '
                        f'during reset'), nreset, nwin
            continue
        for k, (name, width) in enumerate(outs):
            want = golden[c * nout + k]
            have = got[c * nout + k]
            if want != have:
                mask = (1 << width) - 1
                return (f'mismatch at VCD cycle {c - prepended} (replay cycle {c}), port {name}: '
                        f'recorded {want & mask:#x} replayed {have & mask:#x}'), nreset, nwin
    return None, nreset, nwin


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--vcd-dir', required=True)
    ap.add_argument('--work', default=os.path.join(HERE, 'build'))
    ap.add_argument('--dump')
    ap.add_argument('--only', choices=['polyglot', 'pio_block'])
    ap.add_argument('--skip-build', action='store_true')
    ap.add_argument('--converter', default=CONVERTER)
    ap.add_argument('--reset-cycles', type=int, default=RESET_CYCLES)
    ap.add_argument('--keep-startup', action='store_true',
                    help='build without the coverage zeroing at reset exit (the before-numbers build)')
    a = ap.parse_args()

    work = os.path.abspath(a.work)
    os.makedirs(os.path.join(work, 'cov'), exist_ok=True)
    os.makedirs(os.path.join(work, 'stim'), exist_ok=True)
    os.makedirs(os.path.join(work, 'out'), exist_ok=True)
    if a.dump:
        os.makedirs(a.dump, exist_ok=True)

    models = [m for m in MODELS if a.only in (None, m)]
    if not a.skip_build:
        for m in models:
            module, mclock = MODELS[m]
            rc, log = build_model(work, module, mclock, a.keep_startup)
            print(f'build {module}: rc={rc} log={log}')
            if rc != 0:
                sys.exit(f'build of {module} failed, see {log}')

    vcds = sorted(glob.glob(os.path.join(os.path.abspath(a.vcd_dir), '*.vcd')))
    summary = []
    groups = {m: [] for m in models}
    cycles_total = {m: 0 for m in models}
    skipped, failed = [], []
    for path in vcds:
        name = os.path.splitext(os.path.basename(path))[0]
        stem = os.path.join(work, 'stim', name)
        chosen = None
        for m in models:
            module, mclock = MODELS[m]
            for vclock in ('clock', 'clk'):
                cmd = [sys.executable, a.converter, '--verilog', SRC, '--module', module, '--vcd', path,
                       '--clock', vclock, '--mclock', mclock, '--ignore', 'ena', '--out', stem]
                if m == 'polyglot' and vclock == 'clock':
                    cmd += ['--reset-cycles', str(a.reset_cycles)]
                r = subprocess.run(cmd, capture_output=True, text=True)
                if r.returncode == 0:
                    chosen = (m, vclock, r.stdout.strip())
                    break
                if r.returncode != 3:
                    print(f'converter error on {name}: {r.stderr[-300:]}')
            if chosen:
                break
        if not chosen:
            skipped.append(name)
            summary.append(f'SKIP {name}: signal set matches no model')
            continue
        m, vclock, conv = chosen
        cycles = int(conv.split('cycles=')[1].split()[0])
        prepended, ins, outs = read_ports(stem)
        problems = []

        # 1. reset guard: the first replayed cycle has rst_n = 0
        if 'rst_n' in dict(ins):
            k = [n for n, _ in ins].index('rst_n')
            _, words = read_words(stem + '.bin')
            first_rst = words[k]
            if first_rst != 0:
                problems.append(f'reset guard: first replayed cycle has rst_n={first_rst} (prepended={prepended})')

        # 2. cycle-count guard: replayed cycles = rising edges of the VCD + prepended reset cycles
        edges = count_rising_edges(path, vclock)
        if edges is None or edges + prepended != cycles:
            problems.append(f'cycle guard: VCD has {edges} rising edges + {prepended} prepended, '
                            f'converter produced {cycles}')

        # 3. replay, then compare with recorded outputs when the VCD carries them
        golden = os.path.exists(stem + '.golden.bin')
        dump = None
        if golden:
            dump = os.path.join(work, 'out', name + '.out.bin')
        elif a.dump:
            dump = os.path.join(os.path.abspath(a.dump), name + '.out.bin')
        covf = os.path.join(work, 'cov', f'{name}.dat')
        r = subprocess.run([os.path.join(work, 'replay_' + MODELS[m][0]), stem + '.bin', dump or '-', covf],
                           capture_output=True, text=True)
        if r.returncode != 0:
            problems.append(f'replay rc={r.returncode} {r.stderr[-200:]}')
        else:
            driven = None
            for line in r.stderr.splitlines():
                if line.startswith('cycles '):
                    driven = int(line.split()[1])
            if driven != cycles:
                problems.append(f'driver applied {driven} cycles, converter gave {cycles}')
        nreset_file = 0
        nwin_file = 0
        if golden and not problems:
            msg, nreset_file, nwin_file = compare_outputs(stem, dump, prepended, outs, ins)
            if msg:
                problems.append('outputs: ' + msg)
        if problems:
            failed.append(name)
            summary.append(f'FAIL {m} {name}: ' + ' | '.join(problems))
            continue
        groups[m].append(covf)
        cycles_total[m] += cycles
        summary.append(f'OK {m} {name} cycles={cycles} vclock={vclock} prepended={prepended} '
                       f'outputs_checked={"yes" if golden else "no"} reset_cycles_checked={nreset_file} reset_windows={nwin_file}')

    for m in models:
        if groups[m]:
            merged = os.path.join(work, f'merged_{MODELS[m][0]}.dat')
            rc = subprocess.run([VCOV, '--write', merged] + groups[m], capture_output=True, text=True)
            if rc.returncode != 0:
                sys.exit('verilator_coverage failed: ' + rc.stderr)

    with open(os.path.join(work, 'replay_summary.txt'), 'w') as f:
        f.write('\n'.join(summary) + '\n')
    for m in models:
        print(f'{m}: replayed {len(groups[m])} VCDs, {cycles_total[m]} cycles')
    print(f'skipped {len(skipped)} VCDs (signal set matches no model)')
    print(f'failed {len(failed)} VCDs' + (': ' + ', '.join(failed) if failed else ''))
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
