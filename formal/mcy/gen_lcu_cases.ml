(* gen_lcu_cases DIR N: writes N whole-chip LCU cases (lcu = true, 3 SMs, 64 words, seeds 1..N)
   as chip case files DIR/lcu_<seed>.json, from Chip_gen.generate (the generator of chip_cli). *)

open Polyglot_chiplock

let () =
  let dir = Sys.argv.(1) in
  let n = int_of_string Sys.argv.(2) in
  for seed = 1 to n do
    let c = Chip_gen.generate ~lcu:true ~seed ~num_sms:3 ~imem_depth:64 () in
    Chip_case.write_file (Filename.concat dir (Printf.sprintf "lcu_%d.json" seed)) c
  done
;;
