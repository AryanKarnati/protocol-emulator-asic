#!/bin/bash
# mcy test "cocotb": the cocotb suite in test/ (RTL mode, unchanged) on each mutant of the batch.
# The mutant replaces the chip netlist behind the shipped top's pins (wrap_polyglot.v). Writes
# "IDX PASS|FAIL|ERROR" to output.txt. FAIL includes a hang killed by the 900 s limit.
# Note: the 3/64 mutant numbers (215 of 299 strict kills) were measured with 26 cocotb tests (the
# depth-32 tests excluded). With the full suite (67 testcases in the 2026-12-09 control, no
# exclusions), cocotb-only kills may rise slightly.
# Needs POLY_REPO (the worktree) and POLY_MCY (formal/mcy) in the environment, from run.sh.
exec 2>&1
export YOSYS=$HOME/.local/oss-cad-suite/bin/yosys
export PATH=$HOME/.local/venvs/cocotb/bin:$HOME/.local/polyglot-bin:/usr/local/bin:/usr/bin:/bin
# The OSS CAD Suite's vvp loads its own libexpat, which breaks cocotb's embedded libpython on
# this machine. Preloading the system copy avoids it (the test suite itself is not changed).
export LD_PRELOAD=/lib/x86_64-linux-gnu/libexpat.so.1
# mcy runs under the OSS CAD Suite, which exports its own Python settings (PYTHONHOME,
# PYTHONEXECUTABLE, PYTHONNOUSERSITE). Inherited, they break the cocotb venv's python3 (wrong stdlib,
# or cocotb_tools missing), so every job became an ERROR. Clear them for the venv used here.
unset PYTHONHOME PYTHONPATH PYTHONEXECUTABLE PYTHONNOUSERSITE
# The tests run and their expected count come from run.sh's reference check (excluded tests are
# the ones named in cocotb_exclude.txt; they need another HWCFG or depth).
expected=$(cat "$POLY_MCY/build/cocotb_expected.txt")
# The kept test names, comma-separated (COCOTB_TESTCASE on make's command line; a regex filter
# with parentheses would break the shell line cocotb builds).
tests=$(cat "$POLY_MCY/build/cocotb_tests.txt")
here=$(pwd)
while read -r idx mut; do
  args=${mut#mutate }
  job=$here/job_$idx
  rm -rf "$job"
  mkdir -p "$job/src" "$job/test"
  if ! bash "$POLY_MCY/mutate_one.sh" "$idx" "$args" "$job"; then
    echo "$idx ERROR" >> output.txt
    mkdir -p "$POLY_MCY/build/errors"; cp "$job/mutate.log" "$POLY_MCY/build/errors/cocotb_mutate_$idx.log" 2>/dev/null
    continue
  fi
  cp "$POLY_REPO/src/project.v" "$job/src/"
  cat "$POLY_MCY/wrap_polyglot.v" "$job/mutated.v" > "$job/src/polyglot.v"
  cp -r "$POLY_REPO/test/." "$job/test/"
  cp -r "$POLY_REPO/programs" "$job/programs"
  rm -rf "$job/test/sim_build" "$job/test/results.xml"
  (cd "$job/test" && timeout 900 make SRC_DIR="$job/src" COCOTB_TEST_MODULES="$COCOTB_MODULES" COCOTB_TESTCASE="$tests" > make.log 2>&1)
  rc=$?
  if [ $rc -eq 124 ]; then
    verdict=FAIL
    echo "TIMEOUT" > "$job/verdict.txt"
  elif [ ! -f "$job/test/results.xml" ] || [ "$(( $(grep -c '<testcase' "$job/test/results.xml") - $(grep -c '<skipped' "$job/test/results.xml") ))" != "$expected" ]; then
    # No results, or not every selected test ran (the count is the unmutated chip's; the tests
    # left out by COCOTB_TESTCASE are recorded as skipped and are not counted).
    verdict=ERROR
  elif (cd "$job/test" && python -m cocotb_tools.check_results results.xml > check.log 2>&1); then
    verdict=PASS
  else
    verdict=FAIL
  fi
  echo "$idx $verdict" >> output.txt
  if [ "$verdict" = ERROR ]; then
    mkdir -p "$POLY_MCY/build/errors"
    # Keep the evidence: the make log and any partial results for this mutant.
    cp "$job/test/make.log" "$POLY_MCY/build/errors/cocotb_$idx.make.log" 2>/dev/null
    cp "$job/test/results.xml" "$POLY_MCY/build/errors/cocotb_$idx.results.xml" 2>/dev/null
  fi
  rm -rf "$job/test/sim_build" "$job/test/tb.fst" "$job/test/output"
done < input.txt
exit 0
