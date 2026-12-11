(* The Line Coding Unit (docs/lcu.md, DESIGN.md section 10). One per SM, present when the
   [lcu] parameter is set. Block 5.

   The LCU holds its configuration (LCU_CFG, LCU_POLY, LCU_RXCFG and the four enable bits),
   the CRC register, the TX coder state, the RX chain (the DPLL, the NRZI level, the
   Manchester decoder, the RX stuffing run, the idle count), the staging register and the
   sticky ERR flag. The SM does the instruction side: whether a coded OUT proceeds or
   stalls, the OSR, the IN source. This module does the rest, as lcu.md section 4 says.

   Stuffing runs are (value, 3-bit length saturating at 7). The DPLL runs in every RX mode
   (lcu.md 4.6); Manchester uses its wraps only for the idle count. *)

open Hardcaml
open Signal

module I = struct
  type 'a t =
    { clk : 'a
    ; rst_n : 'a
    ; wr : 'a (* host write to this LCU register (lcu_write bit n) *)
    ; wr_reg : 'a [@bits 2]
    ; wdata : 'a [@bits 32]
    ; pins : 'a [@bits 32] (* the physical pin vector of the engine (engine.md R1) *)
    ; set_fire : 'a (* set lcu completes in this cycle *)
    ; set_imm : 'a [@bits 5]
    ; out_pins1 : 'a (* an OUT PINS, 1 is attempted in this cycle *)
    ; out_proc : 'a (* the OUT completes, a stuff OUT included *)
    ; out_base : 'a [@bits 5]
    ; out_data0 : 'a (* the bit a raw out pins, 1 would shift out (peeked if no shift) *)
    ; in_fire : 'a (* in lcu completes: the n oldest staged bits leave *)
    ; in_n : 'a [@bits 6]
    ; in_right : 'a (* IN_SHIFTDIR *)
    }
  [@@deriving hardcaml]
end

module O = struct
  type 'a t =
    { vpins : 'a [@bits 8] (* virtual pins 24 to 31 (lcu.md 4.7) *)
    ; stuff_out : 'a (* this OUT sends a stuff bit (lcu.md 4.4, never stalls) *)
    ; no_shift : 'a (* the coded OUT does not shift the OSR *)
    ; coded : 'a (* the OUT PINS, 1 is coded *)
    ; level : 'a (* the line level of a coded OUT *)
    ; dm : 'a [@bits 32] (* TX_DIFF: the pin OUT_BASE+1 mask, 0 unless coded *)
    ; in_val : 'a [@bits 32] (* the source word of in lcu (lcu.md 4.3) *)
    ; in_short : 'a (* staging count below n: the IN stalls with reason 8 *)
    ; crc : 'a [@bits 32]
    ; cfg_rd : 'a [@bits 32] (* LCU_CFG as read (lcu.md 2) *)
    ; poly_rd : 'a [@bits 32]
    ; rxcfg_rd : 'a [@bits 32]
    ; dbg_flags : 'a [@bits 32] (* lcu.md 3 *)
    ; dbg_stage : 'a [@bits 32]
    ; dbg_p : 'a [@bits 21]
    ; dbg_t : 'a [@bits 17]
    ; dbg_i : 'a [@bits 5]
    }
  [@@deriving hardcaml]
end

let c6 k = of_int ~width:6 k
let bitof x n = select x n n
let zero32 = zero 32

(* Bit j set iff j < n6, for n6 in 0 to 32. *)
let thermo32 n6 = concat_msb (List.rev (List.init 32 (fun j -> c6 j <: n6)))

(* One-hot of a 5-bit index. *)
let onehot32 idx5 = concat_msb (List.rev (List.init 32 (fun j -> idx5 ==: of_int ~width:5 j)))

(* Rotate right by a constant s (1 to 16). *)
let rotr_const x s = concat_msb [ select x (s - 1) 0; select x 31 s ]

(* Rotate right by the 5-bit amount [a5], as one barrel: five stages of 32 mux2. *)
let rotr32 x a5 =
  List.fold_left
    (fun acc k -> mux2 (bitof a5 k) (rotr_const acc (1 lsl k)) acc)
    x
    [ 0; 1; 2; 3; 4 ]

let sat_inc x = mux2 (x ==: ones (width x)) x (x +:one (width x))

(* A data bit on a stuffing run (lcu.md 4.5). The new value is always d. The length: for
   STUFF_SAME 0 it counts 1s (a 0 empties it); for STUFF_SAME 1 it counts equal bits. *)
let run_data ~same len v d =
  let sat = mux2 (len ==: of_int ~width:3 7) len (len +:one 3) in
  let cont = (len <>: zero 3) &: (d ==: v) in
  (* STUFF_SAME 0: a 1 extends the run and a 0 empties it. STUFF_SAME 1: equal bits extend. *)
  let len0 = mux2 d sat (zero 3) in
  let len1 = mux2 cont sat (one 3) in
  mux2 same len1 len0, d
;;

(* A stuff bit on a run: empty for STUFF_SAME 0, (s, 1) for STUFF_SAME 1. *)
let run_stuff ~same s = mux2 same (one 3) (zero 3), mux2 same s gnd

(* [period_bits] (default 20): the width of the PERIOD field of LCU_RXCFG, in 1/16 cycle units
   (bits 8 to 8+period_bits-1). 16 is the fallback cut of lcu.md 9: 12.4 fixed point. P is
   period_bits+1 bits. [manch_rx] (default true): false removes the Manchester receiver (the
   cut of lcu.md 9): RX_CODE 2 then decodes as NRZ, viol and armed are constant, and T is 0. *)
let create ?(period_bits = 20) ?(manch_rx = true) (i : _ I.t) =
  let pw1 = period_bits + 1 in
  let mkr ~reset_to =
    Reg_spec.override (Reg_spec.create () ~clock:i.clk) ~reset:i.rst_n ~reset_edge:Edge.Falling ~reset_to
  in
  let wr_reg k = i.wr &: (i.wr_reg ==: of_int ~width:2 k) in
  (* CLR (lcu.md 4.1): set lcu with imm5[4]. *)
  let clr = (i.set_fire &: bitof i.set_imm 4) -- "clr" in
  (* Configuration. LCU_CFG is host-written in [23:0]; the enable bits only by set lcu. *)
  let cfg_q = reg (mkr ~reset_to:(zero 24)) ~enable:(wr_reg 0) (select i.wdata 23 0) -- "cfg_q" in
  let en_q = reg (mkr ~reset_to:(zero 4)) ~enable:i.set_fire (select i.set_imm 3 0) -- "en_q" in
  let poly_q = reg (mkr ~reset_to:zero32) ~enable:(wr_reg 1) i.wdata -- "poly_q" in
  let rxcfg_q =
    reg (mkr ~reset_to:zero32) ~enable:(wr_reg 2) (i.wdata &: of_int ~width:32 (0x1F lor (((1 lsl period_bits) - 1) lsl 8)))
    -- "rxcfg_q"
  in
  let txc = select cfg_q 1 0 in
  let nrzi_ones = bitof cfg_q 2 in
  let manch_inv = bitof cfg_q 3 in
  let tx_diff = bitof cfg_q 4 in
  let stuff_n = select cfg_q 7 5 in
  let stuff_same = bitof cfg_q 8 in
  let rxc = select cfg_q 10 9 in
  let se0_en = bitof cfg_q 11 in
  let crc_dir = bitof cfg_q 12 in
  let crc_w6 = uresize (select cfg_q 17 13) 6 +:one 6 in
  let crc_refl = bitof cfg_q 18 in
  let init_ones = bitof cfg_q 19 in
  let rx_resync = bitof cfg_q 20 in
  let idle_bits = select cfg_q 23 21 in
  let crc_en = bitof en_q 0 in
  let stuff_en = bitof en_q 1 in
  let txcode_en = bitof en_q 2 in
  let rx_en = bitof en_q 3 in
  let stuff_active = (stuff_en &: (stuff_n <>: zero 3)) -- "stuff_active" in
  (* State. Each register is a wire, assigned at the end. *)
  let crc = wire 32 in
  let tx_level = wire 1 in
  let tx_len = wire 3 in
  let tx_v = wire 1 in
  let tx_second = wire 1 in
  let tx_bit = wire 1 in
  let tx_bstuff = wire 1 in
  let rx_prev = wire 1 in
  let p = wire pw1 in
  let sampled = wire 1 in
  let rx_level = wire 1 in
  let rx_len = wire 3 in
  let rx_v = wire 1 in
  let t = wire 17 in
  let armed = wire 1 in
  let viol = wire 1 in
  let idle = wire 5 in
  let stg = wire 32 in
  let cnt = wire 6 in
  let err = wire 1 in
  (* RX input (lcu.md 4.6): pins RX_PIN and RX_PIN+1; 0 for pins 24 to 31. *)
  let rx_pin = select rxcfg_q 4 0 in
  let period = select rxcfg_q (period_bits + 7) 8 in
  let pin_at idx = mux idx (List.init 32 (fun j -> if j < 24 then bitof i.pins j else gnd)) in
  let s = pin_at rx_pin -- "s" in
  let s2 = pin_at (rx_pin +:one 5) -- "s2" in
  let edge = (s ^: rx_prev) -- "edge" in
  let rx_man = if manch_rx then rxc ==: of_int ~width:2 2 else gnd in
  let rx_nrzi = rxc ==: of_int ~width:2 1 in
  let man_on = (rx_en &: rx_man) -- "man_on" in
  (* DPLL (lcu.md 4.6). Runs whenever RX_EN is set, in every RX mode. *)
  let per21 = uresize period pw1 in
  (* One 22-bit subtraction gives pn >= PERIOD (no borrow) and pn - PERIOD (lcu.md 4.6). *)
  let h21 = uresize (select period (period_bits - 1) 1) pw1 in
  let resync_edge = rx_resync &: edge in
  let pe = mux2 resync_edge (zero pw1) p in
  let se_in = mux2 resync_edge gnd sampled in
  let ge_h = pe >=: h21 in
  let sample = (rx_en &: ~:se_in &: ge_h) -- "sample" in
  let se1 = se_in |: ge_h in
  let pn = pe +: of_int ~width:pw1 16 in
  let pn_d = uresize pn (pw1 + 1) -: uresize per21 (pw1 + 1) in
  let pn_ge = ~:(bitof pn_d pw1) in
  let wrap = (rx_en &: pn_ge) -- "wrap" in
  let pn2 = mux2 pn_ge (select pn_d (pw1 - 1) 0) pn in
  let se2 = mux2 pn_ge gnd se1 in
  let p_run = pn2 in
  let sample_nrzi = (sample &: ~:rx_man) -- "sample_nrzi" in
  (* Manchester decoder (lcu.md 4.6). *)
  let per23 = uresize period 23 in
  let p3 = per23 +: sll per23 1 in
  let p5 = per23 +: sll per23 2 in
  let t64 = concat_msb [ t; zero 6 ] in
  let acc = (edge &: (armed |: (t64 >: p3))) -- "acc" in
  let vio_c = (~:acc &: ~:armed &: (t64 >=: p5)) -- "vio_c" in
  let acc_g = (man_on &: acc) -- "acc_g" in
  let t_man = mux2 acc (one 17) (mux2 vio_c t (sat_inc t)) in
  let armed_man = mux2 acc gnd (mux2 vio_c vdd armed) in
  let viol_man = mux2 acc gnd (mux2 vio_c vdd viol) in
  (* Delivered bit. NRZI: d = 1 for no transition when NRZI_ONES is 0. *)
  let xr = s ^: rx_level in
  let d_nrzi = mux2 nrzi_ones xr (~:xr) in
  let m_d = s ^: manch_inv in
  let rx_del = (sample_nrzi |: acc_g) -- "rx_del" in
  let rx_bit = mux2 rx_man m_d (mux2 rx_nrzi d_nrzi s) -- "rx_bit" in
  (* Idle count: DPLL wraps since the last edge, 5 bits (lcu.md 4.6). *)
  let idle_run = mux2 edge (zero 5) (mux2 wrap (sat_inc idle) idle) in
  let idle_lim = sll (uresize idle_bits 6 +:one 6) 1 in
  let idle_ge = (uresize idle 6 >=: idle_lim) -- "idle_ge" in
  (* Unstuff (lcu.md 4.6 step 1). *)
  let expected_rx = mux2 stuff_same (~:rx_v) gnd in
  let stuff_rx = (rx_del &: stuff_active &: (rx_len >=: stuff_n)) -- "stuff_rx" in
  let rx_err_st = (stuff_rx &: (rx_bit <>: expected_rx)) -- "rx_err_st" in
  let rx_data = (rx_del &: ~:stuff_rx) -- "rx_data" in
  let rl_d, rv_d = run_data ~same:stuff_same rx_len rx_v rx_bit in
  let rl_s, rv_s = run_stuff ~same:stuff_same rx_bit in
  let rx_len_run = mux2 stuff_rx rl_s rl_d in
  let rx_v_run = mux2 stuff_rx rv_s rv_d in
  let rx_upd = (rx_del &: stuff_active) -- "rx_upd" in
  let rx_len_next = mux2 rx_upd rx_len_run rx_len in
  let rx_v_next = mux2 rx_upd rx_v_run rx_v in
  (* Staging (lcu.md 4.3, 4.6 step 3): the n oldest bits leave, then a new bit is appended. *)
  let cnt_after = mux2 i.in_fire (cnt -: i.in_n) cnt -- "cnt_after" in
  let ovf = (rx_data &: (cnt_after ==: c6 32)) -- "ovf" in
  let app = (rx_data &: (cnt_after <: c6 32)) -- "app" in
  (* One rotate of the staging register serves both forms (lcu.md 4.3). Rotating right by n
     moves the oldest n bits to the top: the consumed word keeps the bits below 32-n, and
     rev(rotr(stg, n)) has the oldest bit reversed into bit 0 of the left form. *)
  let stg_rot = rotr32 stg (select i.in_n 4 0) in
  let stg_sh = mux2 i.in_fire (stg_rot &: ~:(reverse (thermo32 i.in_n))) stg in
  let stg_next_run =
    stg_sh |: mux2 (app &: rx_bit) (log_shift sll (one 32) (select cnt_after 4 0)) zero32
  in
  let cnt_next_run = cnt_after +: uresize app 6 in
  (* IN lcu source word (lcu.md 4.3): right shift takes the staged bits at their positions;
     left shift reverses them into the top of the n-bit field. Both come from the staging
     register alone: rev32(stg << (32-n)) puts the i-th oldest bit at n-1-i. *)
  let in_right_val = stg &: thermo32 i.in_n in
  let in_left_val = reverse (stg_rot) &: thermo32 i.in_n in
  let in_val = mux2 i.in_right in_right_val in_left_val -- "in_val" in
  let in_short = (cnt <: i.in_n) -- "in_short" in
  (* TX coder (lcu.md 4.4, 4.5). Only a coded OUT PINS, 1 changes this state. *)
  let tx_man = txc ==: of_int ~width:2 2 in
  let tx_nrzi = txc ==: of_int ~width:2 1 in
  let stuff_due_tx = (stuff_active &: (tx_len >=: stuff_n)) -- "stuff_due_tx" in
  let coded = (txcode_en &: i.out_pins1) -- "coded" in
  let stuff_cond = mux2 tx_man (mux2 tx_second tx_bstuff stuff_due_tx) stuff_due_tx in
  let stuff_out = (coded &: stuff_cond) -- "stuff_out" in
  let no_shift = (coded &: (stuff_out |: (tx_man &: ~:tx_second))) -- "no_shift" in
  let stuff_val = mux2 stuff_same (~:tx_v) gnd in
  let coded_m2 = (coded &: tx_man &: tx_second) -- "coded_m2" in
  let b = mux2 coded_m2 tx_bit (mux2 stuff_out stuff_val i.out_data0) -- "b" in
  let flip = (b ==: nrzi_ones) in
  let tx_level_new = mux2 flip (~:tx_level) tx_level -- "tx_level_new" in
  let level_man = (mux2 tx_second b (~:b)) ^: manch_inv in
  let level = mux2 tx_man level_man (mux2 tx_nrzi tx_level_new b) -- "level" in
  let coded_proc = (coded &: i.out_proc) -- "coded_proc" in
  let tx_run_en = (coded_proc &: (~:tx_man |: tx_second) &: stuff_active) -- "tx_run_en" in
  let tl_d, tv_d = run_data ~same:stuff_same tx_len tx_v b in
  let tl_s, tv_s = run_stuff ~same:stuff_same b in
  let tx_len_run = mux2 stuff_out tl_s tl_d in
  let tx_v_run = mux2 stuff_out tv_s tv_d in
  let man_first_proc = (coded_proc &: tx_man &: ~:tx_second) -- "man_first_proc" in
  (* TX_DIFF (lcu.md 4.4): OUT_BASE+1 gets the complement, whatever OUT_COUNT says. *)
  let dm = repeat (coded &: tx_diff) 32 &: onehot32 (i.out_base +:one 5) in
  (* CRC (lcu.md 5, 4.4, 4.6): one serial step per bit, from TX or RX by CRC_DIR. *)
  let tx_crc_fire =
    (i.out_pins1 &: i.out_proc &: ~:stuff_out &: ~:(coded &: tx_man &: ~:tx_second))
    -- "tx_crc_fire"
  in
  let crc_fire = (crc_en &: mux2 crc_dir rx_data tx_crc_fire) -- "crc_fire" in
  let crc_bit = mux2 crc_dir rx_bit b -- "crc_bit" in
  let th = thermo32 crc_w6 in
  let wmask = mux2 crc_refl th (reverse th) in
  let crc_init = mux2 init_ones wmask zero32 in
  let fb = crc_bit ^: mux2 crc_refl (bitof crc 0) (bitof crc 31) -- "fb" in
  let shifted = mux2 crc_refl (srl crc 1) (sll crc 1) in
  let crc_step = (shifted ^: (repeat fb 32 &: poly_q)) &: wmask -- "crc_step" in
  let crc_next =
    mux2 (wr_reg 3) (i.wdata &: wmask) (mux2 clr crc_init (mux2 crc_fire crc_step crc))
  in
  (* Virtual pins (lcu.md 4.7). *)
  let v24 = (se0_en &: ~:s &: ~:s2) -- "v24" in
  let v25 = (cnt <>: zero 6) -- "v25" in
  let v26 = err -- "v26" in
  let v27 = (rx_en &: (viol |: idle_ge)) -- "v27" in
  let v28 = (txcode_en &: stuff_due_tx &: (~:tx_man |: ~:tx_second)) -- "v28" in
  let vpins = concat_msb [ zero 3; v28; v27; v26; v25; v24 ] -- "vpins" in
  let cfg_rd = concat_msb [ v27; v26; v25; v24; en_q; cfg_q ] -- "cfg_rd" in
  (* Next state. CLR (lcu.md 4.0) overrides the RX chain and the TX coder state. *)
  let tx_level_next = mux2 clr vdd (mux2 (coded_proc &: tx_nrzi) tx_level_new tx_level) in
  let tx_len_next = mux2 clr (zero 3) (mux2 tx_run_en tx_len_run tx_len) in
  let tx_v_next = mux2 clr gnd (mux2 tx_run_en tx_v_run tx_v) in
  let tx_second_next = mux2 clr gnd (mux2 (coded_proc &: tx_man) (~:tx_second) tx_second) in
  let tx_bit_next = mux2 clr gnd (mux2 man_first_proc b tx_bit) in
  let tx_bstuff_next = mux2 clr gnd (mux2 man_first_proc stuff_out tx_bstuff) in
  let p_next = mux2 clr (zero pw1) (mux2 rx_en p_run p) in
  let sampled_next = mux2 clr gnd (mux2 rx_en se2 sampled) in
  let rx_level_next = mux2 clr vdd (mux2 sample_nrzi s rx_level) in
  let rx_len_next_c = mux2 clr (zero 3) rx_len_next in
  let rx_v_next_c = mux2 clr gnd rx_v_next in
  let t_next = if manch_rx then mux2 clr (zero 17) (mux2 man_on t_man t) else zero 17 in
  let armed_next = if manch_rx then mux2 clr vdd (mux2 man_on armed_man armed) else vdd in
  let viol_next = if manch_rx then mux2 clr gnd (mux2 man_on viol_man viol) else gnd in
  let idle_next = mux2 clr (zero 5) (mux2 rx_en idle_run idle) in
  let stg_next = mux2 clr zero32 stg_next_run in
  let cnt_next = mux2 clr (zero 6) cnt_next_run in
  let err_next = mux2 clr gnd (err |: rx_err_st |: ovf) in
  crc <== reg (mkr ~reset_to:zero32) crc_next;
  tx_level <== reg (mkr ~reset_to:vdd) tx_level_next;
  tx_len <== reg (mkr ~reset_to:(zero 3)) tx_len_next;
  tx_v <== reg (mkr ~reset_to:gnd) tx_v_next;
  tx_second <== reg (mkr ~reset_to:gnd) tx_second_next;
  tx_bit <== reg (mkr ~reset_to:gnd) tx_bit_next;
  tx_bstuff <== reg (mkr ~reset_to:gnd) tx_bstuff_next;
  rx_prev <== reg (mkr ~reset_to:gnd) s;
  p <== reg (mkr ~reset_to:(zero pw1)) p_next;
  sampled <== reg (mkr ~reset_to:gnd) sampled_next;
  rx_level <== reg (mkr ~reset_to:vdd) rx_level_next;
  rx_len <== reg (mkr ~reset_to:(zero 3)) rx_len_next_c;
  rx_v <== reg (mkr ~reset_to:gnd) rx_v_next_c;
  t <== reg (mkr ~reset_to:(zero 17)) t_next;
  armed <== reg (mkr ~reset_to:vdd) armed_next;
  viol <== reg (mkr ~reset_to:gnd) viol_next;
  idle <== reg (mkr ~reset_to:(zero 5)) idle_next;
  stg <== reg (mkr ~reset_to:zero32) stg_next;
  cnt <== reg (mkr ~reset_to:(zero 6)) cnt_next;
  err <== reg (mkr ~reset_to:gnd) err_next;
  (* lcu.md 3: the state for the lockstep, with the layout given there. *)
  let flags =
    concat_msb
      [ zero 8
      ; err
      ; rx_prev
      ; viol
      ; armed
      ; sampled
      ; rx_level
      ; tx_bstuff
      ; tx_bit
      ; tx_second
      ; tx_level
      ; tx_v
      ; tx_len
      ; rx_v
      ; rx_len
      ; cnt
      ]
  in
  { O.vpins
  ; stuff_out
  ; no_shift
  ; coded
  ; level
  ; dm
  ; in_val
  ; in_short
  ; crc
  ; cfg_rd
  ; poly_rd = poly_q
  ; rxcfg_rd = rxcfg_q
  ; dbg_flags = flags
  ; dbg_stage = stg
  ; dbg_p = uresize p 21
  ; dbg_t = t
  ; dbg_i = idle
  }
;;

module Hier = Hierarchy.In_scope (I) (O)

(* The LCU as module [lcu] inside the engine's module. *)
let hierarchical ?period_bits ?manch_rx scope i =
  Hier.hierarchical ~scope ~name:"lcu" (fun _ i -> create ?period_bits ?manch_rx i) i

(* The LCU alone, as a circuit named [lcu] (gen_verilog lcu). Flat: no submodule. *)
module Circuit_io = Circuit.With_interface (I) (O)

let circuit ?period_bits ?manch_rx () =
  Circuit_io.create_exn ~name:"lcu" (create ?period_bits ?manch_rx)
