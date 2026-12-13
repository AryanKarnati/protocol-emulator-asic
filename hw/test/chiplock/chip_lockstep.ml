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

(* One clocked cycle with rst_n low and the pads of the case's reset record (chip.md 6.6). The
   model resets in the same cycle (the run loop), so both leave reset on the same edge. The
   earlier 0x80-vs-0x0 MISO mismatch came from a reset with CS_N low and stale pads (H-RST broken);
   the reset records of a case now carry their own pads. *)
let rtl_reset_cycle sim ~ui ~uio =
  set sim "rst_n" 1 0;
  set sim "ui_in" 8 ui;
  set sim "uio_in" 8 uio;
  Sim.cycle_before_clock_edge sim;
  Sim.cycle_at_clock_edge sim;
  Sim.cycle_after_clock_edge sim;
  Sim.cycle_check sim
;;

(* The run-start reset: Sim.reset, then two clocked rst_n-low cycles with CS_N high, SCK and MOSI
   low, then rst_n released (H-RST). *)
let rtl_start_reset sim =
  Sim.reset sim;
  Sim.cycle_check sim;
  for _ = 1 to 2 do
    rtl_reset_cycle sim ~ui:0x80 ~uio:0
  done;
  set sim "rst_n" 1 1
;;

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

(* Run one case; stop at the first difference. *)
let run ?(model = chip_model) ?(cut = false) (c : Chip_case.t) : outcome =
  let module M = (val model : MODEL) in
  let c = Chip_case.normalise c in
  let num_sms = c.Chip_case.num_sms and imem_depth = c.Chip_case.imem_depth in
  let lcu = c.Chip_case.lcu in
  let m = M.create ~num_sms ~imem_depth ~lcu ~cut1:cut ~cut2:cut () in
  let sim = rtl_create ~cut ~lcu ~num_sms ~imem_depth in
  (* LOCKSTEP_VCD_DIR: the pins of every clocked cycle go to a VCD file (vcd_export.ml). *)
  let config =
    Printf.sprintf "suite=chip num_sms=%d lcu=%b cut=%b imem_depth=%d" num_sms lcu cut imem_depth
  in
  let vcd =
    Polyglot_lockstep.Vcd_export.start_chip
      ~case_text:(fun () -> Yojson.Safe.to_string (Chip_case.to_json c))
      ~config ~outputs:chip_output_ports
  in
  (* Reset frames: the outputs are read in the reset state, not compared. *)
  let reset_frame ~ui ~uio =
    Option.iter
      (fun t ->
        let outs = List.map (fun (n, _) -> n, out sim n) chip_output_ports in
        Polyglot_lockstep.Vcd_export.chip_frame ~outs t ~rst:true ~ui ~uio)
      vcd
  in
  (* The run starts from reset, as the file does: the cases' own reset cycles come on top. *)
  M.reset m;
  rtl_start_reset sim;
  reset_frame ~ui:0x80 ~uio:0;
  reset_frame ~ui:0x80 ~uio:0;
  let n = Array.length c.Chip_case.cycles in
  let result = ref None in
  let k = ref 0 in
  while Option.is_none !result && !k < n do
    let y = c.Chip_case.cycles.(!k) in
    if y.Chip_case.rst
    then (
      (* Model and RTL reset in the same cycle: rst_n low with the record's pads. *)
      M.reset m;
      rtl_reset_cycle sim ~ui:y.Chip_case.ui ~uio:y.Chip_case.uio;
      reset_frame ~ui:y.Chip_case.ui ~uio:y.Chip_case.uio)
    else (
      let mobs = M.observe m in
      rtl_drive sim ~ui:y.Chip_case.ui ~uio:y.Chip_case.uio;
      let robs =
        List.map (fun (name, _) -> name, out sim name) mobs
      in
      let rbus = mask_bus (List.map (fun n -> n, out sim n) bus_names) in
      (* The cycle's frame: the pads driven, and the outputs as compared just above (robs and
         rbus cover every output, see check_port_list). *)
      Option.iter
        (fun t ->
          Polyglot_lockstep.Vcd_export.chip_frame ~outs:(robs @ rbus) t ~rst:false ~ui:y.Chip_case.ui
            ~uio:(to_int !(Sim.in_port sim "uio_in")))
        vcd;
      let mismatch = List.find_opt (fun (name, v) -> List.assoc name robs <> v) mobs in
      (match mismatch with
       | Some (name, v) ->
         result := Some (Fail { cycle = !k; port = name; model = v; rtl = List.assoc name robs })
       | None when M.unwritten_fetches m <> [] ->
         let sm, a = List.hd (M.unwritten_fetches m) in
         result := Some (Fail { cycle = !k; port = unwritten_port; model = a; rtl = sm })
       | None ->
         let out_m = M.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio in
         let mbus = M.bus_ports out_m in
         (match List.find_opt (fun (name, v) -> List.assoc name rbus <> v) mbus with
          | Some (name, v) ->
            result := Some (Fail { cycle = !k; port = name; model = v; rtl = List.assoc name rbus })
          | None -> rtl_clock sim)));
    incr k
  done;
  Option.iter (fun t -> ignore (Polyglot_lockstep.Vcd_export.finish t)) vcd;
  match !result with
  | Some o -> o
  | None -> Pass { cycles = n }
;;

(* Shrink a failing case: cut it after the failing cycle, then delete chunks of cycles while the
   case still fails. Deleting cycles changes the pin sequence, but every sequence has a defined
   result, so a smaller case is a valid case. *)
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
