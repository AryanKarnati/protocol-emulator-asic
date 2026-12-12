# Mutation testing of the shipped chip (mcy)

This report asks how many deliberate one-net bugs in the shipped chip the test benches catch. The run is [docs/protocols.md](../../docs/protocols.md) §6 item 3, done in block 4. The Flow lane (Haiku 5.5) built the setup and ran it, and a Sonnet checker reviewed the method on the earlier 3/32 run. The orchestrator wrote this report from the run's outputs.

## What was mutated

- **Netlist.** The chip as shipped: 3 SMs and a 64-word IMEM, with its debug ports. It comes from block 4 RTL at b4-integ `d64ed97`, which includes the three wire reductions and the HALT, STEP and `PAD_INV` logic. `formal/mcy/gen_chip.ml` writes it, and `config.mcy` reads it with `prep -top chip`.
- **Mutants.** 299 single-net mutants from mcy's default kinds: a net tied to 0 or 1 (`const0`, `const1`), a net inverted (`inv`), and a net tied to 0 or 1 only when another net is set (`cnot0`, `cnot1`).
- **The two benches.** Each mutant runs on both:
  - **cocotb.** `test/test.py`, run on the mutated netlist with Icarus Verilog: the host-link, register, pin and debug tests. 26 tests ran. Seven depth-32 tests were left out by name (`cocotb_exclude.txt`), because when the run started `test/` still expected the old 32-word chip. Those tests have since been converted to 64 words. The exclude list is now empty, and the control passes with the whole suite (67 tests on 2026-12-09), so a future run uses all of them.
  - **Lockstep.** Each mutant is built with Verilator and replayed against the whole-chip model (`vlock.ml`), cycle by cycle, on whole-chip cases from the `chip_cli` generator, with the comparison rules of the chip lockstep (`Chip_lockstep.run`). The cases use seeds 1 to 48, with a budget of 600 s per mutant. A difference on any compared port fails the mutant.
- **Control.** Both benches pass on the unmutated netlist.

## Result

| | Mutants | Share |
| --- | --- | --- |
| **Killed** (a bench saw a different output) | **215** | **71.9%** |
| Abort (Verilator stopped on a `parallel_case` violation, with no output difference) | 5 | 1.7% |
| Survived (both benches pass) | 79 | 26.4% |
| Errors | 0 | |

The headline is the strict kill rate: **215 of 299, 71.9%**. An abort is not counted as a kill, because no bench saw a wrong output.

| Bench | Strict kills |
| --- | --- |
| cocotb | 117 (39.1%) |
| Lockstep | 196 (65.6%) |
| Both | 98 |
| cocotb only | 19 |
| Lockstep only | 98 |

Neither bench is enough on its own. The lockstep catches 98 mutants the cocotb tests miss, and the cocotb tests catch 19 that the lockstep misses.

**Survivors by module:** `pio_block` 39, `sm` 20, `fifo_join` 9, `chip` 6, `decode` 4, `clkdiv_dbg` 1.

**Survivors by kind:** `const1` 21, `const0` 21, `cnot1` 19, `inv` 11, `cnot0` 7.

## How many survivors are real gaps

Some survivors cannot be caught by any test, because the mutation changes no output: they are equivalent mutants. To estimate how many, the run took a sample of 25 of the 79 survivors, stratified by module (seed 20261208). Each was checked with ABC's `dsec` against the unmutated chip, with a 600 s limit per check. The scripts are in `equiv/`.

| Verdict | Mutants |
| --- | --- |
| Equivalent on every output | 4 (ids 103, 125, 181, 187) |
| Equivalent at the pins only (a debug port differs) | 1 (id 111): not counted as equivalent |
| Timeout, no verdict | 20 |

So 4 of 25 (16%) are proven equivalent. The 95% Wilson interval is 6.4% to 34.7%, which means about 13 of the 79 survivors (5 to 27). Leaving those out of the denominator gives an **adjusted kill rate of about 75% (73% to 79%)**.

The adjusted rate is a lower bound on the share of real bugs caught, because the 20 timeouts are counted as not equivalent. It rests on a sample of 25, so read it as a range, not a measurement. The strict 71.9% stays the figure to quote.

The equivalence checks have two limits, both described in `equiv/README.md`:

- Asynchronous resets are converted to synchronous ones.
- Both designs start from all flops at 0, so an equivalence holds only for sequences from that state.
- The dsec log itself warns that 8066 registers have don't-care init values, assumed to be 0, and that the result may not verify. The BLIFs also read 3513 (reference) and 3340 (mutant) undriven nets as constant 0.

**Re-check of the dsec classification (block 6 control).** The block 4 mutant database and `equiv/results.txt` were lost in the block 5 rebuild, so ids 103, 125, 181 and 187 cannot be re-run. As a stand-in, the same flow (`dsec_one.sh`, 900 s per run, full outputs then pins) was run on five killed mutants of the block 5 database against the current chip netlist: ids 55, 104, 140, 188 and 198, drawn at random from the 134 kills. All five came out FULL=TIMEOUT PINS=TIMEOUT. None was EQUIV, but none was NOT_EQUIV either, so the control does not show the flow reaching a NOT_EQUIV verdict on a killed mutant. Two planted changes show that dsec does find differences when it can: an inversion of `uo_out[0]` gives FULL=NOT_EQUIV PINS=NOT_EQUIV, and an inversion of `dbg_irq[0]` gives FULL=NOT_EQUIV PINS=EQUIV, so the full check compares the debug outputs and the pins check does not. In the full reference there are 1103 outputs and 4033 latches; ABC `strash` keeps all 1103 outputs and 4033 latches (155938 nodes before, 62033 AND nodes after). The four EQUIV ids stay as reported, unverified, and the adjusted kill rate is unchanged until they are regenerated.

## Compared with the block 3 run

The same setup ran on the 3-SM, 32-word chip in block 3, with 4 lockstep cases per mutant. It killed 167 of 299 strictly (55.9%).

A Sonnet checker then triaged 26 of those survivors by hand. Its 3/32 ids do not carry over to this netlist, but its classes do. It found these gaps:

- **Lockstep breadth.** Four cases were too few. This run uses 48 seeds. Lockstep kills rose from 118 at 3/32 to 196 here, while cocotb kills went from 125 to 117 (seven tests were left out of this run).
- **Debug read-back.** The debug window was read back with trivial values.
- **Coverage holes:** the upper IMEM words, the latch and direction mask paths, and slow clock dividers (integer bit 14).
- **Absent SM.** The absent SM's debug ports were never compared.

The others are queued for the lockstep generator: directed cases, and a check that an absent SM's debug ports read 0.

## Reproducing

```
formal/mcy/run.sh 300                        # netlist, controls, mcy, summary (about 2.5 h on this machine)
CONTROL_ONLY=1 formal/mcy/run.sh             # the two control checks only
formal/mcy/equiv/run_sample.sh 25 20261208 600   # the equivalence sample (about 2 h)
```

The outputs go to `formal/mcy/build/` (git-ignored): `summary.txt`, `lockstep_cases.log` and `equiv/results.txt`.

## Caveats

- **Netlist source.** The mutated netlist is the `chip` module from `gen_chip.ml`, not the shipped top in `src/polyglot.v`. At 3/64 its five modules (`decode`, `clkdiv_dbg`, `sm`, `fifo_join`, `pio_block`) are byte-identical to those in `src/polyglot.v` (md5, 2026-12-09).
  - The shipped top also has a Tiny Tapeout wrapper (chip.md §10) that the netlist lacks: the two-flop reset synchroniser, and a synchroniser on `ui_in[7]`.
  - So the netlist and the top are not equivalent at the pins:
    - `dsec` says not equivalent;
    - 300,000 random cycles with random reset pulses give 22 mismatches, all on MISO (`uo_out[7]`) around reset release, which the synchroniser delays.
  - The mutation numbers describe the chip behind its pins. The wrapper itself is not mutated here. It is covered by the cocotb tests on the shipped top and by the gate-level tests.
- **Abort rule.** A mutant that makes Verilator abort on a `parallel_case` violation is counted as an abort, not a kill. A mutant that aborts after an observed difference is a kill.
- **Lockstep budget.** The lockstep stops at its 600 s budget. A slow mutant may therefore run fewer than 48 cases. The per-mutant counts are in `lockstep_cases.log`.


## Block 5: LCU on the shipped chip (3 SMs, 64 words, LCU cuts 1 and 2)

**Scope.** 200 mutants of the LCU instances `sm.lcu` (68), `sm_0.lcu` (66) and `sm_1.lcu` (66), mcy seed 20261211, default mutation kinds. The netlist is the shipped configuration from `gen_chip` (`circuit_with_database_cut ~lcu ~lcu_period_bits:16 ~lcu_manch_rx:false`, 3 SMs, 64 words). The core modules (decode, lcu, clkdiv_dbg, sm, fifo_join, pio_block) are byte-identical with `src/polyglot.v`. The pending read-back routing change moves the read-back mux into each engine and does not touch these cells.

**Controls on the unmutated cut netlist.** Lockstep: 8 of 8 profile cases PASS (`Chip_profile.case ~num_sms:3 ~cut:true`, seeds 9300..9307). Cocotb: all 26 `test_lcu_*` tests in `test/test_proto_lcu.py` PASS (ran 26, kept 26, excluded 0), including the five from the Model-B round. An earlier cocotb control failed only because the `programs/` directory was missing from the bench copies; `run.sh` and `bench_cocotb.sh` now copy it, and the cocotb module is set by `COCOTB_MODULES` (default `test_proto_lcu`).

**Strict kills** (a mutant is killed only on an observed output difference; ABORT, ERROR and UNKNOWN are not kills).

| Bench | Strict kills | Rate |
|---|---|---|
| Lockstep (all 200) | 125 | 62.5% |
| Cocotb (the 75 lockstep survivors) | 9 | 4.5% of 200 (12.0% of survivors) |
| Combined | 134 of 200 | 67.0% |

Survivors (both benches PASS): 66 of 200 (33.0%).

**Survivors by instance** (killed = lockstep plus cocotb, of all mutants in the instance):

| Instance | Mutants | Lockstep kills | Cocotb kills | Combined kills | Survive both |
|---|---|---|---|---|---|
| `sm.lcu` | 68 | 45 | 3 | 48 | 20 |
| `sm_0.lcu` | 66 | 34 | 6 | 40 | 26 |
| `sm_1.lcu` | 66 | 46 | 0 | 46 | 20 |
| Total | 200 | 125 | 9 | 134 | 66 |

**Survivors by mutation kind:**

| Kind | Mutants | Combined kills | Survive both |
|---|---|---|---|
| const0 | 64 | 35 | 29 |
| const1 | 50 | 35 | 15 |
| inv | 48 | 41 | 7 |
| cnot0 | 19 | 11 | 8 |
| cnot1 | 19 | 12 | 7 |

**Equivalence on the 66 survivors (lcu level, unbounded).** The earlier equivalence verdicts in this block are void, and the bounded checks built on the same miter flow are void too. Two faults in that flow. First, the miter's assertion compared only six lcu outputs (`in_val`, `dm`, `level`, `coded`, `no_shift`, `stuff_out`), so `crc`, `vpins`, `cfg_rd` and the debug words were never compared. Second, `opt_merge` and `opt_clean` reduced the assertion to a tautology (`in_out_data0 === in_out_data0`) and removed about 48 flops. So every "PROVED" and every bounded result from that flow proved nothing. The zero-state wording is withdrawn as well.

Cause, shown on mutant 6 (the cocotb-observable positive control): its pair file does carry the change (`assign _543 = clr ? 32'd536870912 : _542`, against `32'd0` in the gold copy), and the two modules have distinct names. The miter then compared nothing that differs, so it reported equivalence. The first real difference is on `dbg_stage` after CLR at step 2, which the replacement harness reports.

Replacement harness (`eq/genwrap.py`, `eq/pdrrun.py`, `eq/pdrrun_nd.py`, `eq/smpdr.py`): gold and mutant lcu copies share inputs, every output is XOR-compared, and the assertion holds from step 2 on. Both copies start from a common zero state (`zinit`), with reset asserted at step 1 so the three reset-to-1 flops take their reset values. The checker is SBY with `abc pdr`, which is unbounded. The debug-excluded variant drops the `dbg_*` outputs from the comparison.

Negative controls: all 19 killed mutants FAIL with a counterexample, on both the all-output and the debug-excluded comparison. They are the nine cocotb kills (6, 22, 62, 92, 96, 112, 124, 129, 155) and ten lockstep kills drawn at random (66, 80, 100, 101, 109, 128, 167, 180, 183, 185; `random.seed(20261213)`).

Results for the 66 both-survivors, unbounded from reset:

| Result | Count | Mutants |
|---|---|---|
| PROVED equivalent on every lcu output | 11 | 20, 52, 90, 118, 120, 123, 145, 166, 171, 182, 190 |
| PROVED equivalent on every non-debug lcu output; differs only on a `dbg_*` output | 3 | 9, 61, 98 |
| FAIL: differs on a non-debug lcu output | 52 | the rest, including 133 |

The `dbg_*` outputs reach the SM only as the `lcu_flags/stage/p/t/i` bundle and then the chip's `dbg_lcu_*` ports (`src/polyglot.v`, SM instance near line 6097). `docs/chip.md` §8.1 has no host register for them, so the host bus cannot read them. Whether the chip pins expose them was not checked. A difference on a debug output alone does not show the mutant is chip-observable. The 3 mutants are reported as not reaching any non-debug lcu output.

The 52 non-debug differences are not classified further. The worklist for block 6, grouped by first differing output with the cycle from reset, is in `formal/mcy/b5_worklist.md`. Sm-level PDR on mutant 133 hit its 25-minute limit without a verdict, so the sm-level question (masked inside the SM, or reaching a pin or host read) is open for all 52. Sm-level BMC from reset reaches only depth 40 in practice; depth 130 ran out of memory at 2.4 GB.

The earlier sm-level results are withdrawn: the sm-level DIFFERS for 9, 98 and 171 were step-1 artifacts on `dbg_t`, and the sm-level "no difference within 40 cycles" results rest on the void miter flow.

Final classification of the 200 mutants:

| Class | Count | Mutants |
|---|---|---|
| Killed by lockstep | 125 | all except the 75 survivors |
| Killed by cocotb (among the 75 survivors) | 9 | 6, 22, 62, 92, 96, 112, 124, 129, 155 |
| Survives both benches; PROVED equivalent on every lcu output | 11 | 20, 52, 90, 118, 120, 123, 145, 166, 171, 182, 190 |
| Survives both benches; equivalent on every non-debug lcu output; differs on a `dbg_*` output only | 3 | 9, 61, 98 |
| Survives both benches; differs on a non-debug lcu output; sm-level and chip-level observability not established | 52 | the rest, including 133 |

Killed total: 134 of 200. Survivor total: 11 + 3 + 52 = 66.

Mutant 133 (an inverter on bit 24 of `in_val` when `in_right` is 1, in `sm_1.lcu`) was run as chip-level stimulus on the cut netlist through the host link only. On SM1 (block 0x240) the program is `in lcu, n` after an LCU RX stream of NRZ bits on pin 16, with IN_SHIFTDIR right and left, then `DBG_ISR` is read. Gold and mutant read the same value in each run: right, n = 25: `0xAAAAAA00`; left, n = 25: `0x00555555`. Runs on SM0 with n = 28, left and right, also match. The SM datapath in the RTL takes `shift_b_out`, not the LCU word, when IN_SHIFTDIR is right, which may explain the right-shift result; the left-shift result is not traced. The earlier "real test gap" wording for 133 is withdrawn. The lcu-level difference is real, but no chip-level observability has been shown.

Provenance of the lockstep verdicts. The 200 per-mutant lockstep verdicts survive only as the summary in `build/full200.log` (125 strict kills, 75 survivors, 0 ABORT, 0 errors) and the survivor rows of `build/summary.txt`. `build/project` has no database, and `build/lockstep_cases.log` lost the mutant ids. `build/bench_verdicts.txt` (indices 2 to 201) was reconstructed from `summary.txt` and the cocotb job logs. Next time, keep `mcy list --details` or an id-to-verdict file with the run.

**Time per mutant.** Lockstep: mean 37.2 s per mutant (kills 20.5 s, survivors 65.0 s; min 3 s, max 95 s); wall about 97 min for 200 at 2 jobs. Cocotb: about 165 s per mutant (wall about 103 min for 75 at 2 jobs). Individual cocotb times were not recorded, but no run took near the 10 min stop.

**Reproducing.** `formal/mcy/run.sh 201 2` runs the lockstep and cocotb controls and the mutant run (`SKIP_COCOTB=1` or `LOCKSTEP_ONLY=1` to skip either bench). Running `run.sh` overwrites `build/project`, so keep the mutant list from `build/summary.txt` or a fresh `mcy init` before any cocotb-only rerun.
