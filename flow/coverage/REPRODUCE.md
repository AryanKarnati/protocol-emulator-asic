# Reproducing the block 6 coverage table

This regenerates the chip-context coverage table (ruling 15 measure) from a clean checkout. The
corpus is fixed by ruling 16: the cocotb suite on main, plus Model-A's final campaigns. Older mixed
corpora (lockstep 66, campaigns 1 to 3) are superseded; their figures are kept as history in HOLES.md.

Conventions used below:

- `REPO` is a clean checkout of the commit named in the run (main at 1e48200 for the cocotb part).
  Every replay that feeds one table must be built from this same checkout path, because line-point
  keys include the source path (`f/<abs path>/src/polyglot.v`). Do not mix checkouts in one union.
- `SCR` is a scratch directory outside the repo. Keep VCDs out of the repo; do not commit them.
- Tools: the replay tools are in `flow/coverage/` on the branch that carries this file. Copy that
  directory into `REPO` if the commit you check out does not contain it (main at 1e48200 does not).

## 0. Environment

```
export PATH=$HOME/.local/oss-cad-suite/bin:$PATH        # verilator, verilator_coverage, yosys
export SCR=/path/to/scratch/repro                         # any empty directory outside the repo
mkdir -p "$SCR"
```

The cocotb suite needs the cocotb venv and the polyglot iverilog/vvp. Its PATH contains spaces
when inherited from Windows, so set PATH inside a script rather than through `env`:

```
#!/bin/bash
export PATH=$HOME/.local/polyglot-bin:$HOME/.local/venvs/cocotb/bin:/usr/bin:/bin
export LD_PRELOAD=/lib/x86_64-linux-gnu/libexpat.so.1
```

Run long commands under the memory cap, one at a time:
`/home/aryan/protocol-emulator-asic/.claude/orchestrator/capped.sh <MEM> <cmd...>`
(the orchestrator path; any equivalent cap wrapper works).

## 1. Clean checkout

```
git worktree add --detach "$SCR/main" 1e48200     # or: git clone <repo> "$SCR/main" && git -C "$SCR/main" checkout 1e48200
cd "$SCR/main"
```

## 2. cocotb corpus (ruling 16: the suite on main with COVERAGE_VCD=1)

```
cd "$SCR/main/test"
capped.sh 1500M make -B COVERAGE_VCD=1 > "$SCR/cocotb.log" 2>&1; echo $? > "$SCR/cocotb.rc"
```

Expected result at 1e48200: `TESTS=150 PASS=148 FAIL=0 SKIP=2`, and 141 files in `test/cov_vcd/`.
The run takes about 75 minutes.

```
cp -r "$SCR/main/test/cov_vcd" "$SCR/cocotb"
```

## 3. Model-A campaigns (final corpus)

Source: `hw/test/CAMPAIGN.md` on branch b6-model-a (head f17d69a; the frozen test binary is built at
df62e41). Read it with `git show b6-model-a:hw/test/CAMPAIGN.md`. The campaigns are chip-level
lockstep recordings with the shipped configuration (3 SMs, 64 IMEM words, cuts 1 and 2, LCU segments
on). Both campaigns use the same binary; only the seed base differs.

Build the test binary (capped, from the model-A checkout at df62e41):

```
capped.sh 1500M /home/aryan/.local/bin/opam exec --switch=polyglot -- dune build --root . -j 4
```

Copy the built `test_chip_lcu.exe` into `$SCR/model-a/bin/` before the runs, so later rebuilds do not
change it. Then (one run at a time, each capped at 1500 MB):

```
# Campaign A, seeds 30000 to 30299
LOCKSTEP_VCD_DIR=$SCR/vcd_final_a LOCKSTEP_VCD_SHIPPED=1 LOCKSTEP_VCD_CASES=300 \
  LOCKSTEP_VCD_SEED_BASE=30000 capped.sh 1500M $SCR/model-a/bin/test_chip_lcu.exe

# Campaign B, seeds 31000 to 31299
LOCKSTEP_VCD_DIR=$SCR/vcd_final_b LOCKSTEP_VCD_SHIPPED=1 LOCKSTEP_VCD_CASES=300 \
  LOCKSTEP_VCD_SEED_BASE=31000 capped.sh 1500M $SCR/model-a/bin/test_chip_lcu.exe
```

Expected at head f17d69a (binary df62e41): exit 0, 306 files each. Campaign A 648 MB, wall about
5707 s; campaign B 652 MB, wall about 5735 s. Regeneration check (seeds 30000 and 30001, both
configs) is byte-identical to `vcd_final_a` (`cmp`).

Replay both with the same REPO as the cocotb corpus. Reuse the binaries built in section 5 so the
source path and build are the same (`--skip-build`):

```
cd "$SCR/main"
for X in a b; do
  mkdir -p "$SCR/work_final_$X" && cp "$SCR/work_cocotb/replay_polyglot" "$SCR/work_cocotb/replay_pio_block" "$SCR/work_final_$X/"
  python3 flow/coverage/replay.py --vcd-dir "$SCR/vcd_final_$X" --work "$SCR/work_final_$X" --skip-build
done
```

Verified at 1e48200 with the same tools: campaign A 306 selected, 306 OK, 306 with outputs checked,
0 failed, 0 rejected, 27,445,749 cycles. Campaign B 306 selected, 306 OK, 306 with outputs checked,
0 failed, 0 rejected, 27,519,951 cycles.

## 3a. Union and the final table

```
verilator_coverage --write "$SCR/union/merged.dat" \
  "$SCR/work_cocotb/merged_polyglot.dat" "$SCR/work_final_a/merged_polyglot.dat" "$SCR/work_final_b/merged_polyglot.dat"
bash flow/coverage/coverage_report.sh "$SCR/union/merged.dat" "$SCR/flat.json" "$SCR/cr_final" "$SCR/union/merged.dat"
```

The union is cocotb (141) plus Model-A final A and B. All three are chip-level, so no rename is
applied. The fourth argument is the chip-level merge, which here is the union itself; the check
then reports the chip-level CONST hits (must be 0).

Expected at 1e48200 (union of 141 + 306 + 306 = 753 VCDs), chip context, hit / live, CONST and
UNOBS excluded:

| instance | hit / live | % | CONST | UNOBS | line |
|---|---|---|---|---|---|
| sm | 4862 / 4872 | 99.79 | 142 | 60 | 100.00 |
| sm_0 | 4846 / 4872 | 99.47 | 142 | 60 | 100.00 |
| sm_1 | 4768 / 4872 | 97.87 | 142 | 60 | 100.00 |
| sm.lcu | 1150 / 1152 | 99.83 | 86 | 52 | 100.00 |
| sm_0.lcu | 1140 / 1152 | 98.96 | 86 | 52 | 100.00 |
| sm_1.lcu | 1152 / 1152 | 100.00 | 86 | 52 | 100.00 |

CONST points hit by chip-level sources: 0 (must be 0). CONST points hit only by pio_block-top
stimulus: 0. Line coverage comes from the module-context table (`module_context.txt`).

The module-context secondary table (exclusions.txt) gives 99.47 / 99.18 / 97.58 for the SMs and
98.46 / 97.60 / 98.63 for the LCUs. It is kept beside the primary figures, as in ruling 15.

Remaining hole groups (uncovered, not CONST or UNOBS) are in `cr_final/chip_context.txt`, lines
starting `HOLES`. In short: sm has phase, lcu_flags, ss_lvl_val, latch_irqw; sm_0 has lcu_flags
(4 each), ss_dir_val (3), tx_level, execctrl, phase, ss_nbits, latch_irqw; sm_1 has dir_eff_val and
dir_new_val (12 each), dir_eff_mask and dir_new_mask (9 each), tx_level, execctrl, dir_val, phase;
sm.lcu has dbg_flags; sm_0.lcu has dbg_flags (4 each), coded_m2, man_first_proc.

## 4. Netlist for the chip-context classifier

The classifier reads a yosys JSON netlist of `src/polyglot.v`. Generate it from `REPO` with absolute
paths (yosys resolves `read_verilog` and `write_json` relative to its own working directory):

```
cd "$SCR"
sed "s#src/polyglot.v#$SCR/main/src/polyglot.v#; s#write_json flat.json#write_json $SCR/flat.json#" \
    "$SCR/main/flow/coverage/chip_context.yss" > "$SCR/chip_context.yss"
yosys -q -s "$SCR/chip_context.yss"
```

Verified at 1e48200: the regenerated `flat.json` gives the same chip-context table as the earlier
netlist used for HOLES.md.

## 5. Replay with output comparison

Run from `REPO`, so the build uses `REPO/src/polyglot.v`. Without `--skip-build` the script builds
`replay_polyglot` and `replay_pio_block` in the work directory.

```
cd "$SCR/main"
python3 flow/coverage/replay.py --vcd-dir "$SCR/cocotb" --work "$SCR/work_cocotb" > "$SCR/replay_cocotb.log" 2>&1
echo $? > "$SCR/replay_cocotb.rc"
```

Pass criteria, checked in `$SCR/work_cocotb/replay_summary.txt`:

- every polyglot line starts with `OK polyglot` and has `outputs_checked=yes`;
- no `FAIL` lines;
- the exit code is 0. A rejected VCD (fail closed) prints `REJECTED n` and gives a non-zero exit.

Verified at 1e48200: 141 selected, 141 OK, 141 with outputs checked, 0 failed, 0 rejected,
4,507,518 cycles.

The merged toggle and line data is `$SCR/work_cocotb/merged_polyglot.dat`. For a union with the
Model-A campaigns, run the same replay for each corpus in the same `REPO`, then merge the
per-corpus `merged_polyglot.dat` files with `verilator_coverage --write OUT.dat IN1.dat IN2.dat ...`.
Use `flow/coverage/merge_union.sh` only for a corpus recorded at pio_block top (it renames
`TOP.pio_block.*` to `TOP.polyglot.pio_block.*`); the chip-level corpora need no rename.

## 6. Chip-context table

```
cd "$SCR/main"
bash flow/coverage/coverage_report.sh "$SCR/work_cocotb/merged_polyglot.dat" "$SCR/flat.json" "$SCR/cr_cocotb"
```

Outputs: `cr_cocotb/chip_context.txt` (primary), `cr_cocotb/chip_context.json`, and
`cr_cocotb/module_context.txt` (secondary).

To check the chip-level CONST rule (must be 0), pass the chip-level merge as the optional fourth
argument. For the cocotb corpus the chip-level merge is the merge itself:

```
bash flow/coverage/coverage_report.sh "$SCR/work_cocotb/merged_polyglot.dat" "$SCR/flat.json" \
    "$SCR/cr_cocotb" "$SCR/work_cocotb/merged_polyglot.dat"
grep "CONST points" "$SCR/cr_cocotb/chip_context.txt"
```

Expected at 1e48200: `CONST points hit by chip-level sources (must be 0): 0`.

The per-instance toggle figure is hit over live points with CONST and UNOBS excluded. From
`chip_context.json`, `hit / live` for each instance. Line coverage comes from the module-context
table.

Cocotb-only result at 1e48200 (chip context, hit / live, excl CONST+UNOBS):

| instance | hit / live | % |
|---|---|---|
| sm | 3692 / 4872 | 75.78 |
| sm_0 | 2387 / 4872 | 48.99 |
| sm_1 | 1815 / 4872 | 37.25 |
| sm.lcu | 968 / 1152 | 84.03 |
| sm_0.lcu | 704 / 1152 | 61.11 |
| sm_1.lcu | 294 / 1152 | 25.52 |

The cocotb suite alone does not reach the per-instance target. The union with Model-A campaigns
(section 3a) is the official figure.

## Notes

- The replay tools must come from the same commit as the checkout. A difference in
  `src/polyglot.v` between checkouts changes the netlist and the line keys.
- Do not replay VCDs from a checkout other than `REPO` into the same work directory.
