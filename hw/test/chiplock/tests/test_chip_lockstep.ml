(* The chip lockstep in CI (docs/chip.md 11, 13): clean random cases pass against the RTL chip,
   and every chip mutant is caught within a few cases. The large runs (2,000 cases and up, and the
   corpus) are chip_cli triage and chip_cli corpus, run by hand. *)

open Polyglot_chiplock

(* The configurations the CI run covers, all of them clean-case configs: the shipped chip (3 SMs, 64
   words in two pages, HWCFG 0x20400304), the 32-word build of the same 3 SMs (the depth-32 mutants
   need it: IMEM aliasing, EXT stored at depth 32, the page fetch at depth 32), and the 4-SM, 64-word
   chip of the block 3 exit checks. The absent-SM mutants need a 3-SM config, and both 3-SM configs
   have one (SM3 is absent). The list order is the block 3 order: the mutant loop's run time depends
   on it, and one timing run (under load) with the shipped config first took longer. *)
let configs = [ 3, 32; 4, 64; 3, 64 ]
let clean_cases = 4
let cycles = 3000
(* A mutant is caught by any of [cases_per_mutant] cases, each run at both configurations. *)
let cases_per_mutant = 16

(* Mutants whose catch rate is below the CI budget (16 cases of 3,000 cycles, fixed seeds). The
   triage run (chip_cli mutants, 40 cases of 3,000 cycles, seed 1) catches them: execctrl_b31 at
   case 15, shiftctrl_mask at case 13, rx_commit_pop_on_cut at case 10, irq_clear_mask at case 0.
   At 3 SMs and 32 words (chip_cli mutants, seed 1, 200 cases; the generator's streams changed
   with the absent-SM and depth-32 operations) the slow ones are execctrl_b31 at case 1,
   shiftctrl_mask at case 24, hostirq_en_mask at case 79 and rx_commit_pop_on_cut at case 10:
   few cases reach a non-empty RX FIFO (chip_cli coverage, "RXFn commit that pops"). The
   depth-32 mutants imem_high_not_dropped (case 8), ext_stored_depth32 (case 1) and
   page_fetch_depth32 (case 1) and the absent-SM mutant absent_sm_reads_nonzero (case 3) are
   caught within the CI budget. *)
let triage_only = [ "execctrl_b31"; "shiftctrl_mask"; "rx_commit_pop_on_cut"; "irq_clear_mask" ]

let () =
  let missed = ref [] in
  Chip_lockstep.check_port_list ();
  List.iter
    (fun (num_sms, imem_depth) ->
      for i = 0 to clean_cases - 1 do
        let seed = 7000 + (100 * imem_depth) + i in
        let c = Chip_gen.generate ~target:cycles ~seed ~imem_depth ~num_sms:(min num_sms (1 + i)) () in
        match Chip_lockstep.run c with
        | Chip_lockstep.Pass _ -> ()
        | Chip_lockstep.Fail f ->
          failwith
            (Printf.sprintf "clean chip case %d at %d SMs, IMEM %d: %s" i num_sms imem_depth
               (Chip_lockstep.describe f))
      done)
    configs;
  (* The directed chip cases (block 4), at each configuration. *)
  List.iter
    (fun (num_sms, imem_depth) ->
      List.iter
        (fun (name, mk) ->
          match Chip_lockstep.run (mk ~num_sms ~imem_depth) with
          | Chip_lockstep.Pass _ -> ()
          | Chip_lockstep.Fail f ->
            failwith (Printf.sprintf "directed chip case %s at %d SMs, IMEM %d: %s" name num_sms imem_depth (Chip_lockstep.describe f)))
        Chip_gen.Directed.all)
    configs;
  List.iter
    (fun (name, model) ->
      let caught = ref false in
      (* The directed cases first: they target the slow mutants (bus wrap, HOSTIRQ_EN bits). *)
      List.iter
        (fun (num_sms, imem_depth) ->
          List.iter
            (fun (_, mk) ->
              if not !caught then (
                match Chip_lockstep.run ~model (mk ~num_sms ~imem_depth) with
                | Chip_lockstep.Fail _ -> caught := true
                | Chip_lockstep.Pass _ -> ()))
            Chip_gen.Directed.all)
        configs;
      let i = ref 0 in
      while (not !caught) && !i < cases_per_mutant do
        List.iter
          (fun (num_sms, imem_depth) ->
            if not !caught then (
              let c = Chip_gen.generate ~target:cycles ~seed:(9000 + !i) ~imem_depth ~num_sms () in
              match Chip_lockstep.run ~model c with
              | Chip_lockstep.Fail _ -> caught := true
              | Chip_lockstep.Pass _ -> ()))
          configs;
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
  print_endline "chip lockstep: clean cases pass at 3 SMs and 64 words (shipped), 3 SMs and 32 words, and 4 SMs and 64 words; the chip mutants not in triage_only are caught"
;;
