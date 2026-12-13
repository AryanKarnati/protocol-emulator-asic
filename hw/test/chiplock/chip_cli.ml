(* chip_cli: the top-level lockstep from the command line (docs/chip.md 11).
   Every command takes --sms K (1 to 4 SMs) and --imem-depth D (32 or 64 words, default 64).
   The shipped chip is --sms 3 --imem-depth 32.
   triage  --count N --seed S --sms K --imem-depth D [--cycles C] [--out-dir D]   random chip cases
   replay  FILE [--dut rtl]                                        one case file
   shrink  FILE --out PATH                                         shrink a failing case file
   corpus  [--sms K] [--imem-depth D] [--cycles C] [--dir D]       the pico-examples corpus
   gen     --seed S --sms K --imem-depth D --out PATH              write one generated case *)

open Polyglot_chiplock

(* The corpus programs, loaded by the generator in place of the random legal programs when present. *)
let programs_lazy =
  lazy
    (try
       Array.of_list (List.map snd (Polyglot_lockstep.Corpus.cases ~cycles:100 ~dir:"sw/pgasm/test/corpus" ()))
     with _ -> [||])
;;

let programs () = Lazy.force programs_lazy

let flag args name default =
  let rec go = function
    | k :: v :: _ when k = name -> v
    | _ :: rest -> go rest
    | [] -> default
  in
  go args
;;

let int_flag args name default = int_of_string (flag args name (string_of_int default))

let report label = function
  | Chip_lockstep.Pass { cycles } -> Printf.printf "%s: pass, %d cycles\n" label cycles
  | Chip_lockstep.Fail f -> Printf.printf "%s: %s\n" label (Chip_lockstep.describe f)
;;

let cmd_triage args =
  let count = int_flag args "--count" 100 in
  let seed = int_flag args "--seed" 1 in
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let cycles = int_flag args "--cycles" 4000 in
  let out_dir = flag args "--out-dir" "." in
  let t0 = Sys.time () in
  let passed = ref 0 and failed = ref 0 and total = ref 0 in
  for i = 0 to count - 1 do
    let c = Chip_gen.generate ~programs:(programs ()) ~target:cycles ~seed:((seed * 1_000_003) + i) ~imem_depth ~num_sms:sms () in
    total := !total + Array.length c.Chip_case.cycles;
    match Chip_lockstep.run c with
    | Chip_lockstep.Pass _ -> incr passed
    | Chip_lockstep.Fail f when List.mem "--no-shrink" args ->
      incr failed;
      Printf.printf "case %d (seed %d): %s\n" i ((seed * 1_000_003) + i) (Chip_lockstep.describe f)
    | Chip_lockstep.Fail f ->
      incr failed;
      let shrunk, sf, steps = Chip_lockstep.shrink c f in
      let path = Filename.concat out_dir (Printf.sprintf "chip_fail_%d_%d.json" seed i) in
      Chip_case.write_file path shrunk;
      Printf.printf "case %d: %s\n  shrunk in %d runs to %d cycles: %s\n  -> %s\n" i
        (Chip_lockstep.describe f) steps (Array.length shrunk.Chip_case.cycles)
        (Chip_lockstep.describe sf) path
  done;
  let secs = Sys.time () -. t0 in
  Printf.printf
    "chip triage: %d cases at %d SMs, IMEM %d (seed %d): %d passed, %d failed, %d cycles, %.1f s (%.2f cases/s, %.0f cycles/s)\n"
    count sms imem_depth seed !passed !failed !total secs
    (float_of_int count /. secs)
    (float_of_int !total /. secs);
  if !failed = 0 then 0 else 1
;;

(* unwritten --count N --seed S --sms K --imem-depth D [--cycles C]: how many generated cases fetch
   a never-written IMEM word (the model alone). Exit 1 when any case does. *)
let cmd_unwritten args =
  let count = int_flag args "--count" 100 in
  let seed = int_flag args "--seed" 1 in
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let cycles = int_flag args "--cycles" 4000 in
  let hits = ref 0 and cycles_hit = ref 0 in
  for i = 0 to count - 1 do
    let c = Chip_gen.generate ~programs:(programs ()) ~target:cycles ~seed:((seed * 1_000_003) + i) ~imem_depth ~num_sms:sms () in
    let n = Chip_lockstep.unwritten_cycles c in
    if n > 0 then incr hits;
    cycles_hit := !cycles_hit + n
  done;
  Printf.printf "unwritten IMEM fetch: %d of %d cases (%d cycles) at %d SMs, IMEM %d (seed %d)\n" !hits count
    !cycles_hit sms imem_depth seed;
  if !hits = 0 then 0 else 1
;;

let cmd_replay args file =
  let c = Chip_case.normalise (Chip_case.read_file file) in
  ignore args;
  match Chip_lockstep.run c with
  | Chip_lockstep.Pass _ as o ->
    report ("replay " ^ file) o;
    0
  | Chip_lockstep.Fail _ as o ->
    report ("replay " ^ file) o;
    1
;;

let cmd_shrink args file =
  let out = flag args "--out" "shrunk_chip.json" in
  let c = Chip_case.normalise (Chip_case.read_file file) in
  match Chip_lockstep.run c with
  | Chip_lockstep.Pass _ ->
    Printf.printf "shrink %s: passes, nothing to shrink\n" file;
    0
  | Chip_lockstep.Fail f ->
    let shrunk, sf, steps = Chip_lockstep.shrink c f in
    Chip_case.write_file out shrunk;
    Printf.printf "shrunk %s in %d runs to %d cycles: %s -> %s\n" file steps
      (Array.length shrunk.Chip_case.cycles) (Chip_lockstep.describe sf) out;
    1
;;

let cmd_corpus args =
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let cycles = int_flag args "--cycles" 3000 in
  let dir = flag args "--dir" "sw/pgasm/test/corpus" in
  let cases = Polyglot_lockstep.Corpus.cases ~cycles ~dir () in
  let fails = ref 0 in
  List.iter
    (fun (name, lc) ->
      let c = Chip_gen.corpus ~cycles ~imem_depth ~num_sms:sms lc in
      match Chip_lockstep.run c with
      | Chip_lockstep.Pass _ -> ()
      | Chip_lockstep.Fail f ->
        incr fails;
        Printf.printf "corpus %s: %s\n" name (Chip_lockstep.describe f))
    cases;
  Printf.printf "chip corpus: %d programs at %d SMs, IMEM %d, through the host link, %d failed\n"
    (List.length cases) sms imem_depth !fails;
  if !fails = 0 then 0 else 1
;;

(* trace FILE --from A --to B: the pins and the model's pads of each cycle in the range. *)
let cmd_trace args file =
  let c = Chip_case.normalise (Chip_case.read_file file) in
  let from = int_flag args "--from" 0 and upto = int_flag args "--to" 40 in
  let m = Chip.create ~num_sms:c.Chip_case.num_sms ~imem_depth:c.Chip_case.imem_depth () in
  Array.iteri
    (fun k (y : Chip_case.cyc) ->
      if y.rst then Chip.reset m
      else (
        (match (Pgsim.debug (Chip.pio m) 0).Pgsim.latch with
         | Pgsim.Host_latch w -> Printf.printf "LATCH at %d word %04x\n" k w
         | _ -> ());
        let o = Chip.step m ~ui_in:y.ui ~uio_ext:y.uio in
        if o.Chip.bus.Chip.write then Printf.printf "WRITE at %d addr %04x data %08x\n" k o.Chip.bus.Chip.addr o.Chip.bus.Chip.wdata;
        if k >= from && k <= upto then (let (f, r) = Chip.frame_state m in Printf.printf "FS %d ui=%02x open=%b rises=%d\n" k y.ui f r);
        if (o.Chip.bus.Chip.read || o.Chip.bus.Chip.commit) && k >= from && k <= upto then Printf.printf "BUS at %d read=%b commit=%b addr %04x\n" k o.Chip.bus.Chip.read o.Chip.bus.Chip.commit o.Chip.bus.Chip.addr;
        if k >= from && k <= upto && Sys.getenv_opt "TRACE_FSTAT" <> None then
          Printf.printf "FSTAT %d model=%08x\n" k (Pgsim.fstat (Chip.pio m));
        if k >= from && k <= upto then
          Printf.printf "%5d ui=%02x uio=%02x uo=%02x uio_out=%02x uio_oe=%02x\n" k y.ui y.uio o.Chip.uo_out
            o.Chip.uio_out o.Chip.uio_oe))
    c.Chip_case.cycles;
  0
;;

(* coverage --count N --seed S --sms K [--cycles C]: the scenarios of N generated cases. *)
let cmd_coverage args =
  let count = int_flag args "--count" 2000 in
  let seed = int_flag args "--seed" 1 in
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let cycles = int_flag args "--cycles" 3000 in
  let hits = Hashtbl.create 16 in
  let total = ref 0 in
  let p1 = ref 0 in
  for i = 0 to count - 1 do
    let c = Chip_gen.generate ~programs:(programs ()) ~target:cycles ~seed:((seed * 1_000_003) + i) ~imem_depth ~num_sms:sms () in
    total := !total + Array.length c.Chip_case.cycles;
    let flags, (page1_cycles, _) = Chip_gen.chip_scenarios_full c in
    p1 := !p1 + page1_cycles;
    List.iter
      (fun (name, hit) -> if hit then Hashtbl.replace hits name (1 + Option.value ~default:0 (Hashtbl.find_opt hits name)))
      flags
  done;
  Printf.printf "chip coverage over %d cases at %d SMs, IMEM %d (seed %d, %d cycles):\n" count sms imem_depth seed !total;
  List.iter
    (fun name -> Printf.printf "  %-55s %5d\n" name (Option.value ~default:0 (Hashtbl.find_opt hits name)))
    Chip_gen.chip_scenario_names;
  Printf.printf "  cycles with an enabled SM executing from page 1: %d of %d (%.1f%%)\n" !p1 !total
    (100.0 *. float_of_int !p1 /. float_of_int (max 1 !total));
  0
;;

(* mutants [--count N] [--cycles C] [--sms K] [--seed S]: for each chip mutant, the first of the N
   generated cases that catches it, or none. *)
let cmd_mutants args =
  let count = int_flag args "--count" 40 in
  let seed = int_flag args "--seed" 1 in
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let cycles = int_flag args "--cycles" 3000 in
  let missed = ref 0 in
  List.iter
    (fun (name, model) ->
      let caught = ref None and total = ref 0 and i = ref 0 in
      while Option.is_none !caught && !i < count do
        let c = Chip_gen.generate ~programs:(programs ()) ~target:cycles ~seed:((seed * 1_000_003) + !i) ~imem_depth ~num_sms:sms () in
        total := !total + Array.length c.Chip_case.cycles;
        (match Chip_lockstep.run ~model c with
         | Chip_lockstep.Fail f -> caught := Some (!i, f)
         | Chip_lockstep.Pass _ -> ());
        incr i
      done;
      match !caught with
      | Some (k, f) ->
        Printf.printf "%-22s CAUGHT in case %d (%d cycles in): %s\n" name k !total (Chip_lockstep.describe f)
      | None ->
        incr missed;
        Printf.printf "%-22s MISSED in %d cases (%d cycles)\n" name count !total)
    Polyglot_chip_mutants.Chip_mutants.models;
  Printf.printf "chip mutants: %d of %d caught\n" (List.length Polyglot_chip_mutants.Chip_mutants.models - !missed)
    (List.length Polyglot_chip_mutants.Chip_mutants.models);
  if !missed = 0 then 0 else 1
;;

(* rxstats --count N --seed S --sms K --imem-depth D [--cycles C]: RX reads that find a word. *)
let cmd_rxstats args =
  let count = int_flag args "--count" 200 in
  let seed = int_flag args "--seed" 1 in
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let cycles = int_flag args "--cycles" 3000 in
  let reads = ref 0 and found = ref 0 and cases_with = ref 0 in
  for i = 0 to count - 1 do
    let c = Chip_gen.generate ~programs:(programs ()) ~target:cycles ~seed:((seed * 1_000_003) + i) ~imem_depth ~num_sms:sms () in
    let r, f = Chip_gen.rx_read_stats c in
    reads := !reads + r;
    found := !found + f;
    if f > 0 then incr cases_with
  done;
  Printf.printf "rx reads at %d SMs, IMEM %d (seed %d, %d cases): %d RXF reads, %d found a word (%.1f%%), %d cases with one\n"
    sms imem_depth seed count !reads !found
    (if !reads = 0 then 0. else 100. *. float_of_int !found /. float_of_int !reads)
    !cases_with;
  0
;;

(* directed [--sms K] [--imem-depth D]: the directed chip cases (Chip_gen.Directed) against the RTL. *)
(* directed-json NAME FILE: write a directed case (3 SMs, IMEM 32 unless --sms or --imem-depth)
   to FILE, for chip_cli trace. *)
let cmd_directed_json args name file =
  let sms = int_flag args "--sms" 3 in
  let imem_depth = int_flag args "--imem-depth" 32 in
  match List.assoc_opt name Chip_gen.Directed.all with
  | None -> Printf.printf "no directed case %s\n" name; 1
  | Some mk ->
    Chip_case.write_file file (mk ~num_sms:sms ~imem_depth);
    Printf.printf "wrote %s\n" file;
    0
;;

let cmd_directed args =
  let sms = int_flag args "--sms" 3 in
  let imem_depth = int_flag args "--imem-depth" 32 in
  let fails = ref 0 in
  List.iter
    (fun (name, mk) ->
      let c = mk ~num_sms:sms ~imem_depth in
      match Chip_lockstep.run c with
      | Chip_lockstep.Pass { cycles } -> Printf.printf "directed %s at %d SMs, IMEM %d: pass, %d cycles\n" name sms imem_depth cycles
      | Chip_lockstep.Fail f ->
        incr fails;
        Printf.printf "directed %s at %d SMs, IMEM %d: %s\n" name sms imem_depth (Chip_lockstep.describe f))
    Chip_gen.Directed.all;
  if !fails = 0 then 0 else 1
;;

let cmd_gen args =
  let seed = int_flag args "--seed" 1 in
  let sms = int_flag args "--sms" 4 in
  let imem_depth = int_flag args "--imem-depth" 64 in
  let out = flag args "--out" "chip_case.json" in
  let target = int_flag args "--target" 4000 in
  let lcu = List.mem "--lcu" args in
  Chip_case.write_file out (Chip_gen.generate ~target ~lcu ~seed ~imem_depth ~num_sms:sms ());
  Printf.printf "wrote %s\n" out;
  0
;;

let () =
  let argv = Array.to_list Sys.argv in
  (* --no-rx-bias: the generator without the RX feed (the before runs of the RX measurement). *)
  if List.mem "--no-rx-bias" argv then Chip_gen.rx_bias := false;
  let code =
    match argv with
    | _ :: "triage" :: args -> cmd_triage args
    | _ :: "unwritten" :: args -> cmd_unwritten args
    | _ :: "replay" :: file :: args -> cmd_replay args file
    | _ :: "shrink" :: file :: args -> cmd_shrink args file
    | _ :: "corpus" :: args -> cmd_corpus args
    | _ :: "gen" :: args -> cmd_gen args
    | _ :: "mutants" :: args -> cmd_mutants args
    | _ :: "coverage" :: args -> cmd_coverage args
    | _ :: "rxstats" :: args -> cmd_rxstats args
    | _ :: "directed" :: args -> cmd_directed args
    | _ :: "directed-json" :: name :: file :: args -> cmd_directed_json args name file
    | _ :: "trace" :: file :: args -> cmd_trace args file
    | _ ->
      prerr_endline "usage: chip_cli (triage|replay FILE|shrink FILE|corpus|gen) [options]";
      2
  in
  exit code
;;
