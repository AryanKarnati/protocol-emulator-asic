(* Prints Verilog to stdout.

   With no argument: the shipped Tiny Tapeout top, module polyglot, with 3 engines and
   64 words of IMEM (the same Verilog as top --num-sms 3 --imem-depth 64). Its submodules
   are included.
   With one argument, for the block 2 modules (engine.md section 8):
   - decode: the decoder alone;
   - pio_block: the block with 4 engines;
   - pio_block1: the block with 1 engine.
   Each prints the module with all of its submodules.
   - lcu: the LCU of block 5 alone (lcu.md), module [lcu], ports as in hw/lcu.mli.
   --lcu builds the LCU in (block 5, lcu.md 1); --no-lcu (the default) does not.
   Block 3 (chip.md section 3):
   - hostlink: the SPI host link alone;
   - chip: the chip with 4 engines, 64 words and the debug ports;
   - top_sram: the Tiny Tapeout top with the SRAM trial window (chip.md 8.4).
   - top [--num-sms N] [--imem-depth D]: the Tiny Tapeout top with N engines (1 to 4) and
     an instruction memory of D words (32 or 64). Defaults 3 and 64 (the shipped chip).
     --imem-depth 32 gives the 3/32 build, which is not shipped. LCU and SRAM are absent.
     With no options it prints the same Verilog as the no-argument form. *)

open Hardcaml

let usage () =
  prerr_endline "usage: gen_verilog [--lcu | --no-lcu] [--lcu-period-bits 16|20] [--no-manch-rx] [--lcu-sms N] [decode | lcu | pio_block | pio_block1 | hostlink | chip | top_sram | top [--num-sms N] [--imem-depth D]]";
  exit 2
;;

(* The options of the [top] subcommand: --num-sms N and --imem-depth D, in either order,
   each given at most once. *)
let top_options args ~lcu =
  let num_sms = ref 3 and imem_depth = ref 64 in
  let rec go = function
    | [] -> ()
    | "--num-sms" :: n :: rest ->
      num_sms := (match int_of_string_opt n with Some v -> v | None -> usage ());
      go rest
    | "--imem-depth" :: d :: rest ->
      imem_depth := (match int_of_string_opt d with Some v -> v | None -> usage ());
      go rest
    | _ -> usage ()
  in
  go args;
  if !num_sms < 1 || !num_sms > 4 || (!imem_depth <> 32 && !imem_depth <> 64)
  then (
    prerr_endline "gen_verilog top: --num-sms must be 1 to 4, --imem-depth 32 or 64";
    exit 2);
  !num_sms, !imem_depth, lcu
;;

let () =
  (* --lcu and --no-lcu (block 5, lcu.md 1) may go anywhere; the last one wins. The default
     is --no-lcu, so the committed top is unchanged. *)
  let args = List.tl (Array.to_list Sys.argv) in
  let lcu = ref false in
  (* The LCU cuts of lcu.md 9. The defaults are the full LCU. *)
  let period_bits = ref 20 and manch_rx = ref true and lcu_sms = ref None in
  let rec strip acc = function
    | [] -> List.rev acc
    | "--lcu" :: rest -> lcu := true; strip acc rest
    | "--no-lcu" :: rest -> lcu := false; strip acc rest
    | "--no-manch-rx" :: rest -> manch_rx := false; strip acc rest
    | "--lcu-period-bits" :: n :: rest ->
      (match int_of_string_opt n with
       | Some (16 | 20 as v) -> period_bits := v
       | _ ->
         prerr_endline "gen_verilog: --lcu-period-bits must be 16 or 20";
         exit 2);
      strip acc rest
    | "--lcu-sms" :: n :: rest ->
      (match int_of_string_opt n with
       | Some v when v >= 0 && v <= 4 -> lcu_sms := Some v
       | _ ->
         prerr_endline "gen_verilog: --lcu-sms must be 0 to 4";
         exit 2);
      strip acc rest
    | a :: rest -> strip (a :: acc) rest
  in
  let args = strip [] args in
  let lcu = !lcu in
  let lcu_period_bits = !period_bits and lcu_manch_rx = !manch_rx in
  match args with
  | [] ->
    let circuit, database =
      Polyglot_hw.Top.circuit
        ~num_sms:3
        ~imem_depth:64
        ~lcu
        ~lcu_period_bits
        ~lcu_manch_rx
        ?lcu_sms:!lcu_sms
        ~sram:false
        ()
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | "top" :: rest ->
    let num_sms, imem_depth, lcu = top_options rest ~lcu in
    let circuit, database =
      Polyglot_hw.Top.circuit
        ~num_sms
        ~imem_depth
        ~lcu
        ~lcu_period_bits
        ~lcu_manch_rx
        ?lcu_sms:!lcu_sms
        ~sram:false
        ()
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "top_sram" ] ->
    let circuit, database = Polyglot_hw.Top.circuit ~sram:true () in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "decode" ] -> Rtl.print Rtl.Language.Verilog (Polyglot_hw.Decode.circuit ())
  | [ "pio_block" ] ->
    let circuit, database =
      Polyglot_hw.Pio_block.circuit_with_database_cut
        ~lcu
        ~lcu_period_bits
        ~lcu_manch_rx
        ~lcu_sms:(Option.value !lcu_sms ~default:4)
        ~num_sms:4
        ~imem_depth:64
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "pio_block1" ] ->
    let circuit, database =
      Polyglot_hw.Pio_block.circuit_with_database_lcu ~lcu ~num_sms:1 ~imem_depth:64
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "hostlink" ] -> Rtl.print Rtl.Language.Verilog (Polyglot_hw.Hostlink.circuit ())
  | [ "lcu" ] -> Rtl.print Rtl.Language.Verilog (Polyglot_hw.Lcu.circuit ())
  | [ "chip" ] ->
    let circuit, database =
      Polyglot_hw.Chip.circuit_with_database_cut
        ~lcu
        ~lcu_period_bits
        ~lcu_manch_rx
        ~lcu_sms:(Option.value !lcu_sms ~default:4)
        ~num_sms:4
        ~imem_depth:64
        ~sram:false
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | _ -> usage ()
;;
