#!/bin/bash
# mutate_one.sh IDX ARGS JOBDIR
#
# Writes JOBDIR/mutated.v: the chip netlist (the chip netlist of the mcy database) with the single mutation ARGS
# applied, where ARGS is one mcy mutation line without its leading word "mutate" (the form
# mcy writes into input.txt). The design is the one mcy's [script] stored in the database.
# Run from the mcy test directory (mcy's tasks/<id>/), where ../../database is the database.
set -eu
idx=$1
args=$2
job=$3
mkdir -p "$job"
{
  echo "read_rtlil ../../database/design.il"
  echo "mutate $args"
  echo "write_verilog -noattr $job/mutated.v"
} > "$job/mutate.ys"
"${YOSYS:-yosys}" -q -l "$job/mutate.log" "$job/mutate.ys" > /dev/null 2>&1
if [ ! -s "$job/mutated.v" ]; then
  echo "mutant $idx: yosys wrote no netlist, see $job/mutate.log" >&2
  exit 1
fi
