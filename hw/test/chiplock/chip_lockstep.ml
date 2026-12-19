(* The top-level lockstep (docs/chip.md 11): the RTL chip (Cyclesim of Polyglot_hw.Chip) and the
   whole-chip model (Chip), fed the same pins, compared every cycle. The model's [observe] and
   [bus_ports] and the RTL's port reads use the same names, so a difference is named by port.

   Reset: a case's rst cycle calls [Chip.reset] and Cyclesim.reset on the RTL, and nothing is
   compared in it (chip.md 10). IMEM is kept on both sides.

   uio_in: the RTL gets the pad rule of chip.md 9.2 applied to its own uio_out and uio_oe in the
   same cycle, with the case's external levels. The model applies the same rule internally, so a
   difference in the pads shows up in the compared ports. *)

module Sim = Hardcaml.Cyclesim

let bits w v = Hardcaml.Bits.of_int ~width:w v
let to_int b = Hardcaml.Bits.to_int b
let out sim name = to_int !(Sim.out_port ~clock_edge:Hardcaml.Side.Before sim name)
let set sim name w v = Sim.in_port sim name := bits w v

let bus_names = [ "dbg_bus_write"; "dbg_bus_read"; "dbg_bus_commit"; "dbg_bus_addr"; "dbg_bus_wdata"; "dbg_bus_rdata" ]

(* The chip's output ports with widths: the outputs the VCD export writes, in scope "outputs". *)
let chip_output_ports : (string * int) list =
  Polyglot_hw.Chip.O.to_list Polyglot_hw.Chip.O.port_names_and_widths

let rtl_create ~cut ~lcu ~num_sms ~imem_depth =
  let circuit =
    if cut
    then
      Polyglot_hw.Chip.circuit_cut ~lcu:true ~lcu_period_bits:16 ~lcu_manch_rx:false ~lcu_sms:num_sms
        ~num_sms ~imem_depth ~sram:false
    else Polyglot_hw.Chip.circuit_lcu ~lcu ~num_sms ~imem_depth ~sram:false
  in
  let sim = Sim.create circuit in
  Sim.reset sim;
  Sim.cycle_check sim;
  sim
;;

(* A reset cycle (a reset record of a case, or the run start). Cyclesim does not apply rst_n at
   clock edges (engine.md 146), so the RTL is reset with Cyclesim.reset, at the same point as the
   model's reset (chip.md 362): the state after the cycle is the reset state, as if rst_n had been
   low for one cycle (chip.md 10). The record's pads are not stepped into the RTL: the cycle's
   state is the reset state. A clocked rst_n-low cycle here would leave the RTL unreset (the
   earlier clocked resets did that, which produced the mid-case mismatches).

   Accepted scope (block 6 fix round): the RTL reset here is Sim.reset, which does not drive rst_n.
   Reason: Cyclesim cannot apply an asynchronous reset between edges (engine.md section 5). The rst_n
   path on the netlist is covered by the cocotb test_reset_path tests (synchroniser depth and pad
   reset) and by Flow's replays. *)
let rtl_reset_cycle sim ~ui:_ ~uio:_ =
  Sim.reset sim;
  Sim.cycle_check sim
;;

(* The run-start reset: the same Cyclesim.reset (the state at creation). *)
let rtl_start_reset sim = rtl_reset_cycle sim ~ui:0x80 ~uio:0

(* Drive one cycle's pins and settle the outputs. uio_in follows the pad rule on the RTL's own
   uio_out and uio_oe (chip.md 9.2). *)
let rtl_drive sim ~ui ~uio =
  set sim "rst_n" 1 1;
  set sim "ui_in" 8 ui;
  set sim "uio_in" 8 0;
  Sim.cycle_before_clock_edge sim;
  let oe = out sim "uio_oe" and uo = out sim "uio_out" in
  set sim "uio_in" 8 (((oe land uo) lor (uio land lnot oe)) land 0xFF);
  Sim.cycle_before_clock_edge sim
;;

let rtl_clock sim =
  Sim.cycle_at_clock_edge sim;
  Sim.cycle_after_clock_edge sim;
  Sim.cycle_check sim
;;

(* The RTL's values of the bus ports, masked the same way as {!Chip.bus_ports}. *)
let mask_bus (v : (string * int) list) : (string * int) list =
  let g n = List.assoc n v in
  let w = g "dbg_bus_write" = 1 and r = g "dbg_bus_read" = 1 and c = g "dbg_bus_commit" = 1 in
  [ "dbg_bus_write", g "dbg_bus_write"
  ; "dbg_bus_read", g "dbg_bus_read"
  ; "dbg_bus_commit", g "dbg_bus_commit"
  ; "dbg_bus_addr", (if w || r || c then g "dbg_bus_addr" else 0)
  ; "dbg_bus_wdata", (if w then g "dbg_bus_wdata" else 0)
  ; "dbg_bus_rdata", (if r then g "dbg_bus_rdata" else 0)
  ]
;;

type failure =
  { cycle : int
  ; port : string
  ; model : int
  ; rtl : int
  }

type outcome =
  | Pass of { cycles : int }
  | Fail of failure

(* The port name of a failure that is an SM fetching an IMEM word never written since the chip was
   created (IMEM is not reset, chip.md 10, engine.md 9). Such a word is not defined on silicon, so
   the case fails rather than being compared: the model and the RTL agree on the zero they both
   read, which proves nothing. For this failure [model] is the fetch address and [rtl] the SM. *)
let unwritten_port = "UNWRITTEN_IMEM_FETCH"

(* The model side: the whole-chip model, or a faulty copy of it (chip mutants). *)
module type MODEL = sig
  type t
  type outputs

  val create : ?num_sms:int -> ?imem_depth:int -> ?lcu:bool -> ?cut1:bool -> ?cut2:bool -> unit -> t
  val reset : t -> unit
  val observe : t -> (string * int) list
  val step : t -> ui_in:int -> uio_ext:int -> outputs
  val bus_ports : outputs -> (string * int) list

  (** The enabled SMs whose fetch address names a never-written IMEM word: (SM, address). *)
  val unwritten_fetches : t -> (int * int) list
end

let chip_model : (module MODEL) = (module Chip)

let describe (f : failure) =
  if f.port = unwritten_port
  then
    Printf.sprintf "UNWRITTEN IMEM FETCH at cycle %d: SM %d fetched address %d, never written since creation"
      f.cycle f.rtl f.model
  else
    Printf.sprintf "MISMATCH at cycle %d, port %s: model (pgsim chip) = 0x%x, rtl = 0x%x" f.cycle f.port
      f.model f.rtl
;;

(* The pins of the polyglot top (Polyglot_hw.Top, the Tiny Tapeout wrapper: the 2-FF reset
   synchroniser in front of the chip). Its outputs are the pins only. *)
let top_output_ports : (string * int) list = [ "uo_out", 8; "uio_out", 8; "uio_oe", 8 ]

(* The top, built flat (the chip's simulation build flattens its scope too): with Scope.create
   without flatten_design, pio_block stays an instantiation and Cyclesim sees a combinational loop
   through the pad feedback. The cut config passes the LCU parameters that circuit_cut uses. *)
let top_create ~cut ~lcu ~num_sms ~imem_depth =
  let scope = Hardcaml.Scope.create ~flatten_design:true () in
  let build =
    if cut
    then
      Polyglot_hw.Top.create ~lcu:true ~lcu_period_bits:16 ~lcu_manch_rx:false ~lcu_sms:num_sms ~num_sms
        ~imem_depth ~sram:false scope
    else Polyglot_hw.Top.create ~lcu ~num_sms ~imem_depth ~sram:false scope
  in
  let circuit = Polyglot_hw.Top.Circuit_io.create_exn ~name:"polyglot" build in
  let sim = Sim.create circuit in
  Sim.reset sim;
  Sim.cycle_check sim;
  sim
;;

let top_outs ts = List.map (fun (n, _) -> n, out ts n) top_output_ports

(* Run one case; stop at the first difference. The top (polyglot) is run beside the chip on the
   same pins, reset at the same points. A difference in the pins more than 2 cycles after a reset
   fails the case (chip.md 10: the 2-FF synchroniser releases the chip two cycles after rst_n). A
   difference within the 2 cycles is expected and is only logged with LOCKSTEP_TOP_LOG set. Cut
   configs have no top circuit: their VCD is the chip's, marked dut=chip-cut. *)
let run ?(model = chip_model) ?(cut = false) (c : Chip_case.t) : outcome =
  let module M = (val model : MODEL) in
  let c = Chip_case.normalise c in
  let num_sms = c.Chip_case.num_sms and imem_depth = c.Chip_case.imem_depth in
  let lcu = c.Chip_case.lcu in
  let m = M.create ~num_sms ~imem_depth ~lcu ~cut1:cut ~cut2:cut () in
  let sim = rtl_create ~cut ~lcu ~num_sms ~imem_depth in
  (* The top runs with LOCKSTEP_TOP set, and whenever a VCD is written (the Flow replay): the VCD then
     holds the top's pins. Without either, the run is the chip alone. *)
  let use_top = Sys.getenv_opt "LOCKSTEP_TOP" <> None || Sys.getenv_opt "LOCKSTEP_VCD_DIR" <> None in
  let tsim = if use_top then Some (top_create ~cut ~lcu ~num_sms ~imem_depth) else None in
  let top_reset () = Option.iter (fun ts -> Sim.reset ts; Sim.cycle_check ts) tsim in
  let top_log = Sys.getenv_opt "LOCKSTEP_TOP_LOG" <> None in
  let last_reset = ref (-1) in
  (* LOCKSTEP_VCD_DIR: the pins of every clocked cycle go to a VCD file (vcd_export.ml). The
     outputs are the top's pins (dut=polyglot), or the chip's for a cut config (dut=chip-cut). *)
  let config =
    Printf.sprintf "suite=chip dut=%s num_sms=%d lcu=%b cut=%b imem_depth=%d reset=cyclesim-per-record"
      (if use_top then "polyglot" else if cut then "chip-cut" else "chip") num_sms lcu cut imem_depth
  in
  let vcd =
    Polyglot_lockstep.Vcd_export.start_chip
      ~case_text:(fun () -> Yojson.Safe.to_string (Chip_case.to_json c))
      ~config ~outputs:(if use_top then top_output_ports else chip_output_ports)
  in
  let vcd_outs_reset () =
    match tsim with
    | Some ts -> top_outs ts
    | None -> List.map (fun (n, _) -> n, out sim n) chip_output_ports
  in
  (* Reset frames: the outputs are read in the reset state, not compared. *)
  let reset_frame ~ui ~uio =
    Option.iter
      (fun t -> Polyglot_lockstep.Vcd_export.chip_frame ~outs:(vcd_outs_reset ()) t ~rst:true ~ui ~uio)
      vcd
  in
  (* The run starts from reset, as the file does: the cases' own reset cycles come on top. *)
  M.reset m;
  rtl_start_reset sim;
  top_reset ();
  reset_frame ~ui:0x80 ~uio:0;
  reset_frame ~ui:0x80 ~uio:0;
  let n = Array.length c.Chip_case.cycles in
  let result = ref None in
  let k = ref 0 in
  while Option.is_none !result && !k < n do
    let y = c.Chip_case.cycles.(!k) in
    if y.Chip_case.rst
    then (
      (* Model, RTL and top reset in the same cycle: Cyclesim.reset (engine.md section 5). *)
      M.reset m;
      rtl_reset_cycle sim ~ui:y.Chip_case.ui ~uio:y.Chip_case.uio;
      top_reset ();
      last_reset := !k;
      reset_frame ~ui:y.Chip_case.ui ~uio:y.Chip_case.uio)
    else (
      let mobs = M.observe m in
      rtl_drive sim ~ui:y.Chip_case.ui ~uio:y.Chip_case.uio;
      let robs = List.map (fun (name, _) -> name, out sim name) mobs in
      let rbus = mask_bus (List.map (fun n -> n, out sim n) bus_names) in
      let uio_pins = to_int !(Sim.in_port sim "uio_in") in
      (* The top, on the same pins: its pins are compared with the chip's pins every cycle. *)
      let tpins =
        Option.map
          (fun ts ->
            set ts "rst_n" 1 1;
            set ts "ui_in" 8 y.Chip_case.ui;
            set ts "uio_in" 8 uio_pins;
            Sim.cycle_before_clock_edge ts;
            ts, top_outs ts)
          tsim
      in
      let diffs =
        match tpins with
        | None -> []
        | Some (_, tv) ->
          List.filter_map
            (fun name ->
              let cv = out sim name and tvv = List.assoc name tv in
              if cv <> tvv then Some (name, cv, tvv) else None)
            [ "uo_out"; "uio_out"; "uio_oe" ]
      in
      let dist = !k - !last_reset in
      if top_log
      then
        List.iter
          (fun (name, cv, tvv) ->
            Printf.printf "top-vs-chip case cycle %d (%d after reset): %s chip=0x%x top=0x%x\n" !k dist name
              cv tvv)
          diffs;
      (* The cycle's frame: the pads driven, and the outputs compared (the top's pins for a
         polyglot run, the chip's for a cut run). *)
      Option.iter
        (fun t ->
          let outs =
            match tpins with
            | Some (_, tv) -> tv
            | None -> robs @ rbus
          in
          Polyglot_lockstep.Vcd_export.chip_frame ~outs t ~rst:false ~ui:y.Chip_case.ui ~uio:uio_pins)
        vcd;
      let mismatch = List.find_opt (fun (name, v) -> List.assoc name robs <> v) mobs in
      (match mismatch with
       | Some (name, v) ->
         result := Some (Fail { cycle = !k; port = name; model = v; rtl = List.assoc name robs })
       | None when M.unwritten_fetches m <> [] ->
         let sm, a = List.hd (M.unwritten_fetches m) in
         result := Some (Fail { cycle = !k; port = unwritten_port; model = a; rtl = sm })
       | None when dist > 2 && diffs <> [] ->
         let name, cv, tvv = List.hd diffs in
         result := Some (Fail { cycle = !k; port = "TOP_VS_CHIP:" ^ name; model = cv; rtl = tvv })
       | None ->
         let out_m = M.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio in
         let mbus = M.bus_ports out_m in
         (match List.find_opt (fun (name, v) -> List.assoc name rbus <> v) mbus with
          | Some (name, v) ->
            result := Some (Fail { cycle = !k; port = name; model = v; rtl = List.assoc name rbus })
          | None ->
            rtl_clock sim;
            Option.iter
              (fun ts ->
                Sim.cycle_at_clock_edge ts;
                Sim.cycle_after_clock_edge ts;
                Sim.cycle_check ts)
              tsim)));
    incr k
  done;
  Option.iter (fun t -> ignore (Polyglot_lockstep.Vcd_export.finish t)) vcd;
  match !result with
  | Some o -> o
  | None -> Pass { cycles = n }
;;

(* The number of cycles of a case in which some enabled SM's fetch address is a never-written IMEM
   word, by the model alone (no RTL). Used to count the cases a generator produces (chip_cli
   unwritten). *)
let unwritten_cycles ?(model = chip_model) (c : Chip_case.t) : int =
  let module M = (val model : MODEL) in
  let c = Chip_case.normalise c in
  let m =
    M.create ~num_sms:c.Chip_case.num_sms ~imem_depth:c.Chip_case.imem_depth ~lcu:c.Chip_case.lcu
      ~cut1:false ~cut2:false ()
  in
  M.reset m;
  let n = ref 0 in
  Array.iter
    (fun y ->
      if y.Chip_case.rst
      then M.reset m
      else (
        if M.unwritten_fetches m <> [] then incr n;
        ignore (M.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio)))
    c.Chip_case.cycles;
  !n
;;

let shrink ?model ?(limit = 400) (c : Chip_case.t) (f : failure) : Chip_case.t * failure * int =
  let c = { c with Chip_case.cycles = Array.sub c.Chip_case.cycles 0 (f.cycle + 1) } in
  let steps = ref 0 in
  let best = ref c and best_f = ref f in
  let chunk = ref (Array.length !best.Chip_case.cycles / 2) in
  while !chunk >= 1 && !steps < limit do
    let i = ref 0 in
    while !i < Array.length !best.Chip_case.cycles && !steps < limit do
      let cur = !best.Chip_case.cycles in
      let len = Array.length cur in
      let hi = min len (!i + !chunk) in
      if hi - !i > 0 && len - (hi - !i) > 0
      then (
        incr steps;
        let cand =
          { !best with
            Chip_case.cycles = Array.append (Array.sub cur 0 !i) (Array.sub cur hi (len - hi))
          }
        in
        match run ?model cand with
        | Fail g ->
          best := cand;
          best_f := g
        | Pass _ -> i := !i + !chunk)
      else i := !i + !chunk
    done;
    chunk := !chunk / 2
  done;
  !best, !best_f, !steps
;;

(* The ports compared, against the RTL's output list (chip.md 4 and 11): every output of the chip
   is compared by the model, and the model compares nothing that is not an output. A mismatch is
   reported by name, before any case runs. *)
let check_port_list () =
  (* The VCD export's chip port list is the RTL's input ports, in both the shipped and the
     block 4 builds (vcd_export.ml). *)
  List.iter
    (fun (cut, lcu) ->
      let sim = rtl_create ~cut ~lcu ~num_sms:3 ~imem_depth:64 in
      let got =
        Sim.in_ports sim
        |> List.map (fun (n, r) -> n, Hardcaml.Bits.width !r)
        |> List.filter (fun (n, _) -> n <> "clock")
        |> List.sort compare
      in
      let want = List.sort compare Polyglot_lockstep.Vcd_export.chip_ports in
      if got <> want
      then
        failwith
          (Printf.sprintf "VCD chip port list differs from the RTL inputs (cut %b lcu %b)" cut lcu))
    [ true, true; false, false ];
  let rtl = Polyglot_hw.Chip.O.to_list (Polyglot_hw.Chip.O.map Polyglot_hw.Chip.O.port_names_and_widths ~f:(fun (name, _) -> name)) in
  let m = Chip.create ~num_sms:4 () in
  let model_obs = List.map fst (Chip.observe m) in
  let model_bus = List.map fst (Chip.bus_ports (Chip.step m ~ui_in:0 ~uio_ext:0)) in
  let model = List.sort_uniq compare (model_obs @ model_bus) in
  let rtl = List.sort_uniq compare rtl in
  let missing = List.filter (fun n -> not (List.mem n model)) rtl in
  let extra = List.filter (fun n -> not (List.mem n rtl)) model in
  if missing <> [] || extra <> []
  then
    failwith
      (Printf.sprintf "chip port list mismatch: RTL outputs not compared: [%s]; compared but not an RTL output: [%s]"
         (String.concat " " missing) (String.concat " " extra))
;;
