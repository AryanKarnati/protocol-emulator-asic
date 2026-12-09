# gen_chip_tb.py GATE_FILE(mod chip) OUT_TB CYCLES SEED: chip differential. The gold chip is
# chip_g (renamed in the same compile). SPI frames with random commands and addresses (biased
# to the SM register window) drive the host link; every chip output is compared every cycle.
import re, sys
src, out, cycles, seed = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
txt = open(src).read()
m = re.search(r'^module chip \((.*?)^\);\n(.*?)^endmodule', txt, re.S | re.M)
body = m.group(2)
decls = re.findall(r'^\s*(input|output)\s*(\[(\d+):0\])?\s*(\w+);', body, re.M)
ins, outs = [], []
for kind, _, hi, name in decls:
    w = int(hi) + 1 if hi else 1
    if kind == 'input' and name not in ('clock', 'rst_n'): ins.append((name, w))
    if kind == 'output': outs.append((name, w))
print('inputs', len(ins), 'outputs', len(outs))
L = ['module tb;', '  reg clock = 0; always #5 clock = ~clock;', '  reg rst_n;']
for n, w in ins: L.append(f'  reg {"[%d:0] " % (w-1) if w>1 else ""}{n};')
for n, w in outs: L.append(f'  wire {"[%d:0] " % (w-1) if w>1 else ""}g_{n}, n_{n};')
def conn(p):
    parts = ['.clock(clock)', '.rst_n(rst_n)'] + [f'.{n}({n})' for n, _ in ins]
    parts += [f'.{n}({p}_{n})' for n, _ in outs]
    return ', '.join(parts)
L.append('  chip_g gold (' + conn('g') + ');')
L.append('  chip dut_new (' + conn('n') + ');')
L.append('''  integer i, errs, seedv, j, k, nw, rd, fixed, cov_sm, cov_nz, cov_wr;
  initial begin cov_sm = 0; cov_nz = 0; cov_wr = 0; end
  reg [15:0] addr; reg [1:0] sel; reg [31:0] r;
  task spi_bit(input b); begin
    ui_in[6] = b; ui_in[5] = 0; repeat (4) @(posedge clock);
    ui_in[5] = 1; repeat (4) @(posedge clock);
  end endtask
  task spi_frame; begin
    ui_in[7] = 0; repeat (2) @(posedge clock);
    r = $random(seedv); rd = r[0]; fixed = r[1];
    for (j = 7; j >= 0; j = j - 1) spi_bit(j == 7 ? rd : (j == 6 ? fixed : $random(seedv)));
    r = $random(seedv); sel = r[1:0];
    r = $random(seedv);
    if (sel == 0) addr = 16'h0200 | (r[15:0] & 16'h00FC);
    else if (sel == 1) addr = r[15:0] & 16'h00FC;
    else if (sel == 2) addr = 16'h0100 | (r[15:0] & 16'h00FC);
    else addr = r[15:0] & 16'hFFFC;
    for (j = 15; j >= 0; j = j - 1) spi_bit(addr[j]);
    nw = 1 + ($random(seedv) & 1);
    for (k = 0; k < 24 + 32 * nw; k = k + 1) begin
      if (k < 24) spi_bit(0 ? 0 : $random(seedv)); else spi_bit($random(seedv));
    end
    ui_in[7] = 1; repeat (3) @(posedge clock);
  end endtask
  initial begin
    seedv = %d; errs = 0; ui_in = 0; uio_in = 0; rst_n = 0;
    ui_in[7] = 1;
    repeat (4) @(posedge clock); rst_n = 1;
    for (i = 0; i < %d; i = i + 1) begin
      if (i %% 1500 == 0) rst_n = 0; else if (i %% 1500 == 2) rst_n = 1;
      if ($random(seedv) %% 4 == 0) uio_in = $random(seedv);
      if (!ui_in[7]) ; 
      spi_frame;
    end
    $display("frames done, mismatches %%0d, SM-window reads %%0d (nonzero %%0d), SM-window writes %%0d", errs, cov_sm, cov_nz, cov_wr);
    $finish;
  end
  always @(negedge clock) begin''' % (seed, cycles))
for n, w in outs:
    L.append(f'    if (g_{n} !== n_{n}) begin errs = errs + 1; if (errs < 10) $display("MISMATCH t=%0t {n}: gold=%h new=%h", $time, g_{n}, n_{n}); end')
L.append('    if (n_dbg_bus_read && n_dbg_bus_addr[15:10] == 0 && n_dbg_bus_addr[9] == 1 && n_dbg_bus_addr[8] == 0) begin cov_sm = cov_sm + 1; if (n_dbg_bus_rdata != 0) cov_nz = cov_nz + 1; end')
L.append('    if (n_dbg_bus_write && n_dbg_bus_addr[15:10] == 0 && n_dbg_bus_addr[9] == 1 && n_dbg_bus_addr[8] == 0) cov_wr = cov_wr + 1;')
L.append('  end')
L.append('endmodule')
open(out, 'w').write('\n'.join(L) + '\n')
