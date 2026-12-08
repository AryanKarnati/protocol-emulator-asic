#!/bin/bash
# mcy test "lockstep": the Verilator model of each mutant against the pgsim chip model, on the
# fixed case files of run.sh (vlock.ml). Writes "IDX PASS|FAIL|ERROR" to output.txt. A case
# that times out counts as FAIL (a hang is a visible difference). Needs POLY_REPO, POLY_MCY
# and POLY_VLOCK (the built vlock.exe) in the environment, from run.sh.
exec 2>&1
export PATH=$HOME/.local/oss-cad-suite/bin:/usr/bin:/bin
here=$(pwd)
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
  verdict=PASS
  # A DUT that dies before its PORTS header (for example a Verilator assertion, such as a
  # violated synthesis parallel_case, that aborts at time 0) is a visible difference from the
  # model, not a bench error: count it as FAIL and keep the simulator's message.
  if ! timeout 20 "$job/obj/vdut" < /dev/null > "$job/probe.out" 2>&1 \
       || ! grep -q '^PORTS ' "$job/probe.out"; then
    echo "$idx FAIL" >> output.txt
    head -c 2000 "$job/probe.out" > "$job/first_mismatch.txt"
    rm -rf "$job/obj" "$job/mutate.log"
    continue
  fi
  for c in "$POLY_MCY"/build/cases/*.json; do
    timeout 300 "$POLY_VLOCK" "$c" "$job/obj/vdut" > "$job/vlock.out" 2>&1
    rc=$?
    if [ $rc -eq 0 ]; then
      continue
    elif [ $rc -eq 1 ]; then
      verdict=FAIL
      cp "$job/vlock.out" "$job/first_mismatch.txt"
    elif [ $rc -eq 124 ]; then
      verdict=FAIL
      echo "TIMEOUT on $(basename "$c")" > "$job/first_mismatch.txt"
    elif grep -q '%Error' "$job/vlock.out"; then
      # The DUT aborted mid-run (a Verilator assertion, e.g. a violated synthesis parallel_case):
      # a visible difference from the model, not a bench fault.
      verdict=FAIL
      cp "$job/vlock.out" "$job/first_mismatch.txt"
    else
      verdict=ERROR
    fi
    break
  done
  echo "$idx $verdict" >> output.txt
  # Keep only the netlist and the first mismatch of a mutant; drop the build.
  rm -rf "$job/obj" "$job/mutate.log"
done < input.txt
exit 0
