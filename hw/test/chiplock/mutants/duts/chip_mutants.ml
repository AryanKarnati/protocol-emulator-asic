(* The chip mutants, by name: each is the whole-chip model with one source edit (see the dune rules
   of the mutant directories). The harness must catch every one against the RTL chip. *)

open Polyglot_chiplock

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
  ; "fjoin_flush_bit31", (module Pgsim_mut_chip_fjoin_flush_bit31.Chip)
  ; "hostirq_en_mask", (module Pgsim_mut_chip_hostirq_en_mask.Chip)
  ; "hostirq_multi", (module Pgsim_mut_chip_hostirq_multi.Chip)
  ; "irq_clear_mask", (module Pgsim_mut_chip_irq_clear_mask.Chip)
  ; "miso_late", (module Pgsim_mut_chip_miso_late.Chip)
  ; "padin_swap", (module Pgsim_mut_chip_padin_swap.Chip)
  ; "pin14_no_hostirq", (module Pgsim_mut_chip_pin14_no_hostirq.Chip)
  ; "reset_clears_imem", (module Pgsim_mut_chip_reset_clears_imem.Chip)
  ; "rise_no_csn2", (module Pgsim_mut_chip_rise_no_csn2.Chip)
  ; "rise_ignores_csn2", (module Pgsim_mut_chip_rise_ignores_csn2.Chip)
  ; "rise_no_csn3", (module Pgsim_mut_chip_rise_no_csn3.Chip)
  ; "rx_commit_pop_on_cut", (module Pgsim_mut_chip_rx_commit_pop_on_cut.Chip)
  ; "rxunder_at_read", (module Pgsim_mut_chip_rxunder_at_read.Chip)
  ; "shiftctrl_mask", (module Pgsim_mut_chip_shiftctrl_mask.Chip)
  ; "status_stale_start", (module Pgsim_mut_chip_status_stale_start.Chip)
  ; "sync_hi_bits", (module Pgsim_mut_chip_sync_hi_bits.Chip)
  ]
;;
