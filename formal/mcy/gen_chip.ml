(* gen_chip: prints the whole chip with its debug ports, as Verilog, at the shipped configuration
   (3 SMs and a 64-word IMEM, owner ruling of 2026-12-08; block 5: the LCU in every SM, the
   shipped cuts 1 and 2 of lcu.md 9: 16-bit PERIOD, no Manchester RX). Usage:
     gen_chip [--num-sms N] [--imem-depth D] [--no-lcu]
   Defaults 3 and 64, with the shipped LCU cut. --no-lcu gives the block 4 chip (no LCU). *)

open Hardcaml

let () =
  let num_sms = ref 3 and imem_depth = ref 64 and lcu = ref true in
  let rec go = function
    | [] -> ()
    | "--num-sms" :: n :: rest ->
      num_sms := int_of_string n;
      go rest
    | "--imem-depth" :: d :: rest ->
      imem_depth := int_of_string d;
      go rest
    | "--no-lcu" :: rest ->
      lcu := false;
      go rest
    | _ ->
      prerr_endline "usage: gen_chip [--num-sms N] [--imem-depth D] [--no-lcu]";
      exit 2
  in
  go (List.tl (Array.to_list Sys.argv));
  let circuit, database =
    Polyglot_hw.Chip.circuit_with_database_cut ~lcu:!lcu ~lcu_period_bits:16
      ~lcu_manch_rx:false ~lcu_sms:!num_sms ~num_sms:!num_sms ~imem_depth:!imem_depth
      ~sram:false
  in
  Rtl.print ~database Rtl.Language.Verilog circuit
;;
