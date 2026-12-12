#!/bin/sh
# Kill-checks for the block 5 LCU proofs (PROPERTIES.md, Block 5 LCU).
#
# Two sets:
#   full  mutants/lcu__*.sed on build/lcu.v (the full LCU, `make gen`);
#   cut   mutants/cut__*.sed on build/lcu_cut.v (the shipped netlist: gen_verilog
#         --lcu-period-bits 16 --no-manch-rx lcu, ruling 19, lcu.md section 9).
# Each script is a one-line sed script on its netlist and declares the net it changes on line 1
# ("# net: NAME"). The runner checks that the script changes exactly one line, then runs the
# tasks listed for that mutant, in a copy of the netlist. Each mutant is one job, and the jobs run
# in parallel (JOBS, default 4); each job's tasks run in order, in its own directory.
#
# A mutant is KILLED only when one of its tasks ends with "DONE (FAIL" (a counterexample from
# reset, in a BMC or in the basecase of a proof). An induction failure ("DONE (UNKNOWN") is not a
# kill, and neither is an ERROR (for example, contradictory assumptions). SURVIVED otherwise. The
# unmutated netlist must pass every base task first (BASELINE, "DONE (PASS"), or the run stops
# with exit 2.
#
# usage: run_lcu_mutants.sh [full | cut]     (default: full)
# Environment: JOBS (parallel jobs, default 4); SBY (the sby command, default sby; a wrapper that
# caps memory may be given as a single program path). Results: build/lcu_mut/<set>/.

set -u

here=$(cd "$(dirname "$0")" && pwd)
cd "$here"

SBY=${SBY:-sby}
JOBS=${JOBS:-4}

# Base tasks (sby file and task, "file:task") that the unmutated netlist must pass.
BASE_FULL="lcu_inv.sby:prove lcu_inv.sby:bmc lcu_stuff.sby:prove lcu_loop.sby:man lcu_loop.sby:nrzi lcu_crc_check.sby:crc5 lcu_crc_check.sby:crc16 lcu_rxerr.sby:bmc lcu_rxlong.sby:bmc lcu_feed.sby:tx lcu_feed.sby:rx lcu_stuff.sby:bmc lcu_idle.sby:bmc"
BASE_CUT="lcu_cut.sby:cut1 lcu_cut.sby:cut1p lcu_cut.sby:cut2"

# Tasks for each full-set mutant (the first task that ends in DONE (FAIL kills it).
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

# Tasks for each cut-set mutant.
cut_tasks_for() {
  case "$1" in
    cut1_mask)            echo "lcu_cut.sby:cut1" ;;
    rxcode2_as_nrzi)      echo "lcu_cut.sby:cut2" ;;
    cut2_manch_inv_leak)  echo "lcu_cut.sby:cut2" ;;
    cut1_p_bit16_lost)    echo "lcu_cut.sby:cut1p" ;;
    *)                    echo "lcu_cut.sby:cut1 lcu_cut.sby:cut2" ;;
  esac
}

# run_one DIR FILE TASK: runs one task in DIR (which holds build/lcu.v). Prints "ok", "kill" or "error".
run_one() {
  d=$1; f=$2; t=$3
  (cd "$d" && rm -rf "out_$t" && "$SBY" -f "$f" "$t" -d "out_$t" >"$t.log" 2>&1) || true
  if grep -q "DONE (FAIL" "$d/out_$t/logfile.txt" 2>/dev/null; then
    echo kill
  elif grep -q "DONE (PASS" "$d/out_$t/logfile.txt" 2>/dev/null; then
    echo ok
  else
    echo error
  fi
}

# prep_dir DIR NETLIST: the .sby and .v inputs of the LCU proofs, and the netlist as build/lcu.v.
prep_dir() {
  d=$1; netlist=$2
  mkdir -p "$d/build"
  cp "$here"/lcu_*.sby "$here"/lcu_*.v "$d/"
  cp "$netlist" "$d/build/lcu.v"
}

# One job. Kinds: base FILE:TASK (the unmutated netlist), mut SEDFILE (one mutant).
job() {
  set_name=$1; kind=$2; arg=$3
  if [ "$set_name" = cut ]; then net=build/lcu_cut.v; else net=build/lcu.v; fi
  out="$here/build/lcu_mut/$set_name"
  mkdir -p "$out/results"
  case "$kind" in
    base)
      f=${arg%%:*}; t=${arg##*:}
      tag=$(echo "$arg" | tr ':' '_')
      d="$out/base_$tag"
      prep_dir "$d" "$net"
      r=$(run_one "$d" "$f" "$t")
      echo "$arg $r" > "$out/results/base_$tag.res"
      echo "BASELINE $f $t: $r"
      ;;
    mut)
      sedf=$arg
      short=$(basename "$sedf" .sed)
      short=${short#lcu__}
      short=${short#cut__}
      net_name=$(sed -n '1s/^# net: *//p' "$sedf" | tr -d ' \t')
      d="$out/$short"
      prep_dir "$d" "$net"
      sed -f "$sedf" "$net" > "$d/build/lcu.v"
      changed=$(diff "$net" "$d/build/lcu.v" | grep -c '^[<>]')
      if [ "$changed" -ne 2 ]; then
        echo "BAD $short changes $((changed / 2)) lines (need 1), net $net_name" > "$out/results/mut_$short.res"
        exit 0
      fi
      if [ "$set_name" = cut ]; then tasks=$(cut_tasks_for "$short"); else tasks=$(tasks_for "$short"); fi
      result="SURVIVED"
      for ft in $tasks; do
        f=${ft%%:*}; t=${ft##*:}
        r=$(run_one "$d" "$f" "$t")
        if [ "$r" = kill ]; then
          result="KILLED $ft"
          break
        fi
      done
      echo "$result $net_name" > "$out/results/mut_$short.res"
      ;;
  esac
}

if [ "${1:-}" = "--job" ]; then
  shift
  job "$@"
  exit 0
fi

SET=${1:-full}
case "$SET" in
  full) BASE=$BASE_FULL; SEDGLOB="mutants/lcu__*.sed"; NET=build/lcu.v ;;
  cut)  BASE=$BASE_CUT;  SEDGLOB="mutants/cut__*.sed"; NET=build/lcu_cut.v ;;
  *) echo "usage: run_lcu_mutants.sh [full | cut]" >&2; exit 2 ;;
esac
[ -f "$NET" ] || { echo "missing $NET (run make gen, or gen_verilog for the cut netlist)" >&2; exit 2; }

OUT="$here/build/lcu_mut/$SET"
rm -rf "$OUT"
mkdir -p "$OUT/results"

# Stage 1: the unmutated netlist must pass every base task.
for ft in $BASE; do echo "base $ft"; done | xargs -P "$JOBS" -L 1 sh "$here/run_lcu_mutants.sh" --job "$SET"
xs=$?
[ "$xs" -eq 0 ] || { echo "xargs failed in the baseline stage (status $xs)" >&2; exit 2; }
bad=0
for ft in $BASE; do
  tag=$(echo "$ft" | tr ':' '_')
  r=$(cut -d' ' -f2 "$OUT/results/base_$tag.res" 2>/dev/null)
  [ "$r" = ok ] || { echo "BASELINE FAILED: $ft is ${r:-no result}" >&2; bad=1; }
done
if [ "$bad" -ne 0 ]; then exit 2; fi

# Stage 2: the mutants, one job each. Every mutant must produce a result file.
expect=$(ls $SEDGLOB | grep -c .)
for sedf in $(ls $SEDGLOB); do echo "mut $sedf"; done | xargs -P "$JOBS" -L 1 sh "$here/run_lcu_mutants.sh" --job "$SET"
xs=$?
[ "$xs" -eq 0 ] || { echo "xargs failed in the mutant stage (status $xs)" >&2; exit 2; }
got=$(ls "$OUT/results"/mut_*.res 2>/dev/null | grep -c .)
[ "$got" -eq "$expect" ] || { echo "only $got of $expect mutants produced a result" >&2; exit 2; }

killed=0
survived=0
bad=0
for sedf in $(ls $SEDGLOB); do
  short=$(basename "$sedf" .sed)
  short=${short#lcu__}
  short=${short#cut__}
  res=$(cat "$OUT/results/mut_$short.res" 2>/dev/null)
  case "$res" in
    KILLED*)   killed=$((killed + 1)); echo "$short: $res" ;;
    SURVIVED*) survived=$((survived + 1)); echo "SURVIVED $short ($res)" ;;
    *)         bad=$((bad + 1)); echo "BAD $short: ${res:-no result}" >&2 ;;
  esac
done
echo "killed $killed, survived $survived, of $expect mutants"
[ "$bad" -eq 0 ] || exit 2
[ "$survived" -eq 0 ] || exit 1
[ "$killed" -eq "$expect" ] || exit 1
exit 0
