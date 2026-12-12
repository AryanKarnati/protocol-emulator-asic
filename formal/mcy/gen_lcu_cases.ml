(* gen_lcu_cases DIR: writes the lockstep case files DIR/lcu_<seed>.json for the chip-level LCU
   profile (Chip_profile.case, cut = true, 3 SMs, 64 words), at the fixed seeds 9300 to 9307.
   Every SM transmits LCU state on its coded TX pin, so the cases exercise the LCU at the pins. *)

open Polyglot_chiplock

let seeds = [ 9300; 9301; 9302; 9303; 9304; 9305; 9306; 9307 ]

let () =
  let dir = Sys.argv.(1) in
  List.iter
    (fun seed ->
      let case, _probes = Chip_profile.case ~num_sms:3 ~cut:true ~seed in
      Chip_case.write_file (Filename.concat dir (Printf.sprintf "lcu_%d.json" seed)) case)
    seeds
;;
