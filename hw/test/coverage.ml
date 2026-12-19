(* Functional coverage of the lockstep suites, on pgsim's side (ai-usage.md block 6 rulings 3
   and 4; PLAN block 6, Model & tests A).

   The bins are defined here from the docs, not from the RTL:
   - encodings and reserved words: DESIGN.md 9.1 and 9.2, isa.md;
   - instruction semantics and stall reasons: engine.md 6 (R, F, H rules) and DESIGN.md 7 and 8.3;
   - configuration registers: engine.md 1 (EXECCTRL, SHIFTCTRL, PINCTRL);
   - LCU configuration and the LCU instructions: lcu.md, with the shipped chip's cuts (lcu.md 9,
     ruling 19): LCU on, cut 1 (PERIOD 12.4) and cut 2 (no Manchester receiver).

   Two kinds of bin.
   - Attempt bins: an instruction attempt (IMEM fetch, EXEC latch, or forced INSTR write) with
     the bin's encoding or configuration. Whether it completes or stalls does not matter.
   - Effect bins: the bin needs the event that exercises its value. Pgsim counts the events
     (Pgsim.cov_names: autopush, autopull, CRC steps, stuff bits, coded bits, RX bits, wrap
     taken or not) and reports which of them moved during each attempt ([at_fx]). A jump bin
     needs the jump taken or not taken; an autopush bin needs the threshold to fire; an LCU field
     bin needs its enable on and a coded bit, stuff bit, CRC step or RX bit to happen.
   - Stall-resolved bins: a stall reason, and every WAIT and IRQ-wait bin, counts only when the
     same word stalls on the same SM and then completes (the "resolution"). Pending stalls are
     kept per SM and cleared by [new_case] between cases.

   Bins and infeasible crosses are listed in [required] and [infeasible] below. The gate in
   hw/test/tests/test_coverage.ml fails unless every required bin is hit, and fails on any waiver.

   The profile gate is a minimum-traffic check (chip_profile.ml), not a coverage bin: it checks
   that each SM gets at least a floor of each LCU counter in the chip profile.

   Limitations (block 7 items, not closed here):
   - there are no LCU_CFG effect bins for TX_DIFF, NRZI_ONES, MANCH_INV or RX_RESYNC; TX_DIFF is
     covered structurally, by the lcu.dm toggles of Flow's chip-context union (100%);
   - WAIT and IRQ-wait bins credit only stall-then-complete, not an immediately satisfied WAIT;
   - cfg.inshift and cfg.outshift, and the base and range bins, are attempt-based: they count the
     attempt with the value, not the shift or pin write that it causes. *)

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

(* Configuration classes. *)
let cnt_cls n = if n = 0 then "0" else if n = 1 then "1" else if n = 32 then "32" else "mid"
let cnt_all = [ "0"; "1"; "mid"; "32" ]
let set_cnt_cls n = if n = 0 then "0" else if n = 5 then "5" else "mid"
let set_cnt_all = [ "0"; "mid"; "5" ]
let poly_cls p = if p = 0 then "zero" else if p = 0xFFFF_FFFF then "ones" else "mid"
let poly_all = [ "zero"; "mid"; "ones" ]
let idle_cls n = if n = 0 then "0" else if n = 7 then "7" else "mid"
let idle_all = [ "0"; "mid"; "7" ]
let fld v lo n = (v lsr lo) land ((1 lsl n) - 1)

(* ------------------------------------------------------------------------------------ *)
(* Event bits: index of a pgsim event counter in [Pgsim.cov_names]. *)

let ev_index name =
  let rec go i =
    if i >= Array.length Pgsim.cov_names
    then invalid_arg ("Coverage: no pgsim event " ^ name)
    else if Pgsim.cov_names.(i) = name
    then i
    else go (i + 1)
  in
  go 0
;;

let ev name = 1 lsl ev_index name
let fx_has (a : Pgsim.attempt) name = a.Pgsim.at_fx land ev name <> 0
let tx_code_ev k = Printf.sprintf "tx_outs_code%d" k
let rx_code_ev k = Printf.sprintf "rx_bits_code%d" k
let coded_names = List.init 4 tx_code_ev @ List.init 4 rx_code_ev
let rx_names = List.init 4 rx_code_ev
let stuff_names = [ "stuff_sent"; "stuff_removed" ]
let any_of a names = List.exists (fx_has a) names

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

let lcu_tx_names = List.map (fun n -> "lcu.tx." ^ n) [ "nrz"; "nrzi"; "manch"; "code3" ]
let lcu_rx_names = [ "lcu.rx.nrz"; "lcu.rx.nrzi"; "lcu.rx.code2_as_nrz"; "lcu.rx.code3" ]

let lcu_names =
  lcu_tx_names
  @ lcu_rx_names
  @ [ "lcu.stuff.off"; "lcu.stuff.n5"; "lcu.stuff.n6"; "lcu.stuff.other"; "lcu.stuff_same.0"
    ; "lcu.stuff_same.1"; "lcu.crc_dir.tx"; "lcu.crc_dir.rx"; "lcu.crc_reflect.0"
    ; "lcu.crc_reflect.1"; "lcu.period.short"; "lcu.period.mid"; "lcu.period.long"
    ; "lcu.crc_width.1"; "lcu.crc_width.mid"; "lcu.crc_width.32"
    ]
  @ List.map (fun p -> "lcu.poly." ^ p) poly_all
  @ [ "lcu.init_ones.0"; "lcu.init_ones.1" ]
  @ List.map (fun i -> "lcu.idle_bits." ^ i) idle_all
  @ List.map (fun p -> "lcu.rx_pin." ^ p) cls31_all
  @ [ "lcu.se0_en.0"; "lcu.se0_en.1" ]

let vpin_names =
  List.concat_map
    (fun n -> [ Printf.sprintf "vpin.wait_gpio.%d" n; Printf.sprintf "vpin.jmp.%d" n ])
    vpins

let cfg_names =
  [ "cfg.fjoin.none"; "cfg.fjoin.rx"; "cfg.fjoin.tx"; "cfg.autopush.t1"; "cfg.autopush.tmid"
  ; "cfg.autopush.t32"; "cfg.autopull.t1"; "cfg.autopull.tmid"; "cfg.autopull.t32"
  ; "cfg.sticky.on"; "cfg.sticky.off"; "cfg.side_pindir.0"; "cfg.side_pindir.1"
  ; "cfg.inshift.left"; "cfg.inshift.right"; "cfg.outshift.left"; "cfg.outshift.right"
  ; "cfg.wrap.taken"; "cfg.wrap.not_taken" ]
  @ List.map (fun s -> Printf.sprintf "cfg.sideset.%d" s) [ 0; 1; 2; 3; 4; 5 ]
  @ List.concat_map
      (fun s -> List.map (fun n -> Printf.sprintf "cfg.status.%s.%s" s n) [ "n0"; "n1-14"; "n15" ])
      [ "rx"; "tx" ]
  @ List.map (fun b -> Printf.sprintf "cfg.inrange.base%s" b) cls31_all
  @ List.concat_map
      (fun b ->
        List.map (fun c -> Printf.sprintf "cfg.outrange.base%s.count%s" b c) cnt_all)
      cls31_all
  @ List.concat_map
      (fun b ->
        List.map (fun c -> Printf.sprintf "cfg.setrange.base%s.count%s" b c) set_cnt_all)
      cls31_all

(* Each entry: category, bin names. *)
let required : (string * string list) list =
  [ ( "opcode"
    , [ "op.jmp"; "op.wait"; "op.in"; "op.out"; "op.push"; "op.pull"; "op.mov"; "op.irq"
      ; "op.set"; "op.illegal" ] )
  ; ( "jmp"
    , List.concat_map
        (fun (_, n) ->
          if n = "always"
          then [ "jmp.cond.always.taken" ]
          else [ "jmp.cond." ^ n ^ ".taken"; "jmp.cond." ^ n ^ ".not_taken" ])
        cond_names
      @ List.map (fun c -> "jmp.addr." ^ c) cls31_all )
  ; ( "wait"
    , List.concat_map
        (fun s ->
          List.concat_map
            (fun p ->
              (* WAIT GPIO 31 is a virtual pin that reads 0 (lcu.md 4.7): see [infeasible]. *)
              let classes = if s = "gpio" then [ "0"; "mid" ] else cls31_all in
              List.map (fun c -> Printf.sprintf "wait.%s.pol%d.%s" s p c) classes)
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
        (fun f -> List.map (fun b -> Printf.sprintf "push.iffull%d.block%d" f b) [ 0; 1 ])
        [ 0; 1 ]
      @ List.concat_map
          (fun f -> List.map (fun b -> Printf.sprintf "pull.ifempty%d.block%d" f b) [ 0; 1 ])
          [ 0; 1 ] )
  ; ( "fifo_cap0", [ "fifo.cap0.rx.push"; "fifo.cap0.tx.pull" ] )
  ; ( "mov"
    , List.concat_map
        (fun (_, d) ->
          List.concat_map
            (fun (_, o) -> List.map (fun (_, s) -> Printf.sprintf "mov.%s.%s.%s" d o s) mov_src_names)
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
    , cfg_names )
  ; "exec", [ "exec.attempt"; "exec.jump"; "forced.attempt"; "forced.jump" ]
  ; "vpin", vpin_names
  ; "lcu", lcu_names
  ]

(* Bins the design does not reach, with the reason. They are not counted as required. *)
let infeasible : (string * string * string) list =
  [ ( "cfg"
    , "cfg.inline_out.on"
    , "INLINE_OUT_EN (EXECCTRL 23:18) is not modelled. engine.md 2 puts it on the block 4 backlog; both \
       lanes treat it as 0 and the generator never sets it, so no attempt can show it." )
  ; ( "jmp"
    , "jmp.cond.always.not_taken"
    , "JMP ALWAYS has no condition, so it is always taken (engine.md R3, DESIGN 9.1). The not_taken bin \
       cannot be reached." )
  ; ( "wait"
    , "wait.gpio.pol0.31"
    , "WAIT bins are credited only after a stall resolves (header). Virtual pin 31 always reads 0 \
       (lcu.md 4.7, pins 29 to 31), so polarity 0 never stalls, and an immediately satisfied WAIT is not \
       a bin (header limitations). No stall can resolve." )
  ; ( "wait"
    , "wait.gpio.pol1.31"
    , "WAIT bins are credited only after a stall resolves (header). Virtual pin 31 always reads 0 \
       (lcu.md 4.7), so polarity 1 never completes and no release can resolve it." )
  ; ( "lcu"
    , "lcu.rx.manch"
    , "Infeasible in the shipped build: cut 2 has no Manchester receiver (lcu.md 9, ruling 19), so RX_CODE \
       2 decodes as NRZ there (lcu.rx.code2_as_nrz). The LCU bins are counted only for the shipped build \
       (see the LCU bin block), so no full-LCU case is counted for this bin; if one is added, this \
       entry becomes a full-LCU required bin." )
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

(* Bins whose hit needs a stall and its resolution (see the header). *)
let gated name =
  let starts p = String.length name >= String.length p && String.sub name 0 (String.length p) = p in
  starts "stall." || starts "wait." || starts "vpin.wait_gpio."
;;

let keys (a : Pgsim.attempt) : string list =
  let acc = ref [] in
  let add k = acc := k :: !acc in
  let addif b k = if b then add k in
  let c = a.Pgsim.at_cfg in
  let lcu = a.Pgsim.at_lcu_on in
  let shipped = lcu && a.Pgsim.at_cut1 && a.Pgsim.at_cut2 in
  let completed = a.Pgsim.at_stall = None in
  let lc = a.Pgsim.at_lcfg in
  let en = a.Pgsim.at_en in
  let en_on k = (en lsr k) land 1 = 1 in
  let fx = fx_has a in
  let vpin_of n = lcu && List.mem n vpins in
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
  (* Side-set configuration: the side-set happened (the first attempt applies it). *)
  addif (a.Pgsim.at_side <> None) (if c.Config.side_pindir then "cfg.side_pindir.1" else "cfg.side_pindir.0");
  add (Printf.sprintf "cfg.sideset.%d" c.Config.sideset_count);
  (* Instructions. *)
  (match a.Pgsim.at_ins with
   | Isa.Illegal w ->
     add "op.illegal";
     List.iter add (reserved_keys ~lcu w)
   | Isa.Jmp { cond; addr; _ } ->
     add "op.jmp";
     if completed
     then
       add
         (Printf.sprintf "jmp.cond.%s.%s" (List.assoc cond cond_names)
            (if a.Pgsim.at_jump then "taken" else "not_taken"));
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
     add (Printf.sprintf "cfg.inrange.base%s" (cls31 c.Config.in_base));
     add (if c.Config.in_right then "cfg.inshift.right" else "cfg.inshift.left");
     (* Autopush: the threshold fired on this IN (pgsim counts "autopush"). *)
     if fx "autopush" then add ("cfg.autopush." ^ thresh_cls c.Config.push_thresh)
   | Isa.Out { dest; bit_count; _ } ->
     add "op.out";
     add (Printf.sprintf "out.%s.%s" (List.assoc dest out_names) (cls_bits bit_count));
     add (if c.Config.out_right then "cfg.outshift.right" else "cfg.outshift.left");
     add (Printf.sprintf "cfg.outrange.base%s.count%s" (cls31 c.Config.out_base) (cnt_cls c.Config.out_count));
     if dest = Isa.Out_pins && bit_count = 1
     then (if lcu && en_on 2 then add "out.pins1.coded" else add "out.pins1.raw")
     else ();
     (* Autopull: the refill or threshold pull of this OUT (pgsim counts "autopull"). *)
     if fx "autopull" then add ("cfg.autopull." ^ thresh_cls c.Config.pull_thresh)
   | Isa.Push { if_full; block; _ } ->
     add "op.push";
     add (Printf.sprintf "push.iffull%d.block%d" (b01 if_full) (b01 block));
     (* PUSH writes the RX FIFO: capacity 0 when FJOIN_TX joins the TX FIFO into it *)
     if c.Config.fjoin_tx then add "fifo.cap0.rx.push"
   | Isa.Pull { if_empty; block; _ } ->
     add "op.pull";
     add (Printf.sprintf "pull.ifempty%d.block%d" (b01 if_empty) (b01 block));
     (* PULL reads the TX FIFO: capacity 0 when FJOIN_RX joins the RX FIFO into it *)
     if c.Config.fjoin_rx then add "fifo.cap0.tx.pull"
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
     if completed && (match dest with Isa.Mov_pins -> true | _ -> false)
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
      | d ->
        add (Printf.sprintf "set.%s.%s" (List.assoc d set_names) (cls31 data));
        (match d with
         | Isa.Set_pins | Isa.Set_pindirs ->
           add
             (Printf.sprintf "cfg.setrange.base%s.count%s" (cls31 c.Config.set_base)
                (set_cnt_cls c.Config.set_count))
         | _ -> ())));
  (* Sticky OUT (engine.md R2 and OUT_STICKY): a completed pin write, of any kind. *)
  (match a.Pgsim.at_ins with
   | Isa.Out { dest = Out_pins | Out_pindirs; _ } | Isa.Set { dest = Set_pins | Set_pindirs; _ } ->
     if completed then add (if c.Config.out_sticky then "cfg.sticky.on" else "cfg.sticky.off")
   | _ -> ());
  (* Wrap: the PC advance of a completed IMEM instruction without a jump (engine.md R3). *)
  if a.Pgsim.at_src = Pgsim.Imem && completed && not a.Pgsim.at_jump
  then add (if a.Pgsim.at_pc = c.Config.wrap_top then "cfg.wrap.taken" else "cfg.wrap.not_taken");
  (* The LCU bins count only the shipped build: LCU on, cuts 1 and 2 (lcu.md 9). Each field bin
     needs its enable and the event it shows (see the header). *)
  if shipped
  then (
    let coded = any_of a coded_names in
    List.iteri (fun k n -> if fx (tx_code_ev k) then add n) lcu_tx_names;
    if en_on 3
    then List.iteri (fun k n -> if fx (rx_code_ev k) then add n) lcu_rx_names;
    let stuff_ev = any_of a stuff_names in
    let stuff_n = fld lc 5 3 in
    if en_on 1 && coded && stuff_n = 0 then add "lcu.stuff.off";
    if en_on 1 && stuff_ev
    then (
      add
        (match stuff_n with
         | 5 -> "lcu.stuff.n5"
         | 6 -> "lcu.stuff.n6"
         | _ -> "lcu.stuff.other");
      add (Printf.sprintf "lcu.stuff_same.%d" (fld lc 8 1)));
    let crc_ev = fx "crc_step" in
    if en_on 0 && crc_ev
    then (
      add (if fld lc 12 1 = 0 then "lcu.crc_dir.tx" else "lcu.crc_dir.rx");
      add (Printf.sprintf "lcu.crc_reflect.%d" (fld lc 18 1));
      add (Printf.sprintf "lcu.crc_width.%s" (cls_bits (fld lc 13 5 + 1)));
      add (Printf.sprintf "lcu.poly.%s" (poly_cls a.Pgsim.at_poly));
      add (Printf.sprintf "lcu.init_ones.%d" (fld lc 19 1)));
    if en_on 3 && any_of a rx_names
    then (
      let raw = fld a.Pgsim.at_rxcfg 8 16 in
      add
        (if raw <= 96 then "lcu.period.short" else if raw <= 640 then "lcu.period.mid" else "lcu.period.long");
      add (Printf.sprintf "lcu.rx_pin.%s" (cls31 (fld a.Pgsim.at_rxcfg 0 5)));
      add (Printf.sprintf "lcu.se0_en.%d" (fld lc 11 1)));
    if en_on 3 && fx "idle_rise" then add (Printf.sprintf "lcu.idle_bits.%s" (idle_cls (fld lc 21 3))));
  !acc
;;

(* ------------------------------------------------------------------------------------ *)
(* The collector. Attempts are kept as distinct records (the configuration and the word), and
   classified once at report time. Stall resolution is tracked as attempts arrive, per SM. *)

let seen : (Pgsim.attempt, unit) Hashtbl.t = Hashtbl.create 8192

(* A stalled attempt waiting for its word to complete: SM, word, source, and its stall bin. *)
let pending : (int, int * Pgsim.src * string) Hashtbl.t = Hashtbl.create 8

(* Gated bins that were resolved: a stall bin, or a WAIT or IRQ-wait bin of a completion that
   followed a stall of the same word. *)
let resolved : (string, unit) Hashtbl.t = Hashtbl.create 256

(* A pending stall is cleared only by its own word completing on the SM, or by a new stall on
   the SM. Other instructions on the SM (a poll that is not the same word, the OUTs that make a
   TX run due) do not clear it, so "stalled, then released" holds across them. *)
let observe (a : Pgsim.attempt) =
  Hashtbl.replace seen { a with Pgsim.at_sm = 0 } ();
  (match Hashtbl.find_opt pending a.Pgsim.at_sm with
   | Some (w, src, skey) when w = a.Pgsim.at_word && src = a.Pgsim.at_src && a.Pgsim.at_stall = None ->
     Hashtbl.replace resolved skey ();
     List.iter (fun k -> if gated k then Hashtbl.replace resolved k ()) (keys a);
     Hashtbl.remove pending a.Pgsim.at_sm
   | _ -> ());
  match a.Pgsim.at_stall with
  | Some r ->
    Hashtbl.replace pending a.Pgsim.at_sm
      ( a.Pgsim.at_word
      , a.Pgsim.at_src
      , Printf.sprintf "stall.%s.%s" (Pgsim.stall_name r) (src_name a.Pgsim.at_src) )
  | None -> ()
;;

(* Turn collection on for the duration of [f], then off. Nesting is not needed. *)
let collecting f =
  Pgsim.attempt_observer := Some observe;
  Fun.protect ~finally:(fun () -> Pgsim.attempt_observer := None) f
;;

(* Call before each case: a stall does not resolve across cases. *)
let new_case () =
  Hashtbl.reset pending;
  Pgsim.reset_attempt_marks ()
;;

let reset () =
  Hashtbl.reset seen;
  Hashtbl.reset pending;
  Hashtbl.reset resolved
;;

let hit_table () : (string, int) Hashtbl.t =
  let t = Hashtbl.create 1024 in
  let bump k = Hashtbl.replace t k (1 + Option.value ~default:0 (Hashtbl.find_opt t k)) in
  Hashtbl.iter (fun a () -> List.iter (fun k -> if not (gated k) then bump k) (keys a)) seen;
  Hashtbl.iter (fun k () -> bump k) resolved;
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

(* WAIVED: none. Every required bin is hit, or listed as infeasible with its contract reason. The
   gate fails on any waived entry (test_coverage.ml), so a waiver cannot be added silently. *)
let waived : (string * string * string) list = []
;;
