(* Every LCU model mutant (Mutant_duts.lcu_names) must be caught by the LCU lockstep: the model
   mutant as a DUT, not an RTL mutant (these measure whether the lockstep notices a model difference),
   built with lcu = true, against the pgsim reference on the same LCU cases. The number of
   cases needed to catch each mutant is printed, for the mutant table. The budget is
   MUTANT_BUDGET cases per mutant (default 2000); lcu_stuff_due_half needs about 1400 cases
   from seed 901, the others are caught within 60. The reference must pass the first cases. *)
open Polyglot_lockstep

(* The LCU model mutants test the LCU, not the clock divider. The mutant sweep was tuned on the
   narrow CLKDIV draw (INT up to 255); the full 16-bit INT makes the cases slow, and a slow clock
   gives the LCU too few stuff events to catch lcu_stuff_due_half within the budget. So this test
   keeps the narrow draw. The chip campaigns keep the full range (Gen.clkdiv_wide). *)
let () = Gen.clkdiv_wide := false

let budget =
  match Sys.getenv_opt "MUTANT_BUDGET" with
  | Some s -> int_of_string s
  | None -> 2000
;;

let run ~dut_of (case : Case.t) =
  let num_sms = case.Case.num_sms in
  let reference =
    Dut.pgsim ~lcu:true (module Pgsim : Dut.PGSIM) ~name:"pgsim-ref" ~pads_from_pins_in:false
      ~num_sms
  in
  Lockstep.run ~reference ~dut:(dut_of ~num_sms) case
;;

let pgsim_dut ~num_sms =
  Dut.pgsim ~lcu:true (module Pgsim : Dut.PGSIM) ~name:"pgsim" ~pads_from_pins_in:true ~num_sms
;;

(* The directed STUFF_DUE case (Gen.directed_stuff_due): the reference passes it, and it catches
   the STUFF_DUE model mutant at the first sample. Each model mutant's result on it is printed. *)
(* The directed cases of Gen: the reference passes each, and each model mutant's result on each
   is printed. *)
let directed =
  [ "STUFF_DUE", Gen.directed_stuff_due ~num_sms:1
  ; "TX run gate", Gen.directed_tx_run_gate ()
  ; "stuff OSR", Gen.directed_stuff_osr ()
  ; "raw OUT CRC crc_dir 0 w8", Gen.directed_raw_out_crc ~crc_dir:0 ~crc_w:8 ~poly:0x07 ~init:0xFF
  ; "raw OUT CRC crc_dir 1 w32", Gen.directed_raw_out_crc ~crc_dir:1 ~crc_w:32 ~poly:0x04C11DB7 ~init:0xFFFF_FFFF
  ; "IN LCU autopush", Gen.directed_in_autopush_threshold ()
  ; "IN LCU left order", Gen.directed_in_lcu_left_order ()
  ; "restart set CLR", Gen.directed_restart_set ~imm:16
  ; "restart set CLR+en", Gen.directed_restart_set ~imm:31
  ; "restart coded OUT", Gen.directed_restart_out () ]

let () =
  List.iter
    (fun (label, d) ->
      (match run ~dut_of:pgsim_dut d with
       | Lockstep.Pass _ -> ()
       | Lockstep.Fail f ->
         failwith ("reference mismatch on the directed " ^ label ^ " case\n" ^ Lockstep.report f));
      List.iter
        (fun name ->
          let dut_of ~num_sms =
            Option.get (Polyglot_mutant_duts.Mutant_duts.make ~lcu:true name ~num_sms)
          in
          match run ~dut_of d with
          | Lockstep.Fail _ -> Printf.printf "directed %s case catches %s\n%!" label name
          | Lockstep.Pass _ -> ())
        Polyglot_mutant_duts.Mutant_duts.lcu_names)
    directed

let () =
  for i = 0 to 4 do
    match run ~dut_of:pgsim_dut (Gen.generate_lcu_one ~seed:900 i) with
    | Lockstep.Pass _ -> ()
    | Lockstep.Fail f -> failwith ("reference mismatch on LCU case " ^ string_of_int i ^ "\n" ^ Lockstep.report f)
  done;
  List.iter
    (fun name ->
      let dut_of ~num_sms =
        match Polyglot_mutant_duts.Mutant_duts.make ~lcu:true name ~num_sms with
        | Some d -> d
        | None -> failwith ("no model mutant " ^ name)
      in
      let caught_at = ref None in
      let i = ref 0 in
      while !caught_at = None && !i < budget do
        (match run ~dut_of (Gen.generate_lcu_one ~seed:901 !i) with
         | Lockstep.Fail _ -> caught_at := Some !i
         | Lockstep.Pass _ -> ());
        incr i
      done;
      match !caught_at with
      | Some k -> Printf.printf "model mutant %-24s caught at LCU case %d\n%!" name k
      | None -> failwith ("LCU model mutant not caught in " ^ string_of_int budget ^ " cases: " ^ name))
    Polyglot_mutant_duts.Mutant_duts.lcu_names;
  print_endline "lcu model mutants: all caught"
;;
