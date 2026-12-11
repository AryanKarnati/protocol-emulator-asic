(* The RTL with the LCU (lcu = true) against the pgsim reference with the LCU (lcu.md). The
   CI-sized run is LCU_CASES generated cases (default 60) at each of 1, 3 and 4 SMs, plus the
   directed STUFF_DUE case. A longer run uses a larger count, for example LCU_CASES=500. Any
   mismatch fails the test, and its report is printed.

   Coverage (Pgsim.cov, reference side): each case prints the counters it moved, and the totals
   table at the end flags every counter that stayed at zero. *)
open Polyglot_lockstep

let count =
  match Sys.getenv_opt "LCU_CASES" with
  | Some s -> int_of_string s
  | None -> 60
;;

let run (case : Case.t) =
  let num_sms = case.Case.num_sms in
  let reference =
    Dut.pgsim ~lcu:case.Case.lcu
      (module Pgsim : Dut.PGSIM)
      ~name:"pgsim-ref" ~pads_from_pins_in:false ~num_sms
  in
  let dut =
    if case.Case.lcu
    then Polyglot_rtl_dut.Rtl_dut.create_lcu ~num_sms
    else Polyglot_rtl_dut.Rtl_dut.create ~num_sms
  in
  Lockstep.run ~reference ~dut case
;;

let failures = ref 0
let cases = ref 0

(* Run one case and print the coverage it added. *)
let check label (c : Case.t) =
  let before = Array.copy Pgsim.cov in
  let r = run c in
  incr cases;
  let moved =
    List.filter_map
      (fun i ->
        let d = Pgsim.cov.(i) - before.(i) in
        if d > 0 then Some (Printf.sprintf "%s=%d" Pgsim.cov_names.(i) d) else None)
      (List.init (Array.length Pgsim.cov) (fun i -> i))
  in
  Printf.printf "cov %s: %s\n" label (String.concat " " moved);
  match r with
  | Lockstep.Pass _ -> ()
  | Lockstep.Fail f ->
    incr failures;
    Printf.printf "%s\n%s" label (Lockstep.report f);
    Printf.printf "case %s\n" (Case.to_text c)
;;

let () =
  check "directed STUFF_DUE (1 SM)" (Gen.directed_stuff_due ~num_sms:1);
  check "directed TX run gate (1 SM)" (Gen.directed_tx_run_gate ());
  check "directed stuff OSR (1 SM)" (Gen.directed_stuff_osr ());
  check "directed SE0 read, sync (1 SM)" (Gen.directed_se0_read ~bypass:false);
  check "directed SE0 read, bypass (1 SM)" (Gen.directed_se0_read ~bypass:true);
  check "directed raw OUT CRC, crc_dir 0 width 8 (ruling 9)" (Gen.directed_raw_out_crc ~crc_dir:0 ~crc_w:8 ~poly:0x07 ~init:0xFF);
  check "directed raw OUT CRC, crc_dir 1 width 32 (ruling 9)" (Gen.directed_raw_out_crc ~crc_dir:1 ~crc_w:32 ~poly:0x04C11DB7 ~init:0xFFFF_FFFF);
  check "directed raw OUT CRC, crc_dir 0 width 16 (ruling 9)" (Gen.directed_raw_out_crc ~crc_dir:0 ~crc_w:16 ~poly:0x1021 ~init:0xFFFF);
  check "directed IN LCU autopush threshold (right, 1 SM)" (Gen.directed_in_autopush_threshold ());
  check "directed IN LCU left order (1 SM)" (Gen.directed_in_lcu_left_order ());
  check "directed restart with set lcu CLR (ruling 18)" (Gen.directed_restart_set ~imm:16);
  check "directed restart with set lcu CLR and enables (ruling 18)" (Gen.directed_restart_set ~imm:31);
  check "directed restart with coded OUT (ruling 18)" (Gen.directed_restart_out ());
  List.iter
    (fun sms ->
      let only =
        match Sys.getenv_opt "LCU_INDEX" with
        | Some l -> List.map int_of_string (String.split_on_char ',' l)
        | None -> List.init count (fun i -> i)
      in
      List.iter
        (fun i ->
          let c = Gen.generate_lcu_one ~seed:(700 + sms) i in
          check (Printf.sprintf "lcu gen %d (sms %d)" i sms) { c with Case.num_sms = sms })
        only)
    [ 1; 3; 4 ];
  let missing = Polyglot_rtl_dut.Rtl_dut.missing_ports () in
  if missing <> [] then failwith ("RTL ports missing from the circuit: " ^ String.concat " " missing);
  Printf.printf "coverage totals over %d cases (reference side):\n" !cases;
  Array.iteri
    (fun i name ->
      Printf.printf "  %-14s %9d%s\n" name Pgsim.cov.(i) (if Pgsim.cov.(i) = 0 then "  ZERO" else ""))
    Pgsim.cov_names;
  (* Coverage gate (default run and above): every counter below must be hit at least once. *)
  let required =
    [ "tx_outs_code0"; "tx_outs_code1"; "tx_outs_code2"; "tx_outs_code3"
    ; "rx_bits_code0"; "rx_bits_code1"; "rx_bits_code2"; "rx_bits_code3"
    ; "stuff_sent"; "stuff_removed"; "stuff_error"; "overrun"; "violation"; "idle_rise"; "se0_rise"
    ; "in_lcu_1_8"; "in_lcu_9_16"; "in_lcu_17_31"; "in_lcu_32"; "in_lcu_autopush"; "clr"
    ; "dbg_sel_7"; "dbg_sel_8"; "dbg_sel_9"; "dbg_sel_10" ]
  in
  let zero =
    List.filter
      (fun name ->
        let idx = ref (-1) in
        Array.iteri (fun i n -> if n = name then idx := i) Pgsim.cov_names;
        !idx < 0 || Pgsim.cov.(!idx) = 0)
      required
  in
  let gated = count >= 60 && Sys.getenv_opt "LCU_INDEX" = None in
  if zero <> [] && gated
  then (
    Printf.printf "coverage gate FAILED: zero counters: %s\n" (String.concat " " zero);
    incr failures);
  Printf.printf "coverage gate: %s\n" (if not gated then "not enforced (small run)" else if zero = [] then "all required counters hit" else "failed");
  Printf.printf "rtl lcu lockstep: %d cases, %d mismatching\n" !cases !failures;
  if !failures > 0 then exit 1
;;
