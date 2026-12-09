(* The chip mutants, by name: each is the whole-chip model with one source edit (see the dune rules
   of the mutant directories). The harness must catch every one against the RTL chip. *)

open Polyglot_chiplock

(* The mutants the harness must catch. Three of the checker's and mine are equivalent to the
   model, and are listed in [equivalent] with the reason:
   - fjoin_flush_bit31: Pgsim.set_config already discards the FIFO contents on any FJOIN change
     (engine rule), so the chip-level flush pulse has no observable effect.
   - rise_no_csn2: it edits END, and a RISE needs CS_N low (chip.md 6.2), so the edit changes
     nothing.
   - rise_ignores_csn2: a RISE in the END cycle is not processed, because the END branch comes
     first in the step; chip.md 6.2 says a RISE never falls in an END cycle. *)
let equivalent =
  [ "fjoin_flush_bit31", "Pgsim.set_config discards FIFO contents on any FJOIN change"
  ; "rise_no_csn2", "the edit is on END, and RISE needs CS_N low (chip.md 6.2)"
  ; "rise_ignores_csn2", "a RISE in an END cycle is not processed (END first); chip.md 6.2"
  ]
;;

let models : (string * (module Chip_lockstep.MODEL)) list =
  [ "miso_early", (module Pgsim_mut_chip_miso_early.Chip)
  ; "commit_at_read", (module Pgsim_mut_chip_commit_at_read.Chip)
  ; "pad_od_polarity", (module Pgsim_mut_chip_pad_od_polarity.Chip)
  ; "status_swapped", (module Pgsim_mut_chip_status_swapped.Chip)
  ; "fixed_increments", (module Pgsim_mut_chip_fixed_increments.Chip)
  ; "commit_last_bit", (module Pgsim_mut_chip_commit_last_bit.Chip)
  ; "addr_low_bits", (module Pgsim_mut_chip_addr_low_bits.Chip)
  ; "addr_saturate", (module Pgsim_mut_chip_addr_saturate.Chip)
  ; "csn_idle_reset", (module Pgsim_mut_chip_csn_idle_reset.Chip)
  ; "ctrl_en_same_cycle", (module Pgsim_mut_chip_ctrl_en_same_cycle.Chip)
  ; "execctrl_b31", (module Pgsim_mut_chip_execctrl_b31.Chip)
  ; "hostirq_en_mask", (module Pgsim_mut_chip_hostirq_en_mask.Chip)
  ; "hostirq_multi", (module Pgsim_mut_chip_hostirq_multi.Chip)
  ; "irq_clear_mask", (module Pgsim_mut_chip_irq_clear_mask.Chip)
  ; "miso_late", (module Pgsim_mut_chip_miso_late.Chip)
  ; "padin_swap", (module Pgsim_mut_chip_padin_swap.Chip)
  ; "pin14_no_hostirq", (module Pgsim_mut_chip_pin14_no_hostirq.Chip)
  ; "reset_clears_imem", (module Pgsim_mut_chip_reset_clears_imem.Chip)
  ; "rise_no_csn3", (module Pgsim_mut_chip_rise_no_csn3.Chip)
  ; "rx_commit_pop_on_cut", (module Pgsim_mut_chip_rx_commit_pop_on_cut.Chip)
  ; "rxunder_at_read", (module Pgsim_mut_chip_rxunder_at_read.Chip)
  ; "imem_high_not_dropped", (module Pgsim_mut_chip_imem_high_not_dropped.Chip)
  ; "ext_stored_depth32", (module Pgsim_mut_chip_ext_stored_depth32.Chip)
  ; "page_fetch_depth32", (module Pgsim_mut_chip_page_fetch_depth32.Chip)
  ; "absent_sm_reads_nonzero", (module Pgsim_mut_chip_absent_sm_reads_nonzero.Chip)
  ; "shiftctrl_mask", (module Pgsim_mut_chip_shiftctrl_mask.Chip)
  ; "status_stale_start", (module Pgsim_mut_chip_status_stale_start.Chip)
  ; "sync_hi_bits", (module Pgsim_mut_chip_sync_hi_bits.Chip)
  ; "pad_inv_od_after", (module Pgsim_mut_chip_pad_inv_od_after.Chip)
  ; "pad_inv_oe_off_by_one", (module Pgsim_mut_chip_pad_inv_oe_off_by_one.Chip)
  ; "halt_step_only_keeps_halt", (module Pgsim_mut_chip_halt_step_only_keeps_halt.Chip)
  ; "r16_step_cycle_k", (module Pgsim_mut_chip_r16_step_cycle_k.Chip)
  ; "r16_divider_stops_halted", (module Pgsim_mut_chip_r16_divider_stops_halted.Chip)
  ; "absent_dbg_x_nonzero", (module Pgsim_mut_chip_absent_dbg_x_nonzero.Chip)
  ; "page1_ignored", (module Pgsim_mut_chip_page1_ignored.Chip)
  ; "isr_bit31_read_dropped", (module Pgsim_mut_chip_isr_bit31_read_dropped.Chip)
  ; "pinctrl_bit31_dropped", (module Pgsim_mut_chip_pinctrl_bit31_dropped.Chip)
  ; "clkdiv_int_bit14_dropped", (module Pgsim_mut_chip_clkdiv_int_bit14_dropped.Chip)
  ]
;;
