#!/bin/sh
# Block 5 LCU proofs, run as parallel jobs (JOBS, default 4), each task in its own directory.
#
#   full  the properties on build/lcu.v (the full LCU, `make gen`): every LCU task in CI.
#   cut   the properties on build/lcu_cut.v (the shipped netlist: gen_verilog --lcu-period-bits 16
#         --no-manch-rx lcu, cuts 1 and 2 of lcu.md section 9, ruling 19): every property that does
#         not need the Manchester receiver (S2 Manchester and S3b are not on this netlist).
#
# Each task must end with "DONE (PASS"; any other result makes the script exit 1. The results are
# in build/lcu_prove/<set>/results.txt and the logs in build/lcu_prove/<set>/<task>/.
#
# usage: run_lcu_prove.sh full | cut
# Environment: JOBS (default 4); SBY (the sby command, default sby; a wrapper that caps memory may
# be given as a single program path).

set -u

here=$(cd "$(dirname "$0")" && pwd)
cd "$here"

SBY=${SBY:-sby}
JOBS=${JOBS:-4}

TASKS_FULL="lcu_inv.sby:prove lcu_inv.sby:cover lcu_inv.sby:bmc
lcu_rxlong.sby:bmc lcu_rxlong.sby:cover
lcu_idle.sby:bmc lcu_idle.sby:cover
lcu_stuff.sby:bmc lcu_stuff.sby:prove lcu_stuff.sby:cover
lcu_loop.sby:nrzi lcu_loop.sby:nrz5 lcu_loop.sby:man lcu_loop.sby:cover_nrzi lcu_loop.sby:cover_nrz5 lcu_loop.sby:cover_man
lcu_feed.sby:tx lcu_feed.sby:rx lcu_feed.sby:cover_tx lcu_feed.sby:cover_rx
lcu_crcstep.sby:prove lcu_crcstep.sby:rx lcu_crcstep.sby:cover_tx lcu_crcstep.sby:cover_rx
lcu_crc_check.sby:crc5 lcu_crc_check.sby:crc16 lcu_crc_check.sby:crc32 lcu_crc_check.sby:crc15 lcu_crc_check.sby:crc7 lcu_crc_check.sby:cover
lcu_rxerr.sby:bmc lcu_rxerr.sby:cover"

TASKS_CUT="lcu_inv.sby:prove lcu_inv.sby:bmc lcu_inv.sby:cover
lcu_stuff.sby:prove lcu_stuff.sby:bmc lcu_stuff.sby:cover
lcu_crcstep.sby:prove lcu_crcstep.sby:rx lcu_crcstep.sby:cover_tx lcu_crcstep.sby:cover_rx
lcu_crc_check.sby:crc5 lcu_crc_check.sby:crc16 lcu_crc_check.sby:crc32 lcu_crc_check.sby:crc15 lcu_crc_check.sby:crc7 lcu_crc_check.sby:cover
lcu_feed.sby:tx lcu_feed.sby:rx lcu_feed.sby:cover_tx lcu_feed.sby:cover_rx
lcu_rxlong.sby:bmc lcu_rxlong.sby:cover
lcu_idle.sby:bmc lcu_idle.sby:cover
lcu_rxerr.sby:bmc lcu_rxerr.sby:cover
lcu_loop.sby:nrzi lcu_loop.sby:nrz5 lcu_loop.sby:cover_nrzi lcu_loop.sby:cover_nrz5
lcu_cut.sby:cut1 lcu_cut.sby:cut1p lcu_cut.sby:cut2 lcu_cut.sby:cover_cut2"

# One job: prepare build/lcu_prove/<set>/<tag> with the set's netlist as build/lcu.v, run one task.
job() {
  set_name=$1; ft=$2
  f=${ft%%:*}; t=${ft##*:}
  if [ "$set_name" = cut ]; then net=build/lcu_cut.v; else net=build/lcu.v; fi
  tag=$(echo "$ft" | tr ':' '_')
  d="$here/build/lcu_prove/$set_name/$tag"
  mkdir -p "$d/build"
  cp "$here"/lcu_*.sby "$here"/lcu_*.v "$d/"
  cp "$here/$net" "$d/build/lcu.v"
  (cd "$d" && rm -rf "out_$t" && "$SBY" -f "$f" "$t" -d "out_$t" >"$t.log" 2>&1) || true
  if grep -q "DONE (PASS" "$d/out_$t/logfile.txt" 2>/dev/null; then
    echo "PASS $set_name $ft"
  else
    echo "NOT PASS $set_name $ft"
  fi
}

if [ "${1:-}" = "--job" ]; then
  shift
  job "$1" "$2"
  exit 0
fi

SET=${1:-}
case "$SET" in
  full) TASKS=$TASKS_FULL; NET=build/lcu.v ;;
  cut)  TASKS=$TASKS_CUT;  NET=build/lcu_cut.v ;;
  *) echo "usage: run_lcu_prove.sh full | cut" >&2; exit 2 ;;
esac
[ -f "$NET" ] || { echo "missing $NET (run make gen)" >&2; exit 2; }

OUT="$here/build/lcu_prove/$SET"
rm -rf "$OUT"
mkdir -p "$OUT"
expect=$(echo "$TASKS" | tr ' ' '\n' | grep -c .)
echo "$TASKS" | tr ' ' '\n' | grep -v '^$' | xargs -P "$JOBS" -L 1 sh "$here/run_lcu_prove.sh" --job "$SET" > "$OUT/results.txt"
xs=$?
cat "$OUT/results.txt"
n=$(grep -c "^PASS" "$OUT/results.txt")
bad=$(grep -c "^NOT PASS" "$OUT/results.txt")
echo "$SET netlist: $n PASS, $bad not PASS, of $expect tasks (xargs status $xs)"
# Fail unless every task reported PASS and xargs itself succeeded: a job whose shell was killed
# prints no line, so the count of PASS lines is the test, not the absence of NOT PASS lines.
[ "$xs" -eq 0 ] || { echo "xargs failed (status $xs)" >&2; exit 1; }
[ "$n" -eq "$expect" ] || { echo "only $n of $expect tasks reported PASS" >&2; exit 1; }
[ "$bad" -eq 0 ] || exit 1
exit 0
