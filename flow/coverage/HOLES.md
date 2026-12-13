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
