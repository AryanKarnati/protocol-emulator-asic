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
  Printf.printf "rtl lcu lockstep: %d cases, %d mismatching\n" !cases !failures;
  if !failures > 0 then exit 1
;;
