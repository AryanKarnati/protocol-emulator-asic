# gen_tb.py GATE_FILE OUT_TB CYCLES SEED: differential testbench for module sm (gold is sm_g in
# the same compile). Random inputs every cycle, all outputs compared every cycle.
import re, sys
src, out, cycles, seed = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
txt = open(src).read()
m = re.search(r'^module sm \((.*?)^\);\n(.*?)^endmodule', txt, re.S | re.M)
body = m.group(2)
decls = re.findall(r'^\s*(input|output|wire|reg)\s*(\[(\d+):0\])?\s*(\w+);', body, re.M)
ins, outs = [], []
for kind, _, hi, name in decls:
    w = int(hi) + 1 if hi else 1
    if kind == 'input' and name != 'clk': ins.append((name, w))
    if kind == 'output': outs.append((name, w))
print('inputs', len(ins), 'outputs', len(outs))
L = []
L.append('module tb;')
L.append('  reg clk = 0; always #5 clk = ~clk;')
for n, w in ins: L.append(f'  reg {"[%d:0] " % (w-1) if w>1 else ""}{n};')
for n, w in outs:
    L.append(f'  wire {"[%d:0] " % (w-1) if w>1 else ""}g_{n}, n_{n};')
conns_g = ', '.join(f'.{n}({n})' for n, _ in ins if n != 'clk' and n != 'clk') 
def port_conn(prefix):
    parts = ['.clk(clk)']
    for n, _ in ins:
        parts.append(f'.{n}({"clk" if n=="clk" else n})')
    for n, _ in outs:
        parts.append(f'.{n}({prefix}_{n})')
    return ', '.join(parts)
L.append('  sm_g gold (' + port_conn('g') + ');')
L.append('  sm dut_new (' + port_conn('n') + ');')
L.append('  integer i, errs, seedv;')
L.append('  reg [1023:0] dummy;')
L.append('  initial begin')
L.append(f'    seedv = {seed}; errs = 0;')
L.append('    rst_n = 0;')
for n, w in ins:
    if n in ('clk', 'rst_n'): continue
    L.append(f'    {n} = 0;')
L.append(f'    for (i = 0; i < {cycles}; i = i + 1) begin')
L.append('      @(negedge clk);')
L.append('      if (i % 97 == 0) rst_n = 0; else if (i % 97 == 3) rst_n = 1;')
for n, w in ins:
    if n in ('clk', 'rst_n'): continue
    if n == 'imem_word' or n == 'latch_instr' or n.startswith('instr_data'):
        pass
    if w <= 32:
        L.append(f'      {n} = $random(seedv);')
    else:
        L.append(f'      {n} = {{$random(seedv)}};')
L.append('      #1;')
for n, w in outs:
    L.append(f'      if (g_{n} !== n_{n}) begin errs = errs + 1; if (errs < 10) $display("MISMATCH cycle %0d {n}: gold=%h new=%h", i, g_{n}, n_{n}); end')
L.append('    end')
L.append('    $display("cycles %0d mismatches %0d", i, errs);')
L.append('    $finish;')
L.append('  end')
L.append('endmodule')
open(out, 'w').write('\n'.join(L) + '\n')
