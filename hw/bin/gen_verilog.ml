(* Prints Verilog to stdout.

   With no argument: the shipped Tiny Tapeout top, module polyglot, with 3 engines and
   64 words of IMEM, and the shipped LCU (lcu.md 9 cuts 1 and 2: PERIOD 12.4, no
   Manchester receiver). Its submodules are included. This is the Verilog of
   src/polyglot.v.
   With one argument, for the block 2 modules (engine.md section 8):
   - decode: the decoder alone;
   - pio_block: the block with 4 engines;
   - pio_block1: the block with 1 engine.
   Each prints the module with all of its submodules. These default to no LCU.
   - lcu: the LCU of block 5 alone (lcu.md), module [lcu], ports as in hw/lcu.mli.
   Block 3 (chip.md section 3):
   - hostlink: the SPI host link alone;
   - chip: the chip with 4 engines, 64 words and the debug ports;
   - top_sram: the Tiny Tapeout top with the SRAM trial window (chip.md 8.4).
   - top [--num-sms N] [--imem-depth D]: the Tiny Tapeout top with N engines (1 to 4) and
     an instruction memory of D words (32 or 64). Defaults 3 and 64 (the shipped chip).
     --imem-depth 32 gives the 3/32 build, which is not shipped. SRAM is absent.

   LCU options (block 5, lcu.md 1 and 9), any position:
   - --lcu / --no-lcu: with or without the LCU. The chip-level outputs (the no-argument
     form, top, chip, top_sram) default to the LCU; decode, pio_block, pio_block1 and lcu
     do not apply it by default.
   - --full-lcu: the full LCU (PERIOD 20 bits, Manchester receiver), as in the routing
     trials before cuts 1 and 2 (lcu.md 9).
   - --lcu-period-bits 16|20: PERIOD width (cut 1 is 16; the shipped default).
   - --manch-rx / --no-manch-rx: the Manchester receiver (cut 2 is --no-manch-rx; the
     shipped default is none).
   - --lcu-sms N: only engines 0 to N-1 have an LCU (cut 3). Default: all engines. *)

open Hardcaml

let usage () =
  prerr_endline "usage: gen_verilog [--lcu | --no-lcu | --full-lcu] [--lcu-period-bits 16|20] [--manch-rx | --no-manch-rx] [--lcu-sms N] [decode | lcu | pio_block | pio_block1 | hostlink | chip | top_sram | top [--num-sms N] [--imem-depth D]]";
  exit 2
;;

(* The options of the [top] subcommand: --num-sms N and --imem-depth D, in either order,
   each given at most once. *)
let top_options args =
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
  !num_sms, !imem_depth
;;

let () =
  let args = List.tl (Array.to_list Sys.argv) in
  (* None means the subcommand's default (see the header). *)
  let lcu = ref None in
  (* The shipped LCU is cuts 1 and 2 (lcu.md 9, ruling 19). *)
  let period_bits = ref 16 and manch_rx = ref false and lcu_sms = ref None in
  let rec strip acc = function
    | [] -> List.rev acc
    | "--lcu" :: rest -> lcu := Some true; strip acc rest
    | "--no-lcu" :: rest -> lcu := Some false; strip acc rest
    | "--full-lcu" :: rest ->
      lcu := Some true;
      period_bits := 20;
      manch_rx := true;
      strip acc rest
    | "--no-manch-rx" :: rest -> manch_rx := false; strip acc rest
    | "--manch-rx" :: rest -> manch_rx := true; strip acc rest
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
  let lcu_for default = Option.value !lcu ~default in
  let lcu_period_bits = !period_bits and lcu_manch_rx = !manch_rx in
  match args with
  | [] ->
    let circuit, database =
      Polyglot_hw.Top.circuit
        ~num_sms:3
        ~imem_depth:64
        ~lcu:(lcu_for true)
        ~lcu_period_bits
        ~lcu_manch_rx
        ?lcu_sms:!lcu_sms
        ~sram:false
        ()
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | "top" :: rest ->
    let num_sms, imem_depth = top_options rest in
    let circuit, database =
      Polyglot_hw.Top.circuit
        ~num_sms
        ~imem_depth
        ~lcu:(lcu_for true)
        ~lcu_period_bits
        ~lcu_manch_rx
        ?lcu_sms:!lcu_sms
        ~sram:false
        ()
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "top_sram" ] ->
    let circuit, database =
      Polyglot_hw.Top.circuit
        ~lcu:(lcu_for true)
        ~lcu_period_bits
        ~lcu_manch_rx
        ?lcu_sms:!lcu_sms
        ~sram:true
        ()
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "decode" ] -> Rtl.print Rtl.Language.Verilog (Polyglot_hw.Decode.circuit ())
  | [ "pio_block" ] ->
    let circuit, database =
      Polyglot_hw.Pio_block.circuit_with_database_cut
        ~lcu:(lcu_for false)
        ~lcu_period_bits
        ~lcu_manch_rx
        ~lcu_sms:(Option.value !lcu_sms ~default:4)
        ~num_sms:4
        ~imem_depth:64
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "pio_block1" ] ->
    let circuit, database =
      Polyglot_hw.Pio_block.circuit_with_database_cut
        ~lcu:(lcu_for false)
        ~lcu_period_bits
        ~lcu_manch_rx
        ~lcu_sms:(Option.value !lcu_sms ~default:1)
        ~num_sms:1
        ~imem_depth:64
    in
    Rtl.print ~database Rtl.Language.Verilog circuit
  | [ "hostlink" ] -> Rtl.print Rtl.Language.Verilog (Polyglot_hw.Hostlink.circuit ())
  | [ "lcu" ] ->
    Rtl.print
      Rtl.Language.Verilog
      (Polyglot_hw.Lcu.circuit ~period_bits:lcu_period_bits ~manch_rx:lcu_manch_rx ())
  | [ "chip" ] ->
    let circuit, database =
      Polyglot_hw.Chip.circuit_with_database_cut
        ~lcu:(lcu_for true)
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
