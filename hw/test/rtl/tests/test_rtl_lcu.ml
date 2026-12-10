(* The RTL with the LCU (lcu = true) against the pgsim reference with the LCU (lcu.md). The
   CI-sized run is LCU_CASES generated cases (default 60) at each of 1, 3 and 4 SMs. A longer run
   uses a larger count, for example LCU_CASES=500. Any mismatch fails the test, and its report is
   printed. *)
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

let report label = function
  | Lockstep.Pass _ -> incr cases
  | Lockstep.Fail f ->
    incr cases;
    incr failures;
    Printf.printf "%s\n%s" label (Lockstep.report f)
;;

let () =
  List.iter
    (fun sms ->
      for i = 0 to count - 1 do
        let c = Gen.generate_lcu_one ~seed:(700 + sms) i in
        report (Printf.sprintf "lcu gen %d (sms %d)" i sms) (run { c with Case.num_sms = sms })
      done)
    [ 1; 3; 4 ];
  let missing = Polyglot_rtl_dut.Rtl_dut.missing_ports () in
  if missing <> [] then failwith ("RTL ports missing from the circuit: " ^ String.concat " " missing);
  Printf.printf "rtl lcu lockstep: %d cases, %d mismatching\n" !cases !failures;
  if !failures > 0 then exit 1
;;
