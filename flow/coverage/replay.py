#!/usr/bin/env python3
"""Replay input VCDs through a Verilator build of src/polyglot.v and merge line and toggle coverage.

Usage (from the repo root, under the memory cap):
  flow/coverage/replay.py --vcd-dir DIR [--work DIR] [--dump DIR] [--only-chip|--only-pio]

  DIR       directory of .vcd files (lockstep export and/or test/cov_vcd)
  --work    scratch directory (default flow/coverage/build; keep the VCD corpus outside the repo)
  --dump    also write each run's output ports to DIR/<name>.out.bin (for the faithfulness check)

A VCD is replayed through the chip model (module polyglot, clock port clk, the VCD's clock
named "clock" or "clk") when its signal set is the chip's inputs, and through the pio_block
model (clock port "clock") when its signal set is pio_block's inputs. A VCD whose signal set
matches neither is skipped and listed in the summary, not replayed.

Outputs in WORK:
  replay_polyglot, replay_pio_block   the Verilator binaries (line and toggle coverage)
  cov/<name>.dat                      per-VCD coverage
  merged_polyglot.dat, merged_pio_block.dat   merged per model (verilator_coverage)
  replay_summary.txt                  per-VCD status and cycle counts
"""
import argparse
import glob
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
VERILATOR = os.path.expanduser('~/.local/oss-cad-suite/bin/verilator')
VCOV = os.path.expanduser('~/.local/oss-cad-suite/bin/verilator_coverage')
SRC = os.path.join(REPO, 'src', 'polyglot.v')
# Lockstep chip VCDs start at rst_n=1 (the reset is applied by the harness, not in the file), so
# the replay prepends this many rst_n=0 cycles. See the orchestrator's note in the report.
RESET_CYCLES = 4

MODELS = {
    # name: (module, module clock port, VCD clock names accepted)
    'polyglot': ('polyglot', 'clk'),
    'pio_block': ('pio_block', 'clock'),
}


def run(cmd, log, cwd):
    return subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT, cwd=cwd).returncode


def build_model(work, module, mclock):
    obj = os.path.join(work, 'obj_' + module)
    drv = os.path.join(work, 'driver_%s.cpp' % module)
    subprocess.run([sys.executable, os.path.join(HERE, 'gen_harness.py'), '--verilog', SRC,
                    '--module', module, '--clock', mclock, '--cpp', drv, '--tb', os.path.join(work, 'tb_%s.v' % module),
                    '--cycles', '1', '--stim', 'unused.txt', '--ports-out', os.path.join(work, 'ports_%s.txt' % module)],
                   check=True)
    cmd = [VERILATOR, '--cc', '--exe', '--build', '-j', '2', '--coverage-line', '--coverage-toggle', '--coverage-per-instance',
           '--top-module', module, '-Mdir', obj, '-o', os.path.join(work, 'replay_' + module),
           '-Wno-fatal', '-Wno-lint', '-Wno-style', '--x-initial', '0', '--x-assign', '0',
           SRC, drv]
    log_path = os.path.join(work, 'build_%s.log' % module)
    with open(log_path, 'w') as log:
        rc = run(cmd, log=log, cwd=work)
    return rc, log_path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--vcd-dir', required=True)
    ap.add_argument('--work', default=os.path.join(HERE, 'build'))
    ap.add_argument('--dump')
    ap.add_argument('--only', choices=['polyglot', 'pio_block'])
    ap.add_argument('--skip-build', action='store_true')
    a = ap.parse_args()

    work = os.path.abspath(a.work)
    os.makedirs(os.path.join(work, 'cov'), exist_ok=True)
    os.makedirs(os.path.join(work, 'stim'), exist_ok=True)
    if a.dump:
        os.makedirs(a.dump, exist_ok=True)

    models = [m for m in MODELS if a.only in (None, m)]
    if not a.skip_build:
        for m in models:
            module, mclock = MODELS[m]
            rc, log = build_model(work, module, mclock)
            print(f'build {module}: rc={rc} log={log}')
            if rc != 0:
                sys.exit(f'build of {module} failed, see {log}')

    vcds = sorted(glob.glob(os.path.join(os.path.abspath(a.vcd_dir), '*.vcd')))
    summary = []
    cycles_total = {m: 0 for m in models}
    count = {m: 0 for m in models}
    skipped = []
    for path in vcds:
        name = os.path.splitext(os.path.basename(path))[0]
        chosen = None
        stim_base = os.path.join(work, 'stim', name)
        for m in models:
            module, mclock = MODELS[m]
            # VCD clock: lockstep uses "clock", cocotb uses "clk"; try both.
            for vclock in ('clock', 'clk'):
                r = subprocess.run([sys.executable, os.path.join(HERE, 'vcd2stim.py'), '--verilog', SRC,
                                    '--module', module, '--vcd', path, '--clock', vclock, '--mclock', mclock,
                                    '--ignore', 'ena', '--out', stim_base]
                                   + (['--reset-cycles', str(RESET_CYCLES)] if m == 'polyglot' and vclock == 'clock' else []),
                                   capture_output=True, text=True)
                if r.returncode == 0:
                    chosen = (m, vclock, r.stdout.strip())
                    break
            if chosen:
                break
        if not chosen:
            skipped.append(name)
            summary.append(f'SKIP {name}: signal set matches no model')
            continue
        m, vclock, conv = chosen
        cycles = int(conv.split('cycles=')[1].split()[0])
        if a.dump:
            out = os.path.join(a.dump, name + '.out.bin')
        else:
            out = '-'
        covf = os.path.join(work, 'cov', f'{name}.dat')
        r = subprocess.run([os.path.join(work, 'replay_' + MODELS[m][0]), stim_base + '.bin', out, covf],
                           capture_output=True, text=True)
        if r.returncode != 0:
            summary.append(f'FAIL {name}: replay rc={r.returncode} {r.stderr[-200:]}')
            continue
        count[m] += 1
        cycles_total[m] += cycles
        summary.append(f'OK {m} {name} cycles={cycles} vclock={vclock}')

    # merge per model: each replay wrote cov/<name>.dat; group by model from the summary
    groups = {m: [] for m in models}
    for line in summary:
        if line.startswith('OK '):
            _, m, name, *_ = line.split()
            groups[m].append(os.path.join(work, 'cov', name + '.dat'))
    for m in models:
        if groups[m]:
            merged = os.path.join(work, f'merged_{MODELS[m][0]}.dat')
            rc = subprocess.run([VCOV, '--write', merged] + groups[m], capture_output=True, text=True)
            if rc.returncode != 0:
                sys.exit('verilator_coverage failed: ' + rc.stderr)

    with open(os.path.join(work, 'replay_summary.txt'), 'w') as f:
        f.write('\n'.join(summary) + '\n')
    for m in models:
        print(f'{m}: replayed {count[m]} VCDs, {cycles_total[m]} cycles')
    print(f'skipped {len(skipped)} VCDs (signal set matches no model)')


if __name__ == '__main__':
    main()
