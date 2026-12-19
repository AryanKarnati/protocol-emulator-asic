(* The chip lockstep in CI (docs/chip.md 11, 13): clean random cases pass against the RTL chip, the
   directed chip cases pass, and every chip mutant outside [triage_only] is caught. The large runs
   (2,000 cases and up, and the corpus) are chip_cli triage and chip_cli corpus, run by hand; the
   triage-only mutants are caught there (chip_cli mutants, docs/chip.md 13). *)

open Polyglot_chiplock

(* The configurations the CI run covers, all of them clean-case configs: the shipped chip (3 SMs, 64
   words in two pages, HWCFG 0x20400304), the 32-word build of the same 3 SMs (the depth-32 mutants
   need it), and the 4-SM, 64-word chip of the block 3 exit checks. The absent-SM mutants need a
   3-SM config, and both 3-SM configs have one (SM3 is absent). The list order is the one the CI
   budget was measured with (docs/chip.md 13). *)
let all_configs = [ 3, 32; 4, 64; 3, 64 ]

(* VCD-only shipped mode: with LOCKSTEP_VCD_DIR and LOCKSTEP_VCD_SHIPPED set, only the shipped
   configuration (3 SMs, 64 words) runs, and the mutant sweep is skipped. The VCDs are the output. *)
let vcd_shipped = Sys.getenv_opt "LOCKSTEP_VCD_DIR" <> None && Sys.getenv_opt "LOCKSTEP_VCD_SHIPPED" <> None
let configs = if vcd_shipped then [ 3, 64 ] else all_configs

let clean_cases = 4
let cycles = 3000
let cases_per_mutant = 16

(* Mutants whose catch rate is too low for the CI budget (docs/chip.md 13): they are not run in CI.
   chip_cli mutants (40 cases of 3,000 cycles, seed 1) and chip_cli triage run them, and they catch
   them: execctrl_b31 at case 15 (3/32, without the RX feed), shiftctrl_mask at case 7 (4/64),
   rx_commit_pop_on_cut at case 2 (3/64), irq_clear_mask at case 0 (4/64). *)
let triage_only = [ "execctrl_b31"; "shiftctrl_mask"; "rx_commit_pop_on_cut"; "irq_clear_mask" ]

let contains s sub =
  let n = String.length s and m = String.length sub in
  let rec go i = i + m <= n && (String.sub s i m = sub || go (i + 1)) in
  go 0

(* The directed cases that are slow (several seconds at 3 SMs) run only against the mutants they
   can show: a mutant of the same register family. The other directed cases are cheap (under a
   second) and run against every mutant. *)
let directed_scope =
  [ "pad_inv_all_bits", [ "pad"; "padin"; "od" ]
  ; "slow_clkdiv_halt", [ "clkdiv"; "r16"; "halt" ]
  ; "high_bit_config", [ "pinctrl"; "shiftctrl"; "execctrl"; "clkdiv"; "bit31" ]
  ; "dbg_window_values", [ "isr"; "dbg"; "osr" ]
  ; "page1_run", [ "page" ]
  ]

let directed_applies mutant name =
  match List.assoc_opt name directed_scope with
  | None -> true
  | Some keys -> List.exists (contains mutant) keys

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
            (Printf.sprintf "clean chip case %d at %d SMs (of the %d-SM config), IMEM %d: %s" i
               c.Chip_case.num_sms num_sms imem_depth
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
            failwith
              (Printf.sprintf "directed chip case %s at %d SMs, IMEM %d: %s" name num_sms imem_depth
                 (Chip_lockstep.describe f)))
        Chip_gen.Directed.all)
    configs;
  List.iter
    (fun (name, model) ->
      if List.mem name triage_only
      then Printf.printf "chip mutant %s: skipped in CI (triage-only, docs/chip.md 13)\n" name
      else (
        let caught = ref false in
        (* The directed cases first, where they apply to the mutant: they are the cheap, targeted
           catches. *)
        List.iter
          (fun (num_sms, imem_depth) ->
            List.iter
              (fun (dname, mk) ->
                if (not !caught) && directed_applies name dname
                then (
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
        if not !caught then missed := name :: !missed))
    (if vcd_shipped then [] else Polyglot_chip_mutants.Chip_mutants.models);
  if !missed <> []
  then failwith ("chip mutants not caught in CI: " ^ String.concat " " (List.rev !missed));
  if vcd_shipped
  then print_endline "chip lockstep: VCD-only shipped mode (3 SMs, 64 words): clean and directed cases run, mutants skipped"
  else print_endline
    "chip lockstep: clean cases pass at 3 SMs and 32 words, 4 SMs and 64 words, and 3 SMs and 64 words; \
     the directed cases pass at each configuration; every CI chip mutant is caught"
;;
