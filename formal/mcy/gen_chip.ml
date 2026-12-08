(* gen_chip: prints the whole chip with 3 SMs and a 32-word IMEM, with its debug ports, as
   Verilog. This is `gen_verilog chip` (chip.md section 4) at the shipped configuration;
   bin/gen_verilog's `chip` subcommand is fixed at 4 SMs and 64 words. Its usage is
     gen_chip [--num-sms N] [--imem-depth D]        (defaults 3 and 32) *)

open Hardcaml

let () =
  let num_sms = ref 3 and imem_depth = ref 32 in
  let rec go = function
    | [] -> ()
    | "--num-sms" :: n :: rest ->
      num_sms := int_of_string n;
      go rest
    | "--imem-depth" :: d :: rest ->
      imem_depth := int_of_string d;
      go rest
    | _ ->
      prerr_endline "usage: gen_chip [--num-sms N] [--imem-depth D]";
      exit 2
  in
  go (List.tl (Array.to_list Sys.argv));
  let circuit, database =
    Polyglot_hw.Chip.circuit_with_database ~num_sms:!num_sms ~imem_depth:!imem_depth
      ~sram:false
  in
  Rtl.print ~database Rtl.Language.Verilog circuit
;;
