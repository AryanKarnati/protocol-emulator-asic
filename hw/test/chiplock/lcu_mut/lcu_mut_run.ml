(* Chip-level evidence for the LCU model mutants (docs/chip.md 13): each mutant is the chip model
   with its pgsim LCU mutant, run through the lockstep against the RTL chip (full LCU, 3 SMs, 64
   words). The before column is the old ~lcu:true cases (seeds 8000 up, 3,000 cycles); the after
   column is the profile (Chip_profile.case, seeds 9300 up). LCU_MUT_CASES sets the count per
   column (default 12). A case counts as a catch when the lockstep fails. *)

open Polyglot_chiplock

let mutants : (string * (module Chip_lockstep.MODEL)) list =
  [ "clean (no mutant)", Chip_lockstep.chip_model
  ; "lcu_can_stuff_value", (module Chip_lcu_mut_lcu_can_stuff_value.Chip : Chip_lockstep.MODEL)
  ; "lcu_clr_vs_set", (module Chip_lcu_mut_lcu_clr_vs_set.Chip : Chip_lockstep.MODEL)
  ; "lcu_crc_dir", (module Chip_lcu_mut_lcu_crc_dir.Chip : Chip_lockstep.MODEL)
  ; "lcu_crc_tap", (module Chip_lcu_mut_lcu_crc_tap.Chip : Chip_lockstep.MODEL)
  ; "lcu_dbg_field_shift", (module Chip_lcu_mut_lcu_dbg_field_shift.Chip : Chip_lockstep.MODEL)
  ; "lcu_idle_x3", (module Chip_lcu_mut_lcu_idle_x3.Chip : Chip_lockstep.MODEL)
  ; "lcu_in_thresh", (module Chip_lcu_mut_lcu_in_thresh.Chip : Chip_lockstep.MODEL)
  ; "lcu_manch_accept", (module Chip_lcu_mut_lcu_manch_accept.Chip : Chip_lockstep.MODEL)
  ; "lcu_manch_viol", (module Chip_lcu_mut_lcu_manch_viol.Chip : Chip_lockstep.MODEL)
  ; "lcu_nrzi_rx_polarity", (module Chip_lcu_mut_lcu_nrzi_rx_polarity.Chip : Chip_lockstep.MODEL)
  ; "lcu_nrzi_tx_polarity", (module Chip_lcu_mut_lcu_nrzi_tx_polarity.Chip : Chip_lockstep.MODEL)
  ; "lcu_overrun_early", (module Chip_lcu_mut_lcu_overrun_early.Chip : Chip_lockstep.MODEL)
  ; "lcu_stuff_due_half", (module Chip_lcu_mut_lcu_stuff_due_half.Chip : Chip_lockstep.MODEL)
  ; "lcu_stuff_out_shifts_osr", (module Chip_lcu_mut_lcu_stuff_out_shifts_osr.Chip : Chip_lockstep.MODEL)
  ; "lcu_stuff_thresh", (module Chip_lcu_mut_lcu_stuff_thresh.Chip : Chip_lockstep.MODEL)
  ; "lcu_tx_run_gate", (module Chip_lcu_mut_lcu_tx_run_gate.Chip : Chip_lockstep.MODEL)
  ]

let n = match Sys.getenv_opt "LCU_MUT_CASES" with Some s -> int_of_string s | None -> 12

let count model cases =
  List.fold_left
    (fun k c ->
      match Chip_lockstep.run ~model c with
      | Chip_lockstep.Pass _ -> k
      | Chip_lockstep.Fail _ -> k + 1)
    0 cases

let () =
  let before =
    List.init n (fun i ->
        Chip_gen.generate ~target:3000 ~seed:(8000 + i) ~imem_depth:64 ~lcu:true ~num_sms:3 ())
  in
  let after = List.init n (fun i -> fst (Chip_profile.case ~num_sms:3 ~cut:false ~seed:(9300 + i))) in
  Printf.printf "%-26s %8s %8s\n%!" "model" "before" "profile";
  List.iter
    (fun (name, model) ->
      let b = count model before in
      let a = count model after in
      Printf.printf "%-26s %4d/%-3d %4d/%-3d\n%!" name b n a n)
    mutants
;;
