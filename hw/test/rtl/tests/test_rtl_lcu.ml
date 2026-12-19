(* The RTL with the LCU against the pgsim reference, at two configurations: the full LCU
   (lcu.md 1 to 8) and the shipped config (ruling 19, cuts 1 and 2: PERIOD 12.4, no Manchester
   receiver, on every SM). Each configuration runs the same cases: the directed cases, and
   LCU_CASES generated cases (default 60) at each of 1, 3 and 4 SMs. A longer run uses a larger
   count, for example LCU_CASES=500. Any mismatch fails the test, and its report is printed.

   Coverage (Pgsim.cov, reference side): each configuration starts from zero counters, prints the
   counters each case moved, and ends with a totals table and a gate. The gate fails when a
   required counter is zero at the default size or above. The shipped config's gate leaves out the
   Manchester receiver counters (rx_bits_code2 and violation), which cannot occur without it. *)
open Polyglot_lockstep

let count =
  match Sys.getenv_opt "LCU_CASES" with
  | Some s -> int_of_string s
  | None -> 60
;;

let run ~cut (case : Case.t) =
  let num_sms = case.Case.num_sms in
  let reference =
    Dut.pgsim ~lcu:case.Case.lcu ~cut
      (module Pgsim : Dut.PGSIM)
      ~name:"pgsim-ref" ~pads_from_pins_in:false ~num_sms
  in
  let dut =
    if cut
    then Polyglot_rtl_dut.Rtl_dut.create_cut ~num_sms
    else if case.Case.lcu
    then Polyglot_rtl_dut.Rtl_dut.create_lcu ~num_sms
    else Polyglot_rtl_dut.Rtl_dut.create ~num_sms
  in
  Lockstep.run ~build:(Printf.sprintf "cut=%b" cut) ~reference ~dut case
;;

let failures = ref 0
let cases = ref 0

(* Run one case and print the coverage it added. *)
let check ~cut label (c : Case.t) =
  let before = Array.copy Pgsim.cov in
  let r = run ~cut c in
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

(* The cases of one configuration. *)
let config_run ~name ~cut ~required =
  failures := 0;
  cases := 0;
  Array.fill Pgsim.cov 0 (Array.length Pgsim.cov) 0;
  Printf.printf "== configuration: %s\n" name;
  let check = check ~cut in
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
  (* The coverage sweep with the LCU (sweep.ml): every LCU word, and the LCU stall and virtual pin
     cases. The LCU-off sweep runs in test_rtl. *)
  List.iter
    (fun (n, c) -> check ("sweep " ^ n) c)
    (List.filter (fun (_, c) -> c.Case.lcu) (Sweep.for_run ()));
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
  Printf.printf "coverage totals over %d cases (reference side), %s:\n" !cases name;
  Array.iteri
    (fun i n ->
      Printf.printf "  %-14s %9d%s\n" n Pgsim.cov.(i) (if Pgsim.cov.(i) = 0 then "  ZERO" else ""))
    Pgsim.cov_names;
  let zero =
    List.filter
      (fun n ->
        let idx = ref (-1) in
        Array.iteri (fun i m -> if m = n then idx := i) Pgsim.cov_names;
        !idx < 0 || Pgsim.cov.(!idx) = 0)
      required
  in
  let gated = count >= 60 && Sys.getenv_opt "LCU_INDEX" = None in
  if zero <> [] && gated
  then (
    Printf.printf "coverage gate FAILED (%s): zero counters: %s\n" name (String.concat " " zero);
    incr failures);
  Printf.printf "coverage gate (%s): %s\n" name
    (if not gated then "not enforced (small run)" else if zero = [] then "all required counters hit" else "failed");
  Printf.printf "rtl lcu lockstep (%s): %d cases, %d mismatching\n" name !cases !failures;
  !failures
;;

let () =
  let full_required =
    [ "tx_outs_code0"; "tx_outs_code1"; "tx_outs_code2"; "tx_outs_code3"
    ; "rx_bits_code0"; "rx_bits_code1"; "rx_bits_code2"; "rx_bits_code3"
    ; "stuff_sent"; "stuff_removed"; "stuff_error"; "overrun"; "violation"; "idle_rise"; "se0_rise"
    ; "in_lcu_1_8"; "in_lcu_9_16"; "in_lcu_17_31"; "in_lcu_32"; "in_lcu_autopush"; "clr"
    ; "dbg_sel_7"; "dbg_sel_8"; "dbg_sel_9"; "dbg_sel_10" ]
  in
  let shipped_required =
    List.filter (fun n -> n <> "rx_bits_code2" && n <> "violation") full_required
  in
  let f1 = config_run ~name:"full LCU" ~cut:false ~required:full_required in
  let f2 = config_run ~name:"shipped: cuts 1 and 2" ~cut:true ~required:shipped_required in
  if f1 + f2 > 0 then exit 1
;;
