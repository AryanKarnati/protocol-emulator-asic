(* The functional coverage gate (PLAN block 6, Model & tests A; ai-usage.md block 6 rulings 3 and
   4). The cases are the cases of the pio_block lockstep and of the chip lockstep, run on pgsim's
   side only: the bins in hw/test/coverage.ml are classified from pgsim's attempts, not from the
   RTL. The gate fails unless every required bin is hit.

   The LCU crosses count the shipped configuration (LCU on, cuts 1 and 2), so the LCU cases run
   with cut = true. *)

open Polyglot_lockstep
open Polyglot_chiplock

let corpus_dir = "../../../sw/pgasm/test/corpus"

(* pio_block: the lockstep's random cases (test_lockstep, seed 11), its corpus and directed cases,
   and the LCU cases at the shipped cuts (test_lcu_mutants). *)
let pio_cases () =
  let random = List.init 300 (fun i -> "gen", Gen.generate_one ~seed:11 i) in
  let corpus = Corpus.cases ~cycles:1000 ~dir:corpus_dir () in
  let directed =
    List.map (fun (n, mk) -> "directed " ^ n, mk ()) (Directed.all @ Directed.halt_all)
  in
  let lcu = List.init 120 (fun i -> "lcu gen", Gen.generate_lcu_one ~seed:900 i) in
  random @ corpus @ directed @ lcu @ Sweep.all ()
;;

(* The pgsim reference of the lockstep, alone: the same cycles, with no DUT. *)
let run_pio ((_, (c : Case.t)) : string * Case.t) =
  Coverage.new_case ();
  let dut =
    Dut.pgsim ~lcu:c.Case.lcu ~cut:true
      (module Pgsim : Dut.PGSIM)
      ~name:"coverage" ~pads_from_pins_in:false ~num_sms:c.Case.num_sms
  in
  ignore (dut.Dut.cycle (Ports.idle ~rst_n:false));
  Array.iter (fun inp -> ignore (dut.Dut.cycle inp)) (Case.dense c)
;;

(* The chip lockstep's model side (Chip, the whole-chip golden model), alone. *)
let run_chip ~cut (c : Chip_case.t) =
  Coverage.new_case ();
  let c = Chip_case.normalise c in
  let m =
    Chip.create ~num_sms:c.Chip_case.num_sms ~imem_depth:c.Chip_case.imem_depth
      ~lcu:c.Chip_case.lcu ~cut1:cut ~cut2:cut ()
  in
  Array.iter
    (fun (y : Chip_case.cyc) ->
      if y.Chip_case.rst
      then Chip.reset m
      else ignore (Chip.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio))
    c.Chip_case.cycles
;;

let chip_cases () =
  (* The shipped chip: 3 SMs, 64 words, LCU with cuts 1 and 2 (chip_lockstep's configs). *)
  let shipped =
    List.init 8 (fun i ->
      ( "chip shipped"
      , Chip_gen.generate ~target:3000 ~seed:(7000 + (100 * 64) + i) ~imem_depth:64 ~num_sms:3
          ~lcu:true ~cut:true () ))
  in
  (* The other configurations of the chip lockstep, without the LCU (block 4 chips). *)
  let others =
    List.concat_map
      (fun (num_sms, imem_depth) ->
        List.init 4 (fun i ->
          ( Printf.sprintf "chip %d SM %d words" num_sms imem_depth
          , Chip_gen.generate ~target:3000 ~seed:(7000 + (100 * imem_depth) + i) ~imem_depth
              ~num_sms:(min num_sms (1 + i)) () )))
      [ 3, 32; 4, 64 ]
  in
  (* The chip directed cases (chip_lockstep), at the shipped configuration. *)
  let directed =
    List.map
      (fun (n, mk) -> "chip directed " ^ n, mk ~num_sms:3 ~imem_depth:64)
      Chip_gen.Directed.all
  in
  shipped @ others @ directed
;;

let () =
  Coverage.reset ();
  let pio = pio_cases () in
  let chip = chip_cases () in
  Coverage.collecting (fun () ->
    List.iter run_pio pio;
    List.iter (fun (_, c) -> run_chip ~cut:true c) chip);
  let rows, dups = Coverage.summary () in
  Printf.printf
    "functional coverage (pgsim side): %d pio_block cases, %d chip cases, %d required bins\n"
    (List.length pio) (List.length chip) (Coverage.required_total ());
  Printf.printf "%-12s %8s %6s %11s\n" "category" "required" "hit" "infeasible";
  List.iter
    (fun (r : Coverage.row) ->
      Printf.printf "%-12s %8d %6d %11d\n" r.Coverage.category r.Coverage.required_n r.Coverage.hit_n
        r.Coverage.infeasible_n)
    rows;
  let total f = List.fold_left (fun n r -> n + f r) 0 rows in
  let req = total (fun r -> r.Coverage.required_n) and hit = total (fun r -> r.Coverage.hit_n) in
  let inf = List.length Coverage.infeasible in
  Printf.printf "%-12s %8d %6d %11d\n" "total" req hit inf;
  List.iter
    (fun (cat, name, why) -> Printf.printf "infeasible [%s] %s: %s\n" cat name why)
    Coverage.infeasible;
  let missing_all = List.concat_map (fun (r : Coverage.row) -> r.Coverage.missing) rows in
  (* WAIVED bins are printed on every run, hit or not, and do not fail the gate while they are
     missing. A waived bin that is hit is reported, so its waiver can be dropped. *)
  List.iter
    (fun (cat, name, why) ->
      let state = if List.mem name missing_all then "still missing" else "hit, waiver can go" in
      Printf.printf "WAIVED [%s] %s (%s): %s\n" cat name state why)
    Coverage.waived;
  let waived_names = List.map (fun (_, n, _) -> n) Coverage.waived in
  let missing = List.filter (fun m -> not (List.mem m waived_names)) missing_all in
  if dups <> [] then failwith ("coverage: bins listed twice: " ^ String.concat " " dups);
  if Coverage.waived <> []
  then failwith "coverage gate: waivers are not allowed (every required bin must be hit or infeasible)";
  if missing <> []
  then (
    List.iter (fun m -> Printf.printf "MISSING %s\n" m) missing;
    failwith (Printf.sprintf "coverage gate: %d required bins not hit" (List.length missing)));
  Printf.printf "coverage gate: every required bin is hit or waived (%d waived)\n"
    (List.length Coverage.waived)
;;
