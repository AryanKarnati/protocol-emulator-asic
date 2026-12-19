import sys
IV, VL, IVSCOPE, VLSCOPE, CLK = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], 'clk'
INPUTS = ['ui_in', 'uio_in', 'rst_n']

def scan(path, scope):
    """Yield (time, changes, edge_flag, lasttime) per timestamp; changes are relative-name -> value."""
    ids, scopes, cur = {}, [], None
    names = {}
    with open(path) as f:
        in_defs = True
        for line in f:
            if in_defs:
                st = line.strip()
                if st.startswith('$scope'):
                    scopes.append(st.split()[2])
                elif st.startswith('$upscope'):
                    scopes.pop()
                elif st.startswith('$var'):
                    p = st.split()
                    code, name = p[3], p[4]
                    full = '.'.join(scopes[1:] + [name]) if scopes and scopes[0] in ('TOP', 'tb') else '.'.join(scopes + [name])
                    path_full = '.'.join(scopes + [name])
                    if path_full.startswith(scope + '.') and code not in ids:
                        ids[code] = path_full[len(scope) + 1:]
                elif st.startswith('$enddefinitions'):
                    in_defs = False
                continue
            if line[0] == '#':
                if cur is not None:
                    yield cur
                cur = (int(line[1:]), {})
            elif line[0] in '01xzXZ' and len(line) > 1 and line[1:].strip() in ids:
                cur[1][ids[line[1:].strip()]] = int(line[0]) if line[0] in '01' else line[0]
            elif line[0] == 'b':
                v, code = line[1:].split()
                if code in ids:
                    try:
                        cur[1][ids[code]] = int(v, 2)
                    except ValueError:
                        cur[1][ids[code]] = v
            elif line[0] in '01xz' and line[1:].strip() in ids:
                cur[1][ids[line[1:].strip()]] = int(line[0]) if line[0] in '01' else line[0]
        if cur is not None:
            yield cur

def edges(path, scope):
    """For each rising clk edge, the pre-edge full state as a dict (built incrementally)."""
    state = {}
    last_change = {}
    k = 0
    clk_prev = None
    for t, ch in scan(path, scope):
        pending = {}
        clk_rise = False
        for n, v in ch.items():
            if n == CLK:
                if clk_prev == 0 and v == 1:
                    clk_rise = True
                clk_prev = v
        if clk_rise:
            yield k, t, dict(state), dict(last_change)
            k += 1
        for n, v in ch.items():
            state[n] = v
            last_change[n] = t
    if not k:
        return

def aligned(gen):
    # skip edges until pre-edge rst_n has been 0 and then 1 (reset release)
    seen0 = False
    for item in gen:
        k, t, st, lc = item
        r = st.get('rst_n')
        if r == 0:
            seen0 = True
        if seen0 and r == 1:
            yield item
            break
    yield from gen

def main():
    iv = aligned(edges(IV, IVSCOPE))
    vl = aligned(edges(VL, VLSCOPE))
    first = None
    n = 0
    while True:
        a = next(iv, None)
        b = next(vl, None)
        if a is None or b is None:
            print('edge counts: iverilog', n, 'verilator', 'ended' if b is None else 'more', 'a_end', a is None, 'b_end', b is None)
            break
        ka, ta, sa, la = a
        kb, tb, sb, lb = b
        n += 1
        common = set(sa) & set(sb)
        diff = [x for x in sorted(common) if sa[x] != sb[x] and isinstance(sa[x], int) and isinstance(sb[x], int)]
        if diff and first is None:
            first = (ka, kb, ta, tb, diff, sa, sb, la, lb)
            break
    print('common-name edges compared:', n)
    if first is None:
        print('no divergence over', n, 'edges')
        return
    ka, kb, ta, tb, diff, sa, sb, la, lb = first
    print('FIRST DIVERGENCE: iverilog edge', ka, 'at t', ta, '| verilator edge', kb, 'at t', tb)
    for x in diff:
        print('  %s: iverilog %s verilator %s' % (x, sa[x], sb[x]))
    for x in INPUTS:
        print('  input', x, 'iv', sa.get(x), 'vl', sb.get(x), 'iv last change t', la.get(x), 'vl last change t', lb.get(x))
main()
