(* Stimulus and output export for the Flow & proofs lane (ai-usage.md block 6 ruling 3, PLAN block 6 item 3).

   When LOCKSTEP_VCD_DIR names a directory, every pio_block lockstep run and every chip lockstep
   run writes its stimulus as a VCD file there: each DUT input port, cycle by cycle, with the
   clock. The file holds every cycle the DUT was clocked with, with the values the harness drove.
   Reset. The file begins with reset frames (rst_n low), and every reset record of a case is one
   such frame. The lockstep resets the DUT with Cyclesim.reset at that point, and the model with
   its own reset in the same cycle (engine.md section 5 "Reset in simulation", chip.md 11). Cyclesim
   does not apply rst_n at clock edges, so the rst_n-low frame in the file is the input a Verilog
   replay applies; the reset state itself is the one Cyclesim.reset gives. The pads of a reset
   frame are the case's own pads (a CS_N-low reset record has CS_N low), not a fixed value.
   A chip file's $comment names the DUT: dut=chip (the lockstep's circuit, without the 2-FF reset
   synchroniser of polyglot's top) and the configuration (num_sms, lcu, cut, IMEM depth).

   Scopes. The clock and the inputs are in scope "dut", with the same names and timing as before.
   The DUT's outputs, as the lockstep read them, are in scope "outputs", a sibling of "dut", so a
   replay tool keeps inputs and outputs apart. The output names are the RTL port names (pio:
   Ports.fields names such as dbg_pc0; chip: Chip.O port names such as uo_out).

   Sampling of the outputs. Each cycle k has one set of output values, written at time 2k, the
   same timestep as that cycle's inputs. They are the values the comparison read: after the
   cycle's inputs are applied and before the rising edge (2k+1). For pio the read is taken with
   pins_in not yet set (the outputs do not depend on it, see lockstep.ml). For chip the read is
   taken after the pads are driven. Outputs of reset cycles are read in the reset state and are
   not compared.

   Clock. Cycle k is two timesteps: at time 2k the clock is 0 and the inputs and outputs of
   cycle k are set, and at 2k+1 the clock rises and captures the inputs. Timescale 1 ns per step.

   Hold semantics. A pulse with data (txf_data, instr_data, imem_data, ...) keeps its last value
   when the pulse is absent, as the RTL adapter leaves it (rtl_dut.ml drive), so the file reproduces
   the port values the DUT saw.

   File names are "<suite>_<digest>.vcd", where the digest is of the case text (Case.to_text), so a
   case always writes the same file. The port lists are checked against the circuits by
   rtl_dut.ml (Rtl_dut.input_ports, Rtl_dut.output_ports) in hw/test/rtl/tests, and the chip list
   by chip_lockstep.ml. *)

(* The pio_block input ports, engine.md 3 (Verilog names), with widths. [clock] is the clock. *)
let pio_ports : (string * int) list =
  let per n w = List.init 4 (fun i -> Printf.sprintf "%s%d" n i, w) in
  [ "rst_n", 1; "sm_enable", 4 ]
  @ per "clkdiv" 32
  @ per "execctrl" 32
  @ per "shiftctrl" 32
  @ per "pinctrl" 32
  @ [ "sync_bypass", 32; "pins_in", 32; "sm_restart", 4; "clkdiv_restart", 4; "fifo_flush", 4
    ; "irq_clear", 8; "irq_force", 8; "fdebug_clear", 32; "txf_push", 1; "txf_sm", 2
    ; "txf_data", 32; "rxf_pop", 1; "rxf_sm", 2; "instr_write", 1; "instr_sm", 2
    ; "instr_data", 16; "imem_write", 1; "imem_addr", 6; "imem_data", 16 ]
  @ per "ext" 32
  @ [ "fdebug_set", 32; "halt", 4; "step", 4; "dbg_sel", 4; "lcu_write", 4; "lcu_reg", 2
    ; "lcu_wdata", 32 ]
;;

(* The pio_block output ports the lockstep compares (engine.md 3 and 7), with widths. They are
   the names of Ports.fields. A port absent from a build reads 0 (rtl_dut.ml), which the RTL test
   checks does not happen for these names. *)
let pio_out_ports : (string * int) list =
  let per n w = List.init 4 (fun i -> Printf.sprintf "%s%d" n i, w) in
  [ "pins_out", 32; "pins_oe", 32; "irq", 8; "fstat", 32; "flevel", 32; "fdebug", 32 ]
  @ per "dbg_pc" 5
  @ per "dbg_x" 32
  @ per "dbg_y" 32
  @ per "dbg_isr" 32
  @ per "dbg_osr" 32
  @ per "dbg_cnt" 32
  @ per "dbg_exec_stalled" 1
  @ per "dbg_phase" 25
  @ per "dbg_instr" 16
  @ [ "rxf_data", 32 ]
  @ per "dbg_word" 32
  @ per "dbg_lcu_flags" 32
  @ per "dbg_lcu_stage" 32
  @ per "dbg_lcu_p" 21
  @ per "dbg_lcu_t" 17
  @ per "dbg_lcu_i" 5
;;

(* The chip top's input ports (chip.md 9.2 and the chip lockstep's drive). *)
let chip_ports : (string * int) list = [ "rst_n", 1; "ui_in", 8; "uio_in", 8 ]

let dir = Sys.getenv_opt "LOCKSTEP_VCD_DIR"

(* The writer: signals fixed at creation, a frame per clocked cycle. The signals are the inputs
   ([ports] 0 to [n_in] - 1) then the outputs. *)
type t =
  { name : string (** file name *)
  ; ports : (string * int) array (** inputs, then outputs *)
  ; n_in : int
  ; oidx : (string, int) Hashtbl.t (** output name to its index in [ports] *)
  ; last : int array (** last input value driven, per input: the hold of pulse data *)
  ; body : Buffer.t
  ; mutable cycle : int
  ; prev : int array (** last value written to the file, per signal; -1 before the first *)
  ; config : string (** the build configuration, written as a $comment *)
  }

let vcd_id i =
  (* Printable identifiers, base 94 from '!' (33). The clock is "!" itself. *)
  let rec go i acc =
    let acc = String.make 1 (Char.chr (33 + (i mod 94))) ^ acc in
    if i < 94 then acc else go ((i / 94) - 1) acc
  in
  go (i + 1) ""
;;

let create ~suite ~digest ~config ~outputs inputs =
  let ports = Array.of_list (inputs @ outputs) in
  let n_in = List.length inputs in
  let oidx = Hashtbl.create 64 in
  Array.iteri (fun i (n, _) -> if i >= n_in then Hashtbl.replace oidx n i) ports;
  { name = Printf.sprintf "%s_%s.vcd" suite digest
  ; ports
  ; n_in
  ; oidx
  ; last = Array.make n_in 0
  ; body = Buffer.create 65536
  ; cycle = 0
  ; prev = Array.make (Array.length ports) (-1)
  ; config
  }
;;

let bin w v =
  String.init w (fun i -> if (v lsr (w - 1 - i)) land 1 = 1 then '1' else '0')
;;

(* One clocked cycle: [values] is aligned with [ports] (inputs, then outputs). Writes the changes
   at 2k and the rising edge at 2k+1. *)
let frame t (values : int array) =
  let k = t.cycle in
  Printf.bprintf t.body "#%d\n" (2 * k);
  if k = 0 then Buffer.add_string t.body "$dumpvars\n";
  Buffer.add_string t.body "0!\n";
  Array.iteri
    (fun i (_, w) ->
      let v = values.(i) land ((1 lsl w) - 1) in
      if v <> t.prev.(i)
      then (
        t.prev.(i) <- v;
        if w = 1
        then Printf.bprintf t.body "%d%s\n" v (vcd_id (i + 1))
        else Printf.bprintf t.body "b%s %s\n" (bin w v) (vcd_id (i + 1))))
    t.ports;
  if k = 0 then Buffer.add_string t.body "$end\n";
  Printf.bprintf t.body "#%d\n1!\n" ((2 * k) + 1);
  t.cycle <- k + 1
;;

(* The full value array of a frame: the inputs [v] (aligned with the inputs) and the outputs
   [outs] by name. An output not named in [outs] is 0; an unknown name is an error. *)
let full_values t (v : int array) (outs : (string * int) list) =
  let a = Array.make (Array.length t.ports) 0 in
  Array.blit v 0 a 0 t.n_in;
  List.iter
    (fun (n, x) ->
      match Hashtbl.find_opt t.oidx n with
      | Some i -> a.(i) <- x
      | None -> failwith ("vcd_export: output not in the export's port list: " ^ n))
    outs;
  a
;;

(* Write the file to [dir] (created if needed) and return its path. *)
let finish t =
  match dir with
  | None -> None
  | Some d ->
    if not (Sys.file_exists d) then Sys.mkdir d 0o755;
    let path = Filename.concat d t.name in
    let oc = open_out_bin path in
    Printf.fprintf oc "$date\n  (not recorded: the file is a function of the case)\n$end\n";
    Printf.fprintf oc "$version polyglot lockstep stimulus export $end\n$timescale 1ns $end\n";
    Printf.fprintf oc "$comment build: %s $end\n" t.config;
    Printf.fprintf oc "$scope module dut $end\n$var wire 1 ! clock $end\n";
    Array.iteri
      (fun i (n, w) ->
        if i < t.n_in then Printf.fprintf oc "$var wire %d %s %s $end\n" w (vcd_id (i + 1)) n)
      t.ports;
    Printf.fprintf oc "$upscope $end\n";
    if Array.length t.ports > t.n_in
    then (
      Printf.fprintf oc "$scope module outputs $end\n";
      Array.iteri
        (fun i (n, w) ->
          if i >= t.n_in then Printf.fprintf oc "$var wire %d %s %s $end\n" w (vcd_id (i + 1)) n)
        t.ports;
      Printf.fprintf oc "$upscope $end\n");
    Printf.fprintf oc "$enddefinitions $end\n";
    output_string oc (Buffer.contents t.body);
    (* Trailing clock fall: the last cycle's rising edge (2k+1) is followed by its fall. *)
    Printf.fprintf oc "#%d\n0!\n" (2 * t.cycle);
    close_out oc;
    Some path
;;

(* The pio_block stimulus of one cycle, from the inputs the adapter drives. Pulses with data keep
   their last value when absent (see the header). [rxf_pop] is 1 when a pop is presented. [outs]
   are the DUT's outputs of the cycle, as the comparison read them (see the header). *)
let pio_frame ?(outs = []) t (i : Ports.inputs) =
  let v = Array.copy t.last in
  let idx = Hashtbl.create 64 in
  Array.iteri (fun k (n, _) -> if k < t.n_in then Hashtbl.replace idx n k) t.ports;
  let set n x = v.(Hashtbl.find idx n) <- x in
  let per n a = Array.iteri (fun k x -> set (Printf.sprintf "%s%d" n k) x) a in
  set "rst_n" (Bool.to_int i.Ports.rst_n);
  set "sm_enable" i.Ports.sm_enable;
  per "clkdiv" i.Ports.clkdiv;
  per "execctrl" i.Ports.execctrl;
  per "shiftctrl" i.Ports.shiftctrl;
  per "pinctrl" i.Ports.pinctrl;
  set "sync_bypass" i.Ports.sync_bypass;
  set "pins_in" i.Ports.pins_in;
  set "sm_restart" i.Ports.sm_restart;
  set "clkdiv_restart" i.Ports.clkdiv_restart;
  set "fifo_flush" i.Ports.fifo_flush;
  set "irq_clear" i.Ports.irq_clear;
  set "irq_force" i.Ports.irq_force;
  set "fdebug_clear" i.Ports.fdebug_clear;
  (match i.Ports.txf_push with
   | Some (sm, d) ->
     set "txf_push" 1;
     set "txf_sm" sm;
     set "txf_data" d
   | None -> set "txf_push" 0);
  set "rxf_pop" (Bool.to_int (Option.is_some i.Ports.rxf_pop));
  set "rxf_sm" i.Ports.rxf_sm;
  (match i.Ports.instr_write with
   | Some (sm, d) ->
     set "instr_write" 1;
     set "instr_sm" sm;
     set "instr_data" d
   | None -> set "instr_write" 0);
  (match i.Ports.imem_write with
   | Some (a, d) ->
     set "imem_write" 1;
     set "imem_addr" a;
     set "imem_data" d
   | None -> set "imem_write" 0);
  per "ext" i.Ports.sm_ext;
  set "fdebug_set" i.Ports.fdebug_set;
  set "halt" i.Ports.halt;
  set "step" i.Ports.step;
  set "dbg_sel" i.Ports.dbg_sel;
  set "lcu_write" i.Ports.lcu_write;
  set "lcu_reg" i.Ports.lcu_reg;
  set "lcu_wdata" i.Ports.lcu_wdata;
  Array.blit v 0 t.last 0 t.n_in;
  frame t (full_values t v outs)
;;

(* The chip frame: the pad levels the harness drove, and the outputs read in the same cycle
   ([outs], see the header). A reset record carries its own pads. *)
let chip_frame ?(outs = []) t ~rst ~ui ~uio =
  let v = Array.copy t.last in
  v.(0) <- (if rst then 0 else 1);
  (* The pads are the cycle's own, in reset or not: a reset record of a case carries its pads. *)
  v.(1) <- ui;
  v.(2) <- uio;
  Array.blit v 0 t.last 0 t.n_in;
  frame t (full_values t v outs)
;;

(* Digest of the case, which names its file. *)
let digest_of (text : string) = String.sub (Digest.to_hex (Digest.string text)) 0 16

let start_pio ~(case_text : unit -> string) ~config =
  match dir with
  | None -> None
  | Some _ ->
    Some
      (create ~suite:"pio_block" ~digest:(digest_of (case_text ())) ~config ~outputs:pio_out_ports
         pio_ports)
;;

let start_chip ~(case_text : unit -> string) ~config ~outputs =
  match dir with
  | None -> None
  | Some _ ->
    Some (create ~suite:"chip" ~digest:(digest_of (case_text ())) ~config ~outputs chip_ports)
;;
