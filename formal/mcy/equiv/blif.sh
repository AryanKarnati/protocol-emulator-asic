#!/bin/bash
# blif.sh NETLIST TOP OUT [w]
# Reduces a Verilog netlist to a BLIF for ABC's dsec: read, hierarchy, proc, flatten, async2sync
# (flops become combinational with the reset as an input; initial state is not modelled),
# synth, dflegalize to plain DFFs, techmap, abc -g AND, write_blif.
# With "w", the top is chipw (wrapw.v: the shipped pins only, no debug ports).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
export PATH=$HOME/.local/oss-cad-suite/bin:$PATH
if [ "${4:-}" = w ]; then extra="read_verilog $here/wrapw.v"; top=chipw; else extra=""; top=chip; fi
yosys -q -p "read_verilog -sv $1; $extra; hierarchy -top $top; proc; flatten; async2sync; synth -top $top; dfflegalize -cell \$_DFF_P_ 0; techmap; abc -g AND; write_blif $3" >/dev/null 2>&1
