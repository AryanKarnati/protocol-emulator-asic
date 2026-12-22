(* The block 7 survivor cases at the chip (chip_surv.ml) against the shipped RTL chip (cut build),
   with the pgsim chip as the model. SURV_ONLY=<substring> selects cases. With LOCKSTEP_VCD_DIR the
   runs also write chip_<digest>.vcd; the digest of each case is printed. *)
open Polyglot_chiplock

let () =
  let only = Sys.getenv_opt "SURV_ONLY" in
  let contains s sub =
    let n = String.length s and m = String.length sub in
    let rec go i = i + m <= n && (String.sub s i m = sub || go (i + 1)) in
    go 0
  in
  let cases = List.filter (fun (n, _) -> match only with None -> true | Some s -> contains n s) (Chip_surv.all () @ Chip_surv2.all ()) in
  let fails = ref 0 and total = ref 0 in
  let t_all = Sys.time () in
  List.iter
    (fun (name, c) ->
      (match Sys.getenv_opt "SURV_WRITE_DIR" with
       | Some d -> Chip_case.write_file (Filename.concat d (name ^ ".json")) (Chip_case.normalise c)
       | None -> ());
      (match Sys.getenv_opt "SURV_TRACE" with
       | Some step ->
         let step = int_of_string step in
         let m = Chip.create ~num_sms:3 ~imem_depth:64 ~lcu:true ~cut1:true ~cut2:true () in
         Array.iteri
           (fun i (y : Chip_case.cyc) ->
             if i mod step = 0
             then (
               let r a = Chip.read_reg m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio a in
               Printf.printf "  t%d: pc %d %d %d x %x/%x/%x isr0 %x ctrl %x\n" i (r 0x20C) (r 0x24C) (r 0x28C)
                 (r 0x22C) (r 0x26C) (r 0x2AC) (r 0x234) (r 0x008));
             ignore (Chip.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio))
           c.Chip_case.cycles
       | None -> ());
      let t0 = Sys.time () in
      let r = Chip_lockstep.run ~cut:true c in
      Printf.printf "chip_surv %s digest %s cycles %d %.2fs\n%!" name
        (Polyglot_lockstep.Vcd_export.digest_of (Yojson.Safe.to_string (Chip_case.to_json (Chip_case.normalise c))))
        (Array.length c.Chip_case.cycles) (Sys.time () -. t0);
      match r with
      | Chip_lockstep.Pass { cycles } -> total := !total + cycles
      | Chip_lockstep.Fail f ->
        incr fails;
        Printf.printf "MISMATCH in %s: %s\n" name (Chip_lockstep.describe f))
    cases;
  Printf.printf "chip_surv: %d cases, %d cycles, %.1fs, %d failures\n" (List.length cases) !total
    (Sys.time () -. t_all) !fails;
  if !fails > 0 then exit 1
;;
