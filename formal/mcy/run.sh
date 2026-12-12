#!/bin/bash
# Mutation run (docs/protocols.md section 6, item 3) on the shipped chip: 3 SMs, 64 words.
#
#   formal/mcy/run.sh [MUTANTS] [JOBS]
#     MUTANTS defaults to 300 (config.mcy `size`), JOBS to nproc.
#   Environment:
#     SEEDS=48            lockstep case files (chip_cli gen seeds 1..SEEDS)
#     LOCKSTEP_BUDGET=600 seconds of lockstep cases per mutant (bench_lockstep.sh)
#     CONTROL_ONLY=1      stop after the reference checks (both benches on the unmutated chip)
#
# Steps: build the OCaml tools; write the chip netlist (gen_chip, 3 SMs, 64 words, debug ports);
# write the Verilator driver and build the unmutated model; write the lockstep case files;
# check both benches on the unmutated chip (cocotb: every test in test/ not named in
# cocotb_exclude.txt passes; lockstep: every case passes); run mcy in build/project; summarise
# into build/summary.txt.
#
# Needs the toolchain of the lane: opam switch polyglot, OSS CAD Suite (mcy, yosys, verilator),
# polyglot-bin (iverilog, vvp) and the cocotb venv. No sudo.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
mutants=${1:-300}
jobs=${2:-$(nproc)}
seeds=${SEEDS:-48}
budget=${LOCKSTEP_BUDGET:-600}
SMS=3
WORDS=64
build="$here/build"
chip=chip_${SMS}_${WORDS}.v
OPAM_EXEC="$HOME/.local/bin/opam exec --switch=polyglot --"
export PATH="$HOME/.local/oss-cad-suite/bin:$PATH"

cd "$repo"
$OPAM_EXEC dune build --root . --display=quiet ./formal/mcy/gen_chip.exe ./formal/mcy/vlock.exe \
  ./hw/test/chiplock/chip_cli.exe
gen=$repo/_build/default/formal/mcy/gen_chip.exe
export POLY_VLOCK=$repo/_build/default/formal/mcy/vlock.exe
cli=$repo/_build/default/hw/test/chiplock/chip_cli.exe

mkdir -p "$build"
"$gen" --num-sms $SMS --imem-depth $WORDS > "$build/$chip"
python3 "$here/vdut_main.py" "$build/$chip" "$build/vdut_main.cpp"

# The unmutated Verilator model: the reference for the lockstep bench.
rm -rf "$build/ref" && mkdir -p "$build/ref"
(cd "$build/ref" && verilator --cc --exe --build -O1 -Wno-fatal -Wno-lint -Wno-style -j 0 \
   --top-module chip -Mdir obj "$build/$chip" "$build/vdut_main.cpp" -o vdut \
   > verilator.log 2>&1)

# Lockstep case files: random chip cases (chip_cli gen), 3 SMs, 64 words.
rm -rf "$build/cases" && mkdir -p "$build/cases"
for s in $(seq 1 "$seeds"); do
  "$cli" gen --seed "$s" --sms $SMS --imem-depth $WORDS --out "$build/cases/s$s.json" > /dev/null
done

# The unmutated chip must pass the lockstep cases before a mutant result means anything.
ref_ls=PASS
for c in "$build"/cases/*.json; do
  "$POLY_VLOCK" "$c" "$build/ref/obj/vdut" > "$build/ref/vlock_$(basename "$c" .json).txt" || ref_ls=FAIL
done
echo "reference lockstep on $seeds cases: $ref_ls"
[ "$ref_ls" = PASS ] || { echo "reference lockstep failed"; exit 1; }

# The unmutated chip behind the shipped pins, through the cocotb suite (no mutant). SKIP_COCOTB=1
# leaves this out (lockstep-only control and mutant run); the cocotb bench is then not run either.
# Tests named in cocotb_exclude.txt (one name per line, a test that needs another HWCFG or depth) are not run in
# the mutant bench; the control must pass every other test.
if [ "${SKIP_COCOTB:-0}" = 1 ]; then
  echo "cocotb control skipped (SKIP_COCOTB=1)"
else
  ref_co=$build/ref/cocotb
  rm -rf "$ref_co" && mkdir -p "$ref_co/src" "$ref_co/test"
  cp "$repo/src/project.v" "$ref_co/src/"
  cat "$here/wrap_polyglot.v" "$build/$chip" > "$ref_co/src/polyglot.v"
  cp -r "$repo/test/." "$ref_co/test/"
  (cd "$ref_co/test" && env PATH="$HOME/.local/venvs/cocotb/bin:$HOME/.local/polyglot-bin:/usr/local/bin:/usr/bin:/bin" \
     LD_PRELOAD=/lib/x86_64-linux-gnu/libexpat.so.1 timeout 900 make SRC_DIR="$ref_co/src" > make.log 2>&1) || true
  ref_res=$ref_co/test/results.xml
  # The exclusion list: names of test functions (one per line, '#' comments allowed).
  names=$(grep -v '^[[:space:]]*\(#\|$\)' "$here/cocotb_exclude.txt" 2>/dev/null | tr -d ' \t' || true)
  exclude_re=$(echo "$names" | paste -sd'|' -)
  # Every test that ran must pass unless it is excluded. The expected count is all tests minus the
  # excluded ones; a missing results file is a failure.
  verdict=$(python3 "$here/check_cocotb_ref.py" "$ref_res" "$exclude_re" "$build/cocotb_tests.txt" || true)
  echo "$verdict"
  if [ "$(echo "$verdict" | tail -1)" != PASS ]; then
    echo "reference cocotb failed (see $ref_co/test/make.log)"
    exit 1
  fi
  kept_n=$(echo "$verdict" | sed -n 's/^ran [0-9]*, kept \([0-9]*\),.*/\1/p')
  echo "$kept_n" > "$build/cocotb_expected.txt"
fi

project=$build/project
rm -rf "$project" && mkdir -p "$project"
cp -p "$here/config.mcy" "$here/bench_cocotb.sh" "$here/bench_lockstep.sh" "$here/mutate_one.sh" \
   "$here/wrap_polyglot.v" "$build/$chip" "$project/"
sed -i "s/^size [0-9]*/size $mutants/" "$project/config.mcy"

if [ "${CONTROL_ONLY:-0}" = 1 ]; then
  echo "CONTROL_ONLY: reference checks done"
  exit 0
fi

export POLY_REPO=$repo POLY_MCY=$here LOCKSTEP_BUDGET=$budget
cd "$project"
mcy init > mcy_init.log 2>&1
mcy run -j "$jobs" > mcy_run.log 2>&1 || true
mcy list --details -o mutants.txt > mcy_list.log 2>&1
python3 "$here/summarize.py" mutants.txt > "$build/summary.txt"
cat "$build/summary.txt"
