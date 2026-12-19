import sys
ports, out_cpp = sys.argv[1], sys.argv[2]
ins = []
for line in open(ports):
    p = line.split()
    if p and p[0] == 'in':
        ins.append(p[1])
L = []
w = L.append
w('#include "Vpolyglot.h"')
w('#include "verilated.h"')
w('#include "verilated_vcd_c.h"')
w('#include <cstdint>')
w('#include <cstdio>')
w('#include <vector>')
w('int main(int argc, char **argv) {')
w('  VerilatedContext *ctx = new VerilatedContext;')
w('  ctx->commandArgs(argc, argv);')
w('  ctx->traceEverOn(true);')
w('  Vpolyglot *top = new Vpolyglot{ctx};')
w('  VerilatedVcdC *tfp = new VerilatedVcdC;')
w('  top->trace(tfp, 99);')
w('  tfp->open(argv[2]);')
w('  FILE *fi = fopen(argv[1], "rb");')
w('  uint32_t n = 0;')
w('  if (fread(&n, 4, 1, fi) != 1) return 1;')
w('  const int NIN = %d;' % len(ins))
w('  std::vector<uint32_t> in((size_t)n * NIN);')
w('  if (fread(in.data(), 4, (size_t)n * NIN, fi) != (size_t)n * NIN) return 1;')
w('  fclose(fi);')
w('  top->rst_n = 1; top->clk = 0; top->eval(); tfp->dump(ctx->time());')
w('  for (uint32_t c = 0; c < n; c++) {')
w('    const uint32_t *x = &in[(size_t)c * NIN];')
for k, name in enumerate(ins):
    if name == 'rst_n':
        continue
    w('    top->%s = x[%d];' % (name, k))
rk = [k for k, name in enumerate(ins) if name == 'rst_n'][0]
w('    top->rst_n = x[%d];' % rk)
w('    top->clk = 0; top->eval(); tfp->dump(ctx->time()); ctx->timeInc(1);')
w('    top->clk = 1; top->eval(); tfp->dump(ctx->time()); ctx->timeInc(1);')
w('  }')
w('  tfp->close(); top->final(); delete tfp; delete top; delete ctx; return 0;')
w('}')
open(out_cpp, 'w').write('\n'.join(L) + '\n')
print('inputs', ins)
