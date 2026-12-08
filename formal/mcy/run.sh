#!/bin/bash
# Mutation run (docs/protocols.md section 6, item 3) on the shipped chip: 3 SMs, 32 words.
#
#   formal/mcy/run.sh [MUTANTS] [JOBS]      MUTANTS defaults to 300 (config.mcy `size`), JOBS to nproc
#
# Steps: build the OCaml tools; write the chip netlist (gen_chip, debug ports, 3 SMs, 32 words);
# write the Verilator driver and build the unmutated model; write the lockstep case files;
# check both benches on the unmutated chip (33 cocotb tests pass, every case passes in lockstep);
# run mcy in build/project; summarise into build/summary.txt.
# Results and the survivor list are in REPORT.md, written from build/summary.txt.
#
# Needs the toolchain of the lane: opam switch polyglot, OSS CAD Suite (mcy, yosys, verilator),
# polyglot-bin (iverilog, vvp) and the cocotb venv. No sudo.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
mutants=${1:-300}
jobs=${2:-$(nproc)}
build="$here/build"
OPAM_EXEC="$HOME/.local/bin/opam exec --switch=polyglot --"
export PATH="$HOME/.local/oss-cad-suite/bin:$PATH"

cd "$repo"
$OPAM_EXEC dune build --root . --display=quiet ./formal/mcy/gen_chip.exe ./formal/mcy/vlock.exe
gen=$repo/_build/default/formal/mcy/gen_chip.exe
export POLY_VLOCK=$repo/_build/default/formal/mcy/vlock.exe

mkdir -p "$build"
"$gen" --num-sms 3 --imem-depth 32 > "$build/chip_3_32.v"
python3 "$here/vdut_main.py" "$build/chip_3_32.v" "$build/vdut_main.cpp"

# The unmutated Verilator model: the reference for the lockstep bench.
if [ ! -x "$build/ref/obj/vdut" ]; then
  rm -rf "$build/ref" && mkdir -p "$build/ref"
  (cd "$build/ref" && verilator --cc --exe --build -O1 -Wno-fatal -Wno-lint -Wno-style -j 0 \
     --top-module chip -Mdir obj "$build/chip_3_32.v" "$build/vdut_main.cpp" -o vdut \
     > verilator.log 2>&1)
fi

# Lockstep case files: chip cases of the random generator (chip_cli gen), 3 SMs, 32 words.
mkdir -p "$build/cases"
for s in 1 2 3 4; do
  [ -f "$build/cases/s$s.json" ] || "$repo/_build/default/hw/test/chiplock/chip_cli.exe" gen \
    --seed "$s" --sms 3 --imem-depth 32 --out "$build/cases/s$s.json" > /dev/null
done

# The unmutated chip must pass both benches before a mutant result means anything.
ref_ls=PASS
for c in "$build"/cases/*.json; do
  "$POLY_VLOCK" "$c" "$build/ref/obj/vdut" > "$build/ref/vlock_$(basename "$c" .json).txt" || ref_ls=FAIL
done
echo "reference lockstep on $(ls "$build"/cases/*.json | wc -l) cases: $ref_ls"
[ "$ref_ls" = PASS ] || { echo "reference lockstep failed"; exit 1; }

# The unmutated chip behind the shipped pins, through the cocotb bench's own steps (no mutant).
ref_co=$build/ref/cocotb
rm -rf "$ref_co" && mkdir -p "$ref_co/src" "$ref_co/test"
cp "$repo/src/project.v" "$ref_co/src/"
cat "$here/wrap_polyglot.v" "$build/chip_3_32.v" > "$ref_co/src/polyglot.v"
cp -r "$repo/test/." "$ref_co/test/"
(cd "$ref_co/test" && env PATH="$HOME/.local/venvs/cocotb/bin:$HOME/.local/polyglot-bin:/usr/local/bin:/usr/bin:/bin" \
   LD_PRELOAD=/lib/x86_64-linux-gnu/libexpat.so.1 timeout 900 make SRC_DIR="$ref_co/src" > make.log 2>&1) || true
n=$(grep -c '<testcase' "$ref_co/test/results.xml" 2>/dev/null || echo 0)
if [ "$n" = 33 ] && (cd "$ref_co/test" && "$HOME/.local/venvs/cocotb/bin/python" -m cocotb_tools.check_results results.xml > /dev/null 2>&1); then
  echo "reference cocotb: 33 of 33 pass"
else
  echo "reference cocotb failed ($n tests run), see $ref_co/test/make.log"; exit 1
fi

project=$build/project
rm -rf "$project" && mkdir -p "$project"
cp "$here/config.mcy" "$here/bench_cocotb.sh" "$here/bench_lockstep.sh" "$here/mutate_one.sh" \
   "$here/wrap_polyglot.v" "$build/chip_3_32.v" "$project/"
sed -i "s/^size [0-9]*/size $mutants/" "$project/config.mcy"

export POLY_REPO=$repo POLY_MCY=$here
cd "$project"
mcy init > mcy_init.log 2>&1
mcy run -j "$jobs" > mcy_run.log 2>&1 || true
mcy list --details -o mutants.txt > mcy_list.log 2>&1
python3 "$here/summarize.py" mutants.txt > "$build/summary.txt"
cat "$build/summary.txt"
