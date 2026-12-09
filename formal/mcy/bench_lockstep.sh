#!/bin/bash
# mcy test "lockstep": the Verilator model of each mutant against the pgsim chip model, on the
# case files of run.sh (vlock.ml). Writes "IDX PASS|FAIL|ABORT|ERROR" to output.txt.
#
#   PASS   every case run within the budget matched the model.
#   FAIL   an observed output difference (vlock rc 1), or a hang (a timeout). This is a strict kill.
#   ABORT  the mutant's Verilator model aborted: an assertion such as a violated synthesis
#          parallel_case fired ("%Error" from Verilator). Not an output difference, so it is
#          reported separately from FAIL.
#   ERROR  a bench problem (mutate or Verilator build failed, or an unexplained vlock exit).
#
# Budget: the cases run in order and the mutant stops at its first difference. No case starts
# after LOCKSTEP_BUDGET seconds (default 600). Each mutant's case count and time go to
# build/lockstep_cases.log, so a PASS that ran fewer cases than available is visible.
# Needs POLY_REPO, POLY_MCY and POLY_VLOCK from run.sh.
exec 2>&1
export PATH=$HOME/.local/oss-cad-suite/bin:/usr/bin:/bin
budget=${LOCKSTEP_BUDGET:-600}
here=$(pwd)
mkdir -p "$POLY_MCY/build"
log=$POLY_MCY/build/lockstep_cases.log
total=$(ls "$POLY_MCY"/build/cases/*.json | wc -l)
while read -r idx mut; do
  args=${mut#mutate }
  job=$here/job_$idx
  rm -rf "$job"
  mkdir -p "$job"
  if ! bash "$POLY_MCY/mutate_one.sh" "$idx" "$args" "$job"; then
    echo "$idx ERROR" >> output.txt
    continue
  fi
  if ! verilator --cc --exe --build -O1 -Wno-fatal -Wno-lint -Wno-style -j 2 \
       --top-module chip -Mdir "$job/obj" "$job/mutated.v" "$POLY_MCY/build/vdut_main.cpp" \
       -o vdut > "$job/verilator.log" 2>&1 || [ ! -x "$job/obj/vdut" ]; then
    echo "$idx ERROR" >> output.txt
    continue
  fi
  start=$(date +%s)
  verdict=PASS
  ran=0
  # Startup: a DUT that dies before its PORTS header is an abort (or a hang, or another crash).
  timeout 20 "$job/obj/vdut" < /dev/null > "$job/probe.out" 2>&1
  prc=$?
  if ! grep -q '^PORTS ' "$job/probe.out"; then
    if grep -q '%Error' "$job/probe.out"; then
      verdict=ABORT
    elif [ $prc -eq 124 ]; then
      verdict=FAIL
    else
      verdict=ERROR
    fi
    head -c 2000 "$job/probe.out" > "$job/first_mismatch.txt"
  else
    for c in "$POLY_MCY"/build/cases/*.json; do
      elapsed=$(( $(date +%s) - start ))
      if [ "$elapsed" -ge "$budget" ]; then break; fi
      timeout 300 "$POLY_VLOCK" "$c" "$job/obj/vdut" > "$job/vlock.out" 2>&1
      rc=$?
      ran=$((ran + 1))
      if [ $rc -eq 0 ]; then
        continue
      elif [ $rc -eq 1 ]; then
        verdict=FAIL
        cp "$job/vlock.out" "$job/first_mismatch.txt"
      elif [ $rc -eq 124 ]; then
        verdict=FAIL
        echo "TIMEOUT on $(basename "$c")" > "$job/first_mismatch.txt"
      elif grep -q '%Error' "$job/vlock.out"; then
        verdict=ABORT
        cp "$job/vlock.out" "$job/first_mismatch.txt"
      else
        verdict=ERROR
      fi
      break
    done
  fi
  secs=$(( $(date +%s) - start ))
  echo "$idx $verdict" >> output.txt
  echo "$idx $verdict cases_run=$ran of=$total seconds=$secs" >> "$log"
  # Keep only the netlist and the first mismatch of a mutant; drop the build.
  rm -rf "$job/obj" "$job/mutate.log"
done < input.txt
exit 0
