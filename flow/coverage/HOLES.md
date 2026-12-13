# Coverage holes (block 6, Flow lane)

One line per hole: instance, missing direction, contract citation, stimulus that would close it.
Source: `cov_report.py` on the zeroed Verilator merge of the 1417-VCD corpus (`merged_pio_block.dat`).
Rows marked CONST, UNOBS or UNSUP are in `exclusions.txt` and are not holes. Each row is one
bit range; the bit list is in the report table. Instances: `sm`, `sm_0`, `sm_1` are all listed
together when all three miss the same point.

## SM (sm, sm_0, sm_1)

- sm.clkdiv_int[8-15] 0->1 and 1->0 (all three SMs). CLKDIV INT ≥ 256 is never written. Checker mapping (CLKDIV INT ≥ 256). Stimulus: CLKDIV INT in 256..65535 on one SM, both up and down.
- sm.phase[19-24] 1->0, and phase[20-24] 0->1 (all three). Same cause as clkdiv_int: phase accumulates in 1/256 cycle and needs an INT ≥ 256 divider to carry into bits 19-24. Stimulus: as above.
- sm.shiftctrl[30-31] 1->0 (all three). FJOIN clear. Contract: chip.md §8.2 (line 277, FIFO flush on FJOIN change). Stimulus: write SHIFTCTRL with FJOIN_RX/TX from 1 to 0 on each SM while the FIFOs hold data.
- sm.lcu_p[15] 0->1 and 1->0 (all three). P bit 15 is 2048 cycles in 1/16 units; it needs PERIOD ≥ 2048.0 cycles (12.4 field). Contract: lcu.md §4.6 (P 17 bits under cut 1), §9 cut 1. Stimulus: lockstep LCU run at PERIOD ≥ 2048.0 with RX_RESYNC.
- sm.execctrl[5-6]: no longer a hole. Excluded as CONST (EXECCTRL write mask 0x7FFFFF9F, chip.md 8.1 line 242).

## LCU (lcu, lcu.dbg_*)

- lcu.dbg_p[15] 0->1 and 1->0 (same as sm.lcu_p[15]). See above.
- lcu.dm[1,7,10,30] 0->1 and 1->0. Checker mapping: needs an OUT_BASE sweep 0-31 on every SM. Stimulus: OUT_BASE from 0 to 31 on SM 0, SM 1 and SM 2 with the LCU running.
- LCU line coverage (module union 83.10%, per-instance 74.65-77.46%): the uncovered lines are one hole, the RX_PIN sweep 0-31 and the matching SE0 mux arms. Contract: lcu.md §4.6 (RX_PIN is [4:0] of LCU_RXCFG, lcu.md line 29), §4.7 (virtual pins). Stimulus: a sweep of RX_PIN 0-31 with SE0 on each pin.
- lcu.dbg_flags[20], [21]: CONST under cut 2 (armed and viol are Manchester only; viol is tied low, netlist `_905 <= gnd`). Not holes.

## Other modules (not in the SM/LCU exit criterion; listed for completeness)

- decode.gnd/vdd, fifo_join.gnd/vdd, clkdiv_dbg.gnd/vdd: tie-offs, now excluded as CONST.
- fifo_join.join_rx[0], join_tx[0] 1->0 (all three fifo_join instances). FJOIN clear, same stimulus as sm.shiftctrl[30-31].
- fifo_join.rx_cap[*], tx_cap[*], rx_last, tx_last, rx_base, rx_rd_q/phys (instances 0 to 2 as the report lists). FJOIN_RX/TX with 8 pushes (tx_level[3]) and a full-FIFO read-back sweep. Contract: chip.md §8.2.
- clkdiv_dbg.divisor[16-23], int_[8-15], phase[19-24], phase_q, phase_sum (all three). Same as sm.clkdiv_int: CLKDIV INT ≥ 256.
- pio_block-level debug taps (dbg_*, imem_*, ext*, fdebug, fstat, flevel, shiftctrl*, execctrl*, dbg_lcu_*): these mirror the SM and LCU holes above, plus wide-bit trace nets that a single-VCD run doesn't toggle. Covered by the same stimulus as the SM/LCU entries.

## Checker mappings with no matching hole in the report

- out_refill_after (engine.md R5, same-cycle refill, AUTOPULL=1, thresh 8, two TX words, `out x,8` on SM 1): no signal of that name is in the coverage model; not reported as a hole, not verified here.
- tx_level[3] (needs FJOIN_TX and 8 pushes): no signal of that name is in the coverage model; the related fifo_join rows above are the nearest coverage.
- STUFF_DUE on pin 28 on SM 1: no signal of that name is in the coverage model; not verified against the report; do not treat as covered.

## Stimulus summary (contract level)

| Hole group | Stimulus |
| --- | --- |
| CLKDIV INT ≥ 256 | CLKDIV INT 256..65535 on each SM |
| FJOIN clear (1→0) | SHIFTCTRL FJOIN_RX/TX 1→0 while FIFOs hold data |
| P bit 15 | lockstep LCU at PERIOD ≥ 2048.0, RX_RESYNC |
| lcu.dm | OUT_BASE sweep 0-31 on every SM |
| LCU RX_PIN | RX_PIN sweep 0-31 with SE0 |

## Per-instance holes (the 95% target is per instance)

The first HOLES.md (c0f6079) was built from the union view and missed points that only some instances miss. cov_report.py now lists every point that any instance misses, with the missing instances and whether the union covers it.

Per-instance toggle with exclusions (raw / excl. CONST / excl. CONST+UNOBS): sm 95.45 / 99.08 / 99.32, sm_0 95.27 / 98.90 / 99.14, sm_1 94.99 / 98.61 / 98.85. LCU: sm.lcu 88.99 / 98.29 / 98.29, sm_0.lcu 86.28 / 95.29 / 95.29, sm_1.lcu 84.34 / 93.15 / 93.15. sm_1.lcu is below 95% with exclusions. Line: sm 100, sm_0 100, sm_1 100; sm.lcu 77.46, sm_0.lcu 74.65, sm_1.lcu 76.06.

- sm_1 sm.out_refill_after[0] 0->1 and 1->0. Hit by sm and sm_0 (2603 and 4), never by sm_1 (checker counts 2603/4/0). Contract: engine.md R5 (same-cycle refill). Stimulus (checker mapping): AUTOPULL=1, threshold 8, two TX words, `out x,8` on SM 1.
- sm_0 and sm_1 sm.tx_level[3] 0->1 and 1->0. Hit by sm only (115 and 112 hits; checker 115/0/0). Stimulus (checker mapping): FJOIN_TX plus 8 pushes on SM 0 and SM 1.
- sm_1.lcu lcu.stuff_out[0], lcu.stuff_out_0[0], lcu.stuff_due_tx[0] and lcu.v28[0] 0->1 and 1->0 (virtual pin 28, STUFF_DUE, lcu.md 4.7). Hit by sm.lcu (2912 hits in the merge) and sm_0.lcu (1). Checker counts 927/1/0 for its STUFF_DUE point, which does not match the merged 2912; the reason is not established, so the checker number is not reproduced. Stimulus (checker mapping): STUFF_DUE pin 28 on SM 1.
- sm_1.lcu lcu.vpins[4] and vpins_0[4] 0->1 and 1->0 (pin-mux output bit 4). Stimulus: RX_PIN sweep 0-31 on SM 1 (lcu.md 4.6, 4.7).
- sm_0.lcu and sm_1.lcu lcu.dm[*] (several bits, and single bits in sm_1.lcu alone). Stimulus: OUT_BASE sweep 0-31 on every SM (checker mapping for lcu.dm).
- sm_1.lcu lcu.dbg_flags[11,12,14,16,17] and sm_0.lcu flags[16,17]. Not mapped by the checker; flags definitions are lcu.md section 3. Stimulus not yet determined.
- sm_1 sm.dir_eff_val[19,22,23] and sm.dir_new_val[19,22,23] (sm_1 for 19 and 22; sm_0 for 23), sm_1 sm.in_sel_0[28], sm_1 sm.lcu_flags[11,12,14,16,17] (sm_1 only; 16 and 17 also sm_0). Not mapped by the checker; contract citation and stimulus not determined.

## Corpus: shipped-config subset (model lane 55993b5)

Coverage in this file is for the shipped netlist src/polyglot.v only. The corpus is the shipped-config subset of the 1309 VCDs written by 55993b5 (LOCKSTEP_VCD_DIR): 66 files, 6 chip and 60 pio_block, all with num_sms=3, lcu=true, cut=true, imem_depth=64. All 66 pass the output comparison and are merged.

- Replayed and merged: 66 of 66 files, 553734 cycles in total (466 to 94528 per file).
- Output comparison: exact on every non-reset cycle; reset cycles checked as described below. Zero mismatches outside reset cycles in any of the 66 files.
- Reset windows (rst_n low): 165 windows, 322 rst_n-0 cycles, across the 66 files: the replay must be 0 on the zero-reset outputs (uo_out, uio_out, uio_oe, pins_out, pins_oe, irq, fdebug, flevel, dbg_pc0-3; engine.md R0 and chip.md 9.2 and 10) on every rst_n-0 cycle, and uo_out[7] (MISO) must be 0. The reference for the other outputs is the first recorded cycle after the falling edge where the recorded zero-reset outputs are 0. 4 windows have no such cycle (1-cycle windows at the falling edge) and are checked against the contract zeros only.
- Skipped, not replayed (other configs cannot match this netlist):
  - chip, 56 of 62 (num_sms=3 imem 32, 16; num_sms=4 imem 64, 15; num_sms=3 lcu=false imem 64, 15; num_sms=3 lcu=true cut=false, 6; 1 and 2 SMs, 4 files).
  - pio_block, 1187 of 1247 (num_sms=4 lcu=false, 539; num_sms=1 lcu=false, 500; num_sms=4 lcu=true cut=true, 75; num_sms=1 lcu=true cut=true, 73).
- Per-instance coverage over all 66 files, with exclusions (raw / excl. CONST / excl. CONST+UNOBS; line):
  - sm 91.49 / 94.97 / 95.20 (line 97.72); sm_0 86.68 / 89.98 / 90.20 (line 98.17); sm_1 85.38 / 88.63 / 88.84 (line 98.63).
  - sm.lcu 86.59 / 95.63 / 95.63 (line 71.83); sm_0.lcu 82.25 / 90.84 / 90.84 (line 69.01); sm_1.lcu 80.23 / 88.61 / 88.61 (line 71.83).
  - per module, pio_block top 65.50 raw; chip top (6 files): sm 83.05 / 86.21 / 86.30 (line 88.58); lcu 75.81 / 83.73 / 83.73 (line 77.46).
- The 95% per-instance target is not met: sm_1, sm_0.lcu, sm_1.lcu and the other sm_x.lcu instances are below it on this subset. The holes list above (from the earlier corpus) is kept for the per-instance holes; it needs a refresh on this corpus before it is used as the hole list.
