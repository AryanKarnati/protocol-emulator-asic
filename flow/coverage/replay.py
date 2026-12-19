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
import collections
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


SHIPPED = {'num_sms': '3', 'lcu': 'true', 'cut': 'true', 'imem_depth': '64'}


def vcd_config(path):
    """Classify a VCD by its header, failing closed. Returns (key, kv, reason):
    key 'cocotb' with kv = SHIPPED for a cocotb recording; key 'lockstep ...' with kv from the build
    comment for a lockstep recording; key None (and a reason) for anything else, which is rejected.

    cocotb: a "$comment build: suite=cocotb dut=polyglot src=src/polyglot.v ..." line (model lane
    5dca536 onward), or no build line at all but the cocotb output names (out_uo_out, out_uio_out,
    out_uio_oe) that vcd2stim reads. A cocotb build line must name dut=polyglot and src=src/polyglot.v.
    lockstep: a build line whose suite is not cocotb and which carries num_sms=."""
    build = None
    out_names = set()
    with open(path, errors='replace') as f:
        for i, line in enumerate(f):
            if line.startswith('$enddefinitions'):
                break
            if line.startswith('$comment') and 'build:' in line and build is None:
                build = line.split('build:', 1)[1].replace('$end', '')
            if line.startswith('$var'):
                p = line.split()
                if len(p) >= 5:
                    out_names.add(p[4])
    if build is not None:
        kv = dict(t.split('=', 1) for t in build.split() if '=' in t)
        suite = kv.get('suite')
        if suite == 'cocotb':
            if kv.get('dut') == 'polyglot' and kv.get('src') == 'src/polyglot.v':
                return 'cocotb', dict(SHIPPED), ''
            return None, kv, 'cocotb build line with unexpected dut/src'
        if suite and 'num_sms' in kv:
            key = ' '.join([suite] + [f'{k}={kv[k]}' for k in ('num_sms', 'lcu', 'cut', 'imem_depth') if k in kv])
            return 'lockstep ' + key, kv, ''
        return None, kv, 'build line is neither cocotb nor lockstep'
    if {'out_uo_out', 'out_uio_out', 'out_uio_oe'} <= out_names:
        return 'cocotb', dict(SHIPPED), ''
    return None, {}, 'no build line and no out_ outputs'


def is_shipped(kv):
    return all(kv.get(k) == v for k, v in SHIPPED.items())


# Outputs that the contract resets to 0 (engine.md R0: pins_out, pins_oe, IRQ flags, FDEBUG, FIFO level 0 with
# the FIFOs empty, PC 0; chip.md 9.2 pads with PAD_OD and PAD_INV reset to 0, HOSTIRQ_EN 0; chip.md 10 and 6.5:
# MISO cleared). Matched by port name; a port that a model does not have is skipped.
ZERO_RESET = ('uo_out', 'uio_out', 'uio_oe', 'pins_out', 'pins_oe', 'irq', 'fdebug', 'flevel',
              'dbg_pc0', 'dbg_pc1', 'dbg_pc2', 'dbg_pc3')


def compare_outputs(stem, dump, prepended, outs, ins):
    """Compare the replayed outputs with the recorded ones.

    Returns (mismatches, stats). mismatches is a list of strings, one per mismatch outside reset cycles
    and one per failed reset check (every mismatch is reported, not just the first). stats is a dict with
    rst_cycles (rst_n-0 cycles), windows, unreferenced_windows (windows with no recorded reset-state cycle,
    checked against the contract zeros only), reference_cycles (windows where the reference came from the
    recording) and unchecked_nonzero (non-zero-reset outputs on reset cycles with no reference).

    Reset windows (rst_n-0 cycles). For the zero-reset outputs, the replay must be 0 on every rst_n-0
    cycle (contract), and uo_out[7] (MISO) must be 0. The recording shows the pre-reset value on the
    falling cycle, so the reference is the first recorded cycle after the falling edge, inside the window,
    where the recorded zero-reset outputs are all 0. Windows with no such cycle (every one-cycle window and
    any window where the recording shows pre-reset values to its last cycle) are checked against the contract
    zeros only. For the other
    outputs on reset cycles the replay must equal the recorded reference row, when there is one.

    The golden file has one row per replayed cycle; the driver's dump has the same rows with no header."""
    _, golden = read_words(stem + '.golden.bin')
    _, stim = read_words(stem + '.bin')
    got = read_raw(dump)
    nout = len(outs)
    nin = len(ins)
    rows = len(golden) // nout
    stats = {'rst_cycles': 0, 'windows': 0, 'unreferenced_windows': 0, 'reference_cycles': 0,
             'unchecked_nonzero': 0}
    if len(got) != len(golden):
        return [f'length: replay {len(got) // nout} rows, recorded {len(golden) // nout} rows'], stats
    names = [n for n, _ in ins]
    rst_idx = names.index('rst_n') if 'rst_n' in names else None
    onames = [n for n, _ in outs]
    zidx = [onames.index(n) for n in ZERO_RESET if n in onames]
    uo = onames.index('uo_out') if 'uo_out' in onames else None
    in_reset = [rst_idx is not None and stim[c * nin + rst_idx] == 0 for c in range(rows)]
    mism = []

    def rec(c, k):
        return golden[c * nout + k]

    def rep(c, k):
        return got[c * nout + k]

    # outside reset: exact compare of every output, every cycle
    for c in range(prepended, rows):
        if in_reset[c]:
            continue
        for k, (name, width) in enumerate(outs):
            if rec(c, k) != rep(c, k):
                mask = (1 << width) - 1
                mism.append(f'mismatch at VCD cycle {c - prepended} (replay cycle {c}), port {name}: '
                            f'recorded {rec(c, k) & mask:#x} replayed {rep(c, k) & mask:#x}')
    # reset windows
    c = prepended
    while c < rows:
        if not in_reset[c]:
            c += 1
            continue
        a = c
        while c < rows and in_reset[c]:
            c += 1
        b = c - 1
        stats['windows'] += 1
        # reference: first recorded cycle after the falling edge, inside the window (a+1 .. b)
        # where the zero-reset outputs are all 0 in the recording
        ref = None
        # the reference must lie inside the window: cycles a+1 .. b. A window with no such cycle is
        # checked against the contract zeros only (stats unreferenced_windows).
        for r in range(a + 1, b + 1):
            if all(rec(r, k) == 0 for k in zidx):
                ref = r
                break
        if ref is None:
            stats['unreferenced_windows'] += 1
        else:
            stats['reference_cycles'] += 1
        for cc in range(a, b + 1):
            stats['rst_cycles'] += 1
            for k in zidx:
                if rep(cc, k) != 0:
                    mism.append(f'reset cycle {cc - prepended} (replay cycle {cc}), port {outs[k][0]}: '
                                f'contract reset value 0x0 replayed {rep(cc, k):#x}')
            if uo is not None and (rep(cc, uo) >> 7) & 1:
                mism.append(f'reset cycle {cc - prepended} (replay cycle {cc}), uo_out[7] (MISO) is 1 during reset')
            for k, (name, width) in enumerate(outs):
                if k in zidx or ref is None:
                    if k not in zidx and ref is None:
                        stats['unchecked_nonzero'] += 1
                    continue
                if rep(cc, k) != rec(ref, k):
                    mask = (1 << width) - 1
                    mism.append(f'reset cycle {cc - prepended} (replay cycle {cc}), port {name}: '
                                f'reference (recorded cycle {ref - prepended}) {rec(ref, k) & mask:#x} '
                                f'replayed {rep(cc, k) & mask:#x}')
    return mism, stats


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
    skipped, failed, rejected = [], [], []
    config_skips = collections.Counter()
    suite_counts = collections.Counter()
    for path in vcds:
        name = os.path.splitext(os.path.basename(path))[0]
        stem = os.path.join(work, 'stim', name)
        key, kv, reason = vcd_config(path)
        if key is None:
            rejected.append(f'{name}: {reason}')
            continue
        suite = 'cocotb' if key == 'cocotb' else 'lockstep'
        suite_counts[suite] += 1
        if not is_shipped(kv):
            config_skips[key] += 1
            continue
        chosen = None
        for m in models:
            module, mclock = MODELS[m]
            for vclock in ('clock', 'clk'):
                cmd = [sys.executable, a.converter, '--verilog', SRC, '--module', module, '--vcd', path,
                       '--clock', vclock, '--mclock', mclock, '--ignore', 'ena', '--out', stem,
                       '--output-prefix', 'out_']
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
            mism, stats = compare_outputs(stem, dump, prepended, outs, ins)
            nreset_file, nwin_file = stats['rst_cycles'], stats['windows']
            if mism:
                problems.append(f'outputs: {len(mism)} mismatches; first: ' + mism[0] +
                                (' | all: ' + ' ; '.join(mism) if len(mism) <= 20 else ''))
        if problems:
            failed.append(name)
            summary.append(f'FAIL {m} {name}: ' + ' | '.join(problems))
            continue
        groups[m].append(covf)
        cycles_total[m] += cycles
        summary.append(f'OK {m} {name} cycles={cycles} vclock={vclock} prepended={prepended} '
                       f'outputs_checked={"yes" if golden else "no"} reset_cycles_checked={nreset_file} reset_windows={nwin_file} '
                       f'unreferenced_windows={stats["unreferenced_windows"] if golden else 0}')

    for m in models:
        if groups[m]:
            merged = os.path.join(work, f'merged_{MODELS[m][0]}.dat')
            rc = subprocess.run([VCOV, '--write', merged] + groups[m], capture_output=True, text=True)
            if rc.returncode != 0:
                sys.exit('verilator_coverage failed: ' + rc.stderr)

    print(f'suites in the directory: {dict(suite_counts)} (cocotb = cocotb build line or out_ outputs, shipped by construction)')
    print(f'rejected (fail closed) {len(rejected)} VCDs' + (': ' + '; '.join(rejected[:20]) if rejected else ''))
    print(f'config gate: replaying shipped config {SHIPPED}')
    for key, n in sorted(config_skips.items()):
        print(f'skipped (config not shipped) {n} VCDs: {key}')
    print(f'shipped-config VCDs selected: {len(vcds) - sum(config_skips.values()) - len(rejected)} of {len(vcds)}')
    summary.insert(0, f'CONFIG-GATE shipped={SHIPPED} selected={len(vcds) - sum(config_skips.values()) - len(rejected)} rejected={len(rejected)} '
                      f'skipped={sum(config_skips.values())}')
    for key, n in sorted(config_skips.items()):
        summary.insert(1, f'CONFIG-SKIP {n} {key}')
    with open(os.path.join(work, 'replay_summary.txt'), 'w') as f:
        f.write('\n'.join(summary) + '\n')
    for m in models:
        print(f'{m}: replayed {len(groups[m])} VCDs, {cycles_total[m]} cycles')
    print(f'skipped {len(skipped)} VCDs (signal set matches no model)')
    print(f'failed {len(failed)} VCDs' + (': ' + ', '.join(failed) if failed else ''))
    if rejected:
        print(f'REJECTED {len(rejected)} VCDs (fail closed; exit non-zero)')
        with open(os.path.join(work, 'replay_summary.txt'), 'a') as f:
            f.write(f'REJECTED {len(rejected)}\n')
    sys.exit(1 if (failed or rejected) else 0)


if __name__ == '__main__':
    main()
