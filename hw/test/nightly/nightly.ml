(* Nightly lockstep (ai-usage.md block 6 ruling 4; PLAN block 6, nightly long runs).

   The Cyclesim lockstep, run for a wall-clock budget against the RTL, with fresh random cases each
   round. Each round runs one case of each suite:
   - pio_block, block 4 (LCU off): Gen.generate_one, at 1 and 4 SMs;
   - pio_block, the shipped LCU (cuts 1 and 2): Gen.generate_lcu_one, at 1, 3 and 4 SMs;
   - chip, shipped (3 SMs, 64 words, LCU with cuts 1 and 2): Chip_gen.generate;
   - chip, block 4 (3 SMs at 32 words, and 4 SMs at 64 words, LCU off).

   Environment:
   - LOCKSTEP_SEED: the seed of the run (default 1). Every case is a function of this seed and its
     round, so a failure is reproduced from the printed seed alone.
   - LOCKSTEP_BUDGET_S: the wall-clock budget in seconds (default 3600). A round that starts before
     the budget runs to its end.
   - LOCKSTEP_ROUND: run only this round index, then stop (the reproduce line of a mismatch uses it).

   The run prints the seed and the start time, a progress line per 100 rounds, and the case counts
   per suite at the end. On the first mismatch it prints the report (cycle, port, both values, the
   history), the case's seed and index, and the command that reproduces it, then exits 1. A clean
   run exits 0.

   Command (from the repository root, in a worktree with --root .):
     LOCKSTEP_SEED=<seed> LOCKSTEP_BUDGET_S=<seconds> dune exec --root . hw/test/nightly/nightly.exe

   For the Flow & proofs lane's stimulus, set LOCKSTEP_VCD_DIR to a directory as well: the RTL runs
   of this command export their input ports as VCD files there (vcd_export.ml). *)

open Polyglot_lockstep
open Polyglot_chiplock

let env_int name default =
  match Sys.getenv_opt name with
  | Some s -> int_of_string s
  | None -> default
;;

let seed = env_int "LOCKSTEP_SEED" 1
let budget_s = env_int "LOCKSTEP_BUDGET_S" 3600

(* LOCKSTEP_ROUND=<n>: run round n alone, then stop. A round is a function of the seed and its
   index, so this reproduces any round whatever the budget was. *)
let only_round = Option.map int_of_string (Sys.getenv_opt "LOCKSTEP_ROUND")

let counts = Hashtbl.create 8
let bump suite = Hashtbl.replace counts suite (1 + Option.value ~default:0 (Hashtbl.find_opt counts suite))

let fail ~suite ~how ~round report =
  Printf.printf "MISMATCH in %s (%s)\n%s" suite how report;
  Printf.printf
    "reproduce: LOCKSTEP_SEED=%d LOCKSTEP_ROUND=%d dune exec --root . hw/test/nightly/nightly.exe\n"
    seed round;
  exit 1
;;

let pio_run ~suite ~cut ~round ~how (c : Case.t) =
  let num_sms = c.Case.num_sms in
  let reference =
    Dut.pgsim ~lcu:c.Case.lcu ~cut (module Pgsim : Dut.PGSIM) ~name:"pgsim-ref" ~pads_from_pins_in:false
      ~num_sms
  in
  let dut =
    if cut
    then Polyglot_rtl_dut.Rtl_dut.create_cut ~num_sms
    else if c.Case.lcu
    then Polyglot_rtl_dut.Rtl_dut.create_lcu ~num_sms
    else Polyglot_rtl_dut.Rtl_dut.create ~num_sms
  in
  bump suite;
  match Lockstep.run ~reference ~dut c with
  | Lockstep.Pass _ -> ()
  | Lockstep.Fail f -> fail ~suite ~how:(Printf.sprintf "round %d, %s" round how) ~round (Lockstep.report f)
;;

let chip_run ~suite ~cut ~round ~how (c : Chip_case.t) =
  bump suite;
  match Chip_lockstep.run ~cut c with
  | Chip_lockstep.Pass _ -> ()
  | Chip_lockstep.Fail f ->
    fail ~suite ~how:(Printf.sprintf "round %d, %s" round how) ~round (Chip_lockstep.describe f)
;;

let () =
  let start = Unix.gettimeofday () in
  Printf.printf "nightly lockstep: seed %d, budget %d s\n%!" seed budget_s;
  let round = ref (Option.value only_round ~default:0) in
  let ran = ref 0 in
  let more () =
    match only_round with
    | Some _ -> !ran = 0
    | None -> Unix.gettimeofday () -. start < float_of_int budget_s
  in
  while more () do
    incr ran;
    let r = !round in
    let c = Gen.generate_one ~seed r in
    pio_run ~suite:"pio_block block4" ~cut:false ~round:r ~how:(Printf.sprintf "gen seed %d index %d, 4 SMs" seed r)
      { c with Case.num_sms = 4 };
    pio_run ~suite:"pio_block block4" ~cut:false ~round:r ~how:(Printf.sprintf "gen seed %d index %d, 1 SM" seed r)
      { c with Case.num_sms = 1 };
    List.iter
      (fun sms ->
        let lc = Gen.generate_lcu_one ~seed:(seed + 700 + sms) r in
        pio_run ~suite:"pio_block shipped LCU" ~cut:true ~round:r
          ~how:(Printf.sprintf "lcu seed %d index %d, %d SMs" (seed + 700 + sms) r sms)
          { lc with Case.num_sms = sms })
      [ 1; 3; 4 ];
    chip_run ~suite:"chip shipped" ~cut:true ~round:r
      ~how:(Printf.sprintf "chip seed %d, 3 SMs, 64 words, shipped" (seed + r))
      (Chip_gen.generate ~target:3000 ~seed:(seed + r) ~imem_depth:64 ~num_sms:3 ~lcu:true ~cut:true ());
    chip_run ~suite:"chip block4" ~cut:false ~round:r
      ~how:(Printf.sprintf "chip seed %d, 4 SMs, 64 words" (seed + r))
      (Chip_gen.generate ~target:3000 ~seed:(seed + r) ~imem_depth:64 ~num_sms:4 ());
    chip_run ~suite:"chip block4" ~cut:false ~round:r
      ~how:(Printf.sprintf "chip seed %d, 3 SMs, 32 words" (seed + r))
      (Chip_gen.generate ~target:3000 ~seed:(seed + r) ~imem_depth:32 ~num_sms:3 ());
    incr round;
    if !round mod 100 = 0
    then Printf.printf "round %d, %.0f s\n%!" !round (Unix.gettimeofday () -. start)
  done;
  Printf.printf "nightly lockstep: seed %d, %d rounds in %.0f s, no mismatch\n" seed !ran
    (Unix.gettimeofday () -. start);
  Hashtbl.iter (fun suite n -> Printf.printf "  %-22s %d cases\n" suite n) counts
;;
