(* Functional coverage of the lockstep suites, on pgsim's side (ai-usage.md block 6 rulings 3
   and 4; PLAN block 6, Model & tests A).

   The bins are defined here from the docs, not from the RTL:
   - encodings and reserved words: DESIGN.md 9.1 and 9.2, isa.md;
   - instruction semantics and stall reasons: engine.md 6 (R, F, H rules) and DESIGN.md 7 and 8.3;
   - LCU configuration and the LCU instructions: lcu.md, with the shipped chip's cuts (lcu.md 9,
     ruling 19): LCU on, cut 1 (PERIOD 12.4) and cut 2 (no Manchester receiver).

   A bin is hit when pgsim makes an instruction attempt that the bin describes. An attempt is
   every time an SM presents a word to the executor (IMEM fetch, EXEC latch, or forced INSTR
   write), whether it completes or stalls. Pgsim reports attempts through
   [Pgsim.attempt_observer]; this module only classifies them.

   Bins and infeasible crosses are listed in [required] and [infeasible] below. The gate in
   hw/test/tests/test_coverage.ml fails unless every required bin is hit. *)

module Isa = Polyglot_isa.Isa
module Config = Pgsim.Config

(* ------------------------------------------------------------------------------------ *)
(* Names. Each table pairs a constructor with its bin name, so the required list and the
   classifier cannot disagree about a spelling. *)

let cond_names : (Isa.jmp_cond * string) list =
  [ Always, "always"; Not_x, "not_x"; X_dec, "x_dec"; Not_y, "not_y"; Y_dec, "y_dec"
  ; X_ne_y, "x_ne_y"; Jmp_pin, "pin"; Not_osre, "not_osre"
  ]

let in_names : (Isa.in_source * string) list =
  [ In_pins, "pins"; In_x, "x"; In_y, "y"; In_null, "null"; In_lcu, "lcu"; In_isr, "isr"
  ; In_osr, "osr"
  ]

let out_names : (Isa.out_dest * string) list =
  [ Out_pins, "pins"; Out_x, "x"; Out_y, "y"; Out_null, "null"; Out_pindirs, "pindirs"
  ; Out_pc, "pc"; Out_isr, "isr"; Out_exec, "exec"
  ]

let mov_dest_names : (Isa.mov_dest * string) list =
  [ Mov_pins, "pins"; Mov_x, "x"; Mov_y, "y"; Mov_exec, "exec"; Mov_pc, "pc"; Mov_isr, "isr"
  ; Mov_osr, "osr"
  ]

let mov_op_names : (Isa.mov_op * string) list =
  [ Op_none, "none"; Op_invert, "inv"; Op_reverse, "rev" ]

let mov_src_names : (Isa.mov_source * string) list =
  [ Ms_pins, "pins"; Ms_x, "x"; Ms_y, "y"; Ms_null, "null"; Ms_crc, "crc"; Ms_status, "status"
  ; Ms_isr, "isr"; Ms_osr, "osr"
  ]

let set_names : (Isa.set_dest * string) list =
  [ Set_pins, "pins"; Set_x, "x"; Set_y, "y"; Set_pindirs, "pindirs" ]

let stall_reasons : Pgsim.stall list =
  [ Stall_tx_empty; Stall_rx_full; Stall_autopull; Stall_wait_gpio; Stall_wait_pin
  ; Stall_wait_irq; Stall_irq_wait; Stall_lcu
  ]

(* Value classes. *)
let cls_bits n = if n = 1 then "1" else if n = 32 then "32" else "mid"
let cls31 v = if v = 0 then "0" else if v = 31 then "31" else "mid"
let cls_irq i = if i = 0 then "0" else if i <= 3 then "1-3" else "4-7"
let cls_irq_all = [ "0"; "1-3"; "4-7" ]
let cls31_all = [ "0"; "mid"; "31" ]
let cls_bits_all = [ "1"; "mid"; "32" ]
let b01 b = if b then 1 else 0
let thresh_cls t = if t = 1 then "t1" else if t = 32 then "t32" else "tmid"
let status_cls n = if n = 0 then "n0" else if n = 15 then "n15" else "n1-14"
let vpins = [ 24; 25; 26; 27; 28 ]

(* ------------------------------------------------------------------------------------ *)
(* Required bins, by category. *)

let rsv_names =
  [ "rsv.in.src101"; "rsv.wait.src11"; "rsv.mov.dest011"; "rsv.mov.op11"; "rsv.set.dest101"
  ; "rsv.set.dest110"; "rsv.set.dest111"; "rsv.irq.bit3"; "rsv.irq.bit7"
  ; "rsv.lcu.in"; "rsv.lcu.mov"; "rsv.lcu.set"
  ]

let stall_names_all =
  List.concat_map
    (fun r ->
      List.map (fun s -> Printf.sprintf "stall.%s.%s" (Pgsim.stall_name r) s) [ "imem"; "exec"; "host" ])
    stall_reasons

let side_names = [ "side.none"; "side.required"; "side.opt_present"; "side.opt_absent" ]
let side_delay_names =
  List.concat_map
    (fun s -> List.map (fun d -> Printf.sprintf "sidedelay.%s.%s" s d) [ "0"; "max" ])
    side_names

let lcu_tx_names = [ "lcu.tx.nrz"; "lcu.tx.nrzi"; "lcu.tx.manch"; "lcu.tx.code3" ]
let lcu_rx_names = [ "lcu.rx.nrz"; "lcu.rx.nrzi"; "lcu.rx.code2_as_nrz"; "lcu.rx.code3" ]

let lcu_rest_names =
  [ "lcu.stuff.off"; "lcu.stuff.n5"; "lcu.stuff.n6"; "lcu.stuff.other"; "lcu.stuff_same.0"
  ; "lcu.stuff_same.1"; "lcu.crc_dir.tx"; "lcu.crc_dir.rx"; "lcu.crc_reflect.0"
  ; "lcu.crc_reflect.1"; "lcu.period.short"; "lcu.period.mid"; "lcu.period.long"
  ]

let vpin_names =
  List.concat_map
    (fun n -> [ Printf.sprintf "vpin.wait_gpio.%d" n; Printf.sprintf "vpin.jmp.%d" n ])
    vpins

(* Each entry: category, bin names. *)
let required : (string * string list) list =
  [ ( "opcode"
    , [ "op.jmp"; "op.wait"; "op.in"; "op.out"; "op.push"; "op.pull"; "op.mov"; "op.irq"
      ; "op.set"; "op.illegal" ] )
  ; ( "jmp"
    , List.map (fun (_, n) -> "jmp.cond." ^ n) cond_names
      @ List.map (fun c -> "jmp.addr." ^ c) cls31_all )
  ; ( "wait"
    , List.concat_map
        (fun s ->
          List.concat_map
            (fun p -> List.map (fun c -> Printf.sprintf "wait.%s.pol%d.%s" s p c) cls31_all)
            [ 0; 1 ])
        [ "gpio"; "pin" ]
      @ List.concat_map
          (fun p ->
            List.concat_map
              (fun r ->
                List.map (fun c -> Printf.sprintf "wait.irq.pol%d.rel%d.%s" p r c) cls_irq_all)
              [ 0; 1 ])
          [ 0; 1 ] )
  ; ( "in"
    , List.concat_map
        (fun (_, s) -> List.map (fun c -> Printf.sprintf "in.%s.%s" s c) cls_bits_all)
        in_names )
  ; ( "out"
    , List.concat_map
        (fun (_, s) -> List.map (fun c -> Printf.sprintf "out.%s.%s" s c) cls_bits_all)
        out_names
      @ [ "out.pins1.coded"; "out.pins1.raw" ] )
  ; ( "push_pull"
    , List.concat_map
        (fun f ->
          List.map (fun b -> Printf.sprintf "push.iffull%d.block%d" f b) [ 0; 1 ])
        [ 0; 1 ]
      @ List.concat_map
          (fun f ->
            List.map (fun b -> Printf.sprintf "pull.ifempty%d.block%d" f b) [ 0; 1 ])
          [ 0; 1 ] )
  ; ( "mov"
    , List.concat_map
        (fun (_, d) ->
          List.concat_map
            (fun (_, o) ->
              List.map (fun (_, s) -> Printf.sprintf "mov.%s.%s.%s" d o s) mov_src_names)
            mov_op_names)
        mov_dest_names )
  ; ( "irq"
    , List.concat_map
        (fun m ->
          List.concat_map
            (fun r -> List.map (fun c -> Printf.sprintf "irq.%s.rel%d.%s" m r c) cls_irq_all)
            [ 0; 1 ])
        [ "set"; "clear"; "wait"; "clear_wait" ] )
  ; ( "set"
    , List.concat_map
        (fun (_, d) -> List.map (fun c -> Printf.sprintf "set.%s.%s" d c) cls31_all)
        set_names
      @ List.init 32 (fun i -> Printf.sprintf "set.lcu.imm%02d" i) )
  ; "reserved", rsv_names
  ; "side_delay", side_names @ [ "delay.0"; "delay.max" ] @ side_delay_names
  ; "stall", stall_names_all
  ; ( "cfg"
    , [ "cfg.fjoin.none"; "cfg.fjoin.rx"; "cfg.fjoin.tx"; "cfg.autopush.t1"
      ; "cfg.autopush.tmid"; "cfg.autopush.t32"; "cfg.autopull.t1"; "cfg.autopull.tmid"
      ; "cfg.autopull.t32"; "cfg.sticky.on"; "cfg.sticky.off" ]
      @ List.concat_map
          (fun s -> List.map (fun n -> Printf.sprintf "cfg.status.%s.%s" s n) [ "n0"; "n1-14"; "n15" ])
          [ "rx"; "tx" ] )
  ; "exec", [ "exec.attempt"; "exec.jump"; "forced.attempt"; "forced.jump" ]
  ; "vpin", vpin_names
  ; ( "lcu"
    , lcu_tx_names @ lcu_rx_names @ lcu_rest_names )
  ]

(* Bins the design does not reach, with the reason. They are not counted as required. *)
let infeasible : (string * string * string) list =
  [ ( "cfg"
    , "cfg.inline_out.on"
    , "INLINE_OUT_EN (EXECCTRL 23:18) is not modelled. engine.md 2 puts it on the block 4 backlog; both \
       lanes treat it as 0 and the generator never sets it, so no attempt can show it." )
  ; ( "lcu"
    , "lcu.rx.manch"
    , "The shipped chip has no Manchester receiver (cut 2, lcu.md 9, ruling 19). RX_CODE 2 decodes as \
       NRZ there, which is the bin lcu.rx.code2_as_nrz." )
  ]

(* ------------------------------------------------------------------------------------ *)
(* Classification of one attempt. *)

let src_name = function
  | Pgsim.Imem -> "imem"
  | Pgsim.Exec -> "exec"
  | Pgsim.Host -> "host"
;;

(* A reserved word (DESIGN.md 9.1), by its fields. [lcu] is the LCU build of the attempt. *)
let reserved_keys ~lcu w =
  let f lo n = (w lsr lo) land ((1 lsl n) - 1) in
  match f 13 3 with
  | 2 (* IN *) ->
    if f 5 3 = 5 then [ "rsv.in.src101" ] else if f 5 3 = 4 && not lcu then [ "rsv.lcu.in" ] else []
  | 1 (* WAIT *) -> if f 5 2 = 3 then [ "rsv.wait.src11" ] else []
  | 5 (* MOV *) ->
    (if f 5 3 = 3 then [ "rsv.mov.dest011" ] else [])
    @ (if f 3 2 = 3 then [ "rsv.mov.op11" ] else [])
    @ if f 0 3 = 4 && not lcu then [ "rsv.lcu.mov" ] else []
  | 6 (* IRQ *) ->
    (if f 3 1 = 1 then [ "rsv.irq.bit3" ] else []) @ if f 7 1 = 1 then [ "rsv.irq.bit7" ] else []
  | 7 (* SET *) ->
    (match f 5 3 with
     | 5 -> [ "rsv.set.dest101" ]
     | 6 -> [ "rsv.set.dest110" ]
     | 7 -> [ "rsv.set.dest111" ]
     | 3 when not lcu -> [ "rsv.lcu.set" ]
     | _ -> [])
  | _ -> []
;;

let keys (a : Pgsim.attempt) : string list =
  let acc = ref [] in
  let add k = acc := k :: !acc in
  let c = a.Pgsim.at_cfg in
  let lcu = a.Pgsim.at_lcu_on in
  let shipped = lcu && a.Pgsim.at_cut1 && a.Pgsim.at_cut2 in
  let completed = a.Pgsim.at_stall = None in
  let lc = a.Pgsim.at_lcfg in
  let en = a.Pgsim.at_en in
  let vpin_of n = if lcu && List.mem n vpins then true else false in
  (* Configuration, for every attempt. *)
  add
    (if c.Config.fjoin_rx
     then "cfg.fjoin.rx"
     else if c.Config.fjoin_tx
     then "cfg.fjoin.tx"
     else "cfg.fjoin.none");
  (match a.Pgsim.at_stall with
   | Some r -> add (Printf.sprintf "stall.%s.%s" (Pgsim.stall_name r) (src_name a.Pgsim.at_src))
   | None -> ());
  (match a.Pgsim.at_src with
   | Pgsim.Exec ->
     add "exec.attempt";
     if a.Pgsim.at_jump then add "exec.jump"
   | Pgsim.Host ->
     add "forced.attempt";
     if a.Pgsim.at_jump then add "forced.jump"
   | Pgsim.Imem -> ());
  (* Side-set and delay (engine.md R11 and DESIGN 9.1 field split), for every attempt. *)
  let side_class =
    if (not c.Config.side_en) && c.Config.sideset_count = 0
    then "side.none"
    else if not c.Config.side_en
    then "side.required"
    else if a.Pgsim.at_side <> None
    then "side.opt_present"
    else "side.opt_absent"
  in
  let delay_max = (1 lsl (5 - c.Config.sideset_count)) - 1 in
  let delay_class =
    if a.Pgsim.at_delay = 0
    then Some "0"
    else if a.Pgsim.at_delay = delay_max
    then Some "max"
    else None
  in
  add side_class;
  (match delay_class with
   | Some d ->
     add ("delay." ^ d);
     add (Printf.sprintf "sidedelay.%s.%s" side_class d)
   | None -> ());
  (* Instructions. *)
  (match a.Pgsim.at_ins with
   | Isa.Illegal w ->
     add "op.illegal";
     List.iter add (reserved_keys ~lcu w)
   | Isa.Jmp { cond; addr; _ } ->
     add "op.jmp";
     add ("jmp.cond." ^ List.assoc cond cond_names);
     add ("jmp.addr." ^ cls31 addr);
     if cond = Isa.Jmp_pin && vpin_of c.Config.jmp_pin
     then add (Printf.sprintf "vpin.jmp.%d" c.Config.jmp_pin)
   | Isa.Wait { polarity; source; _ } ->
     add "op.wait";
     let p = b01 polarity in
     (match source with
      | Isa.Wsrc_gpio n ->
        add (Printf.sprintf "wait.gpio.pol%d.%s" p (cls31 n));
        if vpin_of n then add (Printf.sprintf "vpin.wait_gpio.%d" n)
      | Isa.Wsrc_pin n -> add (Printf.sprintf "wait.pin.pol%d.%s" p (cls31 n))
      | Isa.Wsrc_irq { index; rel } ->
        add (Printf.sprintf "wait.irq.pol%d.rel%d.%s" p (b01 rel) (cls_irq index)))
   | Isa.In { source; bit_count; _ } ->
     add "op.in";
     add (Printf.sprintf "in.%s.%s" (List.assoc source in_names) (cls_bits bit_count));
     if c.Config.autopush
     then add ("cfg.autopush." ^ thresh_cls c.Config.push_thresh)
   | Isa.Out { dest; bit_count; _ } ->
     add "op.out";
     add (Printf.sprintf "out.%s.%s" (List.assoc dest out_names) (cls_bits bit_count));
     if dest = Isa.Out_pins && bit_count = 1
     then
       if lcu && en land 4 <> 0
       then (
         add "out.pins1.coded";
         if shipped
         then
           add
             (match lc land 3 with
              | 0 -> "lcu.tx.nrz"
              | 1 -> "lcu.tx.nrzi"
              | 2 -> "lcu.tx.manch"
              | _ -> "lcu.tx.code3"))
       else add "out.pins1.raw";
     if c.Config.autopull then add ("cfg.autopull." ^ thresh_cls c.Config.pull_thresh)
   | Isa.Push { if_full; block; _ } ->
     add "op.push";
     add (Printf.sprintf "push.iffull%d.block%d" (b01 if_full) (b01 block))
   | Isa.Pull { if_empty; block; _ } ->
     add "op.pull";
     add (Printf.sprintf "pull.ifempty%d.block%d" (b01 if_empty) (b01 block))
   | Isa.Mov { dest; op; source; _ } ->
     add "op.mov";
     add
       (Printf.sprintf "mov.%s.%s.%s" (List.assoc dest mov_dest_names)
          (List.assoc op mov_op_names) (List.assoc source mov_src_names));
     if source = Isa.Ms_status
     then
       add
         (Printf.sprintf "cfg.status.%s.%s" (if c.Config.status_rx then "rx" else "tx")
            (status_cls c.Config.status_n));
     if completed
        && (match dest with Isa.Mov_pins -> true | _ -> false)
     then add (if c.Config.out_sticky then "cfg.sticky.on" else "cfg.sticky.off")
   | Isa.Irq { clear; wait; index; rel; _ } ->
     add "op.irq";
     let mode =
       match clear, wait with
       | false, false -> "set"
       | true, false -> "clear"
       | false, true -> "wait"
       | true, true -> "clear_wait"
     in
     add (Printf.sprintf "irq.%s.rel%d.%s" mode (b01 rel) (cls_irq index))
   | Isa.Set { dest; data; _ } ->
     add "op.set";
     (match dest with
      | Isa.Set_lcu -> add (Printf.sprintf "set.lcu.imm%02d" data)
      | d -> add (Printf.sprintf "set.%s.%s" (List.assoc d set_names) (cls31 data))));
  (* Sticky OUT (engine.md R2 and OUT_STICKY): a completed pin write, of any kind. *)
  (match a.Pgsim.at_ins with
   | Isa.Out { dest = Out_pins | Out_pindirs; _ }
   | Isa.Set { dest = Set_pins | Set_pindirs; _ } ->
     if completed then add (if c.Config.out_sticky then "cfg.sticky.on" else "cfg.sticky.off")
   | _ -> ());
  (* The LCU configuration crosses (lcu.md) count only the shipped build: LCU on, cuts 1 and 2.
     The LCU instruction bins above count any build with the LCU on. *)
  if shipped
  then (
    if en land 8 <> 0
    then
      add
        (match (lc lsr 9) land 3 with
         | 0 -> "lcu.rx.nrz"
         | 1 -> "lcu.rx.nrzi"
         | 2 -> "lcu.rx.code2_as_nrz"
         | _ -> "lcu.rx.code3");
    add
      (match (lc lsr 5) land 7 with
       | 0 -> "lcu.stuff.off"
       | 5 -> "lcu.stuff.n5"
       | 6 -> "lcu.stuff.n6"
       | _ -> "lcu.stuff.other");
    add (Printf.sprintf "lcu.stuff_same.%d" ((lc lsr 8) land 1));
    if en land 1 <> 0 then add (if (lc lsr 12) land 1 = 0 then "lcu.crc_dir.tx" else "lcu.crc_dir.rx");
    add (Printf.sprintf "lcu.crc_reflect.%d" ((lc lsr 18) land 1));
    let raw = (a.Pgsim.at_rxcfg lsr 8) land 0xFFFF in
    add (if raw <= 96 then "lcu.period.short" else if raw <= 640 then "lcu.period.mid" else "lcu.period.long"));
  !acc
;;

(* ------------------------------------------------------------------------------------ *)
(* The collector. Attempts are kept as distinct records (the configuration and the word), and
   classified once at report time. *)

let seen : (Pgsim.attempt, unit) Hashtbl.t = Hashtbl.create 8192

let observe (a : Pgsim.attempt) = Hashtbl.replace seen { a with Pgsim.at_sm = 0 } ()

(* Turn collection on for the duration of [f], then off. Nesting is not needed. *)
let collecting f =
  Pgsim.attempt_observer := Some observe;
  Fun.protect ~finally:(fun () -> Pgsim.attempt_observer := None) f
;;

let reset () = Hashtbl.reset seen

let hit_table () : (string, int) Hashtbl.t =
  let t = Hashtbl.create 1024 in
  Hashtbl.iter
    (fun a () ->
      List.iter
        (fun k -> Hashtbl.replace t k (1 + Option.value ~default:0 (Hashtbl.find_opt t k)))
        (keys a))
    seen;
  t
;;

type row =
  { category : string
  ; required_n : int
  ; hit_n : int
  ; infeasible_n : int
  ; missing : string list
  }

let summary () : row list * string list =
  let hits = hit_table () in
  let rows =
    List.map
      (fun (cat, names) ->
        let missing = List.filter (fun n -> not (Hashtbl.mem hits n)) names in
        { category = cat
        ; required_n = List.length names
        ; hit_n = List.length names - List.length missing
        ; infeasible_n = List.length (List.filter (fun (c, _, _) -> c = cat) infeasible)
        ; missing
        })
      required
  in
  (* A required name listed twice would be counted twice; check it once. *)
  let all = List.concat_map snd required in
  let dups =
    List.sort_uniq compare (List.filter (fun n -> List.length (List.filter (( = ) n) all) > 1) all)
  in
  rows, dups
;;

let required_total () = List.fold_left (fun n (_, l) -> n + List.length l) 0 required
