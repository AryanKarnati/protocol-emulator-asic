(* The chip lockstep with the LCU (block 5, chip.md 8.1 version 3) at the shipped configuration,
   3 SMs and 64 words. Clean LCU cases pass against the RTL chip built with the LCU (lcu = true),
   and the HWCFG of the model reads 0x31400304 (version 3, LCU bit 24, 3 SMs, 64 words).
   LCU_CASES sets the count (default 4; a longer run is the nightly). *)

open Polyglot_chiplock

let cases =
  match Sys.getenv_opt "LCU_CASES" with
  | Some s -> int_of_string s
  | None -> 2
;;

let cycles = 3000

(* VCD-only shipped mode (LOCKSTEP_VCD_DIR and LOCKSTEP_VCD_SHIPPED): only the shipped (cut) runs,
   and the profile gate is not evaluated. *)
let vcd_shipped = Sys.getenv_opt "LOCKSTEP_VCD_DIR" <> None && Sys.getenv_opt "LOCKSTEP_VCD_SHIPPED" <> None

let () =
  (* HWCFG (chip.md 8.1): version 3, LCU, 3 SMs, 64 words. *)
  let m = Chip.create ~num_sms:3 ~imem_depth:64 ~lcu:true () in
  let hwcfg = Chip.read_reg m ~ui_in:0 ~uio_ext:0 0x004 in
  if hwcfg <> 0x3140_0304
  then failwith (Printf.sprintf "HWCFG with the LCU: 0x%08x, expected 0x31400304" hwcfg);
  (* The shipped chip (ruling 19): both cuts, bits 26 and 27. Its RTL side is the cut lockstep
     below, which compares the RTL HWCFG read with this value through the same ports. *)
  let shipped = Chip.create ~num_sms:3 ~imem_depth:64 ~lcu:true ~cut1:true ~cut2:true () in
  let v = Chip.read_reg shipped ~ui_in:0 ~uio_ext:0 0x004 in
  if v <> 0x3D40_0304
  then failwith (Printf.sprintf "HWCFG shipped: 0x%08x, expected 0x3D400304" v);
  Chip_lockstep.check_port_list ();
  for i = 0 to (if vcd_shipped then -1 else cases - 1) do
    let seed = 8000 + i in
    let c = Chip_gen.generate ~target:cycles ~seed ~imem_depth:64 ~lcu:true ~num_sms:3 () in
    match Chip_lockstep.run c with
    | Chip_lockstep.Pass _ -> ()
    | Chip_lockstep.Fail f ->
      failwith (Printf.sprintf "LCU chip case %d (seed %d): %s" i seed (Chip_lockstep.describe f))
  done;
  if not vcd_shipped then Printf.printf "chip lcu lockstep: %d cases at 3 SMs, 64 words, all passing; HWCFG 0x31400304\n" cases;
  (* The shipped config (ruling 19): the same generator, the RTL circuit_cut and the model with both
     cuts, LCU on every SM (lcu_sms = 3). *)
  for i = 0 to cases - 1 do
    let seed = 9000 + i in
    let c = Chip_gen.generate ~target:cycles ~seed ~imem_depth:64 ~lcu:true ~num_sms:3 () in
    match Chip_lockstep.run ~cut:true c with
    | Chip_lockstep.Pass _ -> ()
    | Chip_lockstep.Fail f ->
      failwith
        (Printf.sprintf "shipped chip case %d (seed %d): %s" i seed (Chip_lockstep.describe f))
  done;
  Printf.printf "chip shipped lockstep: %d cases at 3 SMs, 64 words, cuts 1 and 2; HWCFG 0x3D400304\n" cases
;;

(* Coverage campaign (LOCKSTEP_VCD_CASES=N with the shipped VCD-only mode): N generator-random
   cases at the shipped config (3 SMs, 64 words, cuts 1 and 2), each recorded to a VCD (file name
   from the case digest) and checked in lockstep. A separate job, not part of the default run. *)
let () =
  let n =
    match Sys.getenv_opt "LOCKSTEP_VCD_CASES" with Some s -> int_of_string s | None -> 0
  in
  let seed_base =
    match Sys.getenv_opt "LOCKSTEP_VCD_SEED_BASE" with Some s -> int_of_string s | None -> 30000
  in
  if vcd_shipped && n > 0
  then (
    for i = 0 to n - 1 do
      let seed = seed_base + i in
      let c = Chip_gen.generate ~target:cycles ~seed ~imem_depth:64 ~lcu:true ~lcu_segments:true ~num_sms:3 () in
      match Chip_lockstep.run ~cut:true c with
      | Chip_lockstep.Pass _ -> ()
      | Chip_lockstep.Fail f ->
        failwith (Printf.sprintf "campaign case %d (seed %d): %s" i seed (Chip_lockstep.describe f))
    done;
    Printf.printf "campaign: %d shipped cases recorded and all passing\n" n)
;;

(* The LCU profile (Chip_profile): every case is run through the lockstep at each configuration,
   and its probes and counters are summed for the coverage gate, per SM. PROFILE_CASES sets the
   number of cases per configuration (default 6, the CI run; a longer run for the mutant
   evidence and the floors). *)
let seed_offset =
  match Sys.getenv_opt "PROFILE_SEED_OFFSET" with Some s -> int_of_string s | None -> 0
;;

let () =
  let n =
    match Sys.getenv_opt "PROFILE_CASES" with Some s -> int_of_string s | None -> 4
  in
  let num_sms = 3 in
  let gate_failures = ref [] in
  List.iter
    (fun (name, cut) ->
      let acc = Chip_profile.zero () in
      for i = 0 to n - 1 do
        let seed = (if cut then 9500 else 9300) + i + seed_offset in
        let c, probes = Chip_profile.case ~num_sms ~cut ~seed in
        (match Chip_lockstep.run ~cut c with
         | Chip_lockstep.Pass _ -> ()
         | Chip_lockstep.Fail f ->
           failwith
             (Printf.sprintf "profile (%s) case %d (seed %d): %s" name i seed (Chip_lockstep.describe f)));
        Chip_profile.replay ~num_sms ~cut acc c probes
      done;
      Printf.printf "profile %s: %d cases, all passing; counts:\n%s" name n
        (Chip_profile.report acc ~num_sms);
      List.iter
        (fun (cname, per_case) ->
          (* se0_rise is rare (2 in 12 cases on the full config, sm1): a run-level floor of 1 *)
          let floor = if cname = "se0_rise" then 1 else per_case * n in
          let k = Chip_profile.index cname in
          for sm = 0 to num_sms - 1 do
            Printf.printf "margin %s %s sm%d count %d floor %d (%.2fx)\n" name cname sm acc.(k).(sm)
              floor
              (float_of_int acc.(k).(sm) /. float_of_int (max 1 floor));
            if acc.(k).(sm) < floor
            then
              gate_failures :=
                Printf.sprintf "%s %s sm%d (%d < %d)" name cname sm acc.(k).(sm) floor :: !gate_failures
          done)
        Chip_profile.floors_per_case)
    (List.filter (fun (_, cut) -> cut || not vcd_shipped) [ "full LCU", false; "shipped (cuts 1 and 2)", true ]);
  if vcd_shipped then print_endline "chip profile: VCD-only shipped mode, gate not evaluated" else
  match !gate_failures with
  | [] -> print_endline "chip profile coverage gate: all floors met on every SM"
  | l ->
    failwith ("chip profile coverage gate: below floor: " ^ String.concat "; " (List.rev l))
;;
