# Formal properties, blocks 1 and 2

Sources: DESIGN.md section 17, `docs/gate.md` (block 1), and `docs/engine.md` sections 2 to 5,
and rules R10 and H1 to H9 (block 2). The properties are written from those documents and the
`.mli` port interfaces. The proof lane wrote the properties and most harnesses. Where a row
says the checker wrote the harness, the checker's file was adapted into this directory, with
its header noting that. The checker's mutants are in `formal/mutants/`.

## Disclosure

- **Block 1.** The divider and FIFO RTL bodies were read before the first properties were
  written, against the brief. The block 1 bounded harnesses are kept as extra evidence.
- **Block 2.** The `.ml` sources were not opened. The generated Verilog was read to choose
  kill-check mutants. The mutants do not affect the properties.
- **R10 is not an independent source.** `docs/engine.md` R10 was written after the block 1 RTL
  was seen, and it describes that same algorithm. The divider reference is therefore not
  AI-independent. It matches the spec text and the datasheet, but the owner should weigh it as a
  project reference, not an outside one.
- **Decoder reference.** `Decode_ref` (`formal/decode/decode_ref.ml`) is project code, written
  for this proof, built on `Polyglot_isa`. `Polyglot_isa` is itself checked against the official
  pioasm, not against an outside reference. So the decoder reference is project code over a
  project library, checked at the bottom by pioasm.

## How the harnesses see the design

- **Ports only.** The harness reads just the module's ports.
- **Debug netlist.** Some proofs read storage words, pointers or phase, which are not ports. A
  script adds output ports to the generated Verilog (`tools/add_*_debug.py`). The logic is
  unchanged. This is a trade-off: those proofs are not "ports only". Each row says which kind.

Regenerate and check everything with `make -C formal all`. The timing is in the Runtime section.

## Block 1 FIFO (`fifo_4x32`)

| ID | Sentence | Status | How it is checked |
| --- | --- | --- | --- |
| F1 | LEVEL is the number of accepted pushes minus accepted pops since the last reset. | Proven, unbounded, k-induction, k = 4 | Ports only (`fifo_harness.v`, `fifo.sby flags_prove`). Covers: `full`, `push_dropped`, `pop_empty`, push-and-pop on full and on empty (`cover_all`). Mutants `push_when_full`, `level_no_decrement`, `pop_ignores_empty`, `x_pop_at_empty_with_push`, `x_push_at_full_with_pop` killed by `flags_prove`. |
| F2 | FULL is high exactly when LEVEL is 4, and EMPTY exactly when LEVEL is 0. | Proven, unbounded, k = 4 | Ports only. Mutant `full_at_three` killed by `flags_prove`. |
| F3 | PUSH_DROPPED is high exactly when a push comes while the FIFO is full, and POP_EMPTY is high exactly when a pop comes while it is empty. | Proven, unbounded, k = 4 | Ports only. Mutants `no_overflow_flag`, `no_underflow_flag` killed by `flags_prove`. |
| R1 | While rst_n is low, LEVEL is 0, EMPTY is 1 and FULL is 0. This holds in the first step and in a reset in the middle of a run. | Proven, unbounded, k = 4 | Ports only, with `rst_req` a free input. Cover: reset with words in the FIFO reached. |
| F4 | When the FIFO is not empty, HEAD equals the tracked value tv exactly when the head is the token (ordinal tk). So the token leaves in order, is not lost, and is not duplicated. | Proven, unbounded, k-induction, k = 2 | Debug netlist (`tools/add_fifo_debug.py`, `fifo_ind_harness.v`, written by the checker, adapted). Auxiliary invariants: pointers equal the push and pop counts mod 4, LEVEL is their difference, and each queued slot holds tv exactly when its ordinal is tk. Mutants `head_mux_swapped`, `rd_pointer_skips`, `wr_pointer_skips`, `word0_never_written`, `x_head_slot3_reads_2`, `x_slot3_data_corrupt` killed by the token proof. |

The tracked token is an arbitrary fixed ordinal tk and value tv (anyconst). Every other accepted
push carries a value different from tv.

## Block 1 clock divider (`clkdiv`)

The reference is engine.md R10 (see K1 below).

| ID | Sentence | Status | How it is checked |
| --- | --- | --- | --- |
| R10 | For every INT, every FRAC and every history of INT, FRAC, restart and reset, the phase and TICK equal the reference accumulator in every cycle. In reset, the phase is 0 and TICK is (256 >= D). | Proven, unbounded, k-induction, k = 1 | Harness `clkdiv_dbg_harness.v`, run on the debug form of the block 1 divider (`tools/add_clkdiv_debug.py`, task `prove_b1`) and on the block 2 netlist (`prove`). The invariant is phase equality. Mutants `tick_inverted`, `no_subtract_on_tick`, `phase_step_128`, `restart_ignored`, `tick_one_cycle_late`, `x_restart_phase1`, `x_phase_24bit`, `x_int0_is_2p23`, `x_int_hi_ignored`, `x_drop_remainder_frac_lo` killed by `prove_b1`. |
| D1 | With INT = 1 and FRAC = 0, TICK is 1 in every cycle. | Checked on the block 2 netlist (checker's `clkdiv_gap` and `clkdiv_d1`, unbounded). For block 1 it follows from the R10 equality. | Checker's `clkdiv_d1_harness.v` (k = 2, any history, phase below 2^24). |
| D2 | After a restart, the first tick comes at cycle INT + 1 or earlier. | Checked on the block 2 netlist, unbounded, for all fixed INT and FRAC including INT = 0 (checker's `clkdiv_gap_harness.v`, k = 3). For block 1 it follows from the R10 equality. | Sanity check only. Under R10 the first tick is at cycle ceil(Dq/256) - 1, which is INT or less, so the direct check's antecedent (no tick yet, cycle INT + 1) never holds. |
| D3 | After a restart, every gap between consecutive ticks is INT or INT + 1. | Checked on the block 2 netlist, unbounded, for all fixed INT and FRAC (`clkdiv_gap`, k = 3). For block 1, from the R10 equality. | Ghost counters g and B, with A == B + 256 g. Cover: gap INT + 1 with FRAC != 0 reached (`cover_1_255`). |
| D4 | With FRAC = 0, every gap after a restart is exactly INT. | Checked on the block 2 netlist, unbounded, for all fixed INT (`clkdiv_gap`, k = 3). For block 1, from the R10 equality. | Cover: gap with FRAC = 0 reached (`cover_1_0`). |
| D5 | After a restart, any 256 consecutive gaps sum to 256 x INT + FRAC. | Argued, plus bounded direct checks (manual only, not in CI). | Argument below. Bounded direct check (`clkdiv_d5.sby`, run by `make -C formal d5_slow`): divisor 1/0 to depth 300, PASS (abc bmc3, about 594 s); divisor 1/255 to depth 540 (about 23 minutes, 1.2 GB), which was not completed in the last run, so it has no result yet. Bounded, not unbounded. |

**D5 argument.** Let Dq = 256 INT + FRAC. R10 gives 0 <= P < Dq in every cycle, so in cycle c the
number of ticks so far is N_c = floor(256 c / Dq). Then N_{c + Dq} = N_c + 256, because
256 (c + Dq) / Dq = 256 c / Dq + 256. So any Dq consecutive cycles contain exactly 256 ticks, and
the gap sum over any 256 consecutive gaps is Dq. The argument is sound, and the unbounded form is
not checked: an attempt at a ghost-counter induction did not close, because of a variable multiply.

**Why the D5 bounded checks are manual only.** For divisor 1/0, D1 (TICK is 1 in every cycle,
unbounded) already implies that 256 gaps sum to 256, so the 1/0 bounded run adds almost nothing,
and it costs about 594 s in CI. The 1/255 run costs about 23 minutes and 1.2 GB. Both are kept
for `make -C formal d5_slow` as evidence for the fractional case, and neither is part of
`make -C formal prove` or the CI jobs.

**K1 (the closed form).** K1 is the statement that, after a restart, N_c = floor(256 c / Dq) and
TICK = (256 (c + 1) >= (N + 1) Dq). It is exactly R10 (engine.md R10: "This applies datasheet
section 3.5.5 exactly", with D = 256 INT + FRAC, S = P + 256, tick = (S >= D), P = S - D on a
tick). So K1 is not a strategy choice. The spec pins this schedule. The gap properties D2 to D4
are its consequences. K1 is written after seeing the RTL, and it is not AI-independent (see the
disclosure above). The bounded checks in `clkdiv_harness.v` (`clkdiv.sby`) are kept as extra
evidence only: the fixed divisor 1/255 is checked to depth 300.

## Block 2 decoder (`decode`, engine.md section 4)

| ID | Sentence | Status | How it is checked |
| --- | --- | --- | --- |
| DEC1 | For every 16-bit word and every valid side-set configuration (count 0 to 5, enable only with count 1 or more), every output of `decode` equals the ISA reference. | Proven, exhaustive: all 720,896 cases | `dune test formal/decode` on the Cyclesim circuit, and Verilator on the generated Verilog (`decode/verilator/tb.cpp`). The reference is `Decode_ref`, project code over `Polyglot_isa` (see the disclosure). Mutants `side_valid_ignores_enable`, `bit_count_drops_out`, `is_set_ignores_legal` killed by the Verilator run. |

The enumeration is complete, not a sample: the decoder is combinational, and every input in its
contract is tried.

## Block 2 divider with phase output (`clkdiv_dbg`, engine.md R10)

| ID | Sentence | Status | How it is checked |
| --- | --- | --- | --- |
| DIV2 | For every divisor, every change of divisor in the middle of a run, every restart pattern and every reset in the middle of a run, `dbg_phase` equals the R10 reference and TICK equals the reference tick; in reset, the phase is 0 and TICK is (256 >= D). | Proven, unbounded, k = 1 | `clkdiv_dbg_harness.v` on the generated netlist (`clkdiv_dbg.sby prove`). Same invariant as R10. Mutants `restart_ignored`, `tick_one_cycle_late`, `phase_step_128` (block 2 names) killed by `prove`. |

D1 to D5 for block 2 are the rows above, checked on this netlist.

## Block 2 FIFO join (`fifo_join`, engine.md sections 2, 3 and 5)

One anyconst fixes the join mode for the run: none, TX joined, or RX joined. Both joined is
outside the contract. Capacities: not joined, TX 4 and RX 4; joined TX, TX 8 and RX 0; joined RX,
TX 0 and RX 8.

| ID | Sentence | Status | How it is checked |
| --- | --- | --- | --- |
| FJ1 | LEVEL is the accepted pushes minus the accepted pops since the last flush (F1 analogue). | Proven, unbounded, k-induction, k = 4, all three modes | Ports only (`fifo_join_harness.v`, `fifo_join.sby flags_prove`). The reset-state harness is the checker's (`fifo_join_rst_harness.v`, adapted and renamed). |
| FJ2 | FULL is high exactly when LEVEL equals the capacity, and EMPTY exactly when LEVEL is 0. A capacity-0 FIFO reads as full and empty with LEVEL 0. | Proven, unbounded, k = 4 | Ports only. |
| FJ3 | TX_DROPPED is high exactly when a host TX push comes while the TX FIFO is full at the start of the cycle (H1). RX_UNDERFLOW is high exactly when a host RX pop comes while the RX FIFO is empty at the start (H2). | Proven, unbounded, k = 4 | Ports only. Mutants `tx_dropped_without_full` and `underflow_masked_by_push` are killed by `flags_prove`, which is this row's check, not FJ5. |
| FJ4 | After a flush, both FIFOs are empty (H6). | Proven, unbounded, k = 4 | Ports only. Mutant `rx_flush_keeps_level` killed by `flags_prove`. |
| R1 (join) | While rst_n is low, both FIFOs read empty with LEVEL 0. Holds in the first step and after a reset in the middle of a run. | Proven, unbounded, k = 4 | `fifo_join_harness.v`, with `rst_req` a free input. |
| FJ5 | When a FIFO is non-empty, its head equals the tracked value tv exactly when the head is the token (F1 to F4 analogue, TX and RX). | Proven, unbounded, k-induction, k = 2 | Debug netlist (`tools/add_fifo_join_debug.py`). Harness `fifo_join_ind_harness.v`, written by the checker, adapted into this directory. The two count invariants it needs are `tx_level <= cap_tx` (and RX), and the exact 8-bit difference `{4'b0, level} == np - nq`, not only the mod-16 form. Kill-checks: `tx_wrap_to_slot_one`, `rx_head_reads_other_half`, `tx_head_index_one_swapped`, killed by a boolector run at depth 8 (`token_kill`), which writes a witness. |

## Checker's cross-checks (credited)

Written by the checker, adapted into this directory, and run as part of `make -C formal all`:

- `fifo_ind_harness.v`, `fifo_ind.sby` (F4), with the debug netlist.
- `fifo_join_ind_harness.v`, `fifo_join_ind.sby` (FJ5), with the join debug netlist.
- `fifo_join_harness.v` (FJ1 to FJ4, R1 for the join), with the reset-state checks.
- `clkdiv_gap_harness.v`, `clkdiv_gap.sby` (D2, D3, D4).
- `clkdiv_d1_harness.v`, `clkdiv_d1.sby` (D1).
- Mutants in `formal/mutants/`: `fifo__x_*` (4), `clkdiv__x_*` (5).

## Reset

Checked:

- block 1 FIFO: R1, the reset state, including a reset in the middle of a run (`fifo_harness.v`).
- block 1 and block 2 divider: the reset phase and TICK in reset (R10 and DIV2).
- block 2 FIFO join: R1, the reset state, including a reset in the middle of a run
  (`fifo_join_harness.v`).

Not checked: the reset state of the block 2 top-level and of the `pio_block` integration. Those
are block 3 items.

## Runtime

See the final report for the wall times of the clean run, per task, from `formal/build/times.log`.

## Host link (block 3, `hostlink`, chip.md sections 6 and 7)

**For owner review.** The sentences below are what the proofs check. They come from `docs/chip.md`
6.1 to 6.6 and 7. Each property is checked on the generated `gen_verilog hostlink` netlist, from
reset, with ports only.

**Provenance and disclosures.**
- The first monitor (`hostlink_harness.v`, the b-form) was written from chip.md only, before
  `hw/hostlink.ml` was read.
- After the properties were written, `hw/hostlink.ml` was read (permitted by the orchestrator) to
  name the internal state the unbounded proofs need. Those proofs use a position-form monitor
  (`hostlink_pos_slice.v`, written by the Sonnet checker from the same chip.md text). Two lemmas
  tie the position-form to the b-form and the closed-form address to the incremental one.
- The b-form monitor's R, F and ADDR latches are guarded by `!big`, so a 2^19 wrap of the bit
  counter cannot re-latch them.
- The reset is modelled as asynchronous (L6), following chip.md 7 and 10.

**Plain status.**

| Property | Status | Depth or method | Run |
| --- | --- | --- | --- |
| RST: while `rst_n` is low, `miso`, `bus_write`, `bus_read`, `bus_commit` are 0 | Proven, unbounded | abc pdr, from reset | `hostlink_slice_rst.sby` |
| MISO (monitor shift register; 0 between frames) | Proven, unbounded | abc pdr | `hostlink_slice_miso.sby` |
| L1: MISO changes only in the cycle after START, RISE or END, and reset clears it | Proven, unbounded | abc pdr | `hostlink_slice_l1.sby` |
| L2: hold rule for a counted rise, under the chip.md 6.6 obligations (H-SCK, H-CS, H-RST) | Proven, unbounded | abc pdr | `hostlink_slice_l2.sby` |
| CTRL: `bus_write`, `bus_read`, `bus_commit` equal the monitor's pulses every cycle, at most one per cycle, a write only in a frame and not in a read frame | Proven, unbounded | abc pdr | `hostlink_slice_ctrl.sby` |
| DATA: `bus_wdata` equals the 32-bit word (31 earlier bits and this bit) at each write pulse | Proven, unbounded | abc pdr | `hostlink_slice_data.sby` |
| ADDR: `bus_addr` (bits [1:0] = 0) equals the incremental address (F = 1: ADDR) at each pulse | Proven, unbounded (F = 0 and F = 1 together) | abc pdr | `hostlink_slice_addr_inc.sby`; F = 1 alone: `hostlink_slice_addr_f1.sby` |
| Lemma A: the closed-form address (ADDR + 4m, F = 0; ADDR, F = 1) equals the incremental address at every pulse | Proven, unbounded | k-induction, depth 4 | `hostlink_lemma_addr.sby` |
| Lemma P: the b-form monitor's pulses equal the position-form monitor's | Proven, unbounded | k-induction, depth 4 | `hostlink_lemma_pos.sby` |
| BMC cross-check of the b-form monitor against the DUT: L1, L2, L4, L6 and pulses | No failure to depth 72 (read side) | bounded BMC | `hostlink.sby bmc` |
| Write side of L3 and L5 (first write word at cycle 114) | No failure to depth 115 (manual, unverified in CI) | bounded BMC | manual only |
| Reachability (covers) | 184 cycles; the second write word is reached at step 178 | cover | `hostlink.sby cover` |
| Negative: L2 without the §6.6 obligations | Fails at step 4, as expected | bounded BMC | `hostlink_miso_uncond.sby` |

Monitor state needed by the unbounded slices: 6-bit position `pos` (0 to 55, wrapping 55 to 24),
word counters `mw` and `mc`, and the latched R, F and ADDR at positions 0, 1 and 23. The address
invariant uses the incremental register `am` (ADDR[15:2] then +4 after each word unless F is set).

**What is not proven, and where it goes.**
- The b-form BMC to 72 checks word 0 only. It does not check the address progression, F, or the
  wrap. Those are checked by ADDR and the lemmas, unbounded.
- The write-side BMC to 115 is the deepest bounded check that ran (it covers the first write word
  at cycle 114). It is a manual run; no CI job runs it. It took about 3.5 hours to reach step 115
  and was stopped there.
- The deep BMC (`hostlink.sby bmc_deep`, to 184) has no CI job and no mutant. Its two deep
  mutants were retired (see the mutant list below).
- Block 4 (PLAN block 4: "Formal on the host link, with all proofs running in CI") covers the
  remaining items: running the deep BMC in CI, and the cover at depth 184 in CI.

**Mutants.**
- Slice mutants (`formal/mutants/hostlink_slice__*.sed`, 12). Each is killed by a named slice
  returning FAIL under abc pdr; `formal/run_mutants.sh` (family `hostlink_slice`) runs them. Kills:
  A1 (step 5 of the address increment) by addr_inc; A2 (F ignored) by addr_f1; A3 (F latched at
  bit 2) by addr_f1; A4 (step 8 of the address increment) by addr_inc; B (MISO end does not zero)
  by miso; C (commit at bit 31) by ctrl; D1 (write at bit 54) by ctrl; D2 (wdata bit 0 dropped)
  by data; E (shift in a 1) by miso; G (address wrap saturates) by addr_inc; H (MISO one cycle
  early, taken from the next-state value) by l1; I (reset value of the shift register) by rst.
- Default DUT mutants (`formal/mutants/hostlink__*.sed`, 7): killed by bounded BMC to 72.
- Retired: `hostlink_deep__write_one_early` (same bug as D1, killed by ctrl unbounded; its
  184-cycle BMC was too slow) and `hostlink_deep__addr_step8` (kept as A4, killed by addr_inc).
  The retirements are listed in `formal/run_mutants.sh`.

**Modelling choices.** The b-form bit counter is 19 bits and wraps; the wrap cannot change the
properties because the word index enters only mod 2^14 and the phase only mod 32. Pins before
cycle 0 and during reset are treated as idle (chip.md 6.1).

## Reproduce

```
make -C formal all                 # gen, all proofs and covers, decode, all mutants
make -C formal prove               # proofs and covers only
make -C formal decode              # decoder: Cyclesim and Verilator, and its mutants
make -C formal mutants             # mutant checks only
```

Mutant files are `formal/mutants/<family>__<name>.sed`. `run_mutants.sh` applies each one to its
generated netlist and expects a task to report "Assert failed" (for the host-link slices, "returned
FAIL"). It exits 1 if a mutant survives, and 2 if a sed script does not change its netlist (a bad
mutant) or no mutant is selected; the bad-mutant check runs before any solver.

## Block 5 LCU (`lcu`, docs/lcu.md, hw/lcu.mli)

**Disclosure.** The proofs lane did not read `hw/*.ml`, `sw/pgsim/`, `hw/test/` or `test/`. The
properties come from `docs/lcu.md`, `hw/lcu.mli`, `docs/engine.md`, `docs/chip.md`, and DESIGN 10
(the LCU_CFG bit positions, 10.1; the coordinator supplied DESIGN.md as a permitted source). The
generated `formal/build/lcu.v` was used only for its port list and to choose the kill-check
mutants. The proofs run on the generated netlist from `gen_verilog lcu`.

**Depth convention.** "Proven, k-induction, sby depth d" means `mode prove` with `depth d` in the
`.sby` file (the induction depth the log reports as passing). "Bounded, depth d" means `mode bmc` from
reset with `depth d`. "Cover" means `mode cover`; a cover row says which trigger lines were reached.

**Sentences** (the owner reviews the wording). Each row is one plain sentence.

| ID | Sentence | Status | How it is checked | Mutants killed |
| --- | --- | --- | --- | --- |
| L4a | While rst_n is low, the config, POLY and RXCFG reads, the CRC and the virtual pins are 0, dbg_flags is 0x00144000 (tx_level, rx_level and armed set), and the staging, P, T and I state is 0. | Proven, k-induction, sby depth 2 | `lcu_inv_harness.v`, `lcu_inv.sby prove` | none targeted |
| L4b | The staging count is never above 32, and the staged bits at and above the count are 0. | Proven, k-induction, sby depth 2 | `lcu_inv.sby prove` | `staging_limit_33` (killed by `lcu_rxlong bmc`, see the overrun row) |
| L4c | After a set_fire cycle the enable bits hold set_imm[3:0], and outside reset they change in no other cycle. | Proven, k-induction, sby depth 2 | `lcu_inv.sby prove` | `enable_skipped_on_clr` |
| L4d | ERR (pin 26) stays set until a CLR. | Proven, k-induction, sby depth 2 | `lcu_inv.sby prove` | `err_not_sticky` |
| L4e | A CLR returns the CRC to CRC_INIT and leaves the config (cfg_rd), POLY and RXCFG unchanged, and returns the state of lcu.md 4.0 (runs, levels, P, T, I, staging, ERR) to its reset values. The enables are not kept by CLR: the `set lcu` that carries CLR rewrites them, as L4c says. Not covered: a CLR in the same cycle as a host write to CFG, POLY, RXCFG or CRC (the check in L4h runs only when no write is in that cycle; lcu.md says a host CRC write wins over CLR, and that case is not checked). | Proven, k-induction, sby depth 2 (L4g and L4h in the same run); `bmc` (depth 12) | `lcu_inv_harness.v`, `lcu_inv.sby prove`, `bmc` | `clr_keeps_err`, `clr_cfg`, `clr_crc_zero` (by `lcu_inv bmc`), `clr_rxprev` |
| L4g | After every cycle, rx_prev_in (dbg bit 22) equals the sampled line bit s of that cycle (lcu.md 4.6), including in the cycle of a CLR. | Proven, k-induction, sby depth 2 | `lcu_inv_harness.v` (assertion from the cycle after reset) | `clr_rxprev` |
| L4f | Virtual pins equal their lcu.md 4.7 definitions exactly, read live from the config: SE0 (24), BITRDY (25), ERR (26), IDLE (27), STUFF_DUE (28), pins 29 to 31 zero, and LCU_CFG[31:28] equal pins 24 to 27. | Proven, k-induction, sby depth 2 | `lcu_inv.sby prove` | `se0_polarity`, `idle_drops_count`, `stuff_pin_first_half` |
| L4 cover | Each trigger is reached: ERR, staging count 32, STUFF_DUE, IDLE, SE0, CLR with ERR set, and an enable write. | Cover, reached (depth 40) | `lcu_inv.sby cover` (boolector) | n/a |
| Overrun | When a sampled bit arrives with the staging full and no IN, the bit is dropped, ERR is set in the next state, and the CRC still takes the bit (lcu.md 4.6, steps 2 and 3: the CRC step runs before staging, so the dropped bit is in the CRC). The staging never holds more than 32 bits. | Bounded, depth 140 (BMC, from reset), plus a cover (IDLE count 31, staging 32 and ERR reached at steps 128, 131, 135). The RX CRC is on in this run (CRC_EN, CRC_DIR 1, 5-bit non-reflected, init 0), and its ghost takes every delivered bit, including the dropped one | `lcu_rxlong_harness.v` (NRZ receive, the line held at 1; the counts are asserted against a ghost count from the cycle schedule, and the CRC against a serial ghost), `lcu_rxlong.sby bmc`, `cover` | `ovf_no_err` (`lcu_rxlong bmc`), `staging_limit_33` (`lcu_rxlong bmc`), `ovf_crc_skipped` (`lcu_rxlong bmc`) |
| IDLE | The idle count I counts DPLL wraps since the last edge, saturating at 31; an edge sets it to 0 (lcu.md 4.6, "Idle count"; ruling 13). IDLE (pin 27) = RX_EN AND (viol OR I >= (IDLE_BITS + 1) * 2). | Bounded, depth 48 with symbolic edges, for RX_RESYNC 1, PERIOD 64 and IDLE_BITS 1 only (`lcu_idle.sby bmc`; the ruling 13 early count with RX_RESYNC 0 is not modelled, so RX_RESYNC 0 and other IDLE_BITS are not covered; covers: IDLE high, and an edge that drops a count of 4 or more). Saturation at 31 is checked in the fixed-schedule run below, not here. Fixed-schedule run (`lcu_rxlong`, depth 140, no edges): I = min(max(0, (t-4)/4), 31) at cycle t; this formula holds only for that schedule (constant line, PERIOD 64, CLR at cycle 3) | `lcu_idle_harness.v` (ghost P and I with a free line; RX_RESYNC 1, IDLE_BITS 1), `lcu_idle.sby bmc`; `lcu_rxlong_harness.v` for saturation | `idle_edge_noreset` (`lcu_idle bmc`), `idle_nosat` (`lcu_rxlong bmc`), `idle_drops_count` (`lcu_inv bmc`) |
| S1 | For TX codes NRZI, NRZ and Manchester, STUFF_N from 1 to 7, STUFF_SAME 0 or 1, with STUFF_EN set and the config held since the last CLR, a stuff bit is sent exactly when the run is at least N, the stuffed bit is 0 (STUFF_SAME 0) or NOT the run value (STUFF_SAME 1), and the run never exceeds N, so the TX stream never holds more than N consecutive counted bits. | Proven, k-induction, sby depth 3 | Ghost run from the emitted stream (`lcu_stuff_harness.v`, `lcu_stuff.sby prove`). Invariants: the ghost run equals dbg tx_run; the stored Manchester stuff flag equals the due flag and the stored bit is the stuffed value; the second-half level is the stored bit XOR MANCH_INV. The configuration is checked by asserts (cfg_rd from cycle 2, enables from cycle 3), not assumed. The OUT may stall (out_proc free) and CLR may come at any cycle. **Excluded:** TX_CODE 3 (raw OUT; see S3 and S4), STUFF_N 0, TX_DIFF 1, CRC_EN 1 (the CRC is S3a and S4), and any config write after cycle 1. Covers: stuff bit sent with TX_CODE 0, 1 and 2 each; a stuff bit at N = 7; the run reaches N. | `stuff_due_inverted`, `stuff_threshold_plus1` (both by `lcu_stuff bmc`, depth 30) |
| S1-RX | For NRZ receive with STUFF_N and STUFF_SAME, ERR is set exactly when a bit at a due stuff position is not the expected stuff bit (0, or NOT the run value), and ERR stays as the ghost says. | Bounded, depth 96 (BMC), about 22 bits sampled (one per 4 cycles from cycle 6); cover at depth 96 | Ghost unstuff from the free line bits (`lcu_rxerr_harness.v`, `lcu_rxerr.sby bmc`, `cover`). The schedule counter saturates at 255 (no wrap). | `rx_stuff_error_never` |
| S2 | For three fixed configurations, NRZI (NRZI_ONES 0, stuffing at 6), NRZ with STUFF_SAME at 5, and Manchester (MANCH_INV 0, no stuffing), each at PERIOD 64 with RX_RESYNC 1, one frame, a fixed OUT spacing and one fixed sampling phase: the data bits the receiver stages, in order, are the data bits the transmitter shifted out, with every stuff bit removed, and ERR is never set. | Bounded, depth 96 (BMC) per code in CI: 16 delivered bits reached (cover). Depth 160 for all three codes as a manual run (`make loop_slow`): NRZI PASS 20 s, NRZ5 PASS 19 s, Manchester PASS 13 s. The count of delivered bits at depth 160 is not measured here | Two LCUs, the transmitter's coded line registered into the receiver's RX pin, free data bits; a ghost queue of sent data bits (`lcu_loop_harness.v`, `lcu_loop.sby nrzi, nrz5, man`). Covers: 16 bits delivered per code (`cover_*`); a stuff bit sent before the 16th delivered bit (NRZI and NRZ, `cover`). The check also asserts at most 3 bits in flight. | `nrzi_polarity` (NRZI), `manch_accept_never_timed` (Manchester) |
| S3a | For any POLY, width 1 to 32, reflection and initial value, the hardware's serial CRC step equals the textbook LFSR step, for both directions. The TX side (CRC_DIR 0) is proven, k-induction, sby depth 2. The RX side (CRC_DIR 1) is bounded at depth 40. | TX: proven, k-induction, sby depth 2. RX: bounded, depth 40. RX k-induction was tried at k = 2, 4 and 8 and fails on the RX sampling assertion from an arbitrary start state (not closed; left bounded) | `lcu_crcstep_harness.v`, `lcu_crcstep.sby prove` (TX), `rx` (RX, bounded), `rx_prove`, `rx_prove4`, `rx_prove8` (RX induction, manual). Config read-back is asserted, not assumed. Covers: `cover_tx` and `cover_rx` (three triggers each). | none targeted |
| S3b | For each catalogue configuration (fixed POLY, width, reflection, initial value), for any message of up to 32 symbolic bits (CRC-32: up to 8 bits), the serial CRC after L bits equals the combinational GF(2) remainder reference. | Bounded, depth 40 (every L covered): CRC-5 61 s, CRC-7 12 s, CRC-15 558 s, CRC-16 505 s, all up to 32 bits. CRC-32 up to 8 bits: PASS at depth 40 in 639 s (solver clock). CRC-32 up to 16 bits and up to 32 bits were not run to completion | `lcu_crc_fixed.v`, `lcu_crc_fixed.sby bmc` (`MAXL8` for the 8-bit CRC-32 task), run by `make crc_slow` (manual or nightly, not in CI). | none |
| S3c | Feeding "123456789" through the TX CRC gives the catalogue check values: CRC-5/USB 0x19, CRC-16/USB 0xB4C8, CRC-32 0xCBF43926, CRC-15/CAN 0x059E, CRC-7/MMC 0x75 (after the final XOR where the catalogue has one). Raw OUT PINS only, not a coded line code. | Bounded, depth 80 (BMC); the fed==72 point is reached at cycle 76, and a cover at depth 120 reaches it | `lcu_crc_check.v`, `lcu_crc_check.sby` (five BMC tasks and `cover`). A wrong check value (0x18 for CRC-5) fails, so the passes are not vacuous. | `crc_form_select`, `crc_bit0_cleared` |
| S4 | The CRC is fed by exactly the bits that lcu.md 4.4 and 4.6 name. TX: the CRC equals the ghost CRC over data bits only, with no stuff bits, the second half only for Manchester, and nothing from a stalled OUT. RX: the CRC equals the ghost CRC over the delivered, unstuffed bits only. | Bounded: TX depth 40, RX depth 48 (BMC); covers at the same depths. **Exclusions.** TX: TX_CODE 3 is assumed away (`lcu_feed_harness.v`, the coded codes only); CLR only at setup (cycle 3); OUT attempted every cycle from cycle 4; the TX ghost takes the stuff indicator from the DUT's stuff_out (the stuffing itself is S1). RX: NRZ only, PERIOD 64, RX_RESYNC 1, with a slot-synchronous line (one line bit per sample slot); no RX overrun case (the overrun CRC is in the overrun row, not here) | `lcu_feed_harness.v` (TX: free stalls, stuff bits and codes; RX: a slot-synchronous line with the ghost unstuff), `lcu_feed.sby tx`, `rx`, `cover_tx`, `cover_rx`. | `crc_incl_stuff`, `crc_manch_first`, `crc_ignores_stall` (`lcu_feed tx`), `rxcrc_stuffbit` (`lcu_feed rx`) |

**What the CRC rows establish (not a general correctness proof).**
1. S3a proves, by k-induction at sby depth 2, that the hardware's serial step equals the textbook LFSR step for every POLY, width, reflection and initial value, in the TX direction. The RX direction is bounded at depth 40 (its induction did not close).
2. That an LFSR computes the polynomial remainder of the message is a textbook fact (cited: W. W. Peterson and D. T. Brown, "Cyclic codes for error detection", Proc. IRE, 1961), not proven here.
3. S3b checks the remainder by bounded proof (depth 40), for the listed catalogue polynomials, up to 32 message bits for CRC-5, CRC-7, CRC-15 and CRC-16, and up to 8 bits for CRC-32.
4. S3c checks the five catalogue check values on raw OUT PINS.
5. S4 checks which bits enter the CRC, bounded (TX depth 40, RX depth 48).

Nothing here proves the CRC correct for all polynomials. The general claim would need items 1 and 2 with an unbounded remainder proof, which was not closed.

**Tried, did not close (general harness, `lcu_crc.sby`).** A single BMC with a symbolic POLY, width, reflection and initial value (`lcu_crc_harness.v`) was not closed. The long-division reference was killed at step 9 after about 6 minutes at depth 20 (boolector, 425 MB). The closed-form table reference (x^k mod G) was killed at step 8 after about 6 minutes at depth 20 and at depth 10 after about 4 minutes. The nonlinear POLY terms make the solver stall. The file stays in the repo at depth 10 and is not in CI or `make crc_slow`.

**Scope of each row (what the harness proves, and what it does not).**
- S1: the TX stuffing bound for the three coded TX codes, with the exclusions listed in its row.
- S2: three fixed configurations, one frame, one fixed phase, about 16 delivered bits checked at depth 96. It does not cover USB-style SYNC or EOP, other STUFF_N values, jitter, drift, or phase changes.
- S3: the CRC step and remainder on raw OUT PINS only (TX_CODE 3 for S3c), not on any coded line code.

**Runtimes** (WSL, `-P 4` for the LCU parallel runs; each sby process under a 1 GB cap in the parallel
runs, so the parallel peak is about 4 GB; the sequential tasks under the 1.5 GB cap): `make prove` 1278 s
wall on the final run (the full and cut LCU groups in parallel, 32 and 34 tasks; the total also includes
the other blocks' tasks, which run one at a time, and the LCU-only time was not measured separately);
`make mutants` 159 s wall (the existing families, the 25 full-netlist mutants and the 4 cut mutants,
all in parallel where they are LCU). Manual: `make crc_slow` (S3b, not in CI) and `make
loop_slow` (S2 depth 160, all three codes).

**Mutant kill table.** `formal/run_lcu_mutants.sh` applies each `formal/mutants/lcu__*.sed` to
`build/lcu.v` (one line changed, checked), runs the listed tasks, and counts a kill only when a task
ends with `DONE (FAIL` (a counterexample from reset, in a BMC or in the basecase of a proof). `DONE
(UNKNOWN` (an induction failure) is not a kill, and neither is an ERROR. The unmutated netlist must
pass every task first. Result of the strict run: 25 of 25 full-netlist mutants killed, and 4 of 4
shipped-netlist mutants killed (below), 0 survived; 29 strict kills in all.

**Shipped netlist (cuts 1 and 2, ruling 19).** The chip ships with cuts 1 and 2 on all three SMs, so
these properties run also on `build/lcu_cut.v` (`gen_verilog --lcu-period-bits 16 --no-manch-rx lcu`;
the flags are in the RTL on b5-integ, merged into this branch). `formal/run_lcu_prove.sh cut` runs, on that
netlist, every property that does not need the Manchester receiver, each task as a parallel job:
L4 (`lcu_inv`: prove, bmc, cover), S1 (`lcu_stuff`: prove, bmc, cover), S3a (`lcu_crcstep`: prove, rx,
covers), S3c (`lcu_crc_check`: five tasks, cover), S4 (`lcu_feed`: tx, rx, covers), overrun and CRC
(`lcu_rxlong`: bmc, cover), IDLE (`lcu_idle`: bmc, cover), rxerr (`lcu_rxerr`: bmc, cover), S2 for NRZI
and NRZ5 (`lcu_loop`: bmc, covers), and the two cut properties below. Result: 33 of 33 PASS. Not run on
the cut netlist: S2 Manchester (`lcu_loop man`), which needs the receiver cut 2 removes, and S3b (manual
only, as before). The harnesses are the same files; only the netlist changes.

| ID | Sentence | Status | How it is checked | Mutants killed |
| --- | --- | --- | --- | --- |
| CUT1 | On the shipped netlist, an LCU_RXCFG write of any word `w` at cycle 1 reads back as `w AND 0x00FFFF1F` (lcu.md 9, cut 1: PERIOD in unsigned 12.4 at [23:8], bits [27:24] read 0 and ignore writes). | Bounded, BMC depth 6 from reset (`lcu_cut1_harness.v`, `lcu_cut.sby cut1`); `w` is an anyconst | `lcu_cut.sby cut1` | `cut1_mask` (write mask 0x00FFFF3F, net `_79`) |
| CUT1P | On the shipped netlist, the 17-bit P (lcu.md 4.6 step 3, modulo 2^17) takes one step per cycle for every PERIOD in the full 16-bit range (RXCFG [23:8]) and every P value: P = (Pe + 16) mod 2^17, with Pe = 0 on an edge (RX_RESYNC 1), and on a wrap (Pn >= PERIOD) P = (Pn - PERIOD) mod 2^17 (lcu.md 9, cut 1). | Bounded, BMC depth 6 from an arbitrary state, not from reset: P >= 2^16 is not reachable from reset in this depth, so the start is arbitrary and each cycle is checked against the step on the previous cycle's P, edge and PERIOD (`lcu_cut1p_harness.v`, `lcu_cut.sby cut1p`). This is a one-step transition check, not a k-induction proof: the induction step has an unconstrained cycle counter and gives UNKNOWN | `lcu_cut.sby cut1p` | `cut1_p_bit16_lost` (P after a wrap keeps only 16 bits, net `_879`) |
| CUT2 | On the shipped netlist, RX_CODE 2 decodes exactly as RX_CODE 0, for any MANCH_INV and any STUFF_EN (with STUFF_N 3 and STUFF_SAME 0 only; other STUFF_N and STUFF_SAME are not covered): each sample `r` is delivered as `d = r`, `rx_level` follows each sample, `sampled` follows the DPLL, `armed` = 1, `viol` = 0 and T = 0 (lcu.md 9, cut 2; ruling 16). The CRC over the delivered bits equals the ghost over the samples, so `d = r` is checked as a bit sequence. | Bounded, BMC depth 48 from reset, with a ghost DPLL (RX_RESYNC 1, PERIOD 64), a free line, and MANCH_INV and STUFF_EN as anyconst; the ghost models the RX unstuffing (a dropped stuff bit is not in the CRC, rx_level still follows it) and the rx run (`lcu_cut2_harness.v`, `lcu_cut.sby cut2`); covers at depth 48: a sample of 0, a 1 after a 0, an edge while a sample is pending, a dropped stuff bit, and a dropped stuff bit that is a 1 (`cover_cut2`, all reached) | `lcu_cut.sby cut2`, `cover_cut2` | `rxcode2_as_nrzi` (RX_CODE 2 routed to the NRZI decoder, net `_252`), `cut2_manch_inv_leak` (RX_CODE 2 XORs MANCH_INV into d, net `rx_bit`) |

| Mutant | Netlist change | Killed by (strict: DONE (FAIL) |
| --- | --- | --- |
| clr_rxprev | CLR clears rx_prev_in | lcu_inv bmc |
| clr_cfg | CLR also clears the config | lcu_inv bmc |
| clr_crc_zero | CLR sets the CRC to 0, not CRC_INIT | lcu_inv bmc |
| clr_keeps_err | CLR does not clear ERR | lcu_inv bmc |
| stuff_due_inverted | due flag inverted | lcu_stuff bmc |
| stuff_threshold_plus1 | due when len > N | lcu_stuff bmc |
| nrzi_polarity | NRZI toggles on 0 instead of 1 | lcu_loop nrzi |
| manch_accept_never_timed | Manchester edge never accepted by timing | lcu_loop man |
| crc_form_select | reflection select inverted | lcu_crc_check crc5 |
| crc_bit0_cleared | CRC bit 0 cleared | lcu_crc_check crc16 |
| err_not_sticky | ERR cleared without CLR | lcu_inv bmc |
| enable_skipped_on_clr | enables not written on CLR | lcu_inv bmc |
| staging_limit_33 | staging limit 33 | lcu_rxlong bmc |
| idle_drops_count | IDLE without the count term | lcu_inv bmc |
| idle_nosat | IDLE wraps instead of saturating at 31 | lcu_rxlong bmc |
| ovf_no_err | staging overrun does not set ERR | lcu_rxlong bmc |
| se0_polarity | SE0 pin with the wrong polarity | lcu_inv bmc |
| stuff_pin_first_half | STUFF_DUE without the first-half term | lcu_inv bmc |
| rx_stuff_error_never | RX stuffing error never raised | lcu_rxerr bmc |
| crc_incl_stuff | TX CRC also takes stuff bits | lcu_feed tx |
| crc_manch_first | TX CRC takes the Manchester first half too | lcu_feed tx |
| crc_ignores_stall | TX CRC takes a stalled OUT | lcu_feed tx |
| rxcrc_stuffbit | RX CRC takes stuff bits | lcu_feed rx |
| ovf_crc_skipped | RX CRC does not take the overrun-dropped bit | lcu_rxlong bmc |
| idle_edge_noreset | IDLE is not reset by an edge | lcu_idle bmc |
| cut: cut1_mask | shipped netlist: RXCFG write mask keeps bit 5 | lcu_cut cut1 |
| cut: rxcode2_as_nrzi | shipped netlist: RX_CODE 2 decodes as NRZI | lcu_cut cut2 |
| cut: cut2_manch_inv_leak | shipped netlist: RX_CODE 2 XORs MANCH_INV into d | lcu_cut cut2 |
| cut: cut1_p_bit16_lost | shipped netlist: P loses bit 16 after a wrap | lcu_cut cut1p |

**Harness note (S2, depth 160).** The first Manchester depth-160 run failed at step 134. The cause was in
the harness, not the LCU: its 7-bit time counter wrapped at 128, which restarted the setup writes and
the CLR at t = 1 to 3 and gated the OUTs off for four cycles. The counter now saturates at 255. The
rerun passes for all three codes. Depth 96 never reaches the wrap, so the CI results are unchanged. The
RX error harness (`lcu_rxerr`) had the same 7-bit counter and was changed the same way; its depth is
96.

**Open items.** The general serial-vs-combinational CRC is not proven (see the CRC claim above). S3b is
not in CI; it runs under `make crc_slow`. CRC-32 with up to 16 or 32 bits did not finish at depth 40.
S2 is proven bounded at depth 96 in CI and at depth 160 for all three codes as a manual run; the
number of delivered bits at 160 is not stated.
