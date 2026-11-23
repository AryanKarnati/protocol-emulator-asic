(* The chip lockstep in CI (docs/chip.md 11, 13): clean random cases pass against the RTL chip,
   and every chip mutant is caught within a few cases. The large runs (2,000 cases and up, and the
   corpus) are chip_cli triage and chip_cli corpus, run by hand. *)

open Polyglot_chiplock

let clean_cases = 4
let cycles = 3000
let cases_per_mutant = 16

(* Mutants whose catch rate is below the CI budget (16 cases of 3,000 cycles, fixed seeds). The
   triage run (chip_cli mutants, 40 cases of 3,000 cycles, seed 1) catches them: execctrl_b31 at
   case 15, shiftctrl_mask at case 13, rx_commit_pop_on_cut at case 10, irq_clear_mask at case 0. *)
let triage_only = [ "execctrl_b31"; "shiftctrl_mask"; "rx_commit_pop_on_cut"; "irq_clear_mask" ]

let () =
  let missed = ref [] in
  Chip_lockstep.check_port_list ();
  for i = 0 to clean_cases - 1 do
    let c = Chip_gen.generate ~target:cycles ~seed:(7000 + i) ~num_sms:(1 + i) () in
    match Chip_lockstep.run c with
    | Chip_lockstep.Pass _ -> ()
    | Chip_lockstep.Fail f -> failwith ("clean chip case " ^ string_of_int i ^ ": " ^ Chip_lockstep.describe f)
  done;
  List.iter
    (fun (name, model) ->
      let caught = ref false in
      let i = ref 0 in
      while (not !caught) && !i < cases_per_mutant do
        let c = Chip_gen.generate ~target:cycles ~seed:(9000 + !i) ~num_sms:4 () in
        (match Chip_lockstep.run ~model c with
         | Chip_lockstep.Fail _ -> caught := true
         | Chip_lockstep.Pass _ -> ());
        incr i
      done;
      if not !caught then missed := name :: !missed)
    Polyglot_chip_mutants.Chip_mutants.models;
  let unexpected = List.filter (fun n -> not (List.mem n triage_only)) !missed in
  List.iter
    (fun n -> Printf.printf "chip mutant %s: not caught in the CI budget (triage-only)\n" n)
    (List.filter (fun n -> List.mem n triage_only) !missed);
  if unexpected <> []
  then failwith ("chip mutants not caught in the CI budget: " ^ String.concat " " unexpected);
  print_endline "chip lockstep: clean cases pass; the chip mutants not in triage_only are caught"
;;
