(* The block 7 survivor cases (hw/test/surv.ml) against the shipped RTL (cut build: cuts 1 and 2,
   LCU on, 3 SMs, 64 words) with pgsim as the reference. Every case must pass on every compared port.

   Environment:
   - SURV_ONLY=<substring>: run only the cases whose name contains it.
   - LOCKSTEP_VCD_DIR=<dir>: the RTL runs also export their stimulus and outputs as VCD
     (vcd_export.ml); the "name digest" lines printed here map case names to <digest> in
     pio_block_<digest>.vcd. *)
open Polyglot_lockstep

let () =
  if Sys.getenv_opt "SURV_LEGAL" <> None then (
    let ws = List.filter (fun w -> match Polyglot_isa.Isa.decode w with Polyglot_isa.Isa.Illegal _ -> true | _ -> false) (List.init 65536 (fun i -> i)) in
    Printf.printf "illegal total %d\n" (List.length ws);
    let ws0 = List.filter (fun w -> w land 0x1F00 = 0) ws in
    Printf.printf "illegal field0 %d\n" (List.length ws0);
    (* runs *)
    let rec runs acc cur = function
      | [] -> List.rev (match cur with Some c -> c :: acc | None -> acc)
      | w :: rest -> (match cur with
          | Some (a, b) when w = b + 1 -> runs acc (Some (a, w)) rest
          | Some c -> runs (c :: acc) (Some (w, w)) rest
          | None -> runs acc (Some (w, w)) rest) in
    List.iter (fun (a, b) -> Printf.printf "  %04x-%04x\n" a b) (runs [] None ws0);
    exit 0);
  let only = Sys.getenv_opt "SURV_ONLY" in
  let contains s sub =
    let n = String.length s and m = String.length sub in
    let rec go i = i + m <= n && (String.sub s i m = sub || go (i + 1)) in
    go 0
  in
  let cases =
    List.filter (fun (n, _) -> match only with None -> true | Some s -> contains n s) (Surv.all ())
  in
  Printf.printf "events dropped by normalise: %d\n" !Surv.dropped;
  let failures = ref 0 in
  let total_cycles = ref 0 in
  let t_all = Sys.time () in
  List.iter
    (fun (name, (c : Case.t)) ->
      let t0 = Sys.time () in
      let num_sms = c.Case.num_sms in
      let reference =
        Dut.pgsim ~lcu:c.Case.lcu ~cut:true (module Pgsim : Dut.PGSIM) ~name:"pgsim-ref"
          ~pads_from_pins_in:false ~num_sms
      in
      if Sys.getenv_opt "SURV_STATS" <> None
      then (
        let r = Dut.pgsim ~lcu:c.Case.lcu ~cut:true (module Pgsim : Dut.PGSIM) ~name:"stats" ~pads_from_pins_in:false ~num_sms in
        let h = Hashtbl.create 16 in
        let note k v = let s = try Hashtbl.find h k with Not_found -> Hashtbl.create 8 in Hashtbl.replace s v (); Hashtbl.replace h k s in
        let dense = Case.dense c in
        Array.iter (fun (i : Ports.inputs) ->
          let o = r.Dut.regs i in
          note "pins_out" o.Ports.pins_out; note "pins_oe" o.Ports.pins_oe; note "rxf" o.Ports.rxf_data;
          note "fdebug" o.Ports.fdebug; note "flevel" o.Ports.flevel;
          Array.iteri (fun k v -> note (Printf.sprintf "isr%d" k) v) o.Ports.isr;
          Array.iteri (fun k v -> note (Printf.sprintf "x%d" k) v) o.Ports.x;
          Array.iteri (fun k v -> note (Printf.sprintf "pc%d" k) v) o.Ports.pc;
          Array.iteri (fun k v -> note (Printf.sprintf "instr%d" k) v) o.Ports.instr;
          Array.iteri (fun k v -> note (Printf.sprintf "word%d" k) v) o.Ports.dbg_word;
          Array.iteri (fun k v -> note (Printf.sprintf "lflags%d" k) v) o.Ports.lcu_flags;
          Array.iteri (fun k v -> note (Printf.sprintf "stage%d" k) v) o.Ports.lcu_stage;
          Array.iteri (fun k v -> note (Printf.sprintf "se0_%d" k) ((v lsr 28) land 1)) o.Ports.dbg_word;
          let pins_in = Ports.pins_in_of ~pins_out:o.Ports.pins_out ~pins_oe:o.Ports.pins_oe ~ext:i.Ports.pins_ext in
          ignore (r.Dut.cycle { i with Ports.pins_in })) dense;
        Printf.printf "  stats %s:" name;
        List.iter (fun k -> match Hashtbl.find_opt h k with Some s -> Printf.printf " %s=%d" k (Hashtbl.length s) | None -> ())
          [ "pins_out"; "pins_oe"; "rxf"; "fdebug"; "flevel"; "isr0"; "isr1"; "isr2"; "x0"; "pc0"; "instr0"; "word0"; "se0_0"; "se0_1"; "se0_2"; "lflags0"; "lflags2"; "stage0"; "stage1" ];
        print_newline ());
      let dut = Polyglot_rtl_dut.Rtl_dut.create_cut ~num_sms in
      let r = Lockstep.run ~build:"cut=true" ~reference ~dut c in
      let dt = Sys.time () -. t0 in
      Printf.printf "surv %s digest %s cycles %d %.2fs\n%!" name
        (Vcd_export.digest_of (Case.to_text c)) c.Case.cycles dt;
      match r with
      | Lockstep.Pass { cycles } -> total_cycles := !total_cycles + cycles
      | Lockstep.Fail f ->
        incr failures;
        Printf.printf "MISMATCH in %s\n%s" name (Lockstep.report f))
    cases;
  Printf.printf "surv: %d cases, %d cycles, %.1fs, %d failures\n" (List.length cases) !total_cycles
    (Sys.time () -. t_all) !failures;
  if !failures > 0 then exit 1
;;
