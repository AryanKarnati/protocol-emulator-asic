#!/bin/sh
# Mutant check for the formal proofs.
#
# Each formal/mutants/<family>__<name>.sed is a one-line sed script that breaks a generated
# netlist in formal/build/. The families and the proof tasks that must catch them:
#   fifo__*             block 1 FIFO: flags (fifo.sby flags_prove) and tracked token
#                       (fifo_ind.sby prove, on the debug netlist)
#   clkdiv__*           block 1 divider: the unbounded R10 proof on its debug netlist
#                       (clkdiv_dbg.sby prove_b1)
#   clkdiv_dbg__*       block 2 divider: the unbounded R10 proof (clkdiv_dbg.sby prove)
#   fifo_join__*        block 2 FIFO join: flags (fifo_join.sby flags_prove) and tracked token
#                       (fifo_join.sby token_kill, boolector, depth 8)
#   hostlink__*         host link: bounded BMC to 72 cycles (hostlink.sby bmc)
#   hostlink_slice__*   host link: the candidate unbounded slices (hostlink_slice_<s>.sby pdr),
#                       run in order until one returns FAIL (slice_candidates below)
#
# A mutant is KILLED when its task reports a failed assertion ("Assert failed" in the log;
# for hostlink_slice, "returned FAIL" in the abc pdr log). A solver or witness error is not a
# kill. A mutant that is not killed is SURVIVED and makes this script exit 1.
#
# A sed script that does not change its source is a BAD mutant. Every selected mutant is
# checked for this, and for a known family, before any solver runs. A bad mutant (the net
# names have changed) makes the script print it to stderr and exit 2. Selecting no mutants
# also exits 2.
#
# ONLY=prefix runs the mutants whose name starts with it. The RETIRED list is printed on every
# run; retired mutants are not run and do not affect the exit status.
#
# Needs sby and the solvers on PATH (SBY overrides the binary). Generate the netlists first
# (make gen).

set -eu

here=$(cd "$(dirname "$0")" && pwd)
cd "$here"

SBY=${SBY:-sby}
killed_n=0
survived_n=0

# Retired mutants, one per line: name | reason. Not run.
retired() {
  cat <<'LIST'
hostlink_deep__write_one_early | same planted bug as hostlink_slice__D1_write_bit54 (write pulse one bit early); the ctrl slice kills it unbounded. Its 184-cycle BMC needed hours (PROPERTIES.md).
hostlink_deep__addr_step8 | the bounded BMC is replaced by the unbounded slices; the bug is kept as hostlink_slice__A4_step8 (address step 8), killed by addr_inc.
LIST
}

# Candidate slices for each host-link slice mutant, run in order until one returns FAIL.
slice_candidates() {
  case "$1" in
    A1_step5)        echo "addr_inc" ;;
    A2_F_ignored)    echo "addr_f1 addr_inc" ;;
    A3_F_bit2)       echo "addr_f1 addr_inc" ;;
    A4_step8)        echo "addr_inc" ;;
    B_end_no_zero)   echo "miso rst" ;;
    C_commit_bit31)  echo "ctrl" ;;
    D1_write_bit54)  echo "ctrl" ;;
    D2_wdata_drop)   echo "data" ;;
    E_shift_in_1)    echo "miso" ;;
    G_wrap_sat)      echo "addr_inc" ;;
    H_miso_early)    echo "l1 l2 miso" ;;
    I_rst_sr)        echo "rst miso" ;;
    *)               echo "" ;;
  esac
}

# The generated netlist each family mutates. Empty for an unknown family.
src_for() {
  case "$1" in
    fifo)                    echo build/fifo_4x32.v ;;
    clkdiv)                  echo build/clkdiv.v ;;
    clkdiv_dbg)              echo build/clkdiv_dbg.v ;;
    fifo_join)               echo build/fifo_join.v ;;
    hostlink|hostlink_slice) echo build/hostlink.v ;;
    *)                       echo "" ;;
  esac
}

selected() {
  case "$1" in
    ${ONLY:-}*) return 0 ;;
    *) return 1 ;;
  esac
}

# Replace the DUT file in a copy of a task file, so the mutant is read instead.
#   mk_sby SRC_SBY DUT_PATTERN DUT_READ_NAME MUTANT_PATH OUT_SBY
mk_sby() {
  sed -e "s#$2#$4#" \
      -e "s#read_verilog -formal $3#read_verilog -formal $(basename "$4")#" \
      "$1" > "$5"
}

run_task() {
  # run_task SBY_FILE TASK DIR NAME
  log_dir="$3/$2"
  rm -rf "$log_dir"
  "$SBY" -f "$1" "$2" -d "$log_dir" >/dev/null 2>&1 || true
  if [ -f "$log_dir/logfile.txt" ] && grep -q "Assert failed" "$log_dir/logfile.txt"; then
    return 0
  fi
  return 1
}

# run_task_clean SBY_FILE TASK DIR NAME: a kill only if the log has a failed assertion and a
# clean engine FAIL ("DONE (FAIL"). Used by the host-link BMC family.
run_task_clean() {
  log_dir="$3/$2"
  rm -rf "$log_dir"
  "$SBY" -f "$1" "$2" -d "$log_dir" >/dev/null 2>&1 || true
  if [ -f "$log_dir/logfile.txt" ] && grep -q "Assert failed" "$log_dir/logfile.txt" \
     && grep -q "DONE (FAIL" "$log_dir/logfile.txt"; then
    return 0
  fi
  return 1
}

# Preflight: every selected mutant needs a known family, its netlist, a candidate list (slices)
# and a sed script that changes the netlist. Nothing runs until all of them pass.
bad=0
n_selected=0
for sedf in mutants/*.sed; do
  name=$(basename "$sedf" .sed)
  selected "$name" || continue
  n_selected=$((n_selected + 1))
  family=${name%%__*}
  src=$(src_for "$family")
  if [ -z "$src" ]; then
    echo "ERROR: unknown mutant family in $name" >&2
    exit 2
  fi
  if [ ! -f "$src" ]; then
    echo "ERROR: $src is missing (run make gen)" >&2
    exit 2
  fi
  if [ "$family" = hostlink_slice ] && [ -z "$(slice_candidates "${name#hostlink_slice__}")" ]; then
    echo "ERROR: no candidate slices for $name (add it to slice_candidates)" >&2
    exit 2
  fi
  if sed -f "$sedf" "$src" | cmp -s - "$src"; then
    echo "BAD MUTANT $name: sed did not change $src" >&2
    bad=1
  fi
done
if [ "$bad" -ne 0 ]; then
  echo "ERROR: bad mutant(s) above: the net names in the netlist have changed. Re-anchor the sed scripts." >&2
  exit 2
fi
if [ "$n_selected" -eq 0 ]; then
  echo "ERROR: no mutants selected (ONLY=${ONLY:-})" >&2
  exit 2
fi

retired | while IFS='|' read -r rname rreason; do
  if selected "$(echo "$rname" | tr -d ' ')"; then
    echo "RETIRED  $(echo "$rname" | tr -d ' '):$rreason"
  fi
done

for sedf in mutants/*.sed; do
  name=$(basename "$sedf" .sed)
  selected "$name" || continue
  family=${name%%__*}
  dir=build/mutants/$name
  rm -rf "$dir"
  mkdir -p "$dir"
  sed -f "$sedf" "$(src_for "$family")" > "$dir/mutant.v"

  killed=""
  case "$family" in
    fifo)
      # Flags on the base netlist; the token property on the debug netlist.
      mk_sby fifo.sby 'build/fifo_4x32.v' fifo_4x32.v "$dir/mutant.v" "$dir/flags.sby"
      if run_task "$dir/flags.sby" flags_prove "$dir" "$name"; then killed=flags_prove; fi
      if [ -z "$killed" ]; then
        python3 tools/add_fifo_debug.py "$dir/mutant.v" "$dir/mutant_dbg.v"
        mk_sby fifo_ind.sby 'build/fifo_4x32_dbg.v' fifo_4x32_dbg.v "$dir/mutant_dbg.v" "$dir/token.sby"
        if run_task "$dir/token.sby" prove "$dir" "$name"; then killed=token; fi
      fi
      ;;
    clkdiv)
      # Block 1 divider: unbounded R10 proof on the debug form of the mutant.
      python3 tools/add_clkdiv_debug.py "$dir/mutant.v" "$dir/mutant_dbg.v"
      mk_sby clkdiv_dbg.sby 'build/clkdiv_dbg_b1.v' clkdiv_dbg_b1.v "$dir/mutant_dbg.v" "$dir/r10.sby"
      if run_task "$dir/r10.sby" prove_b1 "$dir" "$name"; then killed=prove_b1; fi
      ;;
    clkdiv_dbg)
      # Block 2 divider: unbounded R10 proof.
      mk_sby clkdiv_dbg.sby 'build/clkdiv_dbg.v' clkdiv_dbg.v "$dir/mutant.v" "$dir/r10.sby"
      if run_task "$dir/r10.sby" prove "$dir" "$name"; then killed=prove; fi
      ;;
    fifo_join)
      mk_sby fifo_join.sby 'build/fifo_join.v' fifo_join.v "$dir/mutant.v" "$dir/join.sby"
      if run_task "$dir/join.sby" flags_prove "$dir" "$name"; then killed=flags_prove; fi
      # The token kill-check uses a witness-writing engine (boolector) at a small depth.
      if [ -z "$killed" ] && run_task "$dir/join.sby" token_kill "$dir" "$name"; then killed=token_kill; fi
      ;;
    hostlink)
      # A host-link kill needs a clean FAIL: the task log has "DONE (FAIL" and "Assert failed".
      # boolector sometimes ends with "Engine terminated without status" after a real failure
      # (seen on cs_stuck_high), so a boolector ERROR is retried with z3. Only a FAIL counts.
      mk_sby hostlink.sby 'build/hostlink.v' hostlink.v "$dir/mutant.v" "$dir/hostlink.sby"
      if run_task_clean "$dir/hostlink.sby" bmc "$dir" "$name"; then killed=bmc; fi
      if [ -z "$killed" ] && grep -q "terminated without status" "$dir/bmc/logfile.txt" 2>/dev/null; then
        sed 's/smtbmc boolector/smtbmc z3/' "$dir/hostlink.sby" > "$dir/hostlink_z3.sby"
        if run_task_clean "$dir/hostlink_z3.sby" bmc "$dir" "$name"; then killed="bmc-z3"; fi
      fi
      ;;
    hostlink_slice)
      # Unbounded slices (abc pdr). A PDR counterexample has no "Assert failed" line, so the
      # kill is "returned FAIL" in the slice's log. The candidates run in order.
      for slice in $(slice_candidates "${name#hostlink_slice__}"); do
        task_sby="$dir/slice_$slice.sby"
        sed -e "s#build/hostlink.v#$dir/mutant.v#" \
            -e "s#read_verilog -formal hostlink.v#read_verilog -formal mutant.v#" \
            -e "s#^hostlink_pos_slice.v\$#$here/hostlink_pos_slice.v#" \
            "hostlink_slice_$slice.sby" > "$task_sby"
        log_dir="$dir/$slice"
        rm -rf "$log_dir"
        "$SBY" -f "$task_sby" pdr -d "$log_dir" >/dev/null 2>&1 || true
        if [ -f "$log_dir/logfile.txt" ] && grep -q "returned FAIL" "$log_dir/logfile.txt"; then
          killed="slice $slice"
          break
        fi
      done
      ;;
  esac

  if [ -n "$killed" ]; then
    echo "KILLED   $name (by $killed)"
    killed_n=$((killed_n + 1))
  else
    echo "SURVIVED $name"
    survived_n=$((survived_n + 1))
  fi
done

echo "mutants: $killed_n killed, $survived_n survived"
if [ "$survived_n" -ne 0 ]; then
  exit 1
fi
exit 0
