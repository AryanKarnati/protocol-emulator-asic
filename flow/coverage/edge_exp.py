"""Edge-aligned input experiment for one cocotb VCD (see HOLES.md, ruling 14). Experiment only.

Usage: edge_exp.py VCD_NAME [full|scan]
Environment (or the defaults shown):
  REPO          repository root (default: two levels above this file's directory)
  FLOW_SCRATCH  scratch root holding tests_b6/test/cov_vcd and the work dirs (required)
  REPLAY        replay_polyglot binary (default: FLOW_SCRATCH/work_cocotb/replay_polyglot)
"""
import sys, os, struct, subprocess, shutil
REPO = os.environ.get('REPO') or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(REPO, 'flow/coverage'))
import replay
F = os.environ.get('FLOW_SCRATCH')
if not F:
    sys.exit('set FLOW_SCRATCH to the scratch root')
VCDDIR = os.path.join(F, 'tests_b6/test/cov_vcd')
REPLAY = os.environ.get('REPLAY') or os.path.join(F, 'work_cocotb/replay_polyglot')
WANT = {'clk': None, 'rst_n': None, 'ui_in': None, 'uio_in': None}

def scan(path):
    ids = {}
    scopes = []
    in_defs = True
    rise = []
    changes = {'rst_n': [], 'ui_in': [], 'uio_in': []}
    clk_prev = None
    cur_t = 0
    cur = {}
    def flush(t, ch):
        nonlocal clk_prev
        if 'clk' in ch and clk_prev == 0 and ch['clk'] == 1:
            rise.append(t)
        if 'clk' in ch:
            clk_prev = ch['clk']
        for n, v in ch.items():
            if n != 'clk':
                changes[n].append((t, v))
    with open(path) as f:
        for line in f:
            if in_defs:
                st = line.strip()
                if st.startswith('$scope'):
                    scopes.append(st.split()[2])
                elif st.startswith('$upscope'):
                    scopes.pop()
                elif st.startswith('$var'):
                    p = st.split()
                    name = p[4]
                    if name in ('clk', 'rst_n', 'ui_in', 'uio_in') and len(scopes) == 1:
                        ids[p[3]] = name
                elif st.startswith('$enddefinitions'):
                    in_defs = False
                continue
            c = line[0]
            if c == '#':
                if cur:
                    flush(cur_t, cur)
                cur_t = int(line[1:])
                cur = {}
            elif c in '01':
                code = line[1:].strip()
                if code in ids:
                    cur[ids[code]] = int(c)
            elif c == 'b':
                v, code = line[1:].split()
                if code in ids:
                    cur[ids[code]] = int(v, 2)
        if cur:
            flush(cur_t, cur)
    return rise, changes

def run_one(name, rise, changes, stem_dir, tag):
    vcd = os.path.join(VCDDIR, name + '.vcd')
    stem = os.path.join(stem_dir, name + '_' + tag)
    os.makedirs(stem_dir, exist_ok=True)
    cmd = [sys.executable, os.path.join(REPO, 'flow/coverage/vcd2stim.py'), '--verilog',
           os.path.join(REPO, 'src/polyglot.v'), '--module', 'polyglot', '--vcd', vcd, '--clock', 'clk',
           '--mclock', 'clk', '--ignore', 'ena', '--out', stem, '--output-prefix', 'out_']
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        return 'converter rc %d' % r.returncode, None
    prepended, ins, outs = replay.read_ports(stem)
    names = [n for n, _ in ins]
    raw = open(stem + '.bin', 'rb').read()
    n = struct.unpack('<I', raw[:4])[0]
    words = list(struct.unpack('<%dI' % (n * len(names)), raw[4:4 + 4 * n * len(names)]))
    return stem, (n, names, words)

def value_at(changes_list, t):
    """Value of a signal just before time t (last change strictly before t), or None."""
    v = None
    for tt, vv in changes_list:
        if tt < t:
            v = vv
        else:
            break
    return v

def exp_bin(name, rise, changes, base):
    n, names, words = base
    stem_dir = os.path.join(F, 'edge_exp', 'exp')
    # experiment: an input change at exactly a rising-edge time applies at that edge
    edge_index = {t: k for k, t in enumerate(rise)}
    exp = list(words)
    applied = 0
    for sig in ('rst_n', 'ui_in', 'uio_in'):
        j = names.index(sig)
        for t, v in changes[sig]:
            if t in edge_index and edge_index[t] < n:
                k = edge_index[t]
                exp[k * len(names) + j] = v
                applied += 1
    return exp, applied

def check_convention(name, rise, changes, base):
    n, names, words = base
    bad = 0
    for k in range(min(n, len(rise))):
        t = rise[k]
        for sig in names:
            j = names.index(sig)
            v = value_at(changes[sig], t)
            if v is None:
                continue
            if v != words[k * len(names) + j]:
                bad += 1
    return bad

def write_bin(stem, n, names, words):
    with open(stem + '.bin', 'wb') as f:
        f.write(struct.pack('<I', n))
        f.write(struct.pack('<%dI' % len(words), *words))

def replay_compare(stem_base, words_name, tag):
    stem = stem_base
    dump = stem + '.out.bin'
    covf = stem + '.dat'
    r = subprocess.run([REPLAY, stem + '.bin', dump, covf], capture_output=True, text=True)
    if r.returncode != 0:
        return 'replay rc %d' % r.returncode, []
    prepended, ins, outs = replay.read_ports(stem)
    mism, stats = replay.compare_outputs(stem, dump, prepended, outs, ins)
    return ('PASS' if not mism else 'FAIL %d mismatches' % len(mism)), mism

if __name__ == '__main__':
    name = sys.argv[1]
    mode = sys.argv[2] if len(sys.argv) > 2 else 'full'
    rise, changes = scan(os.path.join(VCDDIR, name + '.vcd'))
    ea = sum(1 for sig in ('rst_n', 'ui_in', 'uio_in') for t, _ in changes[sig] if t in set(rise))
    tot = sum(len(changes[sig]) for sig in ('rst_n', 'ui_in', 'uio_in'))
    res = {'name': name, 'edges': len(rise), 'input_changes': tot, 'edge_aligned_changes': ea}
    if mode == 'scan':
        print(res)
        sys.exit(0)
    stem_dir = os.path.join(F, 'edge_exp', name)
    os.makedirs(stem_dir, exist_ok=True)
    stem, base = run_one(name, rise, changes, stem_dir, 'base')
    if base is None:
        print(name, 'converter failed', stem)
        sys.exit(0)
    n, names, words = base
    bad = check_convention(name, rise, changes, base)
    base_res, base_mism = replay_compare(stem, name, 'base')
    exp_words, applied = exp_bin(name, rise, changes, base)
    estem = os.path.join(stem_dir, name + '_exp')
    shutil.copy(stem + '.ports', estem + '.ports')
    shutil.copy(stem + '.golden.bin', estem + '.golden.bin')
    write_bin(estem, n, names, exp_words)
    exp_res, exp_mism = replay_compare(estem, name, 'exp')
    print(res, 'convention_mismatches', bad, 'applied_edge_changes', applied,
          'BASE', base_res, 'EXP', exp_res, 'first_base', base_mism[:1], 'first_exp', exp_mism[:1])
