#!/bin/sh
# Kill-checks for the block 5 LCU proofs (PROPERTIES.md, Block 5 LCU).
#
# Each formal/mutants/lcu__<name>.sed is a one-line sed script on formal/build/lcu.v (the
# generated netlist, `make gen`). It declares the net it changes on line 1 ("# net: NAME").
# This runner checks that the script changes exactly one line, then runs the proof tasks
# listed in TASKS for that mutant, in a copy of the netlist. A mutant is KILLED only when one of
# its tasks ends with "DONE (FAIL" (a counterexample from reset, in a BMC or in the basecase of a
# proof). An induction failure ("DONE (UNKNOWN") is not a kill, and neither is an ERROR (for
# example, contradictory assumptions). SURVIVED otherwise. The unmutated netlist must pass every
# task first (BASELINE, "DONE (PASS"), or the run stops with exit 2.
#
# Needs sby and the solvers on PATH. Run each sby through capped.sh when memory is tight.

set -u

here=$(cd "$(dirname "$0")" && pwd)
cd "$here"

SBY=${SBY:-sby}
OUT="$here/build/lcu_mut"
mkdir -p "$OUT"

# Proof tasks: sby file and task name, pairs "file:task".
BASE_TASKS="lcu_inv.sby:prove lcu_inv.sby:bmc lcu_stuff.sby:prove lcu_loop.sby:man lcu_loop.sby:nrzi lcu_crc_check.sby:crc5 lcu_crc_check.sby:crc16 lcu_rxerr.sby:bmc lcu_rxlong.sby:bmc lcu_feed.sby:tx lcu_feed.sby:rx lcu_stuff.sby:bmc lcu_idle.sby:bmc"

tasks_for() {
  case "$1" in
    stuff_due_inverted|stuff_threshold_plus1)  echo "lcu_stuff.sby:bmc lcu_stuff.sby:prove lcu_inv.sby:prove" ;;
    staging_limit_33)                          echo "lcu_rxlong.sby:bmc lcu_inv.sby:bmc" ;;
    nrzi_polarity)                             echo "lcu_loop.sby:nrzi" ;;
    manch_accept_never_timed)                  echo "lcu_loop.sby:man" ;;
    crc_form_select|crc_bit0_cleared)          echo "lcu_crc_check.sby:crc5 lcu_crc_check.sby:crc16" ;;
    rx_stuff_error_never)                      echo "lcu_rxerr.sby:bmc" ;;
    clr_rxprev|clr_cfg|clr_crc_zero)           echo "lcu_inv.sby:bmc" ;;
    idle_nosat|ovf_no_err|ovf_crc_skipped)     echo "lcu_rxlong.sby:bmc" ;;
    idle_edge_noreset)                         echo "lcu_idle.sby:bmc" ;;
    crc_incl_stuff|crc_manch_first|crc_ignores_stall) echo "lcu_feed.sby:tx" ;;
    rxcrc_stuffbit)                            echo "lcu_feed.sby:rx" ;;
    *)                                         echo "lcu_inv.sby:bmc lcu_inv.sby:prove" ;;
  esac
}

# run_one DIR FILE TASK: runs one task in DIR (a copy with build/lcu.v). Prints "ok", "kill" or "error".
run_one() {
  d=$1; f=$2; t=$3
  log="$d/$t.log"
  (cd "$d" && rm -rf "out_$t" && "$SBY" -f "$f" "$t" -d "out_$t" >"$log" 2>&1) || true
  if grep -q "DONE (FAIL" "$d/out_$t/logfile.txt" 2>/dev/null; then
    echo kill
  elif grep -q "DONE (PASS" "$d/out_$t/logfile.txt" 2>/dev/null; then
    echo ok
  else
    echo error
  fi
}

# Prepare the copies of the harness files for one mutant directory.
prep_dir() {
  d=$1; netlist=$2
  mkdir -p "$d/build"
  cp lcu_inv.sby lcu_inv_harness.v lcu_stuff.sby lcu_stuff_harness.v lcu_loop.sby lcu_loop_harness.v \
     lcu_crc_check.sby lcu_crc_check.v lcu_rxerr.sby lcu_rxerr_harness.v \
     lcu_rxlong.sby lcu_rxlong_harness.v lcu_feed.sby lcu_feed_harness.v \
     lcu_idle.sby lcu_idle_harness.v "$d/"
  cp "$netlist" "$d/build/lcu.v"
}

# Baseline: the unmutated netlist must pass.
prep_dir "$OUT/base" build/lcu.v
bad=0
for ft in $BASE_TASKS; do
  f=${ft%%:*}; t=${ft##*:}
  r=$(run_one "$OUT/base" "$f" "$t")
  echo "BASELINE $f $t: $r"
  [ "$r" = ok ] || bad=1
done
if [ "$bad" -ne 0 ]; then
  echo "BASELINE FAILED: a task does not pass on the unmutated netlist" >&2
  exit 2
fi

killed=0
survived=0
for sedf in mutants/lcu__*.sed; do
  name=$(basename "$sedf" .sed)
  short=${name#lcu__}
  net=$(sed -n '1s/^# net: *//p' "$sedf" | tr -d ' \t')
  d="$OUT/$short"
  mkdir -p "$d"
  sed -f "$sedf" build/lcu.v > "$d/lcu_mut.v"
  changed=$(diff build/lcu.v "$d/lcu_mut.v" | grep -c '^[<>]')
  if [ "$changed" -ne 2 ]; then
    echo "BAD MUTANT $short: changes $((changed / 2)) lines (need 1), net $net" >&2
    exit 2
  fi
  prep_dir "$d" "$d/lcu_mut.v"
  result=survived
  which_task=""
  for ft in $(tasks_for "$short"); do
    f=${ft%%:*}; t=${ft##*:}
    r=$(run_one "$d" "$f" "$t")
    if [ "$r" = kill ]; then
      result=killed
      which_task=$ft
      break
    fi
  done
  if [ "$result" = killed ]; then
    killed=$((killed + 1))
    echo "KILLED   $short (net $net) by $which_task"
  else
    survived=$((survived + 1))
    echo "SURVIVED $short (net $net)"
  fi
done
echo "killed $killed, survived $survived"
[ "$survived" -eq 0 ] || exit 1
exit 0
