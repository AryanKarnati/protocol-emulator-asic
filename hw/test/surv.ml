(* Block 7 survivor cases (Model-A lane, .claude/orchestrator/b7surv/requests.md).

   Directed pio_block lockstep cases written from the specs (docs/engine.md, docs/lcu.md,
   docs/isa.md, DESIGN.md 8 to 10), not from the RTL. Each group names the request ids it is for
   (the ids of the mutation run) and the spec section. They are built for the shipped chip: 3 SMs,
   64-word IMEM, LCU on, run against the cut build (cuts 1 and 2). Every case is a plain
   [Case.t], so it runs in the lockstep like any other and is written out as the same JSON.

   Style. Forced instructions (SMn_INSTR, engine.md F1) run one per cycle while the SM is
   disabled, so a case is a script: configuration events, pad levels, host pushes and pops, and
   a forced instruction a cycle. Nothing here depends on the divider. Sweeps use the three SMs
   with different pin or field values, so each (SM, value) pair is met.

   Observation. The lockstep compares every pio_block output every cycle (engine.md 7): pins,
   FIFO levels and heads, ISR/OSR/X/Y, the LCU state and the LCU register words, DBG_INSTR.
   The cases also push results into the RX FIFO and pop them, and move them to pins, so the
   effect of a wrong value reaches the host-visible FIFO and pad registers as well. *)

module Isa = Polyglot_isa.Isa

let enc = Isa.encode
let m32 = 0xFFFF_FFFF
let num_sms = 3

(* ------------------------------------------------------------------------------------ *)
(* Register words (RP2040 layout, engine.md 3). *)

let pinctrl ?(out_base = 0) ?(set_base = 0) ?(side_base = 0) ?(in_base = 0) ?(out_count = 0)
    ?(set_count = 5) ?(side_count = 0) () =
  out_base lor (set_base lsl 5) lor (side_base lsl 10) lor (in_base lsl 15) lor (out_count lsl 20)
  lor (set_count lsl 26) lor (side_count lsl 29)
;;

let execctrl ?(wrap_bottom = 0) ?(wrap_top = 31) ?(sticky = 0) ?(jmp_pin = 0) ?(side_pindir = 0)
    ?(side_en = 0) ?(status_sel = 0) ?(status_n = 0) () =
  status_n lor (status_sel lsl 4) lor (wrap_bottom lsl 7) lor (wrap_top lsl 12) lor (sticky lsl 17)
  lor (jmp_pin lsl 24) lor (side_pindir lsl 29) lor (side_en lsl 30)
;;

let shiftctrl ?(autopush = 0) ?(autopull = 0) ?(in_right = 1) ?(out_right = 1) ?(push_th = 0)
    ?(pull_th = 0) ?(fjoin_tx = 0) ?(fjoin_rx = 0) () =
  (autopush lsl 16) lor (autopull lsl 17) lor (in_right lsl 18) lor (out_right lsl 19)
  lor (push_th lsl 20) lor (pull_th lsl 25) lor (fjoin_tx lsl 30) lor (fjoin_rx lsl 31)
;;

let cfg ?(clkdiv = 0x10000) ?(ex = execctrl ()) ?(sh = shiftctrl ()) ?(pin = pinctrl ()) () : Case.sm_cfg =
  { Case.clkdiv; execctrl = ex; shiftctrl = sh; pinctrl = pin }
;;

let lcfg ?(rx_code = 0) ?(se0 = 0) ?(resync = 1) ?(stuff_n = 0) ?(stuff_same = 0) ?(crc_dir = 1)
    ?(crc_w = 8) ?(tx_code = 0) () =
  Gen.lcu_cfg_word ~tx_code ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n ~stuff_same ~rx_code ~se0
    ~crc_dir ~crc_w ~refl:0 ~init_ones:0 ~resync ~idle_bits:0
;;

(* ------------------------------------------------------------------------------------ *)
(* Instructions. *)

let set_pins d = enc (Isa.Set { delay_side = 0; dest = Set_pins; data = d })
let set_pindirs d = enc (Isa.Set { delay_side = 0; dest = Set_pindirs; data = d })
let set_x d = enc (Isa.Set { delay_side = 0; dest = Set_x; data = d })
let set_y d = enc (Isa.Set { delay_side = 0; dest = Set_y; data = d })
let set_lcu d = enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = d })
let mov ?(op = Isa.Op_none) dest source = enc (Isa.Mov { delay_side = 0; dest; op; source })
let nop = mov Isa.Mov_y Isa.Ms_y
let pull_b = enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
let pull_nb = enc (Isa.Pull { delay_side = 0; if_empty = false; block = false })
let push_b = enc (Isa.Push { delay_side = 0; if_full = false; block = true })
let push_nb = enc (Isa.Push { delay_side = 0; if_full = false; block = false })
let in_ source n = enc (Isa.In { delay_side = 0; source; bit_count = n })
let out_ dest n = enc (Isa.Out { delay_side = 0; dest; bit_count = n })
let jmp cond addr = enc (Isa.Jmp { delay_side = 0; cond; addr })

(* ------------------------------------------------------------------------------------ *)
(* A script builder: [t] is the current run cycle. *)

type b =
  { mutable t : int
  ; mutable ev : (int * Case.event) list
  }

let mk () = { t = 0; ev = [] }
let ev b e = b.ev <- (b.t, e) :: b.ev
let idle b n = b.t <- b.t + n

(* One forced instruction word to [sm], then [gap] cycles. *)
let ins ?(gap = 1) b sm w =
  ev b (Case.Instr_write (sm, w));
  b.t <- b.t + gap
;;

let push_word b sm d = ev b (Case.Tx_push (sm, d))

(* A 32-bit value into the OSR of [sm]: a host push and a blocking PULL. *)
let load_osr b sm v =
  push_word b sm v;
  ins b sm pull_b
;;

let all_sms f =
  for k = 0 to num_sms - 1 do
    f k
  done
;;

let config_all b f = all_sms (fun k -> ev b (Case.Sm_config (k, f k)))

let dropped = ref 0

let build ?(lcu = true) ?(imem = Array.make Case.imem_words 0) ?(sync = 0) ?(extra = 8) ~cfgs b : Case.t =
  let c =
    Case.normalise
      { Case.num_sms
      ; lcu
      ; imem
      ; initial = Array.init 4 (fun i -> if i < Array.length cfgs then cfgs.(i) else cfgs.(0))
      ; initial_sync = sync
      ; cycles = b.t + extra
      ; events = List.rev b.ev
      }
  in
  dropped := !dropped + (List.length b.ev - List.length c.Case.events);
  if b.t + extra > 20_000 then Printf.printf "WARNING: case truncated (%d cycles)\n" (b.t + extra);
  c
;;

let same_cfgs c = Array.make 4 c
let rot x k = ((x + (11 * k)) land 31)

(* ------------------------------------------------------------------------------------ *)
(* Group A: LCU SE0 detect (lcu.md 4.6, 4.7 row 24) and RX sample (lcu.md 4.6). *)

let pad_patterns =
  [ 0; m32; 0x5555_5555; 0xAAAA_AAAA; 0x0000_FFFF; 0xFFFF_0000; 0x3333_3333; 0xCCCC_CCCC ]
;;

(* SE0 = RX_SE0_EN AND s(k) = 0 AND s'(k) = 0 (lcu.md 4.7 row 24); s is pin RX_PIN and s' pin
   (RX_PIN + 1) mod 32 through the input path of R1, 24 to 31 reading 0. SM k uses RX_PIN
   (p + 11 k) mod 32, so p = 0 to 31 gives every SM every RX_PIN, and every adjacent pair, the
   wrap pair (31, 0) and the zero pairs (23, 24) and (24 to 31) included. Four phases take
   RX_SE0_EN and RX_EN each 0 and 1 (SE0 needs neither RX_EN nor sync). The pad patterns hold every
   level combination of every adjacent pin pair (all 0, all 1, the two alternations, and halves).
   Each pattern is read by IN PINS, 32 on the three SMs (pin 24 of the vector), then pushed to the
   RX FIFO and popped, and dbg_word (dbg_sel 7) shows LCU_CFG[31:28] every cycle, and the LCU flags
   show rx_prev_in (s) every cycle. [bypass] sets sync_bypass for every pin. *)
let se0_sweep ~p ~bypass : Case.t =
  let b = mk () in
  ev b (Case.Dbg_sel 7);
  let pin k = rot p k in
  let writes se0 =
    all_sms (fun k ->
      ev b (Case.Lcu_write (k, 0, lcfg ~se0 ~stuff_n:5 ()));
      idle b 1)
  in
  all_sms (fun k ->
    ev b (Case.Lcu_write (k, 2, (64 lsl 8) lor pin k));
    idle b 1);
  List.iter
    (fun (se0, rx_en) ->
      writes se0;
      all_sms (fun k -> ins b k (set_lcu ((rx_en lsl 3) lor 16 lor 1)));
      List.iter
        (fun pat ->
          ev b (Case.Ext_pins pat);
          idle b 4;
          all_sms (fun k -> ins b k (in_ In_pins 32));
          all_sms (fun k -> ins b k push_nb);
          all_sms (fun k ->
            ev b (Case.Rx_pop k);
            idle b 1))
        pad_patterns)
    [ 1, 1; 1, 0; 0, 1; 0, 0 ];
  build ~cfgs:(same_cfgs (cfg ())) ~sync:(if bypass then m32 else 0) b
;;

(* A known frame on each SM's RX_PIN (lcu.md 4.6): SM k receives NRZ (k = 0, 2 for even p) or NRZI
   on pin (p + 11 k) mod 32, with RX_RESYNC, PERIOD 4.0 cycles, CRC_EN, the 8-bit CRC and
   stuffing (USB rule on SM0, no stuffing on SM1, CAN rule on SM2). Frames are ones and zeros with
   runs long enough to need stuff bits. Afterwards each SM reads MOV ISR, CRC, PUSH, and IN LCU 8
   three times with a push each, so the CRC and the staged bits reach the RX FIFO, and dbg_word
   shows LCU_CRC. The frame bits differ per SM and per p. *)
let rx_stream ~p ~bypass : Case.t =
  let b = mk () in
  let pin k = rot p k in
  let code k = (p + k) land 1 in
  let stuff_n k = [| 5; 0; 4 |].(k) in
  let stuff_same k = if k = 2 then 1 else 0 in
  let frame k =
    let rng = Random.State.make [| p; k; 77 |] in
    let runs = List.init 6 (fun i -> if i land 1 = 0 then 1 else 0) in
    let head = if k = 1 then [ 1; 0; 1; 1; 0 ] else [ 1; 1; 1; 1; 1; 1; 1; 0 ] @ runs in
    head @ List.init 22 (fun _ -> Random.State.int rng 2) @ [ 1; 1; 1; 1; 1; 1; 0 ]
  in
  ev b (Case.Dbg_sel 10);
  all_sms (fun k ->
    ev b (Case.Lcu_write (k, 0, lcfg ~rx_code:(code k) ~stuff_n:(stuff_n k) ~stuff_same:(stuff_same k) ()));
    idle b 1;
    ev b (Case.Lcu_write (k, 1, 0x07 lsl 24));
    idle b 1;
    ev b (Case.Lcu_write (k, 2, (64 lsl 8) lor pin k));
    idle b 1);
  let idle_levels = Array.init num_sms (fun k -> fst (Gen.lcu_frame_encode ~code:(code k) ~nrzi_ones:0 ~manch_inv:0 ~stuff_n:(stuff_n k) ~stuff_same:(stuff_same k) (frame k))) in
  all_sms (fun k -> ev b (Case.Pin_set (pin k, idle_levels.(k))));
  idle b 12;
  all_sms (fun k -> ins b k (set_lcu (16 lor 8 lor 1 lor (if stuff_n k > 0 then 2 else 0))));
  idle b 8;
  let start = b.t in
  let longest = ref 0 in
  all_sms (fun k ->
    let _, segs =
      Gen.lcu_frame_encode ~code:(code k) ~nrzi_ones:0 ~manch_inv:0 ~stuff_n:(stuff_n k)
        ~stuff_same:(stuff_same k) (frame k)
    in
    longest := max !longest (List.length segs);
    List.iteri
      (fun i seg ->
        match seg with
        | [ lv ] -> b.ev <- (start + (4 * i), Case.Pin_set (pin k, lv)) :: b.ev
        | _ -> ())
      segs);
  b.t <- start + (4 * !longest) + 24;
  all_sms (fun k ->
    ins b k (mov Mov_isr Ms_crc);
    ins b k push_nb;
    ev b (Case.Rx_pop k);
    idle b 1);
  for _ = 1 to 3 do
    all_sms (fun k ->
      ins ~gap:2 b k (in_ In_lcu 8);
      ins b k push_nb;
      ev b (Case.Rx_pop k);
      idle b 1)
  done;
  ev b (Case.Dbg_sel 7);
  idle b 4;
  build ~cfgs:(same_cfgs (cfg ())) ~sync:(if bypass then m32 else 0) b
;;

(* LCU TX (lcu.md 4.4, 4.5, 5; requests 189 207 218 242 244 268 284, which name no source line:
   "LCU CRC, stuffing or TX select"). Coded OUT PINS, 1 over every TX_CODE (NRZ, NRZI, Manchester,
   and the unused 3), stuffing off, USB rule, CAN rule, CRC_DIR 0 and 1 (TX feed and RX feed),
   CRC width 8, 16 and 32, NRZI_ONES, MANCH_INV and TX_DIFF in rotation, one SM per configuration
   ([pass] shifts which). 24 coded OUTs from a word with long runs, then MOV ISR CRC, PUSH, pop, and
   IN LCU 4 of whatever the RX chain staged. *)
let lcu_tx ~pass : Case.t =
  let b = mk () in
  let i = ref 0 in
  List.iter
    (fun tx_code ->
      List.iter
        (fun (stuff_n, stuff_same) ->
          List.iter
            (fun crc_dir ->
              List.iter
                (fun crc_w ->
                  incr i;
                  let sm = (!i + pass) mod num_sms in
                  let nrzi_ones = (!i lsr 0) land 1 and manch_inv = (!i lsr 1) land 1 and tx_diff = (!i lsr 2) land 1 in
                  let cfgw =
                    Gen.lcu_cfg_word ~tx_code ~nrzi_ones ~manch_inv ~tx_diff ~stuff_n ~stuff_same ~rx_code:0 ~se0:0
                      ~crc_dir ~crc_w ~refl:(!i lsr 3 land 1) ~init_ones:(!i lsr 4 land 1) ~resync:0 ~idle_bits:0
                  in
                  ev b (Case.Lcu_write (sm, 0, cfgw));
                  idle b 1;
                  ev b (Case.Lcu_write (sm, 1, [| 0x07; 0x1021; 0x04C1_1DB7 |].(crc_w / 16 |> min 2) lsl (32 - crc_w)));
                  idle b 1;
                  ev b (Case.Lcu_write (sm, 3, 0x5A5A_C3C3));
                  idle b 1;
                  ins b sm (set_lcu (16 lor 7));
                  load_osr b sm (0xFF00_F0F7 lxor (!i * 0x0101));
                  for _ = 1 to 24 do
                    ins b sm (out_ Out_pins 1)
                  done;
                  ins b sm (mov Mov_isr Ms_crc);
                  ins b sm push_nb;
                  ev b (Case.Rx_pop sm);
                  idle b 1)
                [ 8; 16; 32 ])
            [ 0; 1 ])
        [ 0, 0; 5, 0; 4, 1 ])
    [ 0; 1; 2; 3 ];
  build
    ~cfgs:(Array.init 4 (fun k -> cfg ~pin:(pinctrl ~out_base:(5 * k) ~out_count:2 ()) ()))
    b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group B: the pin read path: IN pins, MOV pins source, JMP PIN, WAIT GPIO and WAIT PIN (R1,
   engine.md 6, isa.md). *)

let pin_patterns base =
  [ 0; m32; 0x5555_5555; 0xAAAA_AAAA
  ; 1 lsl (base land 31)
  ; lnot (1 lsl (base land 31)) land m32
  ; 1 lsl ((base + 7) land 31)
  ; 1 lsl ((base + 14) land 31)
  ; 1 lsl ((base + 21) land 31)
  ]
;;

(* IN_BASE 0 to 31 on each SM ((base + 7 k) mod 32): IN PINS, 32 and a counted IN PINS, and MOV X
   PINS read the 32 pad levels rotated by IN_BASE, through the input path of R1 (synchronised or
   bypassed). Nine pad patterns per base: 0, all 1, the alternations, and single-pin patterns at
   and around the SM's IN_BASE. *)
let pin_read ~bypass : Case.t =
  let b = mk () in
  for base = 0 to 31 do
    config_all b (fun k -> cfg ~pin:(pinctrl ~in_base:((base + (7 * k)) land 31) ()) ());
    idle b 1;
    List.iteri
      (fun pi pat ->
        ev b (Case.Ext_pins pat);
        idle b 4;
        all_sms (fun k -> ins b k (in_ In_pins 32));
        all_sms (fun k -> ins b k (mov Mov_x Ms_pins));
        all_sms (fun k -> ins b k (in_ In_pins (1 + ((base + (3 * k) + (5 * pi)) land 31))));
        all_sms (fun k -> ins b k (mov ~op:Isa.Op_invert Mov_y Ms_pins)))
      (pin_patterns base);
    all_sms (fun k -> ins b k push_nb);
    all_sms (fun k ->
      ev b (Case.Rx_pop k);
      idle b 1)
  done;
  build ~cfgs:(same_cfgs (cfg ())) ~sync:(if bypass then m32 else 0) b
;;

(* JMP PIN (JMP_PIN j), WAIT GPIO g and WAIT PIN n (relative to IN_BASE) for every value 0 to 31,
   SM k at (j + 5 k), (j + 11 k) and (n = j + 2 k, IN_BASE 3 j + 7 k). The pad pattern makes every
   tested pin high (then the complement: low); the forced JMP PIN is taken in the first and not in
   the second (PC), the forced WAITs use the matching polarity, so each completes when the pin is
   read right and stalls (stall reason) when it is not. *)
let jmp_wait_pins ~bypass : Case.t =
  let b = mk () in
  for j = 0 to 31 do
    let jp k = (j + (5 * k)) land 31 in
    let g k = (j + (11 * k)) land 31 in
    let ib k = ((3 * j) + (7 * k)) land 31 in
    let n k = (j + (2 * k)) land 31 in
    let rel k = (ib k + n k) land 31 in
    config_all b (fun k ->
      cfg ~ex:(execctrl ~jmp_pin:(jp k) ()) ~pin:(pinctrl ~in_base:(ib k) ()) ());
    idle b 1;
    let high = ref 0 in
    all_sms (fun k -> high := !high lor (1 lsl jp k) lor (1 lsl g k) lor (1 lsl rel k));
    List.iter
      (fun level ->
        let pat = if level then !high else lnot !high land m32 in
        ev b (Case.Ext_pins pat);
        idle b 5;
        all_sms (fun k -> ins b k (jmp Isa.Jmp_pin 7));
        all_sms (fun k -> ins b k (jmp Isa.Always 0));
        all_sms (fun k ->
          ins ~gap:2 b k (enc (Isa.Wait { delay_side = 0; polarity = level; source = Wsrc_gpio (g k) })));
        all_sms (fun k ->
          ins ~gap:2 b k (enc (Isa.Wait { delay_side = 0; polarity = level; source = Wsrc_pin (n k) })));
        all_sms (fun k -> ins b k (jmp Isa.Always 0)))
      [ true; false ]
  done;
  build ~cfgs:(same_cfgs (cfg ())) ~sync:(if bypass then m32 else 0) b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group C: pin writes: SET and OUT masks, side-set, directions, sticky (engine.md 3, R2). *)

(* SET PINS and SET PINDIRS with SET_BASE 0 to 31 (SM k at base + 11 k) and SET_COUNT 0 to 5: the
   write mask is count pins from the base, wrapping at 32 (R2). Each configuration runs
   SET PINDIRS 31, SET PINS 0x15, 0x0A, 31, SET PINDIRS 0x0A, SET PINS 0, SET PINDIRS 0. *)
let set_sweep ~counts : Case.t =
  let b = mk () in
  List.iter
    (fun cnt ->
      for base = 0 to 31 do
        config_all b (fun k -> cfg ~pin:(pinctrl ~set_base:(rot base k) ~set_count:cnt ()) ());
        idle b 1;
        List.iter
          (fun w -> all_sms (fun k -> ins b k w))
          [ set_pindirs 31; set_pins 0x15; set_pins 0x0A; set_pins 31; set_pindirs 0x0A; set_pins 0
          ; set_pindirs 0 ]
      done)
    counts;
  build ~cfgs:(same_cfgs (cfg ())) b
;;

let osr_pattern i = (0xA5C3_0F96 lxor (i * 0x0101_0101) lxor (i lsl 13)) land m32

(* OUT PINS and OUT PINDIRS with OUT_BASE 0 to 31 (SM k at base + 11 k) and OUT_COUNT in
   {0, 1, 2, 5, 8, 16, 31, 32}, with the OSR shifting right ([right] = true) or left. A 32-bit OUT
   and a 5-bit OUT of a fresh OSR word each: the pins in the mask take the shifted bits (R2). *)
let out_sweep ~right : Case.t =
  let b = mk () in
  let i = ref 0 in
  List.iter
    (fun cnt ->
      for base = 0 to 31 do
        config_all b (fun k ->
          cfg
            ~sh:(shiftctrl ~out_right:(if right then 1 else 0) ())
            ~pin:(pinctrl ~out_base:(rot base k) ~out_count:cnt ()) ());
        idle b 1;
        all_sms (fun k ->
          incr i;
          load_osr b k (osr_pattern !i);
          ins b k (out_ Out_pins 32);
          load_osr b k (osr_pattern (!i + 1));
          ins b k (out_ Out_pindirs 5);
          ins b k (out_ Out_pins 3))
      done)
    [ 0; 1; 2; 5; 8; 16; 31; 32 ];
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* Side-set (R2, R11): SIDESET_COUNT 1 to 5 (the enable bit included), SIDE_EN 0 and 1,
   SIDE_PINDIR 0 and 1, SIDESET_BASE over 9 values per SM, every side-set value of the top
   SIDESET_COUNT bits of the delay field (the delay bits 0). SIDE_PINDIR 1 writes the directions.
   With an even count, the instruction is SET PINS (data the complement of the value) on the same
   pins, so the side-set beats the SET (R2); otherwise MOV Y, Y. *)
let side_sweep ~pindir : Case.t =
  let b = mk () in
  for sc = 1 to 5 do
    List.iter
      (fun en ->
        List.iter
          (fun base ->
            config_all b (fun k ->
              cfg
                ~ex:(execctrl ~side_pindir:pindir ~side_en:en ())
                ~pin:(pinctrl ~side_base:(rot base k) ~set_base:(rot base k) ~side_count:sc ()) ());
            idle b 1;
            all_sms (fun k -> ins b k (set_pindirs 31));
            for v = 0 to (1 lsl sc) - 1 do
              all_sms (fun k ->
                let ds = v lsl (5 - sc) in
                let w =
                  if sc land 1 = 0
                  then enc (Isa.Set { delay_side = ds; dest = Set_pins; data = (v lxor 31) land 31 })
                  else enc (Isa.Mov { delay_side = ds; dest = Mov_y; op = Op_none; source = Ms_y })
                in
                ins b k w)
            done)
          [ 0; 1; 4; 9; 13; 18; 22; 27; 31 ])
      [ 0; 1 ]
  done;
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* OUT_STICKY (engine.md 6, OUT_STICKY): an enabled SM re-asserts its last OUT, SET or MOV pin
   write every cycle it makes none. SM0 and SM2 have OUT_STICKY, SM1 does not. The program sets
   pins, pindirs and OUT, runs idle delays (side-set on pin 0 from SM2 beats the sticky write),
   a SET PINDIRS replaces the record, SM_RESTART and disable stop it, and the host pulls the pins
   by forced writes meanwhile. *)
let sticky () : Case.t =
  let b = mk () in
  let imem = Array.make Case.imem_words 0 in
  let w = ref 0 in
  let put x = imem.(!w) <- x; incr w in
  let dl d x = x lor (d lsl 8) in
  put (set_pindirs 31);
  put (dl 3 (set_pins 21));
  put (dl 5 nop);
  put (dl 2 (out_ Out_pins 5));
  put (dl 6 nop);
  put (dl 1 (set_pindirs 10));
  put (dl 6 nop);
  put (dl 2 (set_pins 5));
  put (dl 7 nop);
  put (jmp Isa.Always 0);
  let cfgs =
    Array.init 4 (fun k ->
      cfg
        ~ex:(execctrl ~sticky:(if k = 1 then 0 else 1) ~wrap_top:9 ())
        ~sh:(shiftctrl ~autopull:(if k = 0 then 1 else 0) ~pull_th:5 ())
        ~pin:(pinctrl ~set_base:(5 * k) ~out_base:((5 * k) + 2) ~out_count:5 ~set_count:5 ()) ())
  in
  all_sms (fun k -> push_word b k (0xAAAA_AAAA lxor (k * 0x1111)); idle b 1);
  ev b (Case.Sm_enable 7);
  idle b 90;
  ev b (Case.Sm_restart 5);
  idle b 20;
  ev b (Case.Sm_enable 2);
  idle b 20;
  all_sms (fun k -> ins b k (set_pins 31));
  idle b 10;
  ev b (Case.Sm_enable 7);
  idle b 30;
  ev b (Case.Sm_enable 0);
  idle b 10;
  ev b (Case.Sm_enable 7);
  idle b 30;
  ev b (Case.Halt 3);
  idle b 20;
  ev b (Case.Halt 0);
  idle b 20;
  build ~imem ~cfgs b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group D: IN, MOV and OUT field sweeps (isa.md, engine.md R6, R4). *)

let x_pat = 0x9E37_79B1
let y_pat = 0x1B87_3593
let o_pat = 0xC2B2_AE35
let pin_pat = 0xA5A5_5A96

(* State for the sweeps: X, Y and the OSR hold distinct patterns, pads hold [pin_pat]. *)
let preload b sm =
  load_osr b sm x_pat;
  ins b sm (mov Mov_x Ms_osr);
  load_osr b sm y_pat;
  ins b sm (mov Mov_y Ms_osr);
  load_osr b sm o_pat
;;

(* IN sources x, y, null, isr, osr, pins and status, every bit count 1 to 32, the ISR shifting
   right or left ([right]) on SM [sm]: ISR is first loaded with a pattern (MOV ISR OSR), then
   IN src n, then PUSH to the RX FIFO and a host pop. The source word is masked to n bits (isa.md
   IN); the old ISR bits shift out the other end. STATUS_SEL 0, N 2 on an empty TX FIFO reads all
   ones. *)
let in_sweep ~sm ~right : Case.t =
  let b = mk () in
  ev b (Case.Ext_pins pin_pat);
  idle b 4;
  preload b sm;
  List.iter
    (fun src ->
      for n = 1 to 32 do
        ins b sm (mov Mov_isr Ms_osr);
        ins b sm (in_ src n);
        ins b sm push_nb;
        ev b (Case.Rx_pop sm);
        idle b 1
      done)
    [ Isa.In_x; In_y; In_null; In_isr; In_osr; In_pins; In_status ];
  let c =
    cfg
      ~ex:(execctrl ~status_sel:0 ~status_n:2 ())
      ~sh:(shiftctrl ~in_right:(if right then 1 else 0) ())
      ~pin:(pinctrl ~in_base:(3 * sm) ()) ()
  in
  build ~cfgs:(same_cfgs c) ~sync:m32 b
;;

(* OUT to X, Y, ISR, NULL, PC, PINS and PINDIRS, every bit count 1 to 32: a fresh OSR word, OUT n,
   then OUT (32 - n) when n < 32 (the OSR shift state), on SM [sm], right or left. *)
let out_dest_sweep ~sm ~right : Case.t =
  let b = mk () in
  let i = ref 0 in
  List.iter
    (fun dest ->
      for n = 1 to 32 do
        incr i;
        load_osr b sm (osr_pattern !i);
        ins b sm (out_ dest n);
        if n < 32 then ins b sm (out_ dest (32 - n))
      done)
    [ Isa.Out_x; Out_y; Out_isr; Out_null; Out_pc; Out_pins; Out_pindirs ];
  let c =
    cfg
      ~sh:(shiftctrl ~out_right:(if right then 1 else 0) ())
      ~pin:(pinctrl ~out_base:(5 * sm) ~out_count:32 ()) ()
  in
  build ~cfgs:(same_cfgs c) b
;;

(* MOV to pins, X, Y, ISR, OSR and PC from each source (pins, X, Y, NULL, CRC, STATUS, ISR, OSR)
   with each operation (none, invert, bit-reverse), on SM [sm]. X, Y and the OSR are preloaded
   per (dest, source) pair, the pads hold a pattern, LCU_CRC holds a value (host write). *)
let mov_sweep ~sm : Case.t =
  let b = mk () in
  ev b (Case.Ext_pins pin_pat);
  ev b (Case.Lcu_write (sm, 0, lcfg ~crc_w:32 ()));
  idle b 1;
  ev b (Case.Lcu_write (sm, 3, 0xC3A5_96F1));
  idle b 4;
  List.iter
    (fun dest ->
      List.iter
        (fun src ->
          preload b sm;
          ins b sm (mov Mov_isr Ms_osr);
          List.iter (fun op -> ins b sm (mov ~op dest src)) [ Isa.Op_none; Op_invert; Op_reverse ];
          ins b sm push_nb;
          ev b (Case.Rx_pop sm);
          idle b 1)
        [ Isa.Ms_pins; Ms_x; Ms_y; Ms_null; Ms_crc; Ms_status; Ms_isr; Ms_osr ])
    [ Isa.Mov_pins; Mov_x; Mov_y; Mov_isr; Mov_osr; Mov_pc ];
  let c =
    cfg
      ~ex:(execctrl ~status_sel:0 ~status_n:3 ())
      ~pin:(pinctrl ~out_base:(2 * sm) ~out_count:32 ~in_base:(5 * sm) ()) ()
  in
  build ~cfgs:(same_cfgs c) ~sync:m32 b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group E: FIFO join, levels and thresholds (engine.md 3, R3 to R7). *)

(* FJOIN none, TX or RX on all three SMs (set at the load, FJOIN never changes later). Each SM:
   twelve host pushes (TXOVER over the capacity 4, 8 or 0), twelve non-blocking PULLs, a blocking
   PULL that stalls on the empty FIFO and is released by a push, twelve counted pushes (SET X, IN X,
   PUSH) with host pops interleaved, a blocking PUSH on a full RX FIFO released by a pop. fstat and
   flevel are compared every cycle, so every level is seen. *)
let set_x_marker = set_x 21

let fifo_join ~mode : Case.t =
  let b = mk () in
  let fj_tx = if mode = 1 then 1 else 0 and fj_rx = if mode = 2 then 1 else 0 in
  let c = cfg ~sh:(shiftctrl ~fjoin_tx:fj_tx ~fjoin_rx:fj_rx ()) () in
  for j = 0 to 11 do
    all_sms (fun k -> push_word b k (0x1000_0000 + (k lsl 16) + j); idle b 1)
  done;
  idle b 2;
  for _ = 0 to 11 do
    all_sms (fun k -> ins b k pull_nb)
  done;
  all_sms (fun k -> ins b k set_x_marker);
  for _ = 0 to 11 do
    all_sms (fun k -> push_word b k 0x5A5A_0000; ins b k pull_nb)
  done;
  all_sms (fun k -> ins ~gap:3 b k pull_b);
  all_sms (fun k -> push_word b k (0x7000_0000 + k); idle b 1);
  idle b 3;
  for j = 0 to 11 do
    all_sms (fun k ->
      ins b k (set_x ((j + (3 * k)) land 31));
      ins b k (in_ In_x 5);
      ins b k push_nb)
  done;
  for _ = 0 to 11 do
    all_sms (fun k ->
      ev b (Case.Rx_pop k);
      idle b 1)
  done;
  for _ = 0 to 4 do
    all_sms (fun k -> ins b k (in_ In_x 5); ins b k push_nb)
  done;
  all_sms (fun k -> ins ~gap:3 b k push_b);
  for _ = 0 to 9 do
    all_sms (fun k ->
      ev b (Case.Rx_pop k);
      idle b 2)
  done;
  idle b 4;
  ev b (Case.Fdebug_clear 0xFFFF_FFFF);
  idle b 2;
  build ~cfgs:(same_cfgs c) b
;;

(* Autopush (R6): PUSH_THRESH t = 0 (32) to 31 on each SM, the ISR shifting right (SM0, SM2) or left
   (SM1). After SM_RESTART the ISR is empty. Three runs per threshold: IN X, 1 repeated t' + 1 times
   (t' = t, or 32 for 0; exactly one push), IN X, t' then IN X, 1, and one IN X, min(32, t' + 3)
   crossing the threshold; the pushed words are popped by the host. Then a run that fills the RX FIFO
   so that the push stalls (R6) and a pop releases it. *)
let thresh_push () : Case.t =
  let b = mk () in
  for t = 0 to 31 do
    let t' = if t = 0 then 32 else t in
    config_all b (fun k ->
      cfg ~sh:(shiftctrl ~autopush:1 ~push_th:t ~in_right:(if k = 1 then 0 else 1) ()) ());
    ev b (Case.Fifo_flush 7);
    idle b 1;
    ev b (Case.Sm_restart 7);
    idle b 1;
    all_sms (fun k -> ins b k (set_x (1 + ((t + k) land 15))));
    for _ = 0 to t' do
      all_sms (fun k -> ins b k (in_ In_x 1))
    done;
    ev b (Case.Sm_restart 7);
    idle b 1;
    all_sms (fun k -> ins b k (in_ In_x t'));
    all_sms (fun k -> ins b k (in_ In_x 1));
    ev b (Case.Sm_restart 7);
    idle b 1;
    all_sms (fun k -> ins b k (in_ In_x (min 32 (t' + 3))));
    all_sms (fun k ->
      ev b (Case.Rx_pop k);
      idle b 1);
    all_sms (fun k ->
      ev b (Case.Rx_pop k);
      idle b 1);
    all_sms (fun k ->
      ev b (Case.Rx_pop k);
      idle b 1)
  done;
  (* A full RX FIFO. *)
  List.iter
    (fun t ->
      config_all b (fun _ -> cfg ~sh:(shiftctrl ~autopush:1 ~push_th:t ()) ());
      ev b (Case.Fifo_flush 7);
      idle b 1;
      ev b (Case.Sm_restart 7);
      idle b 1;
      all_sms (fun k -> ins b k (set_x 17));
      for _ = 0 to 4 do
        all_sms (fun k -> ins b k (push_nb); ins b k (in_ In_x 5))
      done;
      all_sms (fun k -> ins b k (in_ In_x 5); ins b k push_nb);
      all_sms (fun k -> ins ~gap:4 b k (in_ In_x 32));
      for _ = 0 to 5 do
        all_sms (fun k ->
          ev b (Case.Rx_pop k);
          idle b 2)
      done)
    [ 5; 0; 1 ];
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* Autopull (R3, R4, R5): PULL_THRESH p = 0 (32) to 31 on each SM, OUT NULL, 1 repeated p' + 2
   times from a TX FIFO that holds three words, with a JMP !OSRE after each (PC shows the OSRE
   decision, R3) and a JMP back. The refill and its stall (reason 3) come at the threshold. The
   OSR shifts right (SM0, SM2) or left (SM1). *)
let thresh_pull () : Case.t =
  let b = mk () in
  for p = 0 to 31 do
    let p' = if p = 0 then 32 else p in
    config_all b (fun k ->
      cfg ~sh:(shiftctrl ~autopull:1 ~pull_th:p ~out_right:(if k = 1 then 0 else 1) ()) ());
    ev b (Case.Fifo_flush 7);
    idle b 1;
    ev b (Case.Sm_restart 7);
    idle b 1;
    for j = 0 to 2 do
      all_sms (fun k -> push_word b k (osr_pattern ((p * 3) + j + k)); idle b 1)
    done;
    idle b 1;
    for _ = 0 to p' + 1 do
      all_sms (fun k ->
        ins ~gap:2 b k (out_ Out_null 1);
        ins b k (jmp Isa.Not_osre 9);
        ins b k (jmp Isa.Always 0))
    done
  done;
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group F: the instruction memory (engine.md 9). *)

let imem_pattern r w =
  match r with
  | 0 -> 0xFFFF
  | 1 -> 0x0000
  | 2 -> if w land 1 = 0 then 0xAAAA else 0x5555
  | 3 -> 1 lsl (w land 15)
  | 4 -> lnot (1 lsl (w land 15)) land 0xFFFF
  | 5 -> ((w * 0x0409) + 0x1357) land 0xFFFF
  | _ -> ((w * 0x2F1B) lxor 0xC3A5) land 0xFFFF
;;

(* Read word [w] (page = w / 32, PC = w mod 32) on SM [sm]: SMn_EXT sets the page, a forced JMP sets
   the PC, and dbg_instr shows the word at the next cycle. The SM stays disabled. *)
let read_word b sm w =
  ev b (Case.Sm_ext (sm, w lsr 5));
  ins b sm (jmp Isa.Always (w land 31))
;;

(* IMEM write and read (word 57 and the read-port select, engine.md 9). Seven rounds: every one
   of the 64 words written with a pattern (all ones, zeros, alternating, walking one, walking zero,
   two address-dependent), then read on each SM through its own read port by a forced JMP and
   dbg_instr. Then single-word rewrites at words 0, 1, 16, 31, 32, 33, 48, 56, 57, 58, 63, each
   followed by a read of all 64 words on an SM, to see that only the word written changed. *)
let imem_readback () : Case.t =
  let b = mk () in
  let read_all sm = for w = 0 to 63 do read_word b sm w done in
  for r = 0 to 6 do
    for w = 0 to 63 do
      ev b (Case.Imem_write (w, imem_pattern r w));
      idle b 1
    done;
    for sm = 0 to num_sms - 1 do
      read_all sm
    done
  done;
  List.iteri
    (fun i w ->
      ev b (Case.Imem_write (w, 0xBEEF lxor (i * 0x111)));
      idle b 1;
      read_all (i mod num_sms))
    [ 0; 1; 16; 31; 32; 33; 48; 56; 57; 58; 63 ];
  (* Word 57 against every read port, with each of its bits set alone and cleared alone. *)
  for bit = 0 to 15 do
    ev b (Case.Imem_write (57, 1 lsl bit));
    idle b 1;
    for sm = 0 to num_sms - 1 do read_word b sm 57 done;
    ev b (Case.Imem_write (57, lnot (1 lsl bit) land 0xFFFF));
    idle b 1;
    for sm = 0 to num_sms - 1 do read_word b sm 57 done
  done;
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* IMEM execution (engine.md 9, F8): both pages hold a 32-word program of SET X, SET Y and SET PINS
   with different data in each word (word w: data w mod 32), and a distinct page-1 version. The
   three SMs start at different PCs and pages, run freely at CLKDIV 1, and switch pages while they
   run. PC, X, Y, pins and dbg_instr follow every word of both pages. *)
let imem_exec () : Case.t =
  let b = mk () in
  let imem =
    Array.init 64 (fun w ->
      let d = if w < 32 then w land 31 else (31 - (w land 31)) in
      match w mod 3 with
      | 0 -> set_x d
      | 1 -> set_y d
      | _ -> set_pins d)
  in
  let c = cfg ~clkdiv:0x10000 ~ex:(execctrl ~wrap_top:31 ()) ~pin:(pinctrl ~set_base:0 ~set_count:5 ()) () in
  all_sms (fun k -> ev b (Case.Sm_ext (k, k land 1)));
  all_sms (fun k -> ins b k (jmp Isa.Always (9 * k)));
  ev b (Case.Sm_enable 7);
  idle b 40;
  all_sms (fun k -> ev b (Case.Sm_ext (k, (k + 1) land 1)));
  idle b 40;
  ev b (Case.Sm_ext (0, 1));
  ev b (Case.Sm_ext (1, 1));
  ev b (Case.Sm_ext (2, 1));
  idle b 40;
  all_sms (fun k -> ev b (Case.Sm_ext (k, 0)));
  idle b 40;
  build ~imem ~cfgs:(same_cfgs c) b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group G: instruction legality (engine.md 4, R12, DESIGN 9.1). *)

(* Every reserved word (Isa.Illegal) with the delay and side-set field 0, and for each of them the
   words one bit away (legal or not), executed on the three SMs in turn with the LCU on, so the
   LCU encodings are legal. FDEBUG.ILLEGAL (31:28) is compared every cycle with the
   NOP the reserved word runs as (R12). The ILLEGAL flag is cleared by the host between words, so
   each word is judged alone. *)
let legality_words () =
  let illegal w = match Isa.decode w with Isa.Illegal _ -> true | _ -> false in
  let acc = ref [] in
  let seen = Hashtbl.create 4096 in
  let add w = if not (Hashtbl.mem seen w) then (Hashtbl.add seen w (); acc := w :: !acc) in
  for w = 0 to 0xFFFF do
    if w land 0x1F00 = 0 && illegal w
    then (
      add w;
      for bit = 0 to 15 do
        let n = w lxor (1 lsl bit) in
        if n land 0x1F00 = 0 then add n
      done)
  done;
  List.rev !acc
;;

let legality ~part ~parts : Case.t =
  let words = Array.of_list (legality_words ()) in
  let n = Array.length words in
  let lo = n * part / parts and hi = n * (part + 1) / parts in
  let b = mk () in
  for i = lo to hi - 1 do
    ev b (Case.Fdebug_clear 0xF000_0000);
    idle b 1;
    ins ~gap:1 b (i mod num_sms) words.(i)
  done;
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* ------------------------------------------------------------------------------------ *)
(* Group H: the divider and HALT and STEP (engine.md R10, 10). *)

let div_program () =
  let imem = Array.make Case.imem_words 0 in
  imem.(0) <- set_pins 1;
  imem.(1) <- set_pins 0;
  imem.(2) <- jmp Isa.Always 0;
  imem
;;

(* CLKDIV INT and FRAC: the three SMs each take one divider per case and run the same
   SET PINS 1, SET PINS 0, JMP 0 loop on pins 0, 5 and 10 (SET_BASE), so the tick pattern
   (dbg_phase, PC, pins) follows the 8.8 divider exactly; a CLKDIV_RESTART and HALT with STEPs
   in the middle. *)
let clkdiv_case ~divs : Case.t =
  let b = mk () in
  let c k = cfg ~clkdiv:divs.(k) ~pin:(pinctrl ~set_base:(5 * k) ~set_count:1 ()) () in
  let cfgs = Array.init 4 (fun k -> c (min k 2)) in
  ev b (Case.Sm_enable 7);
  idle b 250;
  ev b (Case.Clkdiv_restart 7);
  idle b 120;
  ev b (Case.Halt 7);
  idle b 6;
  for _ = 1 to 12 do
    ev b (Case.Step 7);
    idle b 3
  done;
  ev b (Case.Halt 0);
  idle b 120;
  build ~imem:(div_program ()) ~cfgs b
;;

let clkdiv_cases () =
  let d i f = (i lsl 16) lor (f lsl 8) in
  let sets =
    [ [| d 1 0; d 2 0; d 3 0 |]
    ; [| d 4 0; d 5 0; d 6 0 |]
    ; [| d 7 0; d 8 0; d 9 0 |]
    ; [| d 1 0x80; d 2 0x80; d 3 0x80 |]
    ; [| d 1 0x01; d 2 0x01; d 3 0xFF |]
    ; [| d 2 0x55; d 2 0xAA; d 3 0x55 |]
    ; [| d 3 0xAA; d 4 0x40; d 4 0xC0 |]
    ; [| d 15 0; d 16 0; d 17 0 |]
    ; [| d 31 0x20; d 32 0; d 33 0x7F |]
    ; [| d 63 0; d 64 0x80; d 100 0xFF |]
    ; [| d 255 0; d 256 0; d 257 0x10 |]
    ; [| d 1 0x20; d 1 0x40; d 1 0xC0 |]
    ; [| d 2 0x01; d 2 0x7F; d 2 0xFF |]
    ; [| d 3 0x01; d 3 0x7F; d 3 0xFF |]
    ]
  in
  List.mapi (fun i divs -> Printf.sprintf "clkdiv_%02d" i, clkdiv_case ~divs) sets
;;

(* ------------------------------------------------------------------------------------ *)
(* Group I: instruction forms: JMP conditions, WAIT sources, IRQ forms and PUSH/PULL flags
   (engine.md R3, R7, R9 to R15, isa.md). *)

let ops_matrix () : Case.t =
  let b = mk () in
  let js = [ Isa.Always; Not_x; X_dec; Not_y; Y_dec; X_ne_y; Jmp_pin; Not_osre ] in
  List.iteri
    (fun i (xv, yv, pin, osre) ->
      ev b (Case.Ext_pins (if pin then m32 else 0));
      idle b 4;
      all_sms (fun k ->
        ins b k (set_x ((xv + k) land 31));
        ins b k (set_y ((yv + (2 * k)) land 31));
        if osre then (push_word b k (osr_pattern i); ins b k pull_b) else ins b k (mov Mov_osr Ms_null);
        ins b k (out_ Out_null (if osre then 1 else 32)));
      List.iter
        (fun c ->
          all_sms (fun k -> ins b k (jmp c (4 + (i land 7) + k)));
          all_sms (fun k -> ins b k (jmp Isa.Always 0)))
        js)
    [ 0, 0, false, false; 1, 1, true, true; 5, 5, false, true; 0, 3, true, false; 2, 0, false, true
    ; 31, 31, true, true; 7, 1, false, false ];
  (* IRQ forms and WAIT IRQ, with REL (R14), on each SM (R9, R13, R15). *)
  for idx = 0 to 7 do
    List.iter
      (fun (clear, wait, rel) ->
        all_sms (fun k ->
          ins b k (enc (Isa.Irq { delay_side = 0; clear; wait; index = (if rel then idx land 7 else idx); rel }));
          ev b (Case.Irq_clear 0xFF);
          idle b 1))
      [ false, false, false; false, false, true; true, false, false; true, false, true ];
    all_sms (fun k ->
      ev b (Case.Irq_force (1 lsl idx));
      idle b 1;
      ins ~gap:2 b k (enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_irq { index = idx land 7; rel = false } }));
      ins ~gap:2 b k (enc (Isa.Wait { delay_side = 0; polarity = false; source = Wsrc_irq { index = idx land 7; rel = true } }));
      ev b (Case.Irq_clear 0xFF);
      idle b 1;
      ins ~gap:2 b k (enc (Isa.Irq { delay_side = 0; clear = false; wait = true; index = idx; rel = false }));
      ev b (Case.Irq_clear 0xFF);
      idle b 2)
  done;
  (* PUSH and PULL with every flag in each FIFO state. *)
  List.iter
    (fun (iff, blk) ->
      all_sms (fun k ->
        ins ~gap:2 b k (enc (Isa.Push { delay_side = 0; if_full = iff; block = blk }));
        ins ~gap:2 b k (enc (Isa.Pull { delay_side = 0; if_empty = iff; block = blk }));
        push_word b k (osr_pattern k);
        ins b k (in_ In_x 3);
        ins ~gap:2 b k (enc (Isa.Push { delay_side = 0; if_full = iff; block = blk }));
        ins ~gap:2 b k (enc (Isa.Pull { delay_side = 0; if_empty = iff; block = blk }));
        ev b (Case.Rx_pop k);
        idle b 1))
    [ false, false; true, false; false, true; true, true; true, false; false, false ];
  build ~cfgs:(same_cfgs (cfg ())) b
;;

(* ------------------------------------------------------------------------------------ *)
(* The list: (name, case), with the request ids each group is for in the comment. *)

let all () : (string * Case.t) list =
  let each n f = List.init n (fun i -> f i) in
  (* 70 85 145 154 184 185 195 204 237 238 253 260 261 264 269 276 289 301 (SE0, lcu.md 4.7) *)
  each 32 (fun p -> Printf.sprintf "se0_sweep_p%02d_sync" p, se0_sweep ~p ~bypass:false)
  @ each 32 (fun p -> Printf.sprintf "se0_sweep_p%02d_bypass" p, se0_sweep ~p ~bypass:true)
  (* 21 63 73 92 101 117 122 125 159 202 302 (RX sample, lcu.md 4.6) and 189 207 218 242 244 268 284 *)
  @ each 32 (fun p -> Printf.sprintf "rx_stream_p%02d_sync" p, rx_stream ~p ~bypass:false)
  @ each 32 (fun p -> Printf.sprintf "rx_stream_p%02d_bypass" p, rx_stream ~p ~bypass:true)
  @ [ "lcu_tx_0", lcu_tx ~pass:0; "lcu_tx_1", lcu_tx ~pass:1; "lcu_tx_2", lcu_tx ~pass:2 ]
  (* 8 186 127 (pin read, R1) *)
  @ [ "pin_read_sync", pin_read ~bypass:false
    ; "pin_read_bypass", pin_read ~bypass:true
    ; "jmp_wait_pins_sync", jmp_wait_pins ~bypass:false
    ; "jmp_wait_pins_bypass", jmp_wait_pins ~bypass:true
    ]
  (* 144 169 181 192 222 236 258 292 306 175 215 (pin writes) *)
  @ [ "set_sweep_a", set_sweep ~counts:[ 0; 1; 2 ]
    ; "set_sweep_b", set_sweep ~counts:[ 3; 4; 5 ]
    ; "out_sweep_right", out_sweep ~right:true
    ; "out_sweep_left", out_sweep ~right:false
    ; "side_sweep_levels", side_sweep ~pindir:0
    ; "side_sweep_dirs", side_sweep ~pindir:1
    ; "sticky", sticky ()
    ]
  (* 38 97 84 24 49 81 171 193 66 103 (IN, MOV, OUT fields, shift direction) *)
  @ List.concat
      (each num_sms (fun sm ->
         List.concat_map
           (fun right ->
             let d = if right then "right" else "left" in
             [ Printf.sprintf "in_sweep_sm%d_%s" sm d, in_sweep ~sm ~right
             ; Printf.sprintf "out_dest_sweep_sm%d_%s" sm d, out_dest_sweep ~sm ~right
             ])
           [ true; false ]))
  @ each num_sms (fun sm -> Printf.sprintf "mov_sweep_sm%d" sm, mov_sweep ~sm)
  (* 257 223 106 100 (FIFO join, levels, thresholds) *)
  @ [ "fifo_join_none", fifo_join ~mode:0
    ; "fifo_join_tx", fifo_join ~mode:1
    ; "fifo_join_rx", fifo_join ~mode:2
    ; "thresh_push", thresh_push ()
    ; "thresh_pull", thresh_pull ()
    ]
  (* 55 300 (IMEM) *)
  @ [ "imem_readback", imem_readback (); "imem_exec", imem_exec () ]
  (* 227 (legality) *)
  @ each 4 (fun i -> Printf.sprintf "legality_%d" i, legality ~part:i ~parts:4)
  (* 245 (divider) *)
  @ clkdiv_cases ()
  (* 124 270 296 273 (decode and datapath arms) *)
  @ [ "ops_matrix", ops_matrix () ]
;;
