(* The RTL against the pgsim reference: the corpus at 4 SMs, and 500 generated cases at 1 and 4
   SMs (about 2 minutes in total, for CI). Any mismatch fails this test, and its report is printed. The full runs
   (10,000 cases, triage into classes, case files) are lockstep_cli triage; see the
   README in hw/test/cases/rtl. *)
open Polyglot_lockstep

let rtl ~num_sms = Polyglot_rtl_dut.Rtl_dut.create ~num_sms

let run (case : Case.t) =
  let num_sms = case.Case.num_sms in
  let reference =
    Dut.pgsim (module Pgsim : Dut.PGSIM) ~name:"pgsim-ref" ~pads_from_pins_in:false ~num_sms
  in
  Lockstep.run ~reference ~dut:(rtl ~num_sms) case
;;

let failures = ref 0

let report label = function
  | Lockstep.Pass _ -> ()
  | Lockstep.Fail f ->
    incr failures;
    Printf.printf "%s\n%s" label (Lockstep.report f)
;;

let () =
  List.iter
    (fun (name, c) -> report ("corpus " ^ name) (run c))
    (Corpus.cases ~cycles:3000 ~dir:"../../../../sw/pgasm/test/corpus" ());
  List.iter
    (fun sms ->
      for i = 0 to 499 do
        let c = Gen.generate_one ~seed:(100 + sms) i in
        report (Printf.sprintf "gen %d (sms %d)" i sms) (run { c with Case.num_sms = sms })
      done)
    [ 1; 4 ];
  (* The sweep without the LCU (sweep.ml): every reserved word, and the LCU-free cases. *)
  List.iter
    (fun (name, c) -> report ("sweep " ^ name) (run c))
    (List.filter (fun (_, c) -> not c.Case.lcu) (Sweep.for_run ()));
  (* Checked after the runs: the adapter records a port only when it is accessed. A port
     missing from the circuit reads as 0, which would hide a deleted port whenever its reference
     value is 0. Every port must be present. *)
  let missing = Polyglot_rtl_dut.Rtl_dut.missing_ports () in
  if missing <> [] then failwith ("RTL ports missing from the circuit: " ^ String.concat " " missing);
  (* The VCD export's port list is the circuit's input ports (vcd_export.ml), for every build the
     export runs against. *)
  List.iter
    (fun (cut, lcu, sms) ->
      let want = List.sort compare Vcd_export.pio_ports in
      let got = Polyglot_rtl_dut.Rtl_dut.input_ports ~cut ~lcu ~num_sms:sms in
      let got = List.filter (fun (n, _) -> n <> "clock") got in
      if got <> want
      then
        failwith
          (Printf.sprintf "VCD port list differs from the circuit (cut %b lcu %b sms %d)" cut lcu sms);
      (* The outputs the export writes (scope "outputs") are the circuit's output ports. *)
      let want_out = List.sort compare Vcd_export.pio_out_ports in
      let got_out = Polyglot_rtl_dut.Rtl_dut.output_ports ~cut ~lcu ~num_sms:sms in
      let got_out = List.filter (fun (n, _) -> n <> "clock") got_out in
      if got_out <> want_out
      then
        failwith
          (Printf.sprintf "VCD output list differs from the circuit (cut %b lcu %b sms %d)" cut lcu sms))
    [ false, false, 4; false, true, 4; true, true, 3 ];
  Printf.printf "rtl lockstep: %d mismatching cases\n" !failures;
  if !failures > 0 then exit 1
;;
