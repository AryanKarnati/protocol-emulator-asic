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
