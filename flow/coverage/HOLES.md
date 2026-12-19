# Coverage holes, block 6 Flow lane

> Ruling 16 (2026-12-18): the official block 6 figures come from the final corpus in
> flow/coverage/REPRODUCE.md (cocotb suite on main 1e48200 with COVERAGE_VCD=1, plus Model-A's
> two final campaigns, N=300, seed bases 30000 and 31000). The lockstep 66, cocotb 139 and
> campaign 1 to 3 corpora below are superseded and kept as history only.

Corpus: the shipped-config subset of the model lane's VCDs (commit 55993b5): 66 files, 6 chip and 60 pio_block, all with num_sms=3, lcu=true, cut=true, imem_depth=64. All 66 pass the output comparison (replay rc 0) and are merged. Coverage is for the shipped netlist src/polyglot.v only. Skipped as other configs (cannot match this netlist): chip 56 of 62 (num_sms=3 imem 32, 16; num_sms=4, 15; num_sms=3 lcu=false, 15; num_sms=3 lcu=true cut=false, 6; 1 and 2 SMs, 4), pio_block 1187 of 1247 (num_sms=4 lcu=false, 539; num_sms=1 lcu=false, 500; num_sms=4 cut=true, 75; num_sms=1 cut=true, 73).

Exclusions applied: CONST, UNOBS and UNSUP as in exclusions.txt. Points excluded this way are not listed here.

## Coverage (raw / excl. CONST / excl. CONST+UNOBS; line)

| instance | toggle | line |
| --- | --- | --- |
| sm | 91.49 / 94.97 / 95.20 | 97.72 |
| sm_0 | 86.68 / 89.98 / 90.20 | 98.17 |
| sm_1 | 85.38 / 88.63 / 88.84 | 98.63 |
| sm.lcu | 86.59 / 95.63 / 95.63 | 71.83 |
| sm_0.lcu | 82.25 / 90.84 / 90.84 | 69.01 |
| sm_1.lcu | 80.23 / 88.61 / 88.61 | 71.83 |

The 95% per-instance target is not met: sm_0 and sm_1 are below it, and all three LCUs are below it.

## Uncovered toggle points, by register or function (count = instance, signal, bit, direction)

Counts per instance: sm 232, sm_0 476, sm_1 542, sm.lcu 49, sm_0.lcu 105, sm_1.lcu 131 (1535 in total).

| group | sm | sm_0 | sm_1 | contract | stimulus that hits it |
| --- | --- | --- | --- | --- | --- |
| CLKDIV integer and fraction, phase carry | 40 | 31 | 27 | engine.md (clock divider; phase in 1/256 cycle) | CLKDIV INT in 256 to 65535 (bits 8 to 15), and FRAC bits 1, 4, 6, 7, both directions, with CLKDIV_RESTART |
| PINCTRL fields | 12 | 1 | 0 | chip.md 8.1 line 246 (reset 0x14000000, mask 0xFFFFFFFF, RP2040 layout) | OUT_BASE 0 to 31 (bits 0 and 1 on sm, bit 2 on sm_0); SET_BASE and SIDESET_BASE covering bits 5, 7, 8, 10, 11; IN_BASE bit 18; OUT_COUNT bit 25; SET_COUNT bit 27; SIDESET_COUNT bits 29 and 31 |
| EXECCTRL | 13 | 0 | 2 | chip.md 8.1 line 242 (write mask 0x7FFFFF9F; bits 5, 6 and 31 excluded) | STATUS_N bits 1 and 4; WRAP_BOTTOM bit 11; WRAP_TOP bits 14 to 17 (wrap top 16 to 31); JMP_PIN bits 25, 26, 28 (JMP_PIN 0 to 31); SIDE_PINDIR bit 29; SIDE_EN bit 30; OUT_STICKY bit 17 set and clear |
| SHIFTCTRL | 10 | 5 | 6 | chip.md 8.1 (mask 0xFFFF0000); chip.md 8.2 line 277 (FJOIN flush) | PULL_THRESH bits 25 to 29 (thresholds 1 to 31, and 0 for 32); PUSH_THRESH bit 23 (threshold 8 to 31); OUT_SHIFTDIR bit 19; FJOIN_RX and FJOIN_TX bits 30 and 31 cleared (1 to 0) with FIFO data present |
| FIFO level bit 3 (tx_level, rx_level) | 0 | 0 | 1 (rx_level) | chip.md 8.2, FJOIN | 8 pushes into a 4-deep FIFO joined to 8 (FJOIN_TX), then 8 pops; both directions |
| Pin direction and level (dir_*, lvl_*, pin_*, in_sel) | 45 | 252 | 295 | engine.md (pin levels, PINDIRS), chip.md 9.1 (pad mapping) | Each SM's OUT, SET and SIDESET base swept 0 to 31 with a program that drives every pin high and low; WAIT GPIO and JMP PIN on every input pin 0 to 31 with pins_in toggled per pin; pin direction set and cleared for each pin |
| Side-set (ss_*) | 74 | 98 | 74 | engine.md 8 (ss_nbits up to 6, the enable bit) | SIDESET_COUNT 1 to 5 (plus the enable bit), optional and non-optional, SIDE_PINDIR on and off, side-set values covering all bits |
| IRQ (irq_set, irq_clr, latch) | 24 | 32 | 44 | chip.md 8.1 (IRQ RW1C, IRQ_FORCE); engine.md IRQ flags | IRQ set 0 to 7 (local and relative), IRQ_CLR of each flag, IRQ_FORCE, WAIT IRQ on each flag |
| Execution path (out, mov, pc, delay, pull/push) | 11 | 33 | 70 | isa.md (instruction encodings); engine.md 2 to 8 | OUT with bit counts 1 to 32 into X, Y and PC; MOV from each source; delay 0 to 31; PULL and PUSH, blocking and non-blocking, with autopull and autopush; JMP on each condition |
| LCU interface registers (lcu_p, lcu_flags, lcu_i, lcu_stage, lcu_rxcfg_rd, lcu_crc_rd) | 3 | 20 | 20 | lcu.md 3, 4.6 (DPLL P is 17 bits under cut 1), 9 | DPLL phase P bit 15 needs PERIOD ≥ 2048.0 cycles (12.4 field, lcu.md 9 cut 1), so a slow-bit LCU run; flags and stage bits need receive and transmit frames that exercise each state (lcu.md 3, 4.7) |
| LCU sub-model: dm, stuff_out, stuff_due_tx, v28, vpins, crc, in_val, dbg_* | 0 | 4 | 4 | lcu.md 4.6, 4.7 (virtual pins 24 to 28; STUFF_DUE is pin 28) | OUT_BASE 0 to 31 on every SM (dm); bit stuffing with STUFF_DUE on pin 28 on SM 1; RX_PIN 0 to 31 with an input level sweep (vpins 4, in_val); CRC direction bit 11 |
| LCU instance: sm.lcu, sm_0.lcu, sm_1.lcu | | | | | |

Hole points inside the LCU instances, by signal (instances in brackets):
- sm.lcu 49: dm bits 1, 4 to 7, 9 to 12, 14 to 17, 19, 21, 23, 24, 26, 27, 30, 31 and dbg_stage 31, dbg_p 15.
- sm_0.lcu 105: dm bits 0, 2, 3, 8, 13, 18, 22, 25, 28, 29, dbg_flags 10, 11 to 17, dbg_p 15, coded_m2, coded_proc, man_first_proc, out_base 2, rxcfg_q 23, rxcfg_rd 23, stuff_due_tx 0, stuff_out 0, stuff_out_0 0, tx_run_en 0, v28 0, vpins 4, vpins_0 4.
- sm_1.lcu 131: dm bits 0 to 3, 8 to 30 (partial), dbg_flags 11 to 17, dbg_i 4, dbg_p 14 and 15, dbg_stage 29, crc 11, in_val and in_val_0 14 to 17 and 23 to 30, stuff_due_tx 0, stuff_out 0, stuff_out_0 0, v28 0, vpins 4, vpins_0 4.

## Uncovered lines

- sm: 5 lines (polyglot.v lines 4811, 4819, 4825, 4853, 4857), sm_0: 4 (4809, 4845, 4855, 4857), sm_1: 3 (4823, 4831, 4835). These are case arms of the sm module's select. Their select value and contract meaning are not yet named: this needs a netlist-to-name mapping before directed cases can be written. Open.
- sm.lcu 40, sm_0.lcu 44, sm_1.lcu 40 uncovered lines, in two case blocks of the lcu module (polyglot.v lines 2068 to 2112 and 2337 to 2383, arms for values 8 to 31). The checker's mapping says these are the RX_PIN sweep 0 to 31 and the matching SE0 mux arms (lcu.md 4.6, 4.7). Not verified here: open.

## Open items

- The stimulus column is written from the contract sections cited. It is not yet tied to directed case names in Model-A's generators.
- Line holes in sm and the LCU blocks above are not named from the contract. Both need a mapping from polyglot.v line numbers to named signals.
- The 40 pio_block failing outputs from the earlier corpus are resolved (reset-state rule, commit 4854beb). They are no longer holes.

## Reset windows in the corpus (what the reset rule tests)

- 165 reset windows over the 66 files: 66 start-of-file windows (chip 6, pio_block 60) and 99 mid-file windows (chip 9, pio_block 90).
- Only the 99 mid-file windows test asynchronous assertion against the synchronous reset path. The 66 start-of-file windows are trivial: the replay starts in reset and nothing is asserted mid-run.
- Reference inside the window: the reference for non-zero-reset outputs is the first recorded cycle inside the window, after the falling edge, where the recorded zero-reset outputs are 0. Where no such cycle exists, the window is checked against the contract zeros only: 12 windows (chip 8 of 15, pio_block 4 of 150). Those windows still check the zero-reset outputs and MISO on every reset cycle.
- Mismatches outside reset cycles: 0 in all 66 files.

## Three-way coverage and cocotb replay (2026-12-18)

Replay of the cocotb corpus (b6-tests eae0f41, 126 VCDs, shipped netlist, out_uo_out / out_uio_out / out_uio_oe): 118 OK, 8 FAIL. The 8 failures are all test_i2c_target_* (addr_nack_100k, foreign_address_silent_100k and _400k, stretch_while_tx_empty, write_100k, write_400k, write_read_100k, write_read_400k). Each shows uio_oe recorded 0x8 where the replay gives 0x0, at a non-reset cycle (rst_n = 1; cycle 28349 for the 100k runs, 22965 for the 400k runs; the 400k runs also show uo_out mismatches). These are open: the cause is not yet decided between the netlist and the recording.

Toggle % excl. CONST+UNOBS (raw in brackets); line % in the last column.

| instance | lockstep 66 (pio_block top, 60 pio VCDs) | lockstep chip (polyglot top, 6 VCDs) | cocotb (polyglot top, 126 VCDs) | both (polyglot top) |
| --- | --- | --- | --- | --- |
| sm | 95.20 (91.49), line 97.72 | 70.04 (67.30), line 80.82 | 74.98 (75.04 excl C, 72.41 raw), line 86.30 | 83.16 (80.27), line 89.95 |
| sm_0 | 90.20 (86.68), line 98.17 | 58.24 (56.05), line 79.00 | 48.87 (46.96), line 79.45 | 66.06 (63.56), line 84.93 |
| sm_1 | 88.84 (85.38), line 98.63 | 80.41 (77.36), line 81.74 | 31.56 (30.33), line 71.23 | 82.96 (79.80), line 84.93 |
| sm.lcu | 95.63 (86.59), line 71.83 | 79.71 (72.17), line 64.79 | 81.76 (74.03), line 59.15 | 86.82 (78.60), line 66.20 |
| sm_0.lcu | 90.84 (82.25), line 69.01 | 83.22 (75.35), line 64.79 | 60.27 (54.57), line 59.15 | 86.47 (78.29), line 66.20 |
| sm_1.lcu | 88.61 (80.23), line 71.83 | 82.88 (75.04), line 66.20 | 23.29 (21.09), line 56.34 | 83.73 (75.81), line 66.20 |

The lockstep chip column and the cocotb column are chip-level runs, so the sm instances there are under TOP.polyglot.pio_block; the lockstep 66 column is the 60 pio VCDs (TOP.pio_block). The two tops cannot be merged by instance name, so the lockstep 66 total is not one merged number. Only sm (95.20) and sm.lcu (95.63) reach 95% toggle, and only in the lockstep 66 pio column. sm_0, sm_1, sm_0.lcu and sm_1.lcu are below 95% in every column.

The full hole list for the 'both' run is not inlined here (about 6,000 lines). It is generated by `cov_report.py MERGED.dat --holes-out F`, from `merged_both_polyglot.dat` in the flow scratch directory.

## i2c_target stimulus ambiguity (ruling 14, 2026-12-18)

The 8 test_i2c_target_* cocotb recordings that diverge (see the three-way section) are a stimulus-timing ambiguity in that test's BFM, not a netlist or replay bug. Ruling 14: the default convention stays; Model-B moves the i2c_target BFM's input changes off the clock edge and adds an `edge_aligned_inputs=N` header comment. The re-recorded files are expected to replay with 0 mismatches. Until then the 8 are excluded from coverage (ruling 13); a diverging replay adds nothing.

Evidence (test_i2c_target_write_100k, iverilog FST against a Verilator --trace replay of the same stimulus; tools in flow/coverage/i2c_trace_gen.py, i2c_trace_compare.py and edge_exp.py):
- The convention check passes on all 126 files: the converter samples the pre-edge value at each rising edge, with 0 mismatches.
- Reset release (raw edge 4): pio_block.sm, sm_0 and sm_1 wait_bit and jmp_cond_val differ (iverilog 1 and 0, Verilator 0 and 1). They are assigned in always @* blocks, and both simulators read them with x-selected case defaults. pio_block.sm.word is all x in the iverilog FST from t=0 to at least 90000 ps (reset release at 83330 ps), so the case selectors are x and the default arms give wait_bit=1 and jmp_cond_val=0. In Verilator IMEM is 0 before a program is loaded, which gives the opposite values. chip.md section 10 says IMEM is not reset, so this difference is benign. The same six values differ in the passing test_spi_controller_mode0_1mhz.
- Flop level: the first flop difference is at raw edge 23223, in the input synchroniser flops pio_block.in_r1 to in_r3 (iverilog 33019, Verilator 33023; bit 2, the SCL/SDA bit of uio_in). It repeats at 23523, 23823 and 24724, each at an edge-aligned uio_in change. The first SM-state flop difference is at raw edge 24727 (sm.delay_q, sm.imem_stall_q, sm.pc_q), after the 24724 input-flop difference. The first output-visible difference is at raw edge 28349 (pins_oe), which matches the cocotb uio_oe mismatch. In the passing SPI run the input-flop difference appears once (raw edge 4525) with no SM-state or output effect.
- Experiment (edge_exp.py, default rule unchanged): with edge-aligned changes applied at their own edge, the 8 files pass. The same experiment breaks 4 of 20 sampled passing files (spi_target_mode0_1mhz and mode1_5mhz, usb_dev_keep_alive_ignored, usb_dev_out_zero_length_acked), so the rule is not changed.

## Points credited only by pio_block-top stimulus (2026-12-18)

The pio_block-top replays (60 shipped pio VCDs) hit 26,593 toggle points in the renamed union; the chip-level runs (6 lockstep chip + 118 cocotb) hit 24,160. 4,420 points are hit only by pio_block-top stimulus. These are reachable in the chip, because the same module is instantiated in polyglot, so they count in the union. Per instance (module-context names, before the chip-context classification of ruling 15): sm_0 1,313; sm 711; sm_1 584; sm_0.lcu 110, sm.lcu 132, sm_1.lcu 107; fifo_join_0 249, fifo_join_1 261, fifo_join 42; sm_0.clkdiv_dbg 48, sm_1.clkdiv_dbg 34, sm.clkdiv_dbg 7; sm.decode 11, sm_0.decode 29, sm_1.decode 17; other 765 (pio_block-level signals).

## Chip-context coverage (ruling 15, official measure)

Classification: flow/coverage/chip_context.py on the polyglot netlist (chip_context.yss). CONST and UNOBS are structural in the shipped chip. The module-context table (exclusions.txt) is kept beside it as a secondary column. Line coverage is unchanged by the classification and is reported once, from the module-context run. Union: lockstep 66 (renamed) plus cocotb 118.

| instance | points | CONST | UNOBS | chip raw | chip excl CONST | chip excl CONST+UNOBS | module raw | module excl CONST | module excl CONST+UNOBS | line |
|---|---|---|---|---|---|---|---|---|---|---|
| sm | 5074 | 82 | 60 | 93.91 | 95.45 | 96.17 | 93.91 | 97.36 | 97.35 | 98.63 |
| sm_0 | 5074 | 82 | 60 | 88.85 | 90.30 | 91.04 | 88.85 | 92.23 | 92.37 | 98.63 |
| sm_1 | 5074 | 82 | 60 | 90.70 | 92.19 | 92.94 | 90.70 | 94.15 | 94.30 | 99.09 |
| sm.lcu | 1290 | 40 | 52 | 87.44 | 90.24 | 92.82 | 87.44 | 96.58 | 96.58 | 78.87 |
| sm_0.lcu | 1290 | 40 | 52 | 85.74 | 88.48 | 90.98 | 85.74 | 94.69 | 94.69 | 76.06 |
| sm_1.lcu | 1290 | 40 | 52 | 82.87 | 85.52 | 87.90 | 82.87 | 91.52 | 91.52 | 77.46 |

Module-context CONST and UNOBS counts for the sm instances are 186 and 12, and for the LCUs 122 CONST. The chip-context denominators are larger, because points that the module exclusions removed now count.

Examples (chip context): sm CONST sm_num[0], sm_num[1], dbg_cnt[14]; sm UNOBS execctrl[31], in_sel[24], in_sel[25]; sm.lcu CONST vdd[0], gnd[0], vpins_0[5]; sm.lcu UNOBS pins[24], pins[25], pins[26]. The sm_0 and sm_1 examples match sm; the LCU examples match sm.lcu.

Sanity checks: lcu.pins[24..31] is UNOBS (dangling in the netlist; the LCU reads pins[23:0]); the chip ties them to 0, so both labels exclude them. sm_0.lvl_new_val[20] is not UNOBS: it reaches the outputs through the register read pmux (PAD_OUT and PAD_OE over MISO, chip.md section 8). pins_out[0..14] and pins_out[15] are in the cone for the same reason. 263 CONST-classified points are hit by pio_block-top stimulus only; the chip-level runs hit none of them.

Hole groups, chip context (uncovered, not CONST or UNOBS; signal, direction, bits):
- sm_0 (SM1): ss_lvl_val 0->1 x19 and 1->0 x19; dir_eff_val and dir_new_val 0->1 and 1->0 x18 each; shiftctrl 0->1 and 1->0 x16 each; lcu_rxcfg_rd 0->1 and 1->0 x11 each; clkdiv_int 1->0 x10; dir_eff_mask and dir_new_mask 0->1 and 1->0 x10 each.
- sm_1 (SM2): lvl_new_val 1->0 x22 and lvl_eff_val 1->0 x22; lvl_new_val and lvl_eff_val 0->1 x21 each; shiftctrl 0->1 and 1->0 x16 each; lcu_rxcfg_rd x11 each; ss_dir_val x11 each; ss_lvl_val x9 each; dir_eff_val and dir_new_val x8 each.
- sm_0.lcu: dm 0->1 x31 and 1->0 x31; rxcfg_q x11 each; rxcfg_rd x11 each; dbg_flags x1 each.
- sm_1.lcu: dm 1->0 x31 and 0->1 x30; in_val 1->0 x12 and in_val_0 1->0 x12; rxcfg_q x11 each; rxcfg_rd x11 each; in_val and in_val_0 0->1 x6 each; dbg_flags x2 each.

Run: `coverage_report.sh MERGED.dat FLAT.json OUTDIR` (primary chip_context.txt, secondary module_context.txt).

## Full union with Model-A campaign 1 (2026-12-18)

Union: lockstep 66 (pio renamed to the chip prefix) + cocotb 118 + the 8 re-recorded i2c_target files + campaign 1 (306 VCDs, b6-model-a 7cd7afc, seeds 20000+i, shipped config, old generator). Campaign replay: 306 selected, 306 OK, 0 failed, 0 rejected, outputs checked in all 306, 13,711,133 cycles.

| instance | toggle excl CONST+UNOBS | raw | excl CONST | previous excl CONST+UNOBS | line |
|---|---|---|---|---|---|
| sm | 98.52 | 96.20 | 97.78 | 96.17 | 100.00 |
| sm_0 | 96.33 | 93.99 | 95.53 | 91.04 | 100.00 |
| sm_1 | 97.87 | 95.49 | 97.06 | 92.94 | 100.00 |
| sm.lcu | 92.99 | 87.60 | 90.40 | 92.82 | 100.00 |
| sm_0.lcu | 90.98 | 85.74 | 88.48 | 90.98 | 100.00 |
| sm_1.lcu | 89.23 | 84.11 | 86.80 | 87.90 | 100.00 |

Line coverage is 100% for all six instances in this union (module-context line counts; line points do not depend on the classification).

Hole groups for the instances under 95% (chip context, uncovered, not CONST or UNOBS):
- sm.lcu: dm 0->1 x19 and 1->0 x19; rxcfg_q x11 each; rxcfg_rd x11 each; dbg_flags x1 each.
- sm_0.lcu: dm 0->1 x31 and 1->0 x31; rxcfg_q x11 each; rxcfg_rd x11 each; dbg_flags x1 each.
- sm_1.lcu: dm 1->0 x31 and 0->1 x30; rxcfg_q x11 each; rxcfg_rd x11 each; in_val and in_val_0 1->0 x7 each, 0->1 x4 each; dbg_flags x1 each.
sm_0 (96.33) and sm_1 (97.87) are above 95 in this union. The sm_0 and sm_1 groups that remain are shiftctrl x16 each direction and lcu_rxcfg_rd x11 each direction.

## Reset flops folded as constant (2026-12-18)

chip_context.py now folds a reset flop bit to a constant c when every value it can load is c: its enable is constant 0, or its D input evaluates to c under the hypothesis that the flop holds c (reset value c). Flops with no reset never qualify. Union: the same as the full union above.

| instance | CONST before | CONST after | toggle excl CONST+UNOBS before | after | raw after | excl CONST after |
|---|---|---|---|---|---|---|
| sm | 82 | 142 | 98.52 | 99.73 | 96.20 | 98.97 |
| sm_0 | 82 | 142 | 96.33 | 97.52 | 93.99 | 96.70 |
| sm_1 | 82 | 142 | 97.87 | 99.08 | 95.49 | 98.24 |
| sm.lcu | 40 | 86 | 92.99 | 96.70 | 87.60 | 93.85 |
| sm_0.lcu | 40 | 86 | 90.98 | 94.62 | 85.74 | 91.86 |
| sm_1.lcu | 40 | 86 | 89.23 | 92.80 | 84.11 | 90.12 |

The rule folds 134 flop outputs. Named ones: LCU rxcfg_q[5..7] and [24..31] (11 bits each LCU), rxcfg_rd and lcu_rxcfg_rd (11 each), shiftctrl0..2 (16 each), clkdiv0..2 (8 each), execctrl0..2 (2 each), fdebug and fdebug_q (17 each), halt and sm_enable bit 3 (the fourth SM, absent with num_sms=3), and single bits of lcu_flags and dbg_flags. The rest are internal nets (_N) of the same registers. UNOBS counts are unchanged (60 for the SMs, 52 for the LCUs).

Remaining LCU hole groups (chip context, all in dm and in_val): sm.lcu dm 0->1 x19 and 1->0 x19; sm_0.lcu dm 0->1 x31 and 1->0 x31; sm_1.lcu dm 1->0 x31 and 0->1 x30, in_val and in_val_0 1->0 x7 each and 0->1 x4 each.

Sanity: rxcfg_q[5..7] and [24..31] are CONST in all three LCUs; rxcfg_q[0..4] and [8..23] stay countable. Yosys netlist as before (opt_expr and opt_clean only).

## Cocotb corpus at b6-tests 88cd5fa (139 recordings, 2026-12-18)

The cocotb set is now the full 139-recording corpus from Model-B's run at 88cd5fa (copied to scratch before use). Replay: 139 selected, 139 OK, 0 failed, 0 rejected, outputs checked in all 139, 4,408,486 cycles. The old 118 + 8 cocotb set is dropped from the union. Union: lockstep 66 + cocotb 139 + campaign 306.

The chip-context figures for the six SM and LCU instances are unchanged to two decimals from the bb19506 union: the 139-recording set adds 67 hit points, all in fifo_join_0 and fifo_join_1 word bits.

| instance | CONST | UNOBS | toggle excl CONST+UNOBS | raw | excl CONST | line |
|---|---|---|---|---|---|---|
| sm | 142 | 60 | 99.73 | 96.20 | 98.97 | 100 |
| sm_0 | 142 | 60 | 97.52 | 93.99 | 96.70 | 100 |
| sm_1 | 142 | 60 | 99.08 | 95.49 | 98.24 | 100 |
| sm.lcu | 86 | 52 | 96.70 | 87.60 | 93.85 | 100 |
| sm_0.lcu | 86 | 52 | 94.62 | 85.74 | 91.86 | 100 |
| sm_1.lcu | 86 | 52 | 92.80 | 84.11 | 90.12 | 100 |

## Campaign 2 (pin-base bias, b6-model-a 6aa8e23), 2026-12-18

Replay: 306 selected, 306 OK, 0 failed, 0 rejected, outputs checked in all 306, 13,711,133 cycles. 90 of the 306 files are byte-identical to campaign 1 files of the same name, so 216 are new. Union: lockstep 66 + cocotb 139 + campaign 1 + campaign 2.

| instance | CONST | UNOBS | toggle excl CONST+UNOBS (bdaa3f1) | with campaign 2 | raw | excl CONST |
|---|---|---|---|---|---|---|
| sm | 142 | 60 | 99.73 | 99.82 | 96.28 | 99.05 |
| sm_0 | 142 | 60 | 97.52 | 98.36 | 94.80 | 97.53 |
| sm_1 | 142 | 60 | 99.08 | 99.26 | 95.66 | 98.42 |
| sm.lcu | 86 | 52 | 96.70 | 96.79 | 87.67 | 93.94 |
| sm_0.lcu | 86 | 52 | 94.62 | 94.62 | 85.74 | 91.86 |
| sm_1.lcu | 86 | 52 | 92.80 | 94.88 | 85.97 | 92.11 |

Line is 100% throughout. Remaining LCU holes: sm_0.lcu dm 0->1 x31 and 1->0 x31 (no change); sm.lcu dm 1->0 x19 and 0->1 x18; sm_1.lcu dm 1->0 x30 and 0->1 x29.

## Campaign 3 (directed TX_DIFF and LCU IN segments, b6-model-a 089901c), 2026-12-18

Replay: 306 selected, 306 OK, 0 failed, 0 rejected, outputs checked in all 306, 27,266,004 cycles. Union: lockstep 66 + cocotb 139 + campaigns 1, 2 and 3.

| instance | CONST | UNOBS | toggle excl CONST+UNOBS (7126aef) | with campaign 3 | raw | excl CONST |
|---|---|---|---|---|---|---|
| sm | 142 | 60 | 99.82 | 99.92 | 96.37 | 99.15 |
| sm_0 | 142 | 60 | 98.36 | 98.89 | 95.31 | 98.05 |
| sm_1 | 142 | 60 | 99.26 | 99.38 | 95.78 | 98.54 |
| sm.lcu | 86 | 52 | 96.79 | 100.00 | 90.54 | 97.01 |
| sm_0.lcu | 86 | 52 | 94.62 | 100.00 | 90.54 | 97.01 |
| sm_1.lcu | 86 | 52 | 94.88 | 100.00 | 90.54 | 97.01 |

Line is 100% throughout. No hole groups remain in any LCU instance; the LCU dm holes are closed by the directed LCU IN segments. The per-SM instances have no holes beyond the phase, lvl and dir groups of earlier runs.

## Chip-level-only versus union (campaign 3 union, 2026-12-18)

Toggle figures are hit over live points, with CONST and UNOBS excluded (chip context). The union is lockstep 66 (renamed) plus cocotb 139 plus campaigns 1, 2 and 3. The chip-level-only set is the same runs without the 66 lockstep pio_block-top files and without any pio_block-top-only stimulus, merged from the chip-level .dat files (work_ls chip, work_c139, work_camp, work_camp2, work_camp3; no rename applied).

| instance | union (hit / live) | chip-level only (hit / live) |
|---|---|---|
| sm | 99.92 (4868 / 4872) | 99.67 (4856 / 4872) |
| sm_0 | 98.89 (4818 / 4872) | 98.03 (4776 / 4872) |
| sm_1 | 99.38 (4842 / 4872) | 99.34 (4840 / 4872) |
| sm.lcu | 100.00 (1152 / 1152) | 99.83 (1150 / 1152) |
| sm_0.lcu | 100.00 (1152 / 1152) | 100.00 (1152 / 1152) |
| sm_1.lcu | 100.00 (1152 / 1152) | 100.00 (1152 / 1152) |

The gap between the two columns is the pio_block-top-only stimulus. The two sm.lcu points missed by the chip-level set are closed only by pio_block-top runs.

CONST split (chip_context.py): "CONST points hit by chip-level sources" must be 0. It is computed with `--chip-dat CHIP_LEVEL.dat`. "CONST points hit only by pio_block-top stimulus" is informational: 263 on the full union. These are toggles of inputs the chip ties off, which only the pio_block-top runs drive. They are not a failure.

Replay gate: replay.py exits non-zero when any VCD is rejected (fail closed), and it writes `REJECTED n` to replay_summary.txt. A nightly job must check for either.

Source path: all replays feeding one union must be built from the same source path (src/polyglot.v of the same checkout). Line-point keys include the source path (for example `f/home/aryan/.../src/polyglot.v`), so replays from a different path do not merge.

Run: `coverage_report.sh MERGED.dat FLAT.json OUTDIR [CHIP_LEVEL.dat]`. The optional fourth argument enables the chip-level-sources count.

## Final corpus, cocotb part (ruling 16, main 1e48200), 2026-12-18

Corpus: the cocotb suite on main at 1e48200 with COVERAGE_VCD=1. `TESTS=150 PASS=148 FAIL=0 SKIP=2`; 141 VCDs in test/cov_vcd.

Replay (same REPO for all replays): 141 selected, 141 OK, 141 with outputs checked, 0 failed, 0 rejected, 4,507,518 cycles.

Chip context, hit / live, CONST and UNOBS excluded:

| instance | hit / live | % |
|---|---|---|
| sm | 3692 / 4872 | 75.78 |
| sm_0 | 2387 / 4872 | 48.99 |
| sm_1 | 1815 / 4872 | 37.25 |
| sm.lcu | 968 / 1152 | 84.03 |
| sm_0.lcu | 704 / 1152 | 61.11 |
| sm_1.lcu | 294 / 1152 | 25.52 |

CONST points hit by chip-level sources: 0 (must be 0). CONST points hit only by pio_block-top stimulus: 0.

The netlist regenerated from chip_context.yss with absolute paths gives the same table as the earlier netlist.

## Final union (ruling 16): cocotb 141 + Model-A final A + final B, 2026-12-19

Model-A final campaigns from b6-model-a df62e41 (frozen binary; CAMPAIGN.md head f17d69a), shipped config, segments on. Seed bases 30000 (A) and 31000 (B), 306 files each. Both replayed from the same checkout as the cocotb corpus (main 1e48200): A 306 OK, 306 outputs checked, 27,445,749 cycles; B 306 OK, 306 outputs checked, 27,519,951 cycles; 0 failed, 0 rejected. Union 753 VCDs.

Chip context, hit / live, CONST and UNOBS excluded (official):

| instance | hit / live | % | CONST | UNOBS | line |
|---|---|---|---|---|---|
| sm | 4862 / 4872 | 99.79 | 142 | 60 | 100.00 |
| sm_0 | 4846 / 4872 | 99.47 | 142 | 60 | 100.00 |
| sm_1 | 4768 / 4872 | 97.87 | 142 | 60 | 100.00 |
| sm.lcu | 1150 / 1152 | 99.83 | 86 | 52 | 100.00 |
| sm_0.lcu | 1140 / 1152 | 98.96 | 86 | 52 | 100.00 |
| sm_1.lcu | 1152 / 1152 | 100.00 | 86 | 52 | 100.00 |

CONST points hit by chip-level sources: 0 (must be 0). CONST points hit only by pio_block-top stimulus: 0 (the corpus is chip-level only).

Module context (secondary, exclusions.txt), toggle excl CONST+UNOBS: sm 99.47, sm_0 99.18, sm_1 97.58; LCUs 98.46, 97.60, 98.63.

Remaining hole groups (chip context, HOLES lines of cr_final/chip_context.txt):
- sm: phase, lcu_flags, ss_lvl_val, latch_irqw_next and latch_irqw_q (1 each).
- sm.lcu: dbg_flags (1 each).
- sm_0: lcu_flags (4 each), ss_dir_val (3 each), tx_level, execctrl, phase, ss_nbits, latch_irqw (1 each).
- sm_0.lcu: dbg_flags (4 each), coded_m2, man_first_proc (1 each).
- sm_1: dir_eff_val and dir_new_val (12 each), dir_eff_mask and dir_new_mask (9 each), tx_level, execctrl, dir_val, phase (1 each).
- sm_1.lcu: no hole groups in the chip-context list.

The per-instance target is 95%. Every instance is above it on the chip-context measure. The per-instance groups above are the remaining work.

Source-path rule: this union is built from one checkout (main 1e48200, src/polyglot.v), as required by ruling 16 and the line-point keys.
