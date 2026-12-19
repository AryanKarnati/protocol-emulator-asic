(* pgsim: cycle-accurate golden model of one RP2040-style PIO block (4 state machines),
   base ISA only (block 1 scope). One call to [step] is one system clock cycle.

   Sources: RP2040 datasheet section 3 ("PIO", rev as downloaded to ~/.cache/polyglot).
   Section numbers are cited next to every rule that is not obvious. Where the datasheet
   is silent or ambiguous, the choice is marked AMBIGUITY and listed in sw/pgsim/README.md.

   The LCU (block 5, lcu.md) is modelled when the block is created with ~lcu:true; without it
   its words (in lcu, mov ..., crc, set lcu) are illegal. Not modelled: the host link,
   IO direction and output-only pad rules (DESIGN.md 5), INLINE_OUT_EN / OUT_EN_SEL, EXT
   and PAGE, the pad-level FSTAT/FDEBUG pin-direction details. *)

module Isa = Polyglot_isa.Isa

let m32 = 0xFFFF_FFFF
let mask n = (1 lsl n) - 1
let bit v i = (v lsr i) land 1

let rotl32 x r =
  let r = r land 31 in
  ((x lsl r) lor (x lsr (32 - r))) land m32
;;

let rotr32 x r = rotl32 x ((32 - r) land 31)

let reverse32 x =
  let r = ref 0 in
  for i = 0 to 31 do
    if bit x i = 1 then r := !r lor (1 lsl (31 - i))
  done;
  !r
;;

(* Pins [base .. base+count-1] (mod 32), as a 32-bit mask. *)
let group_mask base count = rotl32 (mask count) base

(* Value bit i goes to pin base+i (mod 32). Only the low [count] bits of [v] are used. *)
let place base count v = rotl32 (v land mask count) base

(* ------------------------------------------------------------------------------------ *)
(* Configuration, in the RP2040 register layout (datasheet 3.7; SMx_CLKDIV, EXECCTRL,
   SHIFTCTRL, PINCTRL). The values here are the numbers a capture script writes. *)

module Config = struct
  type t =
    { clkdiv_int : int (* 0 means 65536 (datasheet 3.7, SMx_CLKDIV) *)
    ; clkdiv_frac : int
    ; side_en : bool (* EXECCTRL.SIDE_EN, datasheet 3.5.1 *)
    ; side_pindir : bool (* EXECCTRL.SIDE_PINDIR *)
    ; jmp_pin : int (* EXECCTRL.JMP_PIN *)
    ; out_sticky : bool (* EXECCTRL.OUT_STICKY *)
    ; wrap_top : int
    ; wrap_bottom : int
    ; status_rx : bool (* EXECCTRL.STATUS_SEL: true = RXLEVEL, false = TXLEVEL *)
    ; status_n : int
    ; fjoin_rx : bool (* SHIFTCTRL.FJOIN_RX, datasheet 3.5.3 *)
    ; fjoin_tx : bool
    ; pull_thresh : int (* 1..32; register value 0 means 32 *)
    ; push_thresh : int
    ; out_right : bool (* SHIFTCTRL.OUT_SHIFTDIR, 1 = right *)
    ; in_right : bool
    ; autopull : bool
    ; autopush : bool
    ; sideset_count : int (* PINCTRL.SIDESET_COUNT, includes the enable bit *)
    ; set_count : int
    ; out_count : int
    ; in_base : int
    ; sideset_base : int
    ; set_base : int
    ; out_base : int
    }

  let field v hi lo = (v lsr lo) land mask (hi - lo + 1)

  let of_registers ~clkdiv ~execctrl ~shiftctrl ~pinctrl =
    let thresh v = match v with 0 -> 32 | n -> n in
    { clkdiv_int = field clkdiv 31 16
    ; clkdiv_frac = field clkdiv 15 8
    ; side_en = field execctrl 30 30 = 1
    ; side_pindir = field execctrl 29 29 = 1
    ; jmp_pin = field execctrl 28 24
    ; out_sticky = field execctrl 17 17 = 1
    ; wrap_top = field execctrl 16 12
    ; wrap_bottom = field execctrl 11 7
    ; status_rx = field execctrl 4 4 = 1
    ; status_n = field execctrl 3 0
    ; fjoin_rx = field shiftctrl 31 31 = 1
    ; fjoin_tx = field shiftctrl 30 30 = 1
    ; pull_thresh = thresh (field shiftctrl 29 25)
    ; push_thresh = thresh (field shiftctrl 24 20)
    ; out_right = field shiftctrl 19 19 = 1
    ; in_right = field shiftctrl 18 18 = 1
    ; autopull = field shiftctrl 17 17 = 1
    ; autopush = field shiftctrl 16 16 = 1
    ; sideset_count = field pinctrl 31 29
    ; set_count = field pinctrl 28 26
    ; out_count = field pinctrl 25 20
    ; in_base = field pinctrl 19 15
    ; sideset_base = field pinctrl 14 10
    ; set_base = field pinctrl 9 5
    ; out_base = field pinctrl 4 0
    }
  ;;

  let put v hi lo x = v lor ((x land mask (hi - lo + 1)) lsl lo)

  let clkdiv_register c = put (put 0 31 16 c.clkdiv_int) 15 8 c.clkdiv_frac

  let execctrl_register c =
    let v = 0 in
    let v = put v 30 30 (Bool.to_int c.side_en) in
    let v = put v 29 29 (Bool.to_int c.side_pindir) in
    let v = put v 28 24 c.jmp_pin in
    let v = put v 17 17 (Bool.to_int c.out_sticky) in
    let v = put v 16 12 c.wrap_top in
    let v = put v 11 7 c.wrap_bottom in
    let v = put v 4 4 (Bool.to_int c.status_rx) in
    put v 3 0 c.status_n
  ;;

  let shiftctrl_register c =
    let t n = if n = 32 then 0 else n in
    let v = 0 in
    let v = put v 31 31 (Bool.to_int c.fjoin_rx) in
    let v = put v 30 30 (Bool.to_int c.fjoin_tx) in
    let v = put v 29 25 (t c.pull_thresh) in
    let v = put v 24 20 (t c.push_thresh) in
    let v = put v 19 19 (Bool.to_int c.out_right) in
    let v = put v 18 18 (Bool.to_int c.in_right) in
    let v = put v 17 17 (Bool.to_int c.autopull) in
    put v 16 16 (Bool.to_int c.autopush)
  ;;

  let pinctrl_register c =
    let v = 0 in
    let v = put v 31 29 c.sideset_count in
    let v = put v 28 26 c.set_count in
    let v = put v 25 20 c.out_count in
    let v = put v 19 15 c.in_base in
    let v = put v 14 10 c.sideset_base in
    let v = put v 9 5 c.set_base in
    put v 4 0 c.out_base
  ;;

  (* RP2040 reset values (datasheet 3.7): CLKDIV 0x00010000, EXECCTRL 0x0001F000,
     SHIFTCTRL 0x000C0000, PINCTRL 0x14000000. *)
  let reset =
    of_registers
      ~clkdiv:0x0001_0000
      ~execctrl:0x0001_F000
      ~shiftctrl:0x000C_0000
      ~pinctrl:0x1400_0000
  ;;
end

(* ------------------------------------------------------------------------------------ *)
(* FIFOs. 4 deep each; joining gives one FIFO 8 deep and the other 0 (datasheet 3.5.3). *)

module Fifo = struct
  type t =
    { mutable items : int list (* head first *)
    ; mutable depth : int
    }

  let create depth = { items = []; depth }
  let level f = List.length f.items
  let full f = level f >= f.depth
  let empty f = match f.items with [] -> true | _ -> false
  let push f w = f.items <- f.items @ [ w ]

  let pop f =
    match f.items with
    | [] -> None
    | h :: tl ->
      f.items <- tl;
      Some h
  ;;

  let flush f = f.items <- []
end

(* ------------------------------------------------------------------------------------ *)
(* Per-cycle pin write accumulators. Level and direction are separate (datasheet 3.5.6). *)

type pinw =
  { mutable lm : int
  ; mutable lv : int
  ; mutable dm : int
  ; mutable dv : int
  }

let pinw_create () = { lm = 0; lv = 0; dm = 0; dv = 0 }

let pinw_copy w = { lm = w.lm; lv = w.lv; dm = w.dm; dv = w.dv }

let pinw_to_tuple w = w.lm, w.lv, w.dm, w.dv

let pinw_empty w = w.lm = 0 && w.dm = 0

let add_lvl w m v =
  w.lm <- w.lm lor m;
  w.lv <- w.lv land lnot m lor (v land m)
;;

let add_dir w m v =
  w.dm <- w.dm lor m;
  w.dv <- w.dv land lnot m lor (v land m)
;;

(* ------------------------------------------------------------------------------------ *)
(* State *)

type stall =
  | No_stall
  | Stall_tx_empty (* blocking PULL, TX FIFO empty *)
  | Stall_rx_full (* blocking PUSH, or autopush, RX FIFO full *)
  | Stall_autopull (* OUT with OSR at its threshold (datasheet 3.5.4.2) *)
  | Stall_wait_gpio (* WAIT GPIO, datasheet 3.4.3 *)
  | Stall_wait_pin (* WAIT PIN *)
  | Stall_wait_irq (* WAIT IRQ, datasheet 3.4.3.2 *)
  | Stall_irq_wait (* IRQ wait: flag raised, waiting for the host to clear it, 3.4.9.2 *)
  | Stall_lcu (* IN LCU with fewer staged bits than its count (lcu.md 4.3), reason 8 *)

type latch =
  | No_latch
  | Exec_latch of int (* from OUT EXEC / MOV EXEC (datasheet 3.5.7) *)
  | Host_latch of int (* written to SMx_INSTR *)

(* The Line Coding Unit of one SM (lcu.md 4.0). Fields are grouped as the contract groups
   them. [cfg] is LCU_CFG[23:0]; [en] holds CRC_EN (bit 0), STUFF_EN (1), TXCODE_EN (2) and
   RX_EN (3). *)
type lcu =
  { mutable lcfg : int
  ; mutable en : int
  ; mutable poly : int
  ; mutable rxcfg : int
  ; mutable cut1 : bool (* cut 1 (lcu.md 9): PERIOD 12.4, 17-bit P *)
  ; mutable cut2 : bool (* cut 2 (lcu.md 9): no Manchester receiver *)
  ; mutable crc : int
  ; mutable tx_run_v : int
  ; mutable tx_run_len : int
  ; mutable tx_level : int
  ; mutable tx_half : int (* 0 = first half, 1 = second *)
  ; mutable tx_bit : int
  ; mutable tx_bit_stuff : int
  ; mutable stuff_out : bool (* the instruction in progress is a stuff-bit OUT (R5, lcu.md 4.4) *)
  ; mutable rx_prev_in : int
  ; mutable p : int (* DPLL phase, 21 bits, 1/16 cycle *)
  ; mutable sampled : int
  ; mutable rx_level : int
  ; mutable rx_run_v : int
  ; mutable rx_run_len : int
  ; mutable t_cnt : int (* Manchester: cycles since the last accepted edge, 17 bits *)
  ; mutable armed : int
  ; mutable viol : int
  ; mutable idle : int (* DPLL wraps since the last edge, saturating at 31 (lcu.md ruling 13) *)
  ; mutable stage : int
  ; mutable stage_n : int
  ; mutable err : int
  ; mutable pend_en : int (* enable bits written by a SET LCU this cycle, -1 for none *)
  ; mutable pend_clr : bool (* a SET LCU with CLR this cycle *)
  }

type sm =
  { index : int
  ; lcu_on : bool (* the [lcu] parameter (lcu.md 1) *)
  ; lc : lcu
  ; mutable cfg : Config.t
  ; mutable enabled : bool
  ; mutable pc : int
  ; mutable x : int
  ; mutable y : int
  ; mutable isr : int
  ; mutable isr_count : int
  ; mutable osr : int
  ; mutable osr_count : int
  ; mutable delay : int
  ; mutable side_done : bool (* side-set already applied to the instruction in progress *)
  ; mutable host_side_done : bool (* same, for the forced instruction in the host latch *)
  ; mutable latch : latch
  ; mutable irq_wait : int option (* flag an IMEM IRQ instruction raised and waits on *)
  ; mutable latch_irq_wait : int option (* same, for a latched EXEC or host IRQ instruction *)
  ; mutable latch_stall : stall (* stall reason of the latched EXEC or host instruction *)
  ; mutable acc : int (* clock divider accumulator, 1/256 units *)
  ; mutable tx : Fifo.t
  ; mutable rx : Fifo.t
  ; mutable txstall : bool (* FDEBUG.TXSTALL *)
  ; mutable txover : bool (* FDEBUG.TXOVER *)
  ; mutable rxunder : bool (* FDEBUG.RXUNDER *)
  ; mutable rxstall : bool (* FDEBUG.RXSTALL *)
  ; mutable illegal : bool (* FDEBUG.ILLEGAL-like sticky flag, see DESIGN.md 9.1 *)
  ; mutable stall : stall
  ; mutable sticky : pinw (* OUT_STICKY: last OUT/SET/MOV pin write *)
  ; mutable page : int (* SMn_EXT.PAGE, bit 0 (engine.md 9) *)
  ; mutable prev_page : int (* PAGE of the previous cycle (engine.md F8) *)
  ; mutable halted : bool (* DBG_CTRL.HALT level for this SM (engine.md R16) *)
  ; mutable step_flop : bool
    (* a STEP was presented in the previous cycle (engine.md R16): the tick of a halted SM *)
  }

type t =
  { sms : sm array
  ; imem : int array (* 64 words, two pages of 32 (engine.md 9) *)
  ; imem_seen : bool array (* a word written since creation: IMEM is not reset (chip.md 10) *)
  ; mutable cycle : int
  ; mutable irq : int (* 8 flags, datasheet 3.2.6 *)
  ; mutable pin_level : int (* output level register, 32 bits *)
  ; mutable pin_dir : int (* output enable register, 1 = driven by PIO *)
  ; mutable ext : int (* external pad levels, set by the caller *)
  ; mutable sync_bypass : int (* INPUT_SYNC_BYPASS (datasheet 3.5.6.3) *)
  ; mutable pads_given : bool
    (* true: [ext] is the pad value the engines see, with no override by the pin's own
       output (chip.md 9.1). false: the block 2 pad rule (engine.md R1). *)
  ; hist : int array (* hist.(k) = pad level k cycles ago *)
  ; virtual_pins : bool
    (* true (the chip): pins 24 to 31 are the LCU's virtual pins, or 0 with lcu false.
       false (an RP2040 or RP2350 PIO block): pins 24 to 31 are real GPIOs and pass through. *)
  }

(* (tx depth, rx depth). Joining one direction gives it 8 entries and the other 0
   (datasheet 3.5.3). *)
let fifo_depths (c : Config.t) =
  if c.fjoin_tx then 8, 0 else if c.fjoin_rx then 0, 8 else 4, 4
;;

let lcu_fresh ~init_ones =
  ignore init_ones;
  { lcfg = 0
  ; en = 0
  ; poly = 0
  ; rxcfg = 0
  ; cut1 = false
  ; cut2 = false
  ; crc = 0
  ; tx_run_v = 0
  ; tx_run_len = 0
  ; tx_level = 1
  ; tx_half = 0
  ; tx_bit = 0
  ; tx_bit_stuff = 0
  ; stuff_out = false
  ; rx_prev_in = 0
  ; p = 0
  ; sampled = 0
  ; rx_level = 1
  ; rx_run_v = 0
  ; rx_run_len = 0
  ; t_cnt = 0
  ; armed = 1
  ; viol = 0
  ; idle = 0
  ; stage = 0
  ; stage_n = 0
  ; err = 0
  ; pend_en = -1
  ; pend_clr = false
  }
;;

(* Coverage counters (lcu.md 4, block 5 lockstep): how often each LCU behaviour is reached in this
   model, read by the lockstep tests through [cov]. Indices follow [cov_names]. *)
let cov_names =
  [| "tx_outs_code0"; "tx_outs_code1"; "tx_outs_code2"; "tx_outs_code3"
   ; "rx_bits_code0"; "rx_bits_code1"; "rx_bits_code2"; "rx_bits_code3"
   ; "stuff_sent"; "stuff_removed"; "stuff_error"; "overrun"; "violation"; "idle_rise"; "se0_rise"
   ; "in_lcu_1_8"; "in_lcu_9_16"; "in_lcu_17_31"; "in_lcu_32"; "in_lcu_autopush"; "clr"
   ; "dbg_sel_7"; "dbg_sel_8"; "dbg_sel_9"; "dbg_sel_10"
   ; "autopush"; "autopull"; "crc_step" |]
;;

let cov = Array.make (Array.length cov_names) 0
(* Per-SM counters (block 5 chip profile): the same events, attributed to the SM whose step
   produced them. [cov_cur] is set at the top of each per-SM loop. *)
let cov_sm = Array.make_matrix 4 (Array.length cov_names) 0
let cov_cur = ref 0
let cov_incr i =
  cov.(i) <- cov.(i) + 1;
  cov_sm.(!cov_cur).(i) <- cov_sm.(!cov_cur).(i) + 1
let cov_mark = Array.make_matrix 4 (Array.length cov_names) 0
let reset_attempt_marks () =
  Array.iteri (fun i row -> Array.blit cov_sm.(i) 0 row 0 (Array.length row)) cov_mark
let cov_prev_idle = Array.make 4 0
let cov_prev_se0 = Array.make 4 0

let create ?(lcu = false) ?(virtual_pins = true) ?(lcu_cut1 = false) ?(lcu_cut2 = false) () =
  Array.fill cov_prev_idle 0 4 0;
  Array.fill cov_prev_se0 0 4 0;
  let cfg = Config.reset in
  let tx_d, rx_d = fifo_depths cfg in
  let sms =
    Array.init 4 (fun index ->
      { index
      ; lcu_on = lcu
      ; lc = { (lcu_fresh ~init_ones:false) with cut1 = lcu_cut1; cut2 = lcu_cut2 }
      ; cfg
      ; enabled = false
      ; pc = 0
      ; x = 0
      ; y = 0
      ; isr = 0
      ; isr_count = 0
      ; osr = 0
      ; osr_count = 32 (* datasheet 3.2.3.3: OSR counter resets to 32 *)
      ; delay = 0
      ; side_done = false
      ; host_side_done = false
      ; latch = No_latch
      ; irq_wait = None
      ; latch_irq_wait = None
      ; latch_stall = No_stall
      ; acc = 0
      ; tx = Fifo.create tx_d
      ; rx = Fifo.create rx_d
      ; txstall = false
      ; txover = false
      ; rxunder = false
      ; rxstall = false
      ; illegal = false
      ; stall = No_stall
      ; sticky = pinw_create ()
      ; page = 0
      ; prev_page = 0
      ; halted = false
      ; step_flop = false
      })
  in
  { sms
  ; imem = Array.make 64 0
  ; imem_seen = Array.make 64 false
  ; cycle = 0
  ; irq = 0
  ; pin_level = 0
  ; pin_dir = 0
  ; ext = 0
  ; sync_bypass = 0
  ; pads_given = false
  ; hist = Array.make 4 0
  ; virtual_pins
  }
;;

(* Pad level for this cycle: a PIO-driven pin shows its level, others show the external
   level. Writes made in cycle c show on the pad in cycle c+1 (one register stage). *)
let pad_now t =
  if t.pads_given
  then t.ext land m32
  else ((t.pin_level land t.pin_dir) lor (t.ext land lnot t.pin_dir)) land m32
;;

(* The value IN, JMP PIN, WAIT GPIO and WAIT PIN see. The pad from 1 cycle ago is bypassed
   for pins in [sync_bypass]; the others go through the 2-FF synchroniser, which adds two
   cycles (datasheet 3.5.6.1 and 3.5.6.3). *)
let synced t =
  ((t.hist.(1) land t.sync_bypass) lor (t.hist.(3) land lnot t.sync_bypass)) land m32
;;

let set_config t i cfg =
  let sm = t.sms.(i) in
  let old = sm.cfg in
  sm.cfg <- cfg;
  if old.fjoin_rx <> cfg.fjoin_rx || old.fjoin_tx <> cfg.fjoin_tx
  then (
    (* Changing FJOIN discards FIFO contents (datasheet 3.5.3). *)
    let tx_d, rx_d = fifo_depths cfg in
    sm.tx <- Fifo.create tx_d;
    sm.rx <- Fifo.create rx_d)
;;

let load_program t words =
  Array.fill t.imem 0 (Array.length t.imem) 0;
  List.iteri (fun i w -> if i < Array.length t.imem then t.imem.(i) <- w land 0xFFFF) words
;;

(* ------------------------------------------------------------------------------------ *)
(* Decoding helpers. Everything the model needs from an instruction goes through here. *)

let delay_side_of (ins : Isa.t) = Isa.delay_side ins

let side_cfg (c : Config.t) : Isa.Side.config option =
  if c.sideset_count = 0
  then None
  else Some { Isa.Side.count = c.sideset_count; enable = c.side_en }
;;

(* Side-set on the first attempt, from the delay/side-set field (datasheet 3.5.1). *)
let split_side (c : Config.t) ds : int option * int =
  match side_cfg c with
  | None -> None, ds
  | Some sc ->
    let s = Isa.Side.split sc ds in
    s.side, s.delay
;;

let irq_index sm_index index rel =
  if rel then index land 4 lor ((index + sm_index) land 3) else index
;;

(* Next PC after a non-jump instruction (datasheet 3.5.2 rule 2 and 3). *)
let wrap_next (c : Config.t) pc = if pc = c.wrap_top then c.wrap_bottom else (pc + 1) land 31

(* ------------------------------------------------------------------------------------ *)
(* Instruction bodies *)

(* Where an instruction came from. Decides PC, delay, latch and IRQ-wait handling
   (datasheet 3.2.2, 3.5.7). *)
type src =
  | Imem
  | Exec
  | Host

type outcome =
  | Stalled of stall
  | Done of
      { jump : int option
      ; delay_applies : bool
      ; exec : int option
      }

let done_ ?jump ?(delay_applies = true) ?exec () = Done { jump; delay_applies; exec }
(* The Line Coding Unit (lcu.md). Field accessors read the start-of-cycle configuration; the
   state updates of a cycle are applied in the order lcu.md 4 gives. *)

let fld v lo n = (v lsr lo) land ((1 lsl n) - 1)
let lc_tx_code lc = fld lc.lcfg 0 2
let lc_nrzi_ones lc = fld lc.lcfg 2 1
let lc_manch_inv lc = fld lc.lcfg 3 1
let lc_tx_diff lc = fld lc.lcfg 4 1
let lc_stuff_n lc = fld lc.lcfg 5 3
let lc_stuff_same lc = fld lc.lcfg 8 1
let lc_rx_code lc = fld lc.lcfg 9 2
let lc_se0_en lc = fld lc.lcfg 11 1
let lc_crc_dir lc = fld lc.lcfg 12 1
let lc_crc_width lc = fld lc.lcfg 13 5 + 1
let lc_crc_reflect lc = fld lc.lcfg 18 1
let lc_init_ones lc = fld lc.lcfg 19 1
let lc_resync lc = fld lc.lcfg 20 1
let lc_idle_bits lc = fld lc.lcfg 21 3
let lc_rx_pin lc = fld lc.rxcfg 0 5
let lc_period lc = fld lc.rxcfg 8 20

(* Enable bits: 0 CRC_EN, 1 STUFF_EN, 2 TXCODE_EN, 3 RX_EN. *)
let lc_en lc k = (lc.en lsr k) land 1

let sat7 n = if n > 7 then 7 else n
let sat17 n = if n > 0x1FFFF then 0x1FFFF else n

(* The bits of the CRC register in use (lcu.md 5). *)
let lc_window lc =
  let w = lc_crc_width lc in
  if lc_crc_reflect lc = 1 then mask w else m32 land lnot (mask (32 - w))
;;

let lc_init lc = if lc_init_ones lc = 1 then lc_window lc else 0

(* The low [n] bits of [x] in reverse order (lcu.md 4.3, left IN_SHIFTDIR). *)
let rev_low n x =
  let r = ref 0 in
  for i = 0 to n - 1 do
    r := !r lor (((x lsr i) land 1) lsl (n - 1 - i))
  done;
  !r
;;


(* One CRC step with data bit [d] (lcu.md 5). *)
let crc_step lc d =
  cov_incr 27;
  let win = lc_window lc in
  if lc_crc_reflect lc = 1
  then (
    let fb = d lxor (lc.crc land 1) in
    lc.crc <- (lc.crc lsr 1) lxor (if fb = 1 then lc.poly else 0) land win)
  else (
    let fb = d lxor ((lc.crc lsr 31) land 1) in
    lc.crc <- ((lc.crc lsl 1) land m32) lxor (if fb = 1 then lc.poly else 0) land win)
;;

(* A stuffing run after a data bit [d] (lcu.md 4.5). *)
let run_data ~same (v, len) d =
  if same = 0
  then if d = 1 then 1, sat7 (len + 1) else 0, 0
  else if len > 0 && d = v
  then v, sat7 (len + 1)
  else d, 1
;;

(* The run after a stuff bit [d] (lcu.md 4.5). *)
let run_stuff ~same d = if same = 0 then 0, 0 else d, 1

(* Stuffing is active: STUFF_EN and N > 0 (lcu.md 4.5). *)
let stuff_active lc = lc_en lc 1 = 1 && lc_stuff_n lc > 0
let tx_stuff_due lc = stuff_active lc && lc.tx_run_len >= lc_stuff_n lc

(* The stuff bit that a TX run takes (lcu.md 4.5). *)
let stuff_value lc = if lc_stuff_same lc = 1 then 1 - lc.tx_run_v else 0

(* A coded line level, written as a raw OUT writes its data (lcu.md 4.4). With TX_DIFF, the
   pin above OUT_BASE gets the complement, replacing what the OUT wrote to it. *)
let write_coded (c : Config.t) lc (bodyw : pinw) level =
  if lc.stuff_out && (lc_tx_code lc <> 2 || lc.tx_half = 1) then cov_incr 8;
  add_lvl bodyw (group_mask c.out_base c.out_count) (place c.out_base c.out_count level);
  if lc_tx_diff lc = 1
  then (
    let p = (c.out_base + 1) land 31 in
    add_lvl bodyw (1 lsl p) (if level = 0 then 1 lsl p else 0))
;;

(* R5 for a consuming OUT (datasheet 3.5.4.2): [Some outcome] if the OUT stalls, after a
   refill if one was possible. [None] if it may shift. *)
let osr_gate sm =
  let c = sm.cfg in
  if c.autopull && sm.osr_count >= c.pull_thresh
  then (
    (if Fifo.empty sm.tx
     then sm.txstall <- true
     else (
       match Fifo.pop sm.tx with
       | Some w ->
         sm.osr <- w;
         sm.osr_count <- 0
       | None -> ()));
    Some (Stalled Stall_autopull))
  else None
;;

(* The bit the next shift takes: bit 0 for a right shift, bit 31 for a left shift. *)
let osr_peek sm =
  let c = sm.cfg in
  if c.out_right then sm.osr land 1 else (sm.osr lsr 31) land 1
;;

(* Shift one bit out of the OSR, with R5's refill at the threshold, and return it. *)
let osr_take sm =
  let c = sm.cfg in
  let value = osr_peek sm in
  let osr' = if c.out_right then sm.osr lsr 1 else (sm.osr lsl 1) land m32 in
  let count' = min 32 (sm.osr_count + 1) in
  if c.autopull && count' >= c.pull_thresh && not (Fifo.empty sm.tx)
  then (
    match Fifo.pop sm.tx with
    | Some w ->
      sm.osr <- w;
      sm.osr_count <- 0
    | None -> ())
  else (
    sm.osr <- osr';
    sm.osr_count <- count');
  value
;;

(* A coded OUT PINS, 1 (lcu.md 4.4). The line, the TX run and the TX CRC follow the code in
   force; a stuff-bit OUT never stalls and never shifts the OSR (ruling 3). *)
let coded_out sm ~(bodyw : pinw) : outcome =
  let c = sm.cfg in
  let lc = sm.lc in
  let same = lc_stuff_same lc in
  let inv = lc_manch_inv lc in
  let due = tx_stuff_due lc in
  let txcrc_on = lc_en lc 0 = 1 && lc_crc_dir lc = 0 in
  let tx_run_update ~stuff b =
    if stuff_active lc
    then (
      let v, l =
        if stuff then run_stuff ~same b else run_data ~same (lc.tx_run_v, lc.tx_run_len) b
      in
      lc.tx_run_v <- v;
      lc.tx_run_len <- l)
  in
  (* NRZI: a 0 toggles with NRZI_ONES = 0 (USB), a 1 with NRZI_ONES = 1. *)
  let nrzi_level b =
    if b = lc_nrzi_ones lc then lc.tx_level <- 1 - lc.tx_level;
    lc.tx_level
  in
  match lc_tx_code lc with
  | 2 ->
    if lc.tx_half = 0
    then
      if due
      then (
        (* First half of a stuff bit. *)
        let b = stuff_value lc in
        lc.tx_bit <- b;
        lc.tx_bit_stuff <- 1;
        lc.tx_half <- 1;
        lc.stuff_out <- true;
        write_coded c lc bodyw (1 - (b lxor inv));
        done_ ())
      else (
        match osr_gate sm with
        | Some o -> o
        | None ->
          (* First half of a data bit: the bit is peeked, not shifted. *)
          let b = osr_peek sm in
          lc.tx_bit <- b;
          lc.tx_bit_stuff <- 0;
          lc.tx_half <- 1;
          lc.stuff_out <- false;
          write_coded c lc bodyw (1 - (b lxor inv));
          done_ ())
    else (
      (* Second half: the bit of the first half. *)
      let b = lc.tx_bit in
      if lc.tx_bit_stuff = 1
      then (
        lc.tx_half <- 0;
        lc.stuff_out <- true;
        write_coded c lc bodyw (b lxor inv);
        tx_run_update ~stuff:true b;
        done_ ())
      else (
        match osr_gate sm with
        | Some o -> o
        | None ->
          ignore (osr_take sm);
          lc.tx_half <- 0;
          lc.stuff_out <- false;
          write_coded c lc bodyw (b lxor inv);
          tx_run_update ~stuff:false b;
          if txcrc_on then crc_step lc b;
          done_ ()))
  | code ->
    (* NRZ (0 and 3) and NRZI (1). *)
    let stuff_out_b b =
      let level = if code = 1 then nrzi_level b else b in
      lc.stuff_out <- true;
      write_coded c lc bodyw level;
      tx_run_update ~stuff:true b;
      done_ ()
    in
    if due
    then stuff_out_b (stuff_value lc)
    else (
      match osr_gate sm with
      | Some o -> o
      | None ->
        let b = osr_take sm in
        let level = if code = 1 then nrzi_level b else b in
        lc.stuff_out <- false;
        write_coded c lc bodyw level;
        tx_run_update ~stuff:false b;
        if txcrc_on then crc_step lc b;
        done_ ())
;;

(* A raw OUT PINS, 1 that proceeds also feeds the TX CRC (lcu.md 4.4, ruling 9). *)
let raw_crc_out lc value =
  if lc_en lc 0 = 1 && lc_crc_dir lc = 0 then crc_step lc value
;;

(* Delivery of a decoded RX bit [d] (lcu.md 4.6): unstuff, then CRC, then staging. *)
let rx_deliver lc d =
  cov_incr (4 + lc_rx_code lc);
  let stuffing = stuff_active lc in
  let n = lc_stuff_n lc in
  if stuffing && lc.rx_run_len >= n
  then (
    (* A stuff bit: dropped. It must be the complement (STUFF_SAME 0) or the NOT of the run
       value (STUFF_SAME 1). *)
    let expected = if lc_stuff_same lc = 0 then 0 else 1 - lc.rx_run_v in
    cov_incr 9;
    if d <> expected then (lc.err <- 1; cov_incr 10);
    let v, l = run_stuff ~same:(lc_stuff_same lc) d in
    lc.rx_run_v <- v;
    lc.rx_run_len <- l)
  else (
    if stuffing
    then (
      let v, l = run_data ~same:(lc_stuff_same lc) (lc.rx_run_v, lc.rx_run_len) d in
      lc.rx_run_v <- v;
      lc.rx_run_len <- l);
    if lc_en lc 0 = 1 && lc_crc_dir lc = 1 then crc_step lc d;
    if lc.stage_n >= 32
    then (lc.err <- 1; cov_incr 11)
    else (
      lc.stage <- lc.stage lor (d lsl lc.stage_n);
      lc.stage_n <- lc.stage_n + 1))
;;

(* The RX chain of one cycle (lcu.md 4.6). [s] is the input level s(k) of RX_PIN. It runs
   only while RX_EN is set, but [rx_prev_in] always follows the input. *)
let rx_chain lc ~s =
  let edge = s <> lc.rx_prev_in in
  if lc_en lc 3 = 1
  then (
    (* The DPLL runs in every RX mode (lcu.md 4.6). NRZ and NRZI decode its samples;
       Manchester discards them and uses its wraps for the idle count. *)
    let per = lc_period lc in
    (* P is 21 bits, 17 under cut 1 (lcu.md 4.6, 9). *)
    let pmask = if lc.cut1 then (1 lsl 17) - 1 else (1 lsl 21) - 1 in
    let h = per lsr 1 in
    let pe, se = if lc_resync lc = 1 && edge then 0, 0 else lc.p, lc.sampled in
    let sample = se = 0 && pe >= h in
    let se = if sample then 1 else se in
    let pn = (pe + 16) land pmask in
    let wrap = pn >= per in
    let pn, se = if wrap then pn - per, 0 else pn, se in
    lc.p <- pn land pmask;
    lc.sampled <- se;
    let rc = lc_rx_code lc in
    (* Cut 2 (lcu.md 9): RX_CODE 2 decodes exactly as NRZ, so no Manchester branch. *)
    let rc = if rc = 2 && lc.cut2 then 0 else rc in
    if rc = 2
    then (
      (* Manchester: an accepted edge is a mid-bit edge. *)
      let inv = lc_manch_inv lc in
      let accepted = lc.armed = 1 || 64 * lc.t_cnt > 3 * per in
      if edge && accepted
      then (
        rx_deliver lc (s lxor inv);
        lc.t_cnt <- 1;
        lc.armed <- 0;
        lc.viol <- 0)
      else if lc.armed = 0 && 64 * lc.t_cnt >= 5 * per
      then (
        lc.viol <- 1;
        cov_incr 12;
        lc.armed <- 1)
      else lc.t_cnt <- sat17 (lc.t_cnt + 1))
    else if sample
    then (
      (* NRZ and NRZI: the sample is decoded. *)
      let r = s in
      let d =
        if rc <> 1
        then r
        else if lc_nrzi_ones lc = 0
        then Bool.to_int (r = lc.rx_level)
        else Bool.to_int (r <> lc.rx_level)
      in
      lc.rx_level <- r; (* lcu.md 4.6, ruling 16: every NRZ and NRZI sample *)
      rx_deliver lc d);
    (* Idle count (lcu.md 4.6): DPLL wraps since the last edge, saturating at 31. *)
    lc.idle <- (if edge then 0 else if wrap then min 31 (lc.idle + 1) else lc.idle));
  lc.rx_prev_in <- s
;;


(* CLR (lcu.md 4.0): resets the state the contract lists. The configuration, the enables
   and [rx_prev_in] stay. *)
let lcu_clear lc =
  cov_incr 20;
  lc.crc <- lc_init lc;
  lc.tx_run_v <- 0;
  lc.tx_run_len <- 0;
  lc.rx_run_v <- 0;
  lc.rx_run_len <- 0;
  lc.tx_level <- 1;
  lc.tx_half <- 0;
  lc.tx_bit <- 0;
  lc.tx_bit_stuff <- 0;
  lc.rx_level <- 1;
  lc.p <- 0;
  lc.sampled <- 0;
  lc.t_cnt <- 0;
  lc.armed <- 1;
  lc.viol <- 0;
  lc.idle <- 0;
  lc.stage <- 0;
  lc.stage_n <- 0;
  lc.err <- 0
;;

(* The virtual pins 24 to 28 of an LCU (lcu.md 4.7), bit j = pin 24+j, as seen at the start of
   the cycle whose input vector is [synced]. Pins 29 to 31 are 0. *)
let lcu_virtual_pins lc ~synced =
  let inp p = if p >= 24 then 0 else bit synced p in
  let rxp = lc_rx_pin lc in
  let s = inp rxp
  and s' = inp ((rxp + 1) land 31) in
  let se0 = lc_se0_en lc = 1 && s = 0 && s' = 0 in
  let bitrdy = lc.stage_n >= 1 in
  let idle =
    lc_en lc 3 = 1 && (lc.viol = 1 || lc.idle >= (lc_idle_bits lc + 1) * 2)
  in
  let stuffdue = lc_en lc 2 = 1 && tx_stuff_due lc && (lc_tx_code lc <> 2 || lc.tx_half = 0) in
  Bool.to_int se0
  lor (Bool.to_int bitrdy lsl 1)
  lor (lc.err lsl 2)
  lor (Bool.to_int idle lsl 3)
  lor (Bool.to_int stuffdue lsl 4)
;;

(* LCU_CFG as read (lcu.md 2): the configuration, the enables, and pins 24 to 27. *)
let lcu_cfg_read lc ~synced =
  (lc.lcfg land 0xFFFFFF)
  lor (lc.en lsl 24)
  lor ((lcu_virtual_pins lc ~synced land 0xF) lsl 28)
;;


(* Writes made by one instruction: body (OUT/SET/MOV) and side-set are kept apart because
   side-set wins on the same pin (datasheet 3.5.6). *)
let body sm ins ~src ~synced ~irq_snap ~(bodyw : pinw) ~(setw : int ref) ~(clrw : int ref) =
  let c = sm.cfg in
  let thr_pull = c.pull_thresh in
  let thr_push = c.push_thresh in
  match ins with
  | Isa.Illegal _ -> done_ ()
  | Isa.Jmp { cond; addr; _ } ->
    let taken =
      match (cond : Isa.jmp_cond) with
      | Always -> true
      | Not_x -> sm.x = 0
      | X_dec ->
        let r = sm.x <> 0 in
        sm.x <- (sm.x - 1) land m32;
        r
      | Not_y -> sm.y = 0
      | Y_dec ->
        let r = sm.y <> 0 in
        sm.y <- (sm.y - 1) land m32;
        r
      | X_ne_y -> sm.x <> sm.y
      | Jmp_pin -> bit synced c.jmp_pin = 1
      (* !OSRE: OSR not empty, i.e. fewer bits shifted out than the pull threshold
         (datasheet 3.4.2.2). AMBIGUITY: "empty" read as count >= threshold. *)
      | Not_osre -> sm.osr_count < thr_pull
    in
    done_ ?jump:(if taken then Some addr else None) ()
  | Isa.Wait { polarity; source; _ } ->
    let pol = Bool.to_int polarity in
    (match (source : Isa.wait_source) with
     | Wsrc_gpio n ->
       if bit synced n = pol then done_ () else Stalled Stall_wait_gpio
     | Wsrc_pin n ->
       if bit synced ((c.in_base + n) land 31) = pol then done_ () else Stalled Stall_wait_pin
     | Wsrc_irq { index; rel } ->
       let i = irq_index sm.index index rel in
       if bit irq_snap i = pol
       then (
         (* WAIT 1 IRQ clears the flag when the condition is met (datasheet 3.4.3.2). *)
         if pol = 1 then clrw := !clrw lor (1 lsl i);
         done_ ())
       else Stalled Stall_wait_irq)
  | Isa.In { source; bit_count = n; _ } ->
    (match (source : Isa.in_source) with
     | In_status -> done_ () (* not reached: is_legal is false, handled by the caller *)
     | In_lcu when sm.lc.stage_n < n -> Stalled Stall_lcu (* lcu.md 4.3: reason 8, no flag *)
     | _ ->
       let lc = sm.lc in
       let v =
         match source with
         | In_pins -> rotr32 synced c.in_base
         | In_x -> sm.x
         | In_y -> sm.y
         | In_null -> 0
         | In_isr -> sm.isr
         | In_osr -> sm.osr
         | In_lcu -> if c.in_right then lc.stage else rev_low n lc.stage
         | In_status -> assert false
       in
       let new_count = min 32 (sm.isr_count + n) in
       (* An autopush that would hit a full RX FIFO stalls before anything changes
          (datasheet 3.5.4.1). *)
       if c.autopush && new_count >= thr_push && Fifo.full sm.rx
       then (
        (* Blocking PUSH or autopush into a full RX FIFO sets RXSTALL (datasheet 3.4.6.2). *)
        sm.rxstall <- true;
        Stalled Stall_rx_full)
       else (
         let data = v land mask n in
         let isr' =
           if c.in_right
           then (sm.isr lsr n) lor (data lsl (32 - n)) land m32
           else ((sm.isr lsl n) lor data) land m32
         in
         if c.autopush && new_count >= thr_push
         then (
           if source = In_lcu then cov_incr 19;
           cov_incr 25;
           Fifo.push sm.rx isr';
           sm.isr <- 0;
           sm.isr_count <- 0)
         else (
           sm.isr <- isr';
           sm.isr_count <- new_count);
         (match source with
          | In_lcu ->
            cov_incr (if n <= 8 then 15 else if n <= 16 then 16 else if n <= 31 then 17 else 18);
            (* The n bits leave the staging register (lcu.md 4.3). *)
            lc.stage <- lc.stage lsr n;
            lc.stage_n <- lc.stage_n - n
          | _ -> ());
         done_ ()))
  | Isa.Out { dest = Out_pins; bit_count = 1; _ } when sm.lcu_on && lc_en sm.lc 2 = 1 ->
    (match coded_out sm ~bodyw with
     | Done _ as o ->
       cov_incr (lc_tx_code sm.lc);
       o
     | o -> o)
  | Isa.Out { dest; bit_count = n; _ } ->
    if c.autopull && sm.osr_count >= thr_pull
    then (
      (* Datasheet 3.5.4.2: OUT with the OSR at threshold pulls if it can, then stalls. *)
      if Fifo.empty sm.tx
      then (
        sm.txstall <- true;
        Stalled Stall_autopull)
      else (
        (match Fifo.pop sm.tx with
         | Some w ->
           sm.osr <- w;
           cov_incr 26;
           sm.osr_count <- 0
         | None -> ());
        Stalled Stall_autopull))
    else (
      let value =
        if c.out_right
        then sm.osr land mask n
        else (sm.osr lsr (32 - n)) land mask n
      in
      let osr' = if c.out_right then sm.osr lsr n else (sm.osr lsl n) land m32 in
      let count' = min 32 (sm.osr_count + n) in
      (* Commit the destination write. *)
      let exec = ref None in
      let jump = ref None in
      let delay_applies = ref true in
      (match (dest : Isa.out_dest) with
       | Out_pins -> add_lvl bodyw (group_mask c.out_base c.out_count) (place c.out_base c.out_count value)
       | Out_pindirs -> add_dir bodyw (group_mask c.out_base c.out_count) (place c.out_base c.out_count value)
       | Out_x -> sm.x <- value
       | Out_y -> sm.y <- value
       | Out_null -> ()
       | Out_pc -> jump := Some (value land 31)
       | Out_isr ->
         sm.isr <- value;
         sm.isr_count <- min 32 n
       | Out_exec ->
         exec := Some (value land 0xFFFF);
         (* Delay on the OUT itself is ignored (datasheet 3.4.5.2). *)
         delay_applies := false);
      (* Autopull refill on the same cycle as the last shift (datasheet 3.5.4.2). *)
      if c.autopull && count' >= thr_pull && not (Fifo.empty sm.tx)
      then (
        (match Fifo.pop sm.tx with
         | Some w ->
           sm.osr <- w;
           cov_incr 26;
           sm.osr_count <- 0
         | None -> ()))
      else (
        sm.osr <- osr';
        sm.osr_count <- count');
      (* A raw OUT PINS, 1 that proceeds feeds the TX CRC too (lcu.md 4.4, ruling 9). *)
      (match dest with
       | Out_pins when n = 1 && sm.lcu_on -> raw_crc_out sm.lc value
       | _ -> ());
      Done { jump = !jump; delay_applies = !delay_applies; exec = !exec })
  | Isa.Push { if_full; block; _ } ->
    if if_full && sm.isr_count < thr_push
    then done_ ()
    else if Fifo.full sm.rx
    then
      if block
      then (
        (* Blocking PUSH or autopush into a full RX FIFO sets RXSTALL (datasheet 3.4.6.2). *)
        sm.rxstall <- true;
        Stalled Stall_rx_full)
      else (
        (* Non-blocking push onto a full RX FIFO: data lost, RXSTALL set, ISR cleared
           (datasheet 3.4.6.2). AMBIGUITY: the ISR count is cleared too. *)
        sm.rxstall <- true;
        sm.isr <- 0;
        sm.isr_count <- 0;
        done_ ())
    else (
      Fifo.push sm.rx sm.isr;
      sm.isr <- 0;
      sm.isr_count <- 0;
      done_ ())
  | Isa.Pull { if_empty; block; _ } ->
    (* OSR still holds unshifted data (count below threshold). *)
    let osr_has_data = sm.osr_count < thr_pull in
    if c.autopull && sm.osr_count = 0
    then done_ () (* R4: under autopull a PULL is a no-op only when the OSR is full (count 0) *)
    else if if_empty && osr_has_data
    then done_ ()
    else if not (Fifo.empty sm.tx)
    then (
      (match Fifo.pop sm.tx with
       | Some w -> sm.osr <- w
       | None -> ());
      sm.osr_count <- 0;
      done_ ())
    else if block
    then (
      sm.txstall <- true;
      Stalled Stall_tx_empty)
    else (
      (* Non-blocking pull from an empty FIFO copies X to OSR (datasheet 3.4.7.2). *)
      sm.osr <- sm.x;
      sm.osr_count <- 0;
      done_ ())
  | Isa.Mov { dest; op; source; _ } ->
    let status_word =
      let level = if c.status_rx then Fifo.level sm.rx else Fifo.level sm.tx in
      if level < c.status_n then m32 else 0
    in
    let v0 =
      match (source : Isa.mov_source) with
      | Ms_pins -> rotr32 synced c.in_base
      | Ms_x -> sm.x
      | Ms_y -> sm.y
      | Ms_null -> 0
      | Ms_crc -> sm.lc.crc
      | Ms_status -> status_word
      | Ms_isr -> sm.isr
      | Ms_osr -> sm.osr
    in
    let v =
      match (op : Isa.mov_op) with
      | Op_none -> v0
      | Op_invert -> v0 lxor m32
      | Op_reverse -> reverse32 v0
    in
    (match (dest : Isa.mov_dest) with
     | Mov_pins -> add_lvl bodyw (group_mask c.out_base c.out_count) (place c.out_base c.out_count v); done_ ()
     | Mov_x ->
       sm.x <- v;
       done_ ()
     | Mov_y ->
       sm.y <- v;
       done_ ()
     | Mov_exec -> done_ ~delay_applies:false ~exec:(v land 0xFFFF) ()
     | Mov_pc -> done_ ~jump:(v land 31) ()
     | Mov_isr ->
       sm.isr <- v;
       sm.isr_count <- 0;
       done_ ()
     | Mov_osr ->
       sm.osr <- v;
       sm.osr_count <- 0;
       done_ ())
  | Isa.Irq { clear; wait; index; rel; _ } ->
    let i = irq_index sm.index index rel in
    (* An IMEM IRQ instruction and a latched (EXEC or host) one each have their own wait
       slot, so a forced IRQ cannot take over the wait of the stalled instruction
       (datasheet 3.2.2, 3.5.7). *)
    let slot_get () =
      match src with
      | Imem -> sm.irq_wait
      | Exec | Host -> sm.latch_irq_wait
    in
    let slot_set v =
      match src with
      | Imem -> sm.irq_wait <- v
      | Exec | Host -> sm.latch_irq_wait <- v
    in
    (match slot_get () with
     | Some w ->
       (* Already raised; stall until the flag is lowered (datasheet 3.4.9.2). *)
       if bit irq_snap w = 1
       then Stalled Stall_irq_wait
       else (
         slot_set None;
         done_ ())
     | None ->
       if clear
       then (
         clrw := !clrw lor (1 lsl i);
         done_ ())
       else (
         setw := !setw lor (1 lsl i);
         if wait
         then (
           slot_set (Some i);
           Stalled Stall_irq_wait)
         else done_ ()))
  | Isa.Set { dest; data; _ } ->
    (match (dest : Isa.set_dest) with
     | Set_pins ->
       add_lvl bodyw (group_mask c.set_base c.set_count) (place c.set_base c.set_count data);
       done_ ()
     | Set_pindirs ->
       add_dir bodyw (group_mask c.set_base c.set_count) (place c.set_base c.set_count data);
       done_ ()
     | Set_x ->
       sm.x <- data;
       done_ ()
     | Set_y ->
       sm.y <- data;
       done_ ()
     | Set_lcu ->
       (* lcu.md 4.1: the enables and CLR take effect at the end of the cycle. *)
       sm.lc.pend_en <- data land 0xF;
       if data land 0x10 <> 0 then sm.lc.pend_clr <- true;
       done_ ())
;;

(* Execute [word] for one attempt. [src] says where it came from, which decides the PC and
   latch update. [sidew] receives the side-set writes of the first attempt. *)
(* Where an instruction came from. Decides PC and latch handling (datasheet 3.2.2, 3.5.7). *)
(* What one SM tick did, for the non-OUT autopull rule (datasheet 3.5.4.2). *)
type tick_kind =
  | Idle (* no enable tick, or a forced instruction: AMBIGUITY, see README *)
  | Out_tick (* an OUT, executed or stalled *)
  | Other_tick (* any other instruction, a delay cycle, or a stall *)

(* The three LCU extension encodings (DESIGN.md 9.2). *)
let lcu_word = function
  | Isa.In { source = In_lcu; _ } | Isa.Mov { source = Ms_crc; _ } | Isa.Set { dest = Set_lcu; _ } -> true
  | _ -> false
;;

(* Functional coverage (hw/test/coverage.ml): one record per instruction attempt, with the
   configuration and LCU enables from before the cycle. [attempt_observer] is None outside
   coverage runs, so the model is the same for every other caller. *)
type attempt =
  { at_sm : int
  ; at_src : src
  ; at_word : int
  ; at_ins : Isa.t (** [Isa.Illegal] when the word does not run (reserved, or LCU with lcu off) *)
  ; at_cfg : Config.t
  ; at_lcu_on : bool
  ; at_lcfg : int
  ; at_en : int
  ; at_rxcfg : int
  ; at_cut1 : bool
  ; at_cut2 : bool
  ; at_side : int option
  ; at_delay : int
  ; at_stall : stall option (** [None]: the attempt completed *)
  ; at_jump : bool
  ; at_stuff : bool
  ; at_fx : int (** bit k set when [cov_names.(k)] moved during this attempt (coverage only) *)
  ; at_poly : int (** LCU_POLY before the attempt *)
  ; at_pc : int (** the PC before the attempt *)
  }

let attempt_observer : (attempt -> unit) option ref = ref None

(* Execute [word] once. [src] decides PC, delay and latch handling. Returns true if the
   instruction is an OUT. *)
let attempt sm ~src ~word ~synced ~irq_snap ~bodyw ~sidew ~setw ~clrw =
  let c = sm.cfg in
  let ins = Isa.decode word in
  (* The LCU extension words (in lcu, mov ..., crc, set lcu) are modelled only with the LCU (block 5).
     They run as a NOP and set ILLEGAL, as reserved words do (R12). *)
  (* With lcu = false the three LCU words stay reserved (R12). *)
  let legal = Isa.is_legal ins && (sm.lcu_on || not (lcu_word ins)) in
  if not legal then sm.illegal <- true;
  let ds = delay_side_of ins in
  let host = src = Host in
  (* R11: the IMEM instruction and the latched one (forced or EXEC) each keep their own
     side-set-done flag. [host_side_done] is the latched flag, so an EXEC completing does not
     change the flag of the IMEM instruction it came from. *)
  let latched = src <> Imem in
  let first = not (if latched then sm.host_side_done else sm.side_done) in
  let side, delay = split_side c ds in
  let ins_body = if legal then ins else Isa.Illegal word in
  (* A stuff-bit OUT counts as a non-OUT tick for R5 (lcu.md 4.4, ruling 3). *)
  sm.lc.stuff_out <- false;
  let lcfg0 = sm.lc.lcfg and en0 = sm.lc.en and rxcfg0 = sm.lc.rxcfg and poly0 = sm.lc.poly in
  let pc0 = sm.pc in
  let observing = Option.is_some !attempt_observer in
  let outcome = body sm ins_body ~src ~synced ~irq_snap ~bodyw ~setw ~clrw in
  (* Coverage only: the event counters (cov_names) that moved on this SM since its previous
     attempt, marked as seen. *)
  let fx =
    if observing
    then (
      let row = cov_sm.(sm.index) and mark = cov_mark.(sm.index) in
      let m = ref 0 in
      Array.iteri (fun i v -> if v > mark.(i) then m := !m lor (1 lsl i)) row;
      Array.blit row 0 mark 0 (Array.length row);
      !m)
    else 0
  in
  let is_out = (match ins with Isa.Out _ -> true | _ -> false) && not sm.lc.stuff_out in
  (match !attempt_observer with
   | None -> ()
   | Some f ->
     f
       { at_sm = sm.index
       ; at_src = src
       ; at_word = word
       ; at_ins = ins_body
       ; at_cfg = c
       ; at_lcu_on = sm.lcu_on
       ; at_lcfg = lcfg0
       ; at_en = en0
       ; at_rxcfg = rxcfg0
       ; at_cut1 = sm.lc.cut1
       ; at_cut2 = sm.lc.cut2
       ; at_side = side
       ; at_delay = delay
       ; at_stall = (match outcome with Stalled r -> Some r | Done _ -> None)
       ; at_jump = (match outcome with Done { jump = Some _; _ } -> true | _ -> false)
       ; at_stuff = sm.lc.stuff_out
       ; at_fx = fx
       ; at_poly = poly0
       ; at_pc = pc0
       });
  (* Side-set is applied on the first attempt, even if the instruction stalls
     (datasheet 3.2.4 note, 3.5.1). It is written after the body, so it wins on a pin. *)
  (match side with
   | Some v when first ->
     let sbits = c.sideset_count - Bool.to_int c.side_en in
     if c.side_pindir
     then add_dir sidew (group_mask c.sideset_base sbits) (place c.sideset_base sbits v)
     else add_lvl sidew (group_mask c.sideset_base sbits) (place c.sideset_base sbits v)
   | _ -> ());
  let set_flag b = if latched then sm.host_side_done <- b else sm.side_done <- b in
  (match outcome with
   | Stalled r ->
     (match src with
      | Imem -> sm.stall <- r
      | Exec | Host -> sm.latch_stall <- r);
     set_flag true
   | Done { jump; delay_applies; exec } ->
     (* A latched instruction (EXEC or host) completes by clearing only [latch_stall]. The
        IMEM reason in [stall] is never touched, so the reported reason is correct on the
        same cycle (README, "Stall reason of a latched instruction"). *)
     (match src with
      | Imem -> sm.stall <- No_stall
      | Exec | Host -> sm.latch_stall <- No_stall);
     set_flag false;
     (* OUT_STICKY (ruling, engine.md): a completed OUT, SET or MOV pin write replaces the
        sticky record even when its pin mask is empty (SET_COUNT 0, OUT_COUNT 0). The record
        is then empty, so nothing is re-asserted. Side-set writes never touch the record. The
        record is kept whether or not OUT_STICKY is set; it is only asserted while set. This is
        the one site where the record is written. *)
     (match ins_body with
      | Isa.Out { dest = Out_pins | Out_pindirs; _ }
      | Isa.Set { dest = Set_pins | Set_pindirs; _ }
      | Isa.Mov { dest = Mov_pins; _ } ->
        sm.sticky <- pinw_copy bodyw
      | _ -> ());
     (match src, jump with
      | Imem, Some a -> sm.pc <- a
      | Imem, None ->
        sm.pc <- wrap_next c sm.pc
      | (Exec | Host), Some a ->
        (* F6: a latched instruction that writes the PC abandons the IMEM instruction in
           progress: its side-set flag, IRQ wait and IMEM stall reason are cleared. *)
        sm.pc <- a;
        sm.side_done <- false;
        sm.irq_wait <- None;
        sm.stall <- No_stall
      | (Exec | Host), None -> ());
     (* A forced instruction's delay is ignored, and it leaves a pending delay alone
        (datasheet 3.5.7: "Delay cycles are ignored on instructions written to the INSTR
        register"). OUT EXEC's own delay is ignored too (3.4.5.2). *)
     if not host then sm.delay <- (if delay_applies then delay else 0);
     if src <> Imem then sm.latch_irq_wait <- None;
     (* R11: a new EXEC latch starts with its own side-set flag clear. *)
     (match exec with Some _ -> sm.host_side_done <- false | None -> ());
     sm.latch
     <- (match exec with
         | Some w -> Exec_latch w
         | None -> No_latch));
  is_out
;;

(* The IMEM address an SM fetches in the current cycle: {PAGE, PC} (engine.md 9). *)
let fetch_addr sm = (sm.page lsl 5) lor sm.pc

(* One SM for one system cycle. [tick] is its clock-divider enable. *)
let run_sm t sm ~tick ~synced ~irq_snap ~bodyw ~sidew ~setw ~clrw : tick_kind =
  let attempt = attempt sm ~synced ~irq_snap ~bodyw ~sidew ~setw ~clrw in
  match sm.latch with
  | Host_latch w ->
    (* Forced instructions run at once, ignoring the divider and the enable
       (datasheet 3.5.7). *)
    ignore (attempt ~src:Host ~word:w);
    Idle
  | _ when not (sm.enabled && tick) -> Idle
  | _ when sm.delay > 0 ->
    sm.delay <- sm.delay - 1;
    Other_tick
  | Exec_latch w -> if attempt ~src:Exec ~word:w then Out_tick else Other_tick
  | No_latch -> if attempt ~src:Imem ~word:t.imem.(fetch_addr sm) then Out_tick else Other_tick
;;

(* Datasheet 3.5.4.2, "On non-OUT cycles": after a non-OUT tick, an osr count at or above
   the threshold refills the OSR from a non-empty TX FIFO (the MOV and PULL count clears
   have already been applied by their own bodies, so the order matches the pseudocode). *)
let autopull_after_non_out sm kind =
  match kind with
  | Other_tick when sm.cfg.autopull ->
    if sm.osr_count >= sm.cfg.pull_thresh && not (Fifo.empty sm.tx)
    then (
      match Fifo.pop sm.tx with
      | Some w ->
        sm.osr <- w;
        sm.osr_count <- 0
      | None -> ())
  | _ -> ()
;;

(* Clock divider: 16.8 fixed point. One tick every divisor/256 cycles, with the fractional
   part spread by a first-order accumulator (datasheet 3.5.5; same rule as docs/gate.md). *)
let divisor (c : Config.t) =
  ((if c.clkdiv_int = 0 then 65536 else c.clkdiv_int) * 256) + c.clkdiv_frac
;;

let divider_tick sm =
  let d = divisor sm.cfg in
  let t' = sm.acc + 256 in
  if t' >= d
  then (
    sm.acc <- t' - d;
    true)
  else (
    sm.acc <- t';
    false)
;;

(* ------------------------------------------------------------------------------------ *)
(* Host operations (block 2 contract, section 5, H1 to H9). An operation presented in cycle
   k is judged against the state at the start of that cycle, and takes effect at its end,
   together with the SMs' own updates. The immediate functions further down (used between
   cycles) apply the same effects at once. *)

module Host_op = struct
  type t =
    | Tx_push of
        { sm : int
        ; data : int
        }
    | Rx_pop of { sm : int }
    | Instr_write of
        { sm : int
        ; data : int
        }
    | Sm_restart of int (* SM mask *)
    | Clkdiv_restart of int (* SM mask *)
    | Irq_clear of int (* IRQ mask, write 1 to clear *)
    | Irq_force of int (* IRQ mask *)
    | Fdebug_clear of int (* FDEBUG layout mask, write 1 to clear *)
    | Fdebug_set of int (* FDEBUG layout mask, sets flags; a set wins over a clear (H8) *)
    | Fifo_flush of int (* SM mask *)
    | Imem_write of
        { addr : int
        ; data : int
        }
    | Step of int (* SM mask: one STEP pulse, engine.md R16 *)
    | Lcu_write of
        { mask : int (* SM mask, bit n for SM n *)
        ; reg : int (* 0 LCU_CFG, 1 LCU_POLY, 2 LCU_RXCFG, 3 LCU_CRC *)
        ; data : int
        } (* lcu.md 3: one shared write port *)
end

type step_result =
  { pads : int (* pads at the start of the cycle *)
  ; rx_data : int list (* one per [Rx_pop] in the list, in order (combinational, H2) *)
  }

let host_sm t i =
  if i < 0 || i > 3 then invalid_arg (Printf.sprintf "pgsim: SM %d out of range" i);
  t.sms.(i)
;;

(* CTRL.SM_RESTART (datasheet 3.7; contract H3). PC, OSR contents, X and Y keep their
   values. *)
let restart_sm sm =
  sm.isr <- 0;
  sm.isr_count <- 0;
  sm.osr_count <- 32;
  sm.delay <- 0;
  sm.latch <- No_latch;
  sm.side_done <- false;
  sm.host_side_done <- false;
  sm.irq_wait <- None;
  sm.latch_irq_wait <- None;
  sm.latch_stall <- No_stall;
  sm.stall <- No_stall;
  sm.sticky <- pinw_create ()
;;

let restart_sms t mask = Array.iteri (fun i sm -> if bit mask i = 1 then restart_sm sm) t.sms

(* SMx_INSTR (datasheet 3.2.2, 3.5.7; contract H7 and F1, F3, F5). The word is latched and
   runs on the next cycle. Its delay is ignored, and it does not touch the side-set state or
   the pending delay of the instruction it interrupts. *)
let latch_instr sm w =
  sm.latch <- Host_latch (w land 0xFFFF);
  sm.latch_irq_wait <- None;
  sm.latch_stall <- No_stall;
  sm.host_side_done <- false
;;

(* FDEBUG flags of one SM. *)
type fdbg =
  { f_txstall : bool
  ; f_txover : bool
  ; f_rxunder : bool
  ; f_rxstall : bool
  ; f_illegal : bool
  }

let fdbg_none =
  { f_txstall = false; f_txover = false; f_rxunder = false; f_rxstall = false; f_illegal = false }
;;

let fdbg_of_sm sm =
  { f_txstall = sm.txstall
  ; f_txover = sm.txover
  ; f_rxunder = sm.rxunder
  ; f_rxstall = sm.rxstall
  ; f_illegal = sm.illegal
  }
;;

let fdbg_store sm f =
  sm.txstall <- f.f_txstall;
  sm.txover <- f.f_txover;
  sm.rxunder <- f.f_rxunder;
  sm.rxstall <- f.f_rxstall;
  sm.illegal <- f.f_illegal
;;

(* The clear mask for SM [i] in the FDEBUG layout (RP2040 3.7, with ILLEGAL at [31:28]). *)
let fdbg_clear_of_mask mask i =
  { f_txstall = bit mask (24 + i) = 1
  ; f_txover = bit mask (16 + i) = 1
  ; f_rxunder = bit mask (8 + i) = 1
  ; f_rxstall = bit mask i = 1
  ; f_illegal = bit mask (28 + i) = 1
  }
;;

(* H8: flag_next = (flag AND NOT clear) OR set. [set] holds the flags set in this cycle. *)
let fdbg_merge ~pre ~clear ~set =
  let f p c s = (p && not c) || s in
  { f_txstall = f pre.f_txstall clear.f_txstall set.f_txstall
  ; f_txover = f pre.f_txover clear.f_txover set.f_txover
  ; f_rxunder = f pre.f_rxunder clear.f_rxunder set.f_rxunder
  ; f_rxstall = f pre.f_rxstall clear.f_rxstall set.f_rxstall
  ; f_illegal = f pre.f_illegal clear.f_illegal set.f_illegal
  }
;;

(* One system clock cycle, with the host operations of this cycle. *)
let step_ex ?(host = []) t =
  let pad = pad_now t in
  t.hist.(3) <- t.hist.(2);
  t.hist.(2) <- t.hist.(1);
  t.hist.(1) <- t.hist.(0);
  t.hist.(0) <- pad;
  let synced = synced t in
  (* Virtual pins 24 to 28 of each LCU, at the start of the cycle (lcu.md 4.7). *)
  let virt = Array.map (fun sm -> if sm.lcu_on then lcu_virtual_pins sm.lc ~synced else 0) t.sms in
  Array.iteri
    (fun i v ->
      cov_cur := i;
      if v land 1 <> 0 && cov_prev_se0.(i) = 0 then cov_incr 14;
      if v land 8 <> 0 && cov_prev_idle.(i) = 0 then cov_incr 13;
      cov_prev_se0.(i) <- v land 1;
      cov_prev_idle.(i) <- (v lsr 3) land 1)
    virt;
  let irq_snap = t.irq in
  (* F7 compares the IMEM write address with the fetch address at the start of the cycle. *)
  let fetch0 = Array.map fetch_addr t.sms in
  (* FDEBUG flags: the start-of-cycle values are kept aside, and the flags are rebuilt from
     the sets of this cycle (H8). *)
  let pre_flags = Array.map fdbg_of_sm t.sms in
  Array.iter (fun sm -> fdbg_store sm fdbg_none) t.sms;
  (* Host operations, judged against the start-of-cycle state (H1, H2). Their effects are
     collected here and applied at the end of the cycle. *)
  let restart = ref 0 in
  let clk_restart = ref 0 in
  let flush = ref 0 in
  let irq_clr = ref 0 in
  let irq_frc = ref 0 in
  let fd_mask = ref 0 in
  let fd_set = ref 0 in
  let tx_in = ref [] in
  let rx_out = ref [] in
  let rx_data = ref [] in
  let instrs = ref [] in
  let imem = ref [] in
  let step_now = ref 0 in
  let lcu_w = ref None in
  let pushed = Array.make 4 false in
  let popped = Array.make 4 false in
  List.iter
    (fun (op : Host_op.t) ->
      match op with
      | Tx_push { sm; data } ->
        let s = host_sm t sm in
        if pushed.(sm) then invalid_arg "pgsim: two TX pushes to one SM in a cycle";
        pushed.(sm) <- true;
        (* H1: a full FIFO drops the word, even if the SM pops in this cycle. *)
        if Fifo.full s.tx then s.txover <- true else tx_in := (sm, data land m32) :: !tx_in
      | Rx_pop { sm } ->
        let s = host_sm t sm in
        if popped.(sm) then invalid_arg "pgsim: two RX pops from one SM in a cycle";
        popped.(sm) <- true;
        (* H2: an empty FIFO gives 0 and sets RXUNDER. *)
        (match s.rx.Fifo.items with
         | [] ->
           s.rxunder <- true;
           rx_data := 0 :: !rx_data
         | w :: _ ->
           rx_data := w :: !rx_data;
           rx_out := sm :: !rx_out)
      | Instr_write { sm; data } ->
        ignore (host_sm t sm);
        instrs := (sm, data land 0xFFFF) :: !instrs
      | Sm_restart m -> restart := !restart lor (m land 0xF)
      | Clkdiv_restart m -> clk_restart := !clk_restart lor (m land 0xF)
      | Irq_clear m -> irq_clr := !irq_clr lor (m land 0xFF)
      | Irq_force m -> irq_frc := !irq_frc lor (m land 0xFF)
      | Fdebug_clear m -> fd_mask := !fd_mask lor m
      | Fdebug_set m -> fd_set := !fd_set lor m
      | Fifo_flush m -> flush := !flush lor (m land 0xF)
      | Imem_write { addr; data } -> imem := (addr land 63, data land 0xFFFF) :: !imem
    | Lcu_write { mask; reg; data } ->
      if !lcu_w <> None then invalid_arg "pgsim: two LCU writes in one cycle";
      lcu_w := Some (mask land 0xF, reg land 3, data land m32)
    | Step m -> step_now := !step_now lor (m land 0xF))
    host;
  (* F8: a change of PAGE since the previous cycle abandons the IMEM instruction in progress. Its
     side-set flag, IRQ wait and IMEM stall reason are ignored, so a fresh attempt starts from
     clear. If no IMEM attempt follows in this cycle, they stay clear. *)
  Array.iter
    (fun sm ->
      if sm.page <> sm.prev_page
      then (
        sm.side_done <- false;
        sm.irq_wait <- None;
        sm.stall <- No_stall))
    t.sms;
  let setw = ref 0 in
  let clrw = ref 0 in
  let pin_writes = Array.init 4 (fun _ -> pinw_create ()) in
  Array.iteri
    (fun i sm ->
      cov_cur := i;
      let tick = divider_tick sm in
      (* R16: a halted SM's tick is the STEP pulse of the previous cycle; its divider tick is
         discarded, and the divider itself runs on. *)
      let tick = if sm.halted then sm.step_flop else tick in
      let bodyw = pinw_create () in
      let sidew = pinw_create () in
      (* The input vector this SM sees: pins 24 to 31 are its LCU's virtual pins, or 0 with
         lcu = false. *)
      let synced_i =
        if sm.lcu_on
        then (synced land 0xFFFFFF) lor (virt.(i) lsl 24)
        else if t.virtual_pins then synced land 0xFFFFFF
        else synced
      in
      let kind = run_sm t sm ~tick ~synced:synced_i ~irq_snap ~bodyw ~sidew ~setw ~clrw in
      (* The RX chain (lcu.md 4.6) runs after the instruction, which may have taken or
         dropped staged bits this cycle. *)
      if sm.lcu_on
      then (
        let rxp = lc_rx_pin sm.lc in
        let s = if rxp >= 24 then 0 else bit synced rxp in
        rx_chain sm.lc ~s);
      autopull_after_non_out sm kind;
      (* OUT_STICKY (datasheet 3.7): the last OUT, SET or MOV pin write is kept, forced
         writes included. It is asserted only while the SM is enabled, in the cycles that
         make no new write. *)
      let eff =
        if sm.cfg.out_sticky && sm.enabled && pinw_empty bodyw
        then pinw_copy sm.sticky
        else bodyw
      in
      let combine (dst : pinw) (src : pinw) =
        dst.lm <- dst.lm lor src.lm;
        dst.lv <- dst.lv land lnot src.lm lor (src.lv land src.lm);
        dst.dm <- dst.dm lor src.dm;
        dst.dv <- dst.dv land lnot src.dm lor (src.dv land src.dm)
      in
      let total = pinw_create () in
      combine total eff;
      combine total sidew;
      pin_writes.(i) <- total)
    t.sms;
  (* Output priority: for each pin the highest-numbered SM that writes it wins
     (datasheet 3.2.5, 3.5.6.1). Applying in ascending order gives that. *)
  Array.iter
    (fun (w : pinw) ->
      t.pin_level <- t.pin_level land lnot w.lm lor (w.lv land w.lm);
      t.pin_dir <- t.pin_dir land lnot w.dm lor (w.dv land w.dm))
    pin_writes;
  (* IRQ flags (H5): irq_next = (irq AND NOT (SM clears or host clears)) OR SM sets OR
     forced. A set always beats a clear in the same cycle (datasheet 3.2.7). WAIT and IRQ
     read the flags as they were at the start of the cycle. *)
  t.irq <- (irq_snap land lnot (!clrw lor !irq_clr)) lor !setw lor !irq_frc land 0xFF;
  (* FIFOs (H1, H2, H6): an SM pop happens before the host push joins the tail. *)
  List.iter (fun sm -> ignore (Fifo.pop t.sms.(sm).rx)) !rx_out;
  List.iter (fun (sm, w) -> Fifo.push t.sms.(sm).tx w) (List.rev !tx_in);
  for i = 0 to 3 do
    if bit !flush i = 1
    then (
      Fifo.flush t.sms.(i).tx;
      Fifo.flush t.sms.(i).rx)
  done;
  (* SM_RESTART (H3) overrides what the SM did in this cycle, then an INSTR write is latched
     (H7). CLKDIV_RESTART (H4) sets the phase to 0 after this cycle's tick. *)
  restart_sms t !restart;
  (* LCU end of cycle (lcu.md 2, 4.1, 4.0): CLR, then the enables of a SET LCU, then a host
     register write, which wins over CLR for the CRC. Config and CRC writes use the
     start-of-cycle configuration for everything above, which they only follow here. *)
  Array.iteri
    (fun i sm ->
      cov_cur := i;
      if sm.lcu_on
      then (
        let lc = sm.lc in
        if lc.pend_clr then lcu_clear lc;
        if lc.pend_en >= 0 then lc.en <- lc.pend_en;
        lc.pend_clr <- false;
        lc.pend_en <- -1;
        match !lcu_w with
        | Some (mask, reg, data) when bit mask i = 1 ->
          (match reg with
           | 0 -> lc.lcfg <- data land 0xFFFFFF
           | 1 -> lc.poly <- data
           | 2 -> lc.rxcfg <- data land (if lc.cut1 then 0x00FFFF1F else 0x0FFFFF1F)
           | _ -> lc.crc <- data land lc_window lc)
        | _ -> ()))
    t.sms;
  for i = 0 to 3 do
    if bit !clk_restart i = 1 then t.sms.(i).acc <- 0
  done;
  List.iter
    (fun (addr, data) ->
      t.imem.(addr) <- data;
      t.imem_seen.(addr) <- true)
    (List.rev !imem);
  (* F7: a write to the address equal to an SM's PC abandons that SM's IMEM instruction: its
     side-set flag, IRQ wait and IMEM stall reason are cleared. The value does not matter,
     and the delay counter is untouched. This overrides the SM's own attempt of this cycle. *)
  List.iter
    (fun (addr, _) ->
      Array.iteri
        (fun i sm ->
          if fetch0.(i) = addr
          then (
            sm.side_done <- false;
            sm.irq_wait <- None;
            sm.stall <- No_stall))
        t.sms)
    !imem;
  List.iter (fun (sm, w) -> latch_instr t.sms.(sm) w) (List.rev !instrs);
  (* FDEBUG (H8): the host set and the SMs' sets both win over a clear. *)
  Array.iteri
    (fun i sm ->
      let set = fdbg_of_sm sm in
      let hs = fdbg_clear_of_mask !fd_set i in
      fdbg_store
        sm
        (fdbg_merge
           ~pre:pre_flags.(i)
           ~clear:(fdbg_clear_of_mask !fd_mask i)
           ~set:
             { f_txstall = set.f_txstall || hs.f_txstall
             ; f_txover = set.f_txover || hs.f_txover
             ; f_rxunder = set.f_rxunder || hs.f_rxunder
             ; f_rxstall = set.f_rxstall || hs.f_rxstall
             ; f_illegal = set.f_illegal || hs.f_illegal
             }))
    t.sms;
  Array.iter (fun sm -> sm.prev_page <- sm.page) t.sms;
  (* R16: a STEP presented in this cycle ticks the SM in the next one, whatever HALT is then. *)
  Array.iteri (fun i sm -> sm.step_flop <- bit !step_now i = 1) t.sms;
  t.cycle <- t.cycle + 1;
  { pads = pad; rx_data = List.rev !rx_data }
;;

(* One system clock cycle with no host operations. Returns the pad levels seen at the start
   of this cycle. *)
let step ?host t = (step_ex ?host t).pads

(* Pads at the start of the cycle, before the next step: (level, output enable). Both are
   32-bit masks. The level is the PIO output level where the pin is driven, and the external
   level elsewhere. *)
let pads t = pad_now t, t.pin_dir

(* Block-level register values (RP2040 layouts, datasheet 3.7). *)
let pins_out t = t.pin_level
let pins_oe t = t.pin_dir

(* Head of the RX FIFO of SM [i], 0 if it is empty: the combinational rxf_data (H2). *)
let rx_head t i =
  match (host_sm t i).rx.Fifo.items with
  | [] -> 0
  | w :: _ -> w
;;

let fstat t =
  let v = ref 0 in
  Array.iteri
    (fun i sm ->
      if Fifo.empty sm.tx then v := !v lor (1 lsl (24 + i));
      if Fifo.full sm.tx then v := !v lor (1 lsl (16 + i));
      if Fifo.empty sm.rx then v := !v lor (1 lsl (8 + i));
      if Fifo.full sm.rx then v := !v lor (1 lsl i))
    t.sms;
  !v
;;

let flevel t =
  let v = ref 0 in
  Array.iteri
    (fun i sm ->
      v := !v lor ((Fifo.level sm.tx land 15) lsl (8 * i));
      v := !v lor ((Fifo.level sm.rx land 15) lsl ((8 * i) + 4)))
    t.sms;
  !v
;;

(* FDEBUG, with the Polyglot ILLEGAL flag at [31:28]. *)
let fdebug t =
  let v = ref 0 in
  Array.iteri
    (fun i sm ->
      if sm.txstall then v := !v lor (1 lsl (24 + i));
      if sm.txover then v := !v lor (1 lsl (16 + i));
      if sm.rxunder then v := !v lor (1 lsl (8 + i));
      if sm.rxstall then v := !v lor (1 lsl i);
      if sm.illegal then v := !v lor (1 lsl (28 + i)))
    t.sms;
  !v
;;

(* ------------------------------------------------------------------------------------ *)
(* Immediate host operations, between cycles. Each is the effect of the matching
   [Host_op.t] in a cycle with no SM activity. *)

let write_tx t i w =
  let sm = host_sm t i in
  if Fifo.full sm.tx then sm.txover <- true else Fifo.push sm.tx (w land m32)
;;

let read_rx t i =
  let sm = host_sm t i in
  match Fifo.pop sm.rx with
  | Some w -> Some w
  | None ->
    sm.rxunder <- true;
    None
;;

let write_instr t i w = latch_instr (host_sm t i) w
let set_enabled t i b = (host_sm t i).enabled <- b
let sm_restart t mask = restart_sms t mask

let clkdiv_restart t mask =
  Array.iteri (fun i sm -> if bit mask i = 1 then sm.acc <- 0) t.sms
;;

(* Host write-1-to-clear on the IRQ register (datasheet 3.7, IRQ). *)
let clear_irq t mask = t.irq <- t.irq land lnot mask land 0xFF

(* IRQ_FORCE (datasheet 3.7). *)
let force_irq t mask = t.irq <- (t.irq lor mask) land 0xFF

let clear_fdebug t mask =
  Array.iteri
    (fun i sm ->
      fdbg_store
        sm
        (fdbg_merge ~pre:(fdbg_of_sm sm) ~clear:(fdbg_clear_of_mask mask i) ~set:fdbg_none))
    t.sms
;;

let flush_fifos t mask =
  Array.iteri
    (fun i sm ->
      if bit mask i = 1
      then (
        Fifo.flush sm.tx;
        Fifo.flush sm.rx))
    t.sms
;;

let write_imem t addr data = t.imem.(addr land 63) <- data land 0xFFFF; t.imem_seen.(addr land 63) <- true

let imem_written t addr = t.imem_seen.(addr land 63)

let unwritten_fetches t =
  List.filter_map
    (fun i ->
      let sm = t.sms.(i) in
      let a = fetch_addr sm land 63 in
      if sm.enabled && not t.imem_seen.(a) then Some (i, a) else None)
    [ 0; 1; 2; 3 ]
;;

(* SMn_EXT.PAGE (bit 0 of EXT) for SM [i]. A level: it applies to the fetch of the next step
   (engine.md 9). *)
let set_page t i v = (host_sm t i).page <- v land 1

(* DBG_CTRL.HALT (engine.md R16): the level of each SM in the mask. It applies from the next
   {!step}, and a change takes no tick of its own. *)
let set_halt t mask = Array.iteri (fun i sm -> sm.halted <- bit mask i = 1) t.sms

(* ------------------------------------------------------------------------------------ *)
(* Debug view, for the block 2 lockstep harness. *)

(* Sticky OUT_STICKY state of an SM: (level mask, level value, dir mask, dir value). *)
type sticky_view = int * int * int * int

type debug =
  { pc : int
  ; x : int
  ; y : int
  ; isr : int
  ; isr_count : int
  ; osr : int
  ; osr_count : int
  ; tx_fifo : int list (* head first *)
  ; rx_fifo : int list
  ; tx_level : int
  ; rx_level : int
  ; delay : int (* remaining delay ticks *)
  ; acc : int (* clock divider phase P, 1/256 units (R10) *)
  ; stall : stall
  ; stall_code : int (* DBG_CNT.stall_reason code, see [stall_code] *)
  ; enabled : bool
  ; illegal : bool
  ; latch : latch (* pending EXEC or host instruction *)
  ; irq_wait : int option (* IMEM IRQ instruction waiting on a flag *)
  ; latch_irq_wait : int option (* latched EXEC or host IRQ instruction waiting on a flag *)
  ; latch_stall : stall (* stall of the latched instruction; [stall] reports it when set *)
  ; exec_stalled : bool (* a host instruction is latched and its latest attempt stalled (F4) *)
  ; side_done : bool
  ; host_side_done : bool
  ; sticky : sticky_view
  ; txstall : bool
  ; txover : bool
  ; rxunder : bool
  ; rxstall : bool
  ; instr : int (* IMEM word at the fetch address (dbg_instr, engine.md 3) *)
  }

(* DBG_CNT.stall_reason, as DESIGN.md 7 now defines it: one code per stall reason, 0 for none. *)
let stall_code = function
  | No_stall -> 0
  | Stall_tx_empty -> 1
  | Stall_rx_full -> 2
  | Stall_autopull -> 3
  | Stall_wait_gpio -> 4
  | Stall_wait_pin -> 5
  | Stall_wait_irq -> 6
  | Stall_irq_wait -> 7
  | Stall_lcu -> 8
;;

let stall_name = function
  | No_stall -> "none"
  | Stall_tx_empty -> "tx_empty"
  | Stall_rx_full -> "rx_full"
  | Stall_autopull -> "autopull"
  | Stall_wait_gpio -> "wait_gpio"
  | Stall_wait_pin -> "wait_pin"
  | Stall_wait_irq -> "wait_irq"
  | Stall_irq_wait -> "irq_wait"
  | Stall_lcu -> "lcu"
;;

let debug t i =
  let sm = host_sm t i in
  (* A stalled latched instruction is the current one; otherwise the IMEM reason applies.
     Completing a latched instruction never changes the IMEM reason (see README). *)
  let effective = if sm.latch_stall <> No_stall then sm.latch_stall else sm.stall in
  { pc = sm.pc
  ; x = sm.x
  ; y = sm.y
  ; isr = sm.isr
  ; isr_count = sm.isr_count
  ; osr = sm.osr
  ; osr_count = sm.osr_count
  ; tx_fifo = sm.tx.Fifo.items
  ; rx_fifo = sm.rx.Fifo.items
  ; tx_level = Fifo.level sm.tx
  ; rx_level = Fifo.level sm.rx
  ; delay = sm.delay
  ; acc = sm.acc
  ; stall = effective
  ; stall_code = stall_code effective
  ; latch_stall = sm.latch_stall
  ; enabled = sm.enabled
  ; illegal = sm.illegal
  ; latch = sm.latch
  ; irq_wait = sm.irq_wait
  ; latch_irq_wait = sm.latch_irq_wait
  ; exec_stalled =
      (match sm.latch with
       | Host_latch _ -> sm.latch_stall <> No_stall
       | No_latch | Exec_latch _ -> false)
  ; side_done = sm.side_done
  ; host_side_done = sm.host_side_done
  ; sticky = pinw_to_tuple sm.sticky
  ; txstall = sm.txstall
  ; txover = sm.txover
  ; rxunder = sm.rxunder
  ; rxstall = sm.rxstall
  ; instr = t.imem.(fetch_addr sm)
  }
;;

(* DBG_CNT (DESIGN.md 7): ISR count [5:0], OSR count [13:8], delay [20:16], stall reason
   [27:24]. All other bits 0. *)
let dbg_cnt t i =
  let d = debug t i in
  (d.isr_count land 63)
  lor ((d.osr_count land 63) lsl 8)
  lor ((d.delay land 31) lsl 16)
  lor (d.stall_code lsl 24)
;;

(* The LCU registers as a bus read returns them (lcu.md 2), for SM [i] and register [reg]:
   0 LCU_CFG, 1 LCU_POLY, 2 LCU_RXCFG, 3 LCU_CRC. The read is at the start of the cycle the
   next {!step} runs, so the virtual pins are those of that cycle (lcu.md 4.7). 0 with
   lcu = false. *)
let lcu_reg t i reg =
  let sm = host_sm t i in
  if not sm.lcu_on
  then 0
  else (
    let lc = sm.lc in
    match reg with
    | 0 ->
      (* The input vector of the next step: the pads of two and four cycles ago (engine.md
         R1); the virtual pins do not pass the synchroniser. *)
      let synced_next = ((t.hist.(0) land t.sync_bypass) lor (t.hist.(2) land lnot t.sync_bypass)) land m32 in
      lcu_cfg_read lc ~synced:synced_next
    | 1 -> lc.poly
    | 2 -> lc.rxcfg
    | _ -> lc.crc)
;;

(* The dbg_lcu_* ports of SM [i] (lcu.md 3), at the start of the cycle: flags, stage, P, T and
   the idle count. 0 with lcu = false. *)
let lcu_dbg t i =
  let sm = host_sm t i in
  if not sm.lcu_on
  then 0, 0, 0, 0, 0
  else (
    let lc = sm.lc in
    let flags =
      lc.stage_n land 63
      lor (lc.rx_run_len lsl 6)
      lor (lc.rx_run_v lsl 9)
      lor (lc.tx_run_len lsl 10)
      lor (lc.tx_run_v lsl 13)
      lor (lc.tx_level lsl 14)
      lor (lc.tx_half lsl 15)
      lor (lc.tx_bit lsl 16)
      lor (lc.tx_bit_stuff lsl 17)
      lor (lc.rx_level lsl 18)
      lor (lc.sampled lsl 19)
      lor (lc.armed lsl 20)
      lor (lc.viol lsl 21)
      lor (lc.rx_prev_in lsl 22)
      lor (lc.err lsl 23)
    in
    flags, lc.stage, lc.p, lc.t_cnt, lc.idle)
;;

(* dbg_word for dbg_sel 7 to 10 (engine.md 3, lcu.md 3): the LCU register words. *)
let lcu_dbg_word t i sel =
  cov_cur := i;
  if sel >= 7 && sel <= 10 then cov_incr (21 + sel - 7);
  if sel >= 7 && sel <= 10 then lcu_reg t i (sel - 7) else 0
