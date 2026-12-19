# Reproducing the block 6 coverage table

This regenerates the chip-context coverage table (ruling 15 measure) from a clean checkout. The
corpus is fixed by ruling 16: the cocotb suite on main, plus Model-A's two final campaigns. The
older mixed corpora (lockstep 66, campaigns 1 to 3) are superseded; their figures are kept as
history in HOLES.md.

Steps run in this order: 0 environment, 1 checkout, 2 cocotb corpus, 3 netlist, 4 cocotb replay,
5 Model-A campaigns, 6 campaign replays, 7 union and table.

## Provenance

- Published cocotb corpus: generated from commit 1e48200 (main). test/ and src/ are unchanged on
  main since then, so running the same steps on current main gives the same corpus.
- Published Model-A campaigns: generated from b6-model-a at df62e41 (frozen binary). Model-A checks
  that campaign regeneration at its final head (f17d69a) is byte-identical: seeds 30000 and 30001,
  both configs, compared with `cmp`.
- Every replay that feeds one table must use one checkout, because line-point keys include the
  source path (`f/<abs path>/src/polyglot.v`). Step 1 makes that one checkout.

## 0. Environment

Paths below use the names `$REV`, `$SCR` and `$CAMP`. Set them once:

```
export REV=main                                    # commit to check out; before the merge use b6-flow
export SCR=/absolute/path/to/an/empty/scratch/dir  # outside the repo; VCDs are not committed
export CAMP=df62e41                                # commit the Model-A campaigns were generated from
mkdir -p "$SCR"
```

Tools needed on PATH: `verilator`, `verilator_coverage` and `yosys` (OSS CAD Suite), `dune` and
`opam` (switch `polyglot`), `python3`, `iverilog` and `vvp`, and the cocotb venv.

The cocotb suite needs the cocotb venv and the polyglot iverilog/vvp on PATH. This machine's PATH
contains spaces (from Windows), so set PATH in a script, not with `env`. Machine-specific: the
LD_PRELOAD path below is for this WSL machine; on another system, drop it or point it at your
libexpat.

```
#!/bin/bash
# cocotb environment (save as $SCR/cocotb_env.sh and `source` it)
export PATH="$HOME/.local/polyglot-bin:$HOME/.local/venvs/cocotb/bin:$HOME/.local/oss-cad-suite/bin:/usr/bin:/bin"
export LD_PRELOAD=/lib/x86_64-linux-gnu/libexpat.so.1    # machine-specific (this WSL machine)
```

Optional memory cap: any wrapper that caps resident memory will do. We used `capped.sh 1500M`
(an orchestrator script, not in the repo). The commands below run without it; prefix them with a
cap if you want one.

## 1. One checkout

```
git worktree add --detach "$SCR/src" "$REV"        # or: git clone <repo> "$SCR/src" && git -C "$SCR/src" checkout "$REV"
cd "$SCR/src"
```

This checkout holds `flow/coverage/` (replay and report tools), `test/` (cocotb suite), `hw/test/`
(Model-A's test binary sources) and `src/polyglot.v`. Everything below runs from it, so every replay
is built from the same `src/polyglot.v` path.

## 2. cocotb corpus (the suite with COVERAGE_VCD=1)

Run from the checkout's `test/` directory, with the environment from section 0 loaded:

```
source "$SCR/cocotb_env.sh"
cd "$SCR/src/test"
make -B COVERAGE_VCD=1 > "$SCR/cocotb.log" 2>&1; echo $? > "$SCR/cocotb.rc"
```

Expected: `TESTS=150 PASS=148 FAIL=0 SKIP=2` at the end of `cocotb.log`, and 141 files in
`test/cov_vcd/`. The run takes about 75 minutes.

Copy the corpus out of the checkout:

```
mkdir -p "$SCR/cocotb" && cp "$SCR/src/test/cov_vcd/"*.vcd "$SCR/cocotb/"
```

## 3. Netlist for the chip-context classifier

The classifier reads a yosys JSON netlist of `src/polyglot.v`. yosys resolves `read_verilog` and
`write_json` relative to its own working directory, so the script is generated with absolute paths:

```
cd "$SCR"
sed "s#src/polyglot.v#$SCR/src/src/polyglot.v#; s#write_json flat.json#write_json $SCR/flat.json#" \
    "$SCR/src/flow/coverage/chip_context.yss" > "$SCR/chip_context.yss"
yosys -q -s "$SCR/chip_context.yss"
```

Expected: `$SCR/flat.json` exists (about 50 MB). At 1e48200 this gives the same chip-context table as
the netlist used for HOLES.md.

## 4. Replay the cocotb corpus with output comparison

Run from the checkout. Without `--skip-build` the script builds `replay_polyglot` and
`replay_pio_block` in the work directory, from `$SCR/src/src/polyglot.v`:

```
cd "$SCR/src"
python3 flow/coverage/replay.py --vcd-dir "$SCR/cocotb" --work "$SCR/work_cocotb" > "$SCR/replay_cocotb.log" 2>&1
echo $? > "$SCR/replay_cocotb.rc"
```

Pass criteria, in `$SCR/work_cocotb/replay_summary.txt`:

- every polyglot line starts with `OK polyglot` and has `outputs_checked=yes`;
- no `FAIL` lines;
- `replay_cocotb.rc` is 0. A rejected VCD (fail closed) prints `REJECTED n` and gives a non-zero exit.

Expected at 1e48200: 141 selected, 141 OK, 141 with outputs checked, 0 failed, 0 rejected,
4,507,518 cycles. The merged toggle and line data is `$SCR/work_cocotb/merged_polyglot.dat`.

## 5. Model-A campaigns (generate the VCDs)

Source: `hw/test/CAMPAIGN.md` on branch b6-model-a (head f17d69a). Read it with
`git show b6-model-a:hw/test/CAMPAIGN.md`. The campaigns are chip-level lockstep recordings with the
shipped configuration (3 SMs, 64 IMEM words, cuts 1 and 2, LCU segments on).

The published campaigns were generated from `$CAMP` (df62e41, frozen binary). To regenerate the
same bytes, use a separate checkout of that commit for the campaign binary only. The VCDs are data;
the source-path rule concerns `src/polyglot.v` in the replay checkout, which is unchanged between
df62e41 and main:

```
git -C "$SCR/src" worktree add --detach "$SCR/campaign" "$CAMP"
cd "$SCR/campaign"
opam exec --switch=polyglot -- dune build --root . -j 4 > "$SCR/campaign_build.log" 2>&1; echo $? > "$SCR/campaign_build.rc"
mkdir -p "$SCR/model-a/bin"
cp _build/default/hw/test/chiplock/tests/test_chip_lcu.exe "$SCR/model-a/bin/"
```

Copy the binary out before any later rebuild, so the campaign binary does not change. Then run the
two campaigns, one at a time (each under a memory cap if you use one):

```
# Campaign A, seeds 30000 to 30299
LOCKSTEP_VCD_DIR="$SCR/vcd_final_a" LOCKSTEP_VCD_SHIPPED=1 LOCKSTEP_VCD_CASES=300 \
  LOCKSTEP_VCD_SEED_BASE=30000 "$SCR/model-a/bin/test_chip_lcu.exe" > "$SCR/campaign_a.log" 2>&1; echo $? > "$SCR/campaign_a.rc"

# Campaign B, seeds 31000 to 31299
LOCKSTEP_VCD_DIR="$SCR/vcd_final_b" LOCKSTEP_VCD_SHIPPED=1 LOCKSTEP_VCD_CASES=300 \
  LOCKSTEP_VCD_SEED_BASE=31000 "$SCR/model-a/bin/test_chip_lcu.exe" > "$SCR/campaign_b.log" 2>&1; echo $? > "$SCR/campaign_b.rc"
```

Expected: exit 0 and 306 files in each directory. Campaign A is 648 MB and took about 5707 s; campaign B
is 652 MB and took about 5735 s. The per-case VCD-only mode prints "gate not evaluated".

Regeneration check (Model-A, at its final head): seeds 30000 and 30001, both configs, are
byte-identical to the `vcd_final_a` files (`cmp`).

## 6. Replay both campaigns

Reuse the replay binaries built in step 4, so the build and source path are the same:

```
cd "$SCR/src"
for X in a b; do
  mkdir -p "$SCR/work_final_$X"
  cp "$SCR/work_cocotb/replay_polyglot" "$SCR/work_cocotb/replay_pio_block" "$SCR/work_final_$X/"
  python3 flow/coverage/replay.py --vcd-dir "$SCR/vcd_final_$X" --work "$SCR/work_final_$X" --skip-build \
      > "$SCR/replay_final_$X.log" 2>&1
  echo $? > "$SCR/replay_final_$X.rc"
done
```

Expected at 1e48200: campaign A 306 selected, 306 OK, 306 with outputs checked, 0 failed, 0 rejected,
27,445,749 cycles. Campaign B 306 selected, 306 OK, 306 with outputs checked, 0 failed, 0 rejected,
27,519,951 cycles.

## 7. Union and the chip-context table

Merge the three corpora (all chip-level, so no rename):

```
verilator_coverage --write "$SCR/union/merged.dat" \
  "$SCR/work_cocotb/merged_polyglot.dat" "$SCR/work_final_a/merged_polyglot.dat" "$SCR/work_final_b/merged_polyglot.dat"
```

Run the report. The fourth argument is the chip-level merge; for the union it is the union itself,
so the report also prints the chip-level CONST hits (must be 0):

```
cd "$SCR/src"
bash flow/coverage/coverage_report.sh "$SCR/union/merged.dat" "$SCR/flat.json" "$SCR/cr_final" "$SCR/union/merged.dat"
grep "CONST points" "$SCR/cr_final/chip_context.txt"
```

Outputs: `cr_final/chip_context.txt` (primary, with the HOLES lines), `cr_final/chip_context.json`,
and `cr_final/module_context.txt` (secondary).

Expected at 1e48200 (union of 141 + 306 + 306 = 753 VCDs), chip context, hit / live, CONST and UNOBS
excluded:

| instance | hit / live | % | CONST | UNOBS | line |
|---|---|---|---|---|---|
| sm | 4862 / 4872 | 99.79 | 142 | 60 | 100.00 |
| sm_0 | 4846 / 4872 | 99.47 | 142 | 60 | 100.00 |
| sm_1 | 4768 / 4872 | 97.87 | 142 | 60 | 100.00 |
| sm.lcu | 1150 / 1152 | 99.83 | 86 | 52 | 100.00 |
| sm_0.lcu | 1140 / 1152 | 98.96 | 86 | 52 | 100.00 |
| sm_1.lcu | 1152 / 1152 | 100.00 | 86 | 52 | 100.00 |

`CONST points hit by chip-level sources (must be 0): 0`, and `CONST points hit only by pio_block-top
stimulus: 0`. Line coverage comes from `module_context.txt`.

The module-context secondary table (exclusions.txt) gives 99.47 / 99.18 / 97.58 for the SMs and
98.46 / 97.60 / 98.63 for the LCUs. It is kept beside the primary figures, as in ruling 15.

Remaining hole groups (uncovered, not CONST or UNOBS): sm has phase, lcu_flags, ss_lvl_val and
latch_irqw (1 each); sm_0 has lcu_flags (4 each), ss_dir_val (3 each), tx_level, execctrl, phase,
ss_nbits and latch_irqw (1 each); sm_1 has dir_eff_val and dir_new_val (12 each), dir_eff_mask and
dir_new_mask (9 each), tx_level, execctrl, dir_val and phase (1 each); sm.lcu has dbg_flags (1 each);
sm_0.lcu has dbg_flags (4 each), coded_m2 and man_first_proc (1 each); sm_1.lcu has none. Full list:
the HOLES lines in `cr_final/chip_context.txt`.

The per-instance target is 95%. Every instance is above it on the chip-context measure.

## Notes

- The replay tools and `src/polyglot.v` must come from the same checkout (step 1). A different
  `src/polyglot.v` changes the netlist and the line keys. Do not replay VCDs from another checkout
  into the same work directory or union.
- Cocotb-only (step 4 corpus, no campaigns) at 1e48200, hit / live, excl CONST+UNOBS: sm 3692 / 4872
  (75.78), sm_0 2387 / 4872 (48.99), sm_1 1815 / 4872 (37.25), sm.lcu 968 / 1152 (84.03), sm_0.lcu
  704 / 1152 (61.11), sm_1.lcu 294 / 1152 (25.52). The union in step 7 is the official figure.
