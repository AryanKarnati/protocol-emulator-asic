(* The faulty DUTs by name. Each is pgsim with one source edit, built as a port-level DUT. *)

let names =
  [ "delay_off_by_one"
  ; "sideset_loses_to_out"
  ; "autopull_no_refill_non_out"
  ; "irq_clear_beats_set"
  ; "input_latency_2"
  ; "host_push_same_cycle"
  ; "x_forced_refills"
  ; "x_forced_counts_delay"
  ; "x_autopush_gt"
  ; "x_pin_prio_reversed"
  ; "x_div_gt"
  ; "x_status_le"
  ; "x_irq_rel_add7"
  ; "x_restart_keeps_latch_irq"
  ; "b3_f7_pc_only"
  ; "b3_imem_5bit"
  ; "b3_instr_pc_only"
  ; "b3_page_ignored"
  ; "b3_set_ignores_illegal"
  ; "b3_set_loses_to_clear"
  ; "b3_set_loses_txover"
  ]
;;

(* Block 5 LCU model mutants: single edits of the pgsim model (sw/pgsim/pgsim.ml), not RTL
   mutants. Each measures whether the lockstep notices a model difference, with lcu = true cases
   (test_lcu_mutants). RTL mutation coverage is the formal lane's and the RTL checker's. *)
let lcu_names =
  [ "lcu_crc_tap"
  ; "lcu_stuff_thresh"
  ; "lcu_nrzi_rx_polarity"
  ; "lcu_nrzi_tx_polarity"
  ; "lcu_manch_accept"
  ; "lcu_manch_viol"
  ; "lcu_idle_x3"
  ; "lcu_overrun_early"
  ; "lcu_clr_vs_set"
  ; "lcu_stuff_due_half"
  ; "lcu_dbg_field_shift"
  ; "lcu_can_stuff_value"
  ; "lcu_tx_run_gate"
  ; "lcu_stuff_out_shifts_osr"
  ; "lcu_crc_dir"
  ; "lcu_in_thresh"
  ]
;;

(* The lcu_* model mutants need lcu = true cases (see test_lcu_mutants); the others run with lcu = false. *)
let make ?(lcu = false) name ~num_sms : Polyglot_lockstep.Dut.port_dut option =
  let port ?(lcu = lcu) (module P : Polyglot_lockstep.Dut.PGSIM) =
    Some
      (Polyglot_lockstep.Dut.pgsim
         ~lcu
         (module P)
         ~name:("mut-" ^ name)
         ~pads_from_pins_in:true
         ~num_sms)
  in
  match name with
  | "delay_off_by_one" -> port (module Pgsim_mut_delay_off_by_one.Pgsim)
  | "sideset_loses_to_out" -> port (module Pgsim_mut_sideset_loses_to_out.Pgsim)
  | "autopull_no_refill_non_out" -> port (module Pgsim_mut_autopull_no_refill_non_out.Pgsim)
  | "irq_clear_beats_set" -> port (module Pgsim_mut_irq_clear_beats_set.Pgsim)
  | "input_latency_2" -> port (module Pgsim_mut_input_latency_2.Pgsim)
  | "host_push_same_cycle" -> port (module Pgsim_mut_host_push_same_cycle.Pgsim)
  | "x_forced_refills" -> port (module Pgsim_mut_x_forced_refills.Pgsim)
  | "x_forced_counts_delay" -> port (module Pgsim_mut_x_forced_counts_delay.Pgsim)
  | "x_autopush_gt" -> port (module Pgsim_mut_x_autopush_gt.Pgsim)
  | "x_pin_prio_reversed" -> port (module Pgsim_mut_x_pin_prio_reversed.Pgsim)
  | "x_div_gt" -> port (module Pgsim_mut_x_div_gt.Pgsim)
  | "x_status_le" -> port (module Pgsim_mut_x_status_le.Pgsim)
  | "x_irq_rel_add7" -> port (module Pgsim_mut_x_irq_rel_add7.Pgsim)
  | "x_restart_keeps_latch_irq" -> port (module Pgsim_mut_x_restart_keeps_latch_irq.Pgsim)
  | "b3_f7_pc_only" -> port (module Pgsim_mut_b3_f7_pc_only.Pgsim)
  | "b3_imem_5bit" -> port (module Pgsim_mut_b3_imem_5bit.Pgsim)
  | "b3_instr_pc_only" -> port (module Pgsim_mut_b3_instr_pc_only.Pgsim)
  | "b3_page_ignored" -> port (module Pgsim_mut_b3_page_ignored.Pgsim)
  | "b3_set_ignores_illegal" -> port (module Pgsim_mut_b3_set_ignores_illegal.Pgsim)
  | "b3_set_loses_to_clear" -> port (module Pgsim_mut_b3_set_loses_to_clear.Pgsim)
  | "b3_set_loses_txover" -> port (module Pgsim_mut_b3_set_loses_txover.Pgsim)
  | "lcu_crc_tap" -> port ~lcu:true (module Pgsim_mut_lcu_crc_tap.Pgsim)
  | "lcu_crc_dir" -> port ~lcu:true (module Pgsim_mut_lcu_crc_dir.Pgsim)
  | "lcu_in_thresh" -> port ~lcu:true (module Pgsim_mut_lcu_in_thresh.Pgsim)
  | "lcu_stuff_thresh" -> port ~lcu:true (module Pgsim_mut_lcu_stuff_thresh.Pgsim)
  | "lcu_nrzi_rx_polarity" -> port ~lcu:true (module Pgsim_mut_lcu_nrzi_rx_polarity.Pgsim)
  | "lcu_nrzi_tx_polarity" -> port ~lcu:true (module Pgsim_mut_lcu_nrzi_tx_polarity.Pgsim)
  | "lcu_manch_accept" -> port ~lcu:true (module Pgsim_mut_lcu_manch_accept.Pgsim)
  | "lcu_manch_viol" -> port ~lcu:true (module Pgsim_mut_lcu_manch_viol.Pgsim)
  | "lcu_idle_x3" -> port ~lcu:true (module Pgsim_mut_lcu_idle_x3.Pgsim)
  | "lcu_overrun_early" -> port ~lcu:true (module Pgsim_mut_lcu_overrun_early.Pgsim)
  | "lcu_clr_vs_set" -> port ~lcu:true (module Pgsim_mut_lcu_clr_vs_set.Pgsim)
  | "lcu_stuff_due_half" -> port ~lcu:true (module Pgsim_mut_lcu_stuff_due_half.Pgsim)
  | "lcu_dbg_field_shift" -> port ~lcu:true (module Pgsim_mut_lcu_dbg_field_shift.Pgsim)
  | "lcu_can_stuff_value" -> port ~lcu:true (module Pgsim_mut_lcu_can_stuff_value.Pgsim)
  | "lcu_tx_run_gate" -> port ~lcu:true (module Pgsim_mut_lcu_tx_run_gate.Pgsim)
  | "lcu_stuff_out_shifts_osr" -> port ~lcu:true (module Pgsim_mut_lcu_stuff_out_shifts_osr.Pgsim)
  | _ -> None
;;
