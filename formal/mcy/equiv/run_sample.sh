#!/bin/bash
# run_sample.sh [N] [SEED] [DSEC_LIMIT]
#
# Equivalence triage of a stratified random sample of the survivors of the 3 SMs / 64 words mcy
# run (formal/mcy/build). Steps:
#   1. sample.py picks N survivors from build/summary.txt with random.Random(SEED), stratified by
#      module; the ids are written to WORK/ids.txt.
#   2. make_ref.sh builds the reference BLIFs from build/chip_3_64.v (WORK/ref).
#   3. For each id, mutate_one.sh regenerates the mutant netlist from the mcy database
#      (build/project/database; the id is the line number in its mutations.txt).
#   4. dsec_one.sh runs the ABC sequential equivalence check, 4 mutants in parallel, all
#      under an overall cap of CAP seconds (default 10800).
# Results: WORK/results.txt, one "ID FULL=... PINS=..." line per finished sample id. Ids not
# finished when the cap is reached are written as "ID NOT_RUN".
set -u
N=${1:-25}
SEED=${2:-20261208}
DSEC_LIMIT=${3:-600}
CAP=${CAP:-10800}
here=$(cd "$(dirname "$0")" && pwd)
mcy=$(cd "$here/.." && pwd)
work=${WORK:-$mcy/build/equiv}
export PATH=$HOME/.local/oss-cad-suite/bin:$PATH
export YOSYS=$HOME/.local/oss-cad-suite/bin/yosys
export DSEC_LIMIT
unset PYTHONHOME PYTHONPATH PYTHONEXECUTABLE PYTHONNOUSERSITE
mkdir -p "$work/tasks/s" "$work/mut"
ln -sfn "$mcy/build/project/database" "$work/database"
cd "$work/tasks/s" || exit 1

python3 "$here/sample.py" "$mcy/build/summary.txt" "$N" "$SEED" "$work/ids.txt" || exit 1
"$here/make_ref.sh" "$mcy/build/chip_3_64.v" "$work/ref" > "$work/make_ref.log" 2>&1 || {
  echo "make_ref failed, see $work/make_ref.log"; exit 1; }

db=$mcy/build/project/database/mutations.txt
for id in $(cat "$work/ids.txt"); do
  args=$(sed -n "${id}p" "$db" | sed 's/^mutate //')
  if ! "$mcy/build/project/mutate_one.sh" "$id" "$args" "$work/mut/$id" 2> "$work/mut/$id.err"; then
    echo "$id MUTATE_FAILED" >> "$work/results.txt"
  fi
done

ids_ok=$(for id in $(cat "$work/ids.txt"); do [ -s "$work/mut/$id/mutated.v" ] && echo "$id"; done)
printf '%s\n' $ids_ok > "$work/ids_ok.txt"
timeout "$CAP" bash -c "printf '%s\n' \$(cat '$work/ids_ok.txt') | xargs -P 4 -I{} '$here/dsec_one.sh' {} '$work/mut/{}/mutated.v' '$work/ref' >> '$work/results.txt' 2>> '$work/dsec_err.log'"
echo "cap or completion reached, rc=$?"
for id in $(cat "$work/ids.txt"); do
  grep -q "^$id " "$work/results.txt" 2>/dev/null || echo "$id NOT_RUN" >> "$work/results.txt"
done
echo done
