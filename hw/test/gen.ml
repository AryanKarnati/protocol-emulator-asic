(* Random cases with Base_quickcheck: generators, shrinkers, and search.

   Programs are legal words (all nine instructions, jump targets inside the program), with
   a small rate of reserved and LCU words so that the ILLEGAL path is exercised directly. The
   configuration is within the contract. The stimulus covers pads (levels, single-pin changes,
   one-cycle pulses), enables (mostly on, from cycle 0), host operations, IRQ and FDEBUG
   writes, and mid-run resets. Every case goes through [Case.normalise], so shrinking can cut
   cases freely and still yield a valid one. *)

module G = Base_quickcheck.Generator
module S = Base_quickcheck.Shrinker
module Isa = Polyglot_isa.Isa
module Config = Pgsim.Config
module Sequence = Base.Sequence

let bind x f = G.bind x ~f
let int_g lo hi = G.int_inclusive lo hi
let bool_g = G.bool
let pick xs = G.of_list xs
let weighted xs = G.weighted_union xs
let ret = G.return
let delay_side_g = int_g 0 31
let w32_g = int_g 0 0xFFFF_FFFF

(* Reserved and LCU words (engine.md 9.1; the three extension encodings of 9.2). Written as
   raw words, since Isa.t cannot name a reserved field value. *)
let reserved_words =
  [ 0xA060 (* MOV destination 011 *)
  ; 0xA018 (* MOV operation 11 *)
  ; 0xA004 (* MOV source 100, CRC (LCU) *)
  ; 0x4088 (* IN source 100, LCU *)
  ; 0x40A8 (* IN source 101, status (reserved in v0) *)
  ; 0xE060 (* SET destination 011, LCU *)
  ; 0x2065 (* WAIT source 11 *)
  ; 0xC008 (* IRQ index bit 3 *)
  ; 0xC080 (* IRQ bit 7 *)
  ]
;;

let instr_g ~len : Isa.t G.t =
  let jmp =
    G.map3
      (pick [ Isa.Always; Not_x; X_dec; Not_y; Y_dec; X_ne_y; Jmp_pin; Not_osre ])
      (int_g 0 (len - 1))
      delay_side_g
      ~f:(fun cond addr ds -> Isa.Jmp { delay_side = ds; cond; addr })
  in
  let wait =
    bind (G.both bool_g delay_side_g) (fun (polarity, ds) ->
      G.map
        (G.union
           [ G.map (int_g 0 31) ~f:(fun n -> Isa.Wsrc_gpio n)
           ; G.map (int_g 0 31) ~f:(fun n -> Isa.Wsrc_pin n)
           ; G.map (G.both (int_g 0 7) bool_g) ~f:(fun (index, rel) -> Isa.Wsrc_irq { index; rel })
           ])
        ~f:(fun source -> Isa.Wait { delay_side = ds; polarity; source }))
  in
  let inp =
    G.map3
      (pick [ Isa.In_pins; In_x; In_y; In_null; In_isr; In_osr ])
      (int_g 1 32) delay_side_g
      ~f:(fun source bit_count ds -> Isa.In { delay_side = ds; source; bit_count })
  in
  let out =
    G.map3
      (pick [ Isa.Out_pins; Out_x; Out_y; Out_null; Out_pindirs; Out_pc; Out_isr; Out_exec ])
      (int_g 1 32) delay_side_g
      ~f:(fun dest bit_count ds -> Isa.Out { delay_side = ds; dest; bit_count })
  in
  let push =
    G.map3 bool_g bool_g delay_side_g ~f:(fun if_full block ds ->
      Isa.Push { delay_side = ds; if_full; block })
  in
  let pull =
    G.map3 bool_g bool_g delay_side_g ~f:(fun if_empty block ds ->
      Isa.Pull { delay_side = ds; if_empty; block })
  in
  let mov =
    G.map3
      (G.both
         (pick [ Isa.Mov_pins; Mov_x; Mov_y; Mov_exec; Mov_pc; Mov_isr; Mov_osr ])
         (pick [ Isa.Op_none; Op_invert; Op_reverse ]))
      (pick [ Isa.Ms_pins; Ms_x; Ms_y; Ms_null; Ms_status; Ms_isr; Ms_osr ])
      delay_side_g
      ~f:(fun (dest, op) source ds -> Isa.Mov { delay_side = ds; dest; op; source })
  in
  let irq =
    bind (G.both bool_g bool_g) (fun (clear, wait) ->
      G.map3 (int_g 0 7) bool_g delay_side_g ~f:(fun index rel ds ->
        Isa.Irq { delay_side = ds; clear; wait; index; rel }))
  in
  let set =
    G.map3
      (pick [ Isa.Set_pins; Set_x; Set_y; Set_pindirs ])
      (int_g 0 31) delay_side_g
      ~f:(fun dest data ds -> Isa.Set { delay_side = ds; dest; data })
  in
  G.union [ jmp; wait; inp; out; push; pull; mov; irq; set ]
;;

(* The three LCU instructions (lcu.md 4.1 to 4.3) and coded OUTs. The encodings are those of
   Isa.encode: IN source 100, MOV source 100 (crc), SET destination 011 (lcu) with imm5 in the
   low bits. A coded OUT is an ordinary OUT PINS, 1 (TXCODE_EN decides whether it is coded). *)
let lcu_word_g =
  weighted
    [ 0.35, G.map (weighted [ 0.2, ret 32; 0.8, int_g 1 32 ]) ~f:(fun n -> Isa.encode (Isa.In { delay_side = 0; source = In_lcu; bit_count = n }))
    ; 0.25, G.map (pick [ Isa.Op_none; Op_invert ]) ~f:(fun op ->
        Isa.encode (Isa.Mov { delay_side = 0; dest = Mov_osr; op; source = Ms_crc }))
    ; 0.30, G.map (int_g 0 31) ~f:(fun imm -> Isa.encode (Isa.Set { delay_side = 0; dest = Set_lcu; data = imm }))
    ; 0.30, ret (Isa.encode (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }))
    ]

(* One program word. Reserved words are the LCU encodings too, which are only reserved when the
   LCU is absent, so they are kept for lcu = false cases. With [lcu], LCU instructions are a
   larger share of the words. *)
let prog_word_g ~len ~lcu =
  if lcu
  then
    weighted
      [ 0.6, G.map (instr_g ~len) ~f:Isa.encode
      ; 0.02, pick reserved_words
      ; 0.38, lcu_word_g
      ]
  else
    weighted
      [ 0.97, G.map (instr_g ~len) ~f:Isa.encode
      ; 0.03, pick reserved_words
      ]

(* A word for a forced or IMEM write: mostly legal, sometimes any 16-bit word. *)
let word_g ~len =
  weighted [ 0.9, G.map (instr_g ~len) ~f:Isa.encode; 0.1, int_g 0 0xFFFF ]

let program_g ~lcu len : int list G.t = G.list_with_length (prog_word_g ~len ~lcu) ~length:len

(* ------------------------------------------------------------------------------------ *)
(* Configuration (datasheet 3.7 fields, through the RP2040 register encoders) *)

(* The clock divider, weighted to the cases that matter: exactly 1.0, small and large
   integer parts, and INT = 0 (65536). INT = 0 with FRAC <> 0 is outside the contract. *)
(* Set to false by the LCU mutant test (test_lcu_mutants.ml) before it generates: the mutant
   sweep was tuned on the narrow draw, and a slow clock gives the LCU too few stuff events for it.
   The chip campaigns and the default run keep the full 16-bit INT (campaigns 1 to 3 depend on it). *)
let clkdiv_wide = ref true

let clkdiv_g () : (int * int) G.t =
  let narrow =
    [ 0.35, ret (1, 0)
    ; 0.15, G.map (int_g 0 255) ~f:(fun f -> 1, f)
    ; 0.2, G.map (G.both (int_g 2 6) (int_g 0 255)) ~f:(fun (i, f) -> i, (if f < 128 then 0 else f))
    ; 0.1, G.map (G.both (int_g 7 255) (int_g 0 255)) ~f:(fun (i, f) -> i, (if f < 128 then 0 else f))
    ; 0.05, ret (0, 0)
    ; 0.05, G.map (int_g 0 255) ~f:(fun f -> 0, (if f = 0 then 0 else 0))
    ]
  in
  (* the full 16-bit INT (SM_CLKDIV, engine.md 3): INT 0 is 65536 and needs FRAC 0 (the contract),
     so FRAC is zeroed there *)
  let wide = [ 0.1, G.map (G.both (int_g 0 65535) (int_g 0 255)) ~f:(fun (i, f) -> i, (if i = 0 then 0 else f)) ] in
  weighted (if !clkdiv_wide then narrow @ wide else narrow)
;;

(* Thresholds: boundary values often, the whole range otherwise. Register 0 means 32. *)
let thresh_g = weighted [ 0.4, pick [ 1; 2; 31; 32 ]; 0.2, int_g 7 9; 0.4, int_g 1 32 ]

(* Pin bases for pin writes (OUT, SET, SIDESET): half the time in pins 0 to 14, the chip's pad
   range for the shipped chip (chip.md 9.2), the rest uniform over 0 to 31 so the wrap and the
   high pins are exercised. *)
let pin_base_g = weighted [ 0.5, int_g 0 14; 0.5, int_g 0 31 ]

let sm_cfg_g ~len ~fjoin : Case.sm_cfg G.t =
  let ( let* ) x f = bind x f in
  let ( let+ ) x f = G.map x ~f in
  let* clkint, clkfrac = clkdiv_g () in
  let* side_en = bool_g in
  let* side_pindir = bool_g in
  let* jmp_pin = int_g 0 31 in
  let* out_sticky = bool_g in
  let* wa = int_g 0 (len - 1) in
  let* wb = int_g 0 (len - 1) in
  let* status_rx = bool_g in
  let* status_n = int_g 0 15 in
  let* pull_thresh = thresh_g in
  let* push_thresh = thresh_g in
  let* out_right = bool_g in
  let* in_right = bool_g in
  let* autopull = bool_g in
  let* autopush = bool_g in
  let* sideset_count = int_g 0 5 in
  let* set_count = int_g 0 5 in
  let* out_count = int_g 0 32 in
  let* in_base = int_g 0 31 in
  let* sideset_base = pin_base_g in
  let* set_base = pin_base_g in
  let+ out_base = pin_base_g in
  let c =
    { Config.clkdiv_int = clkint
    ; clkdiv_frac = clkfrac
    ; side_en
    ; side_pindir
    ; jmp_pin
    ; out_sticky
    ; wrap_top = max wa wb
    ; wrap_bottom = min wa wb
    ; status_rx
    ; status_n
    ; fjoin_rx = fst fjoin
    ; fjoin_tx = snd fjoin
    ; pull_thresh
    ; push_thresh
    ; out_right
    ; in_right
    ; autopull
    ; autopush
    ; sideset_count
    ; set_count
    ; out_count
    ; in_base
    ; sideset_base
    ; set_base
    ; out_base
    }
  in
  { Case.clkdiv = Config.clkdiv_register c
  ; execctrl = Config.execctrl_register c
  ; shiftctrl = Config.shiftctrl_register c
  ; pinctrl = Config.pinctrl_register c
  }
;;

(* FJOIN never changes after the load phase (see Case), so it is chosen once per SM. *)
let fjoin_g = G.map (int_g 0 2) ~f:(fun k -> k = 1, k = 2)

(* SM_ENABLE levels: mostly SM 0 alone, or all four, otherwise anything. *)
let enable_g =
  weighted [ 0.4, ret 1; 0.15, ret 0xF; 0.15, ret 3; 0.1, ret 5; 0.2, int_g 0 15 ]
;;

(* ------------------------------------------------------------------------------------ *)
(* Stimulus *)

let sm_g = int_g 0 3

(* One event at [cycle], as a list (a pin pulse is two events). *)
let event_g ?(lcu = false) ~len ~cycles (cycle : int) : (int * Case.event) list G.t =
  let single e = ret [ cycle, e ] in
  let kinds =
    [ (* pad changes: single pins and pulses are the common ones *)
      G.map (G.both (int_g 0 31) bool_g) ~f:(fun (p, l) -> [ cycle, Case.Pin_set (p, Bool.to_int l) ])
    ; G.map (G.both (int_g 0 7) bool_g) ~f:(fun (p, l) -> [ cycle, Case.Pin_set (p, Bool.to_int l) ])
    ; bind (int_g 0 7) (fun p ->
        let width = if cycle + 1 < cycles then 1 else 0 in
        ret
          ((cycle, Case.Pin_set (p, 1))
           :: (if width = 1 then [ cycle + 1, Case.Pin_set (p, 0) ] else [])))
    ; G.map w32_g ~f:(fun v -> [ cycle, Case.Ext_pins v ])
    ; G.map enable_g ~f:(fun v -> [ cycle, Case.Sm_enable v ])
    ; bind (G.both sm_g fjoin_g) (fun (sm, fj) ->
        G.map (sm_cfg_g ~len ~fjoin:fj) ~f:(fun c -> [ cycle, Case.Sm_config (sm, c) ]))
    ; G.map w32_g ~f:(fun v -> [ cycle, Case.Sync_bypass v ])
    ; G.map (G.both sm_g w32_g) ~f:(fun (sm, d) -> [ cycle, Case.Tx_push (sm, d) ])
    ; G.map sm_g ~f:(fun s -> [ cycle, Case.Rx_pop s ])
    ; G.map (G.both sm_g (word_g ~len)) ~f:(fun (s, d) -> [ cycle, Case.Instr_write (s, d) ])
    ; G.map (int_g 0 15) ~f:(fun m -> [ cycle, Case.Sm_restart m ])
    ; G.map (int_g 0 15) ~f:(fun m -> [ cycle, Case.Clkdiv_restart m ])
    ; G.map (int_g 0 15) ~f:(fun m -> [ cycle, Case.Fifo_flush m ])
    ; G.map (int_g 0 255) ~f:(fun m -> [ cycle, Case.Irq_clear m ])
    ; G.map (int_g 0 255) ~f:(fun m -> [ cycle, Case.Irq_force m ])
    ; G.map w32_g ~f:(fun m -> [ cycle, Case.Fdebug_clear m ])
    ; G.map w32_g ~f:(fun m -> [ cycle, Case.Fdebug_set m ])
    ; (* a clear and a set of FDEBUG in one cycle (H8: the set wins) *)
      bind (G.both w32_g w32_g) (fun (c, st) -> ret [ cycle, Case.Fdebug_clear c; cycle, Case.Fdebug_set st ])
    ; G.map (G.both (int_g 0 63) (word_g ~len:32)) ~f:(fun (a, d) -> [ cycle, Case.Imem_write (a, d) ])
    ; (* PAGE changes mid-run (engine.md 9) *)
      G.map (G.both sm_g (int_g 0 1)) ~f:(fun (sm, p) -> [ cycle, Case.Sm_ext (sm, p) ])
    ; (* PAGE and an IMEM write in one cycle, at {page, PC} for a small PC (engine.md F7: the page
         presented in this cycle decides which word is the fetch address) *)
      G.map
        (G.both (G.both sm_g (int_g 0 1)) (G.both (int_g 0 3) (word_g ~len:32)))
        ~f:(fun ((sm, p), (k, d)) ->
          [ cycle, Case.Sm_ext (sm, p); cycle, Case.Imem_write ((p * 32) + k, d) ])
    ; G.map sm_g ~f:(fun s -> [ cycle, Case.Rxf_sel s ])
    ; single Case.Reset_low
    ; (* a HALT level, and a STEP pulse on its own (engine.md 10) *)
      G.map (int_g 0 15) ~f:(fun m -> [ cycle, Case.Halt m ])
    ; G.map (int_g 1 15) ~f:(fun m -> [ cycle, Case.Step m ])
    ]
  in
  let lcu_kinds =
    [ (* host LCU register writes (lcu.md 2, 3): CFG, POLY, RXCFG and CRC, random data *)
      G.map (G.both (G.both sm_g (int_g 0 3)) w32_g) ~f:(fun ((sm, reg), d) ->
        [ cycle, Case.Lcu_write (sm, reg, d) ])
    ; (* LCU_CFG with random fields; the enables and CLR come from SET LCU in programs *)
      G.map (G.both sm_g (int_g 0 0xFFFFFF)) ~f:(fun (sm, d) ->
        [ cycle, Case.Lcu_write (sm, 0, d) ])
    ; G.map (int_g 0 4) ~f:(fun k -> [ cycle, Case.Dbg_sel (if k = 0 then 0 else 6 + k) ])
    ]
  in
  G.union (if lcu then kinds @ lcu_kinds else kinds)
;;

(* One step of a debug episode at [cy]: mostly a STEP, sometimes a forced instruction (which runs
   while halted, engine.md 10), a PAGE change, a HALT change, or nothing. *)
let episode_event_g ~len ~cy : (int * Case.event) list G.t =
  weighted
    [ 0.6, G.map (int_g 1 15) ~f:(fun m -> [ cy, Case.Step m ])
    ; 0.15, G.map (G.both sm_g (word_g ~len)) ~f:(fun (s, d) -> [ cy, Case.Instr_write (s, d) ])
    ; 0.08, G.map (int_g 0 15) ~f:(fun m -> [ cy, Case.Halt m ])
    ; 0.07, G.map (G.both sm_g (int_g 0 1)) ~f:(fun (sm, p) -> [ cy, Case.Sm_ext (sm, p) ])
    ; 0.1, ret []
    ]
;;

(* A debug episode: HALT on a random set of SMs, then a run of STEPs with gaps of 1 to 5 cycles,
   so that the halted programs step (one tick per STEP), with forced instructions and PAGE changes
   in between. Half of the episodes release HALT after the last STEP. *)
let episode_g ~len ~cycles : (int * Case.event) list G.t =
  let ( let* ) x f = bind x f in
  let* c0 = int_g 0 (max 0 (cycles - 2)) in
  let* hm = int_g 1 15 in
  let* n = int_g 1 12 in
  let* gaps = G.all (List.init n (fun _ -> int_g 1 5)) in
  let times =
    List.rev
      (snd
         (List.fold_left
            (fun (cur, acc) g ->
              let cur = cur + g in
              cur, cur :: acc)
            (c0, [])
            gaps))
  in
  let* evs = G.all (List.map (fun cy -> episode_event_g ~len ~cy) times) in
  let last = List.fold_left max c0 times in
  let* release = weighted [ 0.5, ret []; 0.5, ret [ last + 1, Case.Halt 0 ] ] in
  ret (((c0, Case.Halt hm) :: List.concat evs) @ release)
;;

let events_g ~lcu ~len ~cycles : (int * Case.event) list G.t =
  bind (int_g 0 80) (fun n ->
    G.map (G.all (List.init n (fun _ -> bind (int_g 0 (cycles - 1)) (fun cy -> event_g ~lcu ~len ~cycles cy))))
      ~f:List.concat)
;;

(* ------------------------------------------------------------------------------------ *)
(* LCU stimulus (block 5, lcu.md). Each case with [lcu] sets up every SM's LCU registers,
   enables RX with a forced set lcu, and drives encoded frames into the RX pin. The encoder only
   makes stimulus: both models see the same pins, so the lockstep does not depend on it being
   exact. Bit flips give stuffing errors; random pad events add noise. *)

(* LCU_CFG from its fields (lcu.md 2, DESIGN 10.1). *)
let lcu_cfg_word ~tx_code ~nrzi_ones ~manch_inv ~tx_diff ~stuff_n ~stuff_same ~rx_code ~se0
    ~crc_dir ~crc_w ~refl ~init_ones ~resync ~idle_bits =
  tx_code lor (nrzi_ones lsl 2) lor (manch_inv lsl 3) lor (tx_diff lsl 4) lor (stuff_n lsl 5)
  lor (stuff_same lsl 8) lor (rx_code lsl 9) lor (se0 lsl 11) lor (crc_dir lsl 12)
  lor ((crc_w - 1) lsl 13) lor (refl lsl 18) lor (init_ones lsl 19) lor (resync lsl 20)
  lor (idle_bits lsl 21)
;;

(* Stuffing and line coding of a frame (lcu.md 4.5, 4.4). Returns the idle level and one list of
   sub-levels per line bit (one for NRZ and NRZI, two for Manchester). *)
let lcu_frame_encode ~code ~nrzi_ones ~manch_inv ~stuff_n ~stuff_same bits =
  let out = ref [] in
  let emit b = out := b :: !out in
  let v = ref 0 in
  let len = ref 0 in
  List.iter
    (fun b ->
      emit b;
      if stuff_n > 0
      then
        if stuff_same = 0
        then (
          if b = 1 then incr len else len := 0;
          if !len >= stuff_n
          then (
            emit 0;
            len := 0))
        else (
          if !len > 0 && b = !v then incr len
          else (
            v := b;
            len := 1);
          if !len >= stuff_n
          then (
            let s = 1 - !v in
            emit s;
            v := s;
            len := 1)))
    bits;
  let line = List.rev !out in
  let lv = ref 1 in
  let segs =
    List.map
      (fun b ->
        if code = 2
        then (
          let h = b lxor manch_inv in
          [ 1 - h; h ])
        else if code = 1
        then (
          if b = nrzi_ones then lv := 1 - !lv;
          [ !lv ])
        else [ b ])
      line
  in
  (if code = 2 then 0 else 1), segs
;;

(* Pin events of one frame. Times are in 1/16 cycle (PERIOD is 16.4 fixed point, lcu.md 2): bit
   b of the frame starts at start16 + b * per16, and a Manchester bit has two halves. [jit] makes
   each edge move by -1, 0 or +1 cycle with probability [jit_p], never to the cycle of the
   previous event. *)
let lcu_frame_events ~pin ~per16 ~start ~code ~jit_p ~rng (idle, segs) : (int * Case.event) list =
  let nsub = if code = 2 then 2 else 1 in
  let evs = ref [ start - 1, Case.Pin_set (pin, idle) ] in
  let cur = ref idle in
  let last = ref (start - 1) in
  let k = ref 0 in
  List.iter
    (fun seg ->
      List.iter
        (fun l ->
          (* the sub-bit index [!k] within the frame, and the time of its start *)
          if l <> !cur
          then (
            let t16 = (start * 16) + (!k * per16 / nsub) in
            let j = if Random.State.float rng 1.0 < jit_p then Random.State.int rng 3 - 1 else 0 in
            let c = max (!last + 1) ((t16 / 16) + j) in
            evs := (c, Case.Pin_set (pin, l)) :: !evs;
            last := c;
            cur := l);
          incr k)
        seg)
    segs;
  List.rev !evs
;;

let lcu_stim_g ~num_sms ~cycles : (int * Case.event) list G.t =
  let ( let* ) x f = bind x f in
  let* pin = int_g 0 7 in
  (* TX profile (about a third of the LCU cases): STUFF_EN and CRC_EN on, CRC_DIR 0, every TX code,
     STUFF_N 1 to 7, and a coded OUT stream fed by host TX words with long runs (all ones, all
     zeros, 0xFFFF0000 or random), so stuff bits, TX runs and the TX CRC are exercised. *)
  let* tx_profile = weighted [ 0.33, ret true; 0.67, ret false ] in
  (* PERIOD: usually 32 to 48 cycles, sometimes large (up to about 2000 cycles), with a random
     fraction in 1/16 cycle (lcu.md 2). Frames are short at large PERIOD, so a case stays bounded. *)
  let* large = weighted [ 0.75, ret false; 0.25, ret true ] in
  let* per_int = if large then int_g 64 2000 else int_g 32 48 in
  let* frac = int_g 0 15 in
  let per16 = (per_int * 16) + frac in
  let* code = int_g 0 2 in
  let* nrzi_ones = int_g 0 1 in
  let* manch_inv = int_g 0 1 in
  let* tx_code = if tx_profile then int_g 0 3 else weighted [ 0.2, ret 0; 0.2, ret 1; 0.6, ret 2 ] in
  let* tx_diff = int_g 0 1 in
  let* stuff_n = if tx_profile then int_g 1 7 else weighted [ 0.2, ret 0; 0.8, int_g 1 7 ] in
  let* stuff_same = int_g 0 1 in
  let* se0 = int_g 0 1 in
  let* crc_dir = if tx_profile then ret 0 else int_g 0 1 in
  let* crc_w = int_g 1 32 in
  let* refl = int_g 0 1 in
  let* init_ones = int_g 0 1 in
  let* resync = int_g 0 1 in
  let* idle_bits = int_g 0 7 in
  let* poly = int_g 0 0xFFFF_FFFF in
  let* imm = if tx_profile then ret 15 else weighted [ 0.5, ret 14; 0.5, int_g 8 15 ] in
  let cfg =
    lcu_cfg_word ~tx_code ~nrzi_ones ~manch_inv ~tx_diff ~stuff_n ~stuff_same ~rx_code:code
      ~se0 ~crc_dir ~crc_w ~refl ~init_ones ~resync ~idle_bits
  in
  let rxcfg = (per16 lsl 8) lor pin in
  (* Jitter (lcu.md 4.6): NRZ and NRZI with RX_RESYNC at PERIOD 40 and up; Manchester at PERIOD 64
     and up, where the margin is far wider than one cycle. *)
  let* jit_on = int_g 0 1 in
  let jit_p =
    if jit_on = 1 && resync = 1 && code <> 2 && per_int >= 40 then 0.3
    else if jit_on = 1 && code = 2 && per_int >= 64 then 0.2
    else 0.0
  in
  let rng = Random.State.make [| per16; code; pin |] in
  (* Setup: one host write per cycle (Case allows one LCU write a cycle), cycles 0 to 3n-1. *)
  let writes =
    List.concat (List.init num_sms (fun sm ->
      [ sm, 0, cfg; sm, 1, poly; sm, 2, rxcfg ]))
  in
  let setup = List.mapi (fun k (sm, reg, d) -> k, Case.Lcu_write (sm, reg, d)) writes in
  (* RX enabled by a forced SET LCU (RX_EN is bit 3 of imm5), in cycles 12 onward. *)
  let enables =
    List.init num_sms (fun sm ->
      12 + sm, Case.Instr_write (sm, Isa.encode (Isa.Set { delay_side = 0; dest = Set_lcu; data = imm })))
  in
  let* nframes = int_g 1 3 in
  let* frames =
    G.all
      (List.init nframes (fun _ ->
         let* n = if large then int_g 4 6 else int_g 4 32 in
         let* bits = G.list_with_length (int_g 0 1) ~length:n in
         let* flip = weighted [ 0.6, ret (-1); 0.4, int_g 0 (n - 1) ] in
         let* gap = int_g 20 80 in
         ret (bits, flip, gap)))
  in
  let start = ref 24 in
  let frame_evs =
    List.concat_map
      (fun (bits, flip, gap) ->
        let bits = List.mapi (fun i b -> if i = flip then 1 - b else b) bits in
        let len = List.length bits * per_int + (gap / 2) in
        let fits = !start + len < cycles - 4 in
        let evs =
          if fits
          then
            lcu_frame_events ~pin ~per16 ~start:!start ~code ~jit_p ~rng
              (lcu_frame_encode ~code ~nrzi_ones ~manch_inv ~stuff_n ~stuff_same bits)
          else []
        in
        if fits then start := !start + (List.length bits * per_int) + gap;
        evs)
      frames
  in
  (* Noise bursts (lcu.md 4.6): the pin is toggled for 1 to 3 cycles at a few random cycles. *)
  let* nnoise = weighted [ 0.7, ret 0; 0.3, int_g 1 3 ] in
  let* noise =
    G.all
      (List.init nnoise (fun _ ->
         let* c = int_g 24 (max 25 (cycles - 8)) in
         let* w = int_g 1 3 in
         ret
           (List.concat (List.init w (fun k ->
              [ c + k, Case.Pin_set (pin, Random.State.int rng 2) ])))))
  in
  (* CLR mid-frame, and a host CRC write in the same cycle as that SET LCU with CLR (lcu.md 4.1,
     2): the write must lose to the CLR's CRC initial value, the CLR must not lose its enables. *)
  let* clr_on = weighted [ 0.6, ret false; 0.4, ret true ] in
  let* clr_c = int_g 40 (max 41 (cycles - 8)) in
  let* crc_d = int_g 0 0xFFFF_FFFF in
  let* clr_imm = int_g 0 15 in
  let clr =
    if clr_on
    then
      [ clr_c, Case.Instr_write (0, Isa.encode (Isa.Set { delay_side = 0; dest = Set_lcu; data = 16 lor clr_imm }))
      ; clr_c, Case.Lcu_write (0, 3, crc_d) ]
    else []
  in
  (* Forced IN PINS, 32, on every cycle of a random window on random SMs: the pins (including the
     virtual pins 24 to 28 of lcu.md 4.7, e.g. STUFF_DUE) are sampled into ISR, which the lockstep
     compares every cycle, so a pin that is high for one cycle still reaches the comparison. *)
  let* wstart = int_g 20 (max 20 (cycles - 1)) in
  let* wlen = int_g 64 200 in
  let* samples =
    G.all
      (List.init (min wlen (max 0 (cycles - wstart))) (fun k ->
         let* sm = int_g 0 (num_sms - 1) in
         ret (wstart + k, Case.Instr_write (sm, Isa.encode (Isa.In { delay_side = 0; source = In_pins; bit_count = 32 })))))
  in
  (* Host TX pushes at random cycles, so an autopull or a program's PULL can load the OSR with
     data for the coded OUTs (their stuff bits, lcu.md 4.5). *)
  let samples = if tx_profile then [] else samples in
  (* IN LCU, 32 on SM 0 at one to three random cycles: the staging register is nearly full in most
     cases (overruns), so the full-width IN LCU reads it, and it is counted in every run. *)
  let* nin = int_g 1 3 in
  let* in_lcu32 =
    G.all
      (List.init nin (fun _ ->
         let* c = int_g 30 (max 31 (cycles - 10)) in
         ret (c, Case.Instr_write (0, Isa.encode (Isa.In { delay_side = 0; source = In_lcu; bit_count = 32 })))))
  in
  let* npush = int_g 2 10 in
  let* pushes =
    if tx_profile
    then
      (* one TX word every 16 cycles on SM 0, each with a run-heavy pattern *)
      G.all
        (List.init ((cycles - 28) / 16) (fun k ->
           let c = 20 + (16 * k) in
           let* pat = int_g 0 3 in
           let* d = int_g 0 0xFFFF_FFFF in
           let w = match pat with 0 -> 0xFFFF_FFFF | 1 -> 0 | 2 -> 0xFFFF_0000 | _ -> d in
           ret (c, Case.Tx_push (0, w))))
    else
      G.all
        (List.init npush (fun _ ->
           let* c = int_g 20 (max 21 (cycles - 8)) in
           let* sm = int_g 0 (num_sms - 1) in
           let* d = int_g 0 0xFFFF_FFFF in
           ret (c, Case.Tx_push (sm, d))))
  in
  (* TX profile: a coded OUT PINS 1 on every second cycle from 30 (SM 0), which the autopull feeds,
     then MOV OSR, CRC near the end (the TX CRC, lcu.md 4.4). The cycles are kept odd or even
     apart from the MOV, and the MOV takes an odd cycle of its own. *)
  let tx_outs =
    if tx_profile
    then (
      let out = Isa.encode (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }) in
      let n = (cycles - 60) / 2 in
      let outs = List.init n (fun k -> (30 + (2 * k), Case.Instr_write (0, out))) in
      let mc = cycles - 25 in
      let mc = if (mc - 30) mod 2 = 0 then mc + 1 else mc in
      outs
      @ [ mc, Case.Instr_write (0, Isa.encode (Isa.Mov { delay_side = 0; dest = Mov_osr; op = Op_none; source = Ms_crc })) ])
    else []
  in
  ret (in_lcu32 @ setup @ enables @ frame_evs @ List.concat noise @ clr @ samples @ pushes @ tx_outs)
;;

(* ------------------------------------------------------------------------------------ *)
(* Whole cases *)

let case_g_with ~lcu : Case.t G.t =
  let ( let* ) x f = bind x f in
  let ( let+ ) x f = G.map x ~f in
  let* len = int_g 1 32 in
  let* num_sms = int_g 1 4 in
  let* prog = program_g ~lcu len in
  (* A second program in page 1, at IMEM words 32 and up (engine.md 9). *)
  let* len1 = int_g 1 32 in
  let* prog1 = program_g ~lcu len1 in
  let* page0 =
    weighted
      [ 0.6, ret []
      ; 0.4, G.map (G.all (List.init 4 (fun _ -> int_g 0 1))) ~f:(fun ps ->
          List.mapi (fun sm p -> 0, Case.Sm_ext (sm, p)) ps)
      ]
  in
  let* initial = G.all (List.init 4 (fun _ -> let* fj = fjoin_g in sm_cfg_g ~len ~fjoin:fj)) in
  (* LCU cases: autopull with a pull threshold of 8, so the OSR refills from the host TX pushes of
     [lcu_stim_g] and coded OUTs take data bits (their stuff bits, lcu.md 4.5). *)
  let initial =
    if lcu
    then
      List.map
        (fun (s : Case.sm_cfg) ->
          { s with Case.shiftctrl = (s.Case.shiftctrl land lnot ((1 lsl 17) lor (0x1F lsl 25))) lor (1 lsl 17) lor (8 lsl 25) })
        initial
    else initial
  in
  let* cycles = if lcu then int_g 400 3000 else int_g 20 300 in
  (* Most cases enable an SM at cycle 0, so the program runs from the start. *)
  let* enable0 =
    weighted [ 0.85, G.map enable_g ~f:(fun v -> [ 0, Case.Sm_enable v ]); 0.15, ret [] ]
  in
  let* sync = weighted [ 0.4, ret 0; 0.2, ret 0xFFFF_FFFF; 0.2, w32_g; 0.2, int_g 0 0xFF ] in
  (* One mid-run reset in about one case in six. *)
  let* resets =
    weighted [ 0.85, ret []; 0.15, G.map (int_g 1 (max 1 (cycles - 2))) ~f:(fun c -> [ c, Case.Reset_low ]) ]
  in
  (* Zero to two debug episodes per case (HALT and STEP, engine.md 10). *)
  let* episodes =
    bind (int_g 0 2) (fun k -> G.map (G.all (List.init k (fun _ -> episode_g ~len ~cycles))) ~f:List.concat)
  in
  let* events = events_g ~lcu ~len ~cycles in
  let+ lcu_ev = if lcu then lcu_stim_g ~num_sms ~cycles else ret [] in
  let imem = Array.make Case.imem_words 0 in
  List.iteri (fun i w -> imem.(i) <- w) prog;
  List.iteri (fun i w -> imem.(32 + i) <- w) prog1;
  Case.normalise
    { num_sms
    ; imem
    ; initial = Array.of_list initial
    ; initial_sync = sync
    ; cycles
    ; events = enable0 @ page0 @ resets @ events @ episodes @ lcu_ev
    ; lcu
    }
;;

let case_g : Case.t G.t = case_g_with ~lcu:false

let generator : Case.t G.t = case_g

(* LCU cases: the LCU built in (lcu = true) and the LCU stimulus of [lcu_stim_g]. *)
let case_lcu_g : Case.t G.t = case_g_with ~lcu:true

(* ------------------------------------------------------------------------------------ *)
(* Shrinking. Candidates are smaller cases; each is normalised before it is run. The
   greedy search accepts a candidate only if [score] drops, so it always ends. *)

let popcount x =
  let rec go x acc = if x = 0 then acc else go (x land (x - 1)) (acc + 1) in
  go (x land 0xFFFF_FFFF) 0
;;

let event_bits (ev : Case.event) =
  match ev with
  | Case.Ext_pins v | Sync_bypass v -> popcount v
  | Pin_set (p, l) -> p + l
  | Sm_enable v -> popcount v
  | Sm_config (sm, c) ->
    sm + popcount c.Case.clkdiv + popcount c.execctrl + popcount c.shiftctrl + popcount c.pinctrl
  | Tx_push (sm, d) | Instr_write (sm, d) -> sm + popcount d
  | Rx_pop sm -> sm
  | Sm_restart m | Clkdiv_restart m | Fifo_flush m | Irq_clear m | Irq_force m | Fdebug_clear m ->
    popcount m
  | Imem_write (a, d) -> a + popcount d
  | Sm_ext (sm, p) -> sm + p
  | Rxf_sel sm -> sm
  | Fdebug_set m -> popcount m
  | Reset_low -> 0
  | Halt m | Step m -> popcount m
  | Lcu_write (sm, reg, d) -> sm + reg + popcount d
  | Dbg_sel v -> popcount v
;;

let nondefault_regs (c : Case.t) =
  Array.fold_left
    (fun acc (s : Case.sm_cfg) ->
      let d = Case.default_cfg in
      acc
      + (if s.clkdiv <> d.clkdiv then 1 else 0)
      + (if s.execctrl <> d.execctrl then 1 else 0)
      + (if s.shiftctrl <> d.shiftctrl then 1 else 0)
      + if s.pinctrl <> d.pinctrl then 1 else 0)
    0 c.Case.initial
;;

(* Lexicographic: fewer events, shorter, fewer non-zero words, fewer non-default config
   registers, fewer set bits in the payloads. *)
let score (c : Case.t) =
  ( List.length c.Case.events
  , c.Case.cycles
  , Array.fold_left (fun a w -> if w <> 0 then a + 1 else a) 0 c.Case.imem
  , nondefault_regs c
  , List.fold_left (fun a (_, ev) -> a + event_bits ev) 0 c.Case.events
    + Array.fold_left (fun a w -> a + popcount w) 0 c.Case.imem )
;;

(* A NOP for shrinking: MOV Y, Y (a legal instruction that does nothing visible). *)
let nop_word = Isa.encode (Isa.Mov { delay_side = 0; dest = Mov_y; op = Op_none; source = Ms_y })

let shrink_event (ev : Case.event) : Case.event list =
  match ev with
  | Case.Ext_pins v when v <> 0 -> [ Case.Ext_pins 0 ]
  | Case.Pin_set (p, 1) -> [ Case.Pin_set (p, 0) ]
  | Case.Tx_push (sm, d) when d <> 0 -> [ Case.Tx_push (sm, 0) ]
  | Case.Instr_write (sm, d) when d <> 0 -> [ Case.Instr_write (sm, 0); Case.Instr_write (sm, nop_word) ]
  | Case.Imem_write (a, d) when d <> 0 -> [ Case.Imem_write (a, 0); Case.Imem_write (a, nop_word) ]
  | Case.Sync_bypass v when v <> 0 -> [ Case.Sync_bypass 0 ]
  | Case.Irq_force m when m <> 0 -> [ Case.Irq_force 0 ]
  | Case.Irq_clear m when m <> 0 -> [ Case.Irq_clear 0 ]
  | Case.Fdebug_clear m when m <> 0 -> [ Case.Fdebug_clear 0 ]
  | Case.Fdebug_set m when m <> 0 -> [ Case.Fdebug_set 0 ]
  | Case.Sm_ext (sm, p) when p <> 0 -> [ Case.Sm_ext (sm, 0) ]
  | Case.Rxf_sel s when s <> 0 -> [ Case.Rxf_sel 0 ]
  | Case.Halt m when m <> 0 -> [ Case.Halt 0 ]
  | Case.Step m when m <> 0 -> [ Case.Step 0 ]
  | Case.Sm_config (sm, c) ->
    let d = Case.default_cfg in
    (* whole config to default, then one register at a time *)
    [ Case.Sm_config (sm, d)
    ; Case.Sm_config (sm, { c with clkdiv = d.clkdiv })
    ; Case.Sm_config (sm, { c with execctrl = d.execctrl })
    ; Case.Sm_config (sm, { c with shiftctrl = d.shiftctrl })
    ; Case.Sm_config (sm, { c with pinctrl = d.pinctrl })
    ]
  | _ -> []
;;

let shrink_case (c : Case.t) : Case.t Sequence.t =
  let open Sequence in
  let evs = c.Case.events in
  let n = List.length evs in
  let drop_range lo hi = List.filteri (fun i _ -> i < lo || i >= hi) evs in
  (* Delta debugging: remove chunks of decreasing size, then single events. *)
  let chunk_sizes =
    let rec go k acc = if k < 1 then acc else go (k / 2) (if List.mem k acc then acc else k :: acc) in
    go (max 1 (n / 2)) []
  in
  let drops =
    List.concat_map
      (fun k ->
        List.init ((n + k - 1) / k) (fun j -> j * k)
        |> List.map (fun lo -> { c with Case.events = drop_range lo (min n (lo + k)) }))
      chunk_sizes
  in
  (* Earlier cycles: halve each event's cycle, or move it one cycle earlier. *)
  (* The last SM_ENABLE moved to cycle 0 or halfway: enables gate every later event. *)
  let last_enable =
    List.fold_left
      (fun acc (i, (cy, ev)) ->
        match (ev, acc) with
        | Case.Sm_enable _, Some (_, cy') when cy' >= cy -> acc
        | Case.Sm_enable _, _ -> Some (i, cy)
        | _ -> acc)
      None
      (List.mapi (fun i e -> (i, e)) evs)
  in
  let enable_moves =
    match last_enable with
    | None -> []
    | Some (i, cy) ->
      List.filter_map
        (fun cy' ->
          if cy' >= cy || cy' < 0
          then None
          else
            Some
              { c with
                Case.events =
                  List.mapi (fun j (c0, e) -> if i = j then (cy', e) else (c0, e)) evs
              })
        (List.sort_uniq Stdlib.compare [ 0; cy / 2 ])
  in
  let moves =
    enable_moves
    @ List.concat
      (List.mapi
         (fun i (cy, ev) ->
           if cy = 0
           then []
           else
             List.map
               (fun cy' ->
                 { c with
                   Case.events = List.mapi (fun j e -> if i = j then cy', ev else e) evs
                 })
               (List.sort_uniq Stdlib.compare [ cy / 2; cy - 1 ]))
         evs)
  in
  (* Idle prefix: shift every event to start at cycle 0 and cut the cycles. *)
  let trim =
    match evs with
    | [] -> []
    | _ ->
      let m = List.fold_left (fun a (cy, _) -> min a cy) max_int evs in
      if m > 0
      then
        [ { c with
            Case.cycles = max 1 (c.Case.cycles - m)
          ; events = List.map (fun (cy, ev) -> cy - m, ev) evs
          }
        ]
      else []
  in
  let replace_each =
    List.concat
      (List.mapi
         (fun i (cy, ev) ->
           List.map
             (fun ev' ->
               { c with Case.events = List.mapi (fun j e -> if i = j then cy, ev' else e) evs })
             (shrink_event ev))
         evs)
  in
  let shorter =
    if c.Case.cycles > 1
    then
      [ { c with
          Case.cycles = max 1 (c.Case.cycles / 2)
        ; events = List.filter (fun (cy, _) -> cy < max 1 (c.Case.cycles / 2)) evs
        }
      ]
    else []
  in
  let fewer_sms = if c.Case.num_sms > 1 then [ { c with Case.num_sms = c.Case.num_sms - 1 } ] else [] in
  let imem_words =
    List.concat
      (List.init Case.imem_words (fun i ->
         let w = c.Case.imem.(i) in
         if w = 0
         then []
         else (
           let zero = Array.copy c.Case.imem in
           zero.(i) <- 0;
           let nop = Array.copy c.Case.imem in
           nop.(i) <- nop_word;
           [ { c with Case.imem = zero }; { c with Case.imem = nop } ])))
  in
  let initial_regs =
    List.concat
      (List.init 4 (fun i ->
         let s = c.Case.initial.(i) in
         let d = Case.default_cfg in
         let with_ f =
           let initial = Array.copy c.Case.initial in
           initial.(i) <- f;
           { c with Case.initial }
         in
         List.filter_map
           (fun (cur, def, f) -> if cur = def then None else Some (with_ (f def)))
           [ s.clkdiv, d.clkdiv, (fun v -> { s with clkdiv = v })
           ; s.execctrl, d.execctrl, (fun v -> { s with execctrl = v })
           ; s.shiftctrl, d.shiftctrl, (fun v -> { s with shiftctrl = v })
           ; s.pinctrl, d.pinctrl, (fun v -> { s with pinctrl = v })
           ]))
  in
  let sync0 = if c.Case.initial_sync <> 0 then [ { c with Case.initial_sync = 0 } ] else [] in
  of_list
    (List.concat
       [ trim
       ; drops
       ; shorter
       ; fewer_sms
       ; imem_words
       ; initial_regs
       ; sync0
       ; moves
       ; replace_each
       ])
;;

let shrinker : Case.t S.t = S.create shrink_case

(* ------------------------------------------------------------------------------------ *)
(* Search *)

type search_result =
  | Passed of { count : int; total_cycles : int; seconds : float }
  | Failed of
      { index : int (** which generated case failed (0-based) *)
      ; case : Case.t (** the shrunk case, normalised *)
      ; failure : Lockstep.failure
      ; shrink_steps : int
      }

(* Greedy shrinking: take the first candidate that still fails and scores lower, repeat.
   [limit] bounds the candidates tried in total. *)
(* Port base name without the SM index: dbg_pc0 and dbg_pc1 are the same port. *)
let port_base name =
  let rec strip s =
    let n = String.length s in
    if n > 0 && s.[n - 1] >= '0' && s.[n - 1] <= '9' then strip (String.sub s 0 (n - 1)) else s
  in
  strip name
;;

(* A shrunk case must still fail on the same port, or it is a different failure. *)
let same_port (a : Lockstep.failure) (b : Lockstep.failure) = port_base a.Lockstep.port = port_base b.Lockstep.port

let shrink_failing ~check ~limit (c : Case.t) (f : Lockstep.failure) =
  let tried = ref 0 in
  let rec go c f steps =
    let s0 = score c in
    let next =
      Sequence.find_map (shrink_case c) ~f:(fun cand ->
        if !tried >= limit
        then None
        else (
          let cand = Case.normalise cand in
          if Stdlib.compare (score cand) s0 >= 0
          then None
          else (
            incr tried;
            match check cand with
            | Lockstep.Fail f' when same_port f' f -> Some (cand, f', steps + 1)
            | Lockstep.Fail _ | Lockstep.Pass _ -> None)))
    in
    match next with
    | Some (c', f', steps') -> go c' f' steps'
    | None -> c, f, steps
  in
  go c f 0
;;

(* One generated case, the i-th from [seed], for hand-off files. *)
(* The unbiased case of index [i]. *)
(* A directed LCU case for STUFF_DUE (lcu.md 4.5, pin 28): Manchester TX with STUFF_N 1 and STUFF_EN
   and TXCODE_EN set, so STUFF_DUE is high in the first half of every bit that follows a run, and
   the pins are sampled in the cycles between the coded OUTs. A mutant that moves STUFF_DUE to the
   other half is caught on the first sample, not by chance. *)
let directed_stuff_due ~num_sms : Case.t =
  let cfg = { Case.clkdiv = 0x10000; execctrl = 0x1F000; shiftctrl = 0x000C_0000; pinctrl = 0x1400_0000 } in
  let lcfg = lcu_cfg_word ~tx_code:2 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:1 ~stuff_same:0
      ~rx_code:0 ~se0:0 ~crc_dir:0 ~crc_w:8 ~refl:0 ~init_ones:0 ~resync:0 ~idle_bits:0 in
  let setup =
    List.concat (List.init num_sms (fun sm ->
      [ (3 * sm), Case.Lcu_write (sm, 0, lcfg); (3 * sm) + 1, Case.Lcu_write (sm, 2, (32 * 16) lsl 8) ]))
  in
  let enable =
    List.init num_sms (fun sm ->
      12 + sm, Case.Instr_write (sm, Isa.encode (Isa.Set { delay_side = 0; dest = Set_lcu; data = 6 })))
  in
  (* one forced OUT PINS 1 every 4 cycles, and IN PINS, 32 on the other cycles *)
  let outs = List.init 20 (fun k -> 30 + (4 * k), Case.Instr_write (0, Isa.encode (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }))) in
  let samples =
    List.filter_map
      (fun cy ->
        if cy >= 20 && (cy - 30) mod 4 <> 0 && cy < 130
        then Some (cy, Case.Instr_write (0, Isa.encode (Isa.In { delay_side = 0; source = In_pins; bit_count = 32 })))
        else None)
      (List.init 130 (fun c -> c))
  in
  Case.normalise
    { Case.num_sms
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 3
    ; cycles = 160
    ; events =
        setup @ enable @ outs @ samples
        (* a TX word into the OSR (PULL NOBLOCK at cycle 26, outside the sample window), so the OUTs
           take data bits instead of stalling on an empty OSR; alternating 1s and 0s give a stuff
           bit after every data bit *)
        @ [ 25, Case.Tx_push (0, 0xAAAA_AAAA)
          ; 26, Case.Instr_write (0, Isa.encode (Isa.Pull { delay_side = 0; if_empty = false; block = false })) ]
    }
;;

(* Two directed NRZ cases for the TX run and the OSR of a stuff OUT (lcu.md 4.4, 4.5). Both use
   STUFF_N 1 and STUFF_SAME 0 on SM 0, with a PULL NOBLOCK that loads the OSR from a TX word, and
   coded OUT PINS 1 on fixed cycles.

   [directed_tx_run_gate]: STUFF_EN is off for the first OUTs (TXCODE_EN only) and on from cycle 50.
   TX run tracking moves only with STUFF_EN, so the first OUT with STUFF_EN on sees an empty run and
   sends its data bit with no stuff bit. A mutant that keeps tracking the run while STUFF_EN is off
   sends a stuff bit there.

   [directed_stuff_osr]: STUFF_EN on from the start, data 0xAAAAAAAA: a stuff bit follows every 1.
   A stuff OUT must not take a bit from the OSR, so the data bits come out unchanged. *)
let directed_nrz_stuff ~phase2 ~num_sms:_ : Case.t =
  let cfg = { Case.clkdiv = 0x10000; execctrl = 0x1F000; shiftctrl = 0x000C_0000; pinctrl = 0x1400_0000 } in
  let lcfg = lcu_cfg_word ~tx_code:0 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:1 ~stuff_same:0
      ~rx_code:0 ~se0:0 ~crc_dir:0 ~crc_w:8 ~refl:0 ~init_ones:0 ~resync:0 ~idle_bits:0 in
  let set imm = Isa.encode (Isa.Set { delay_side = 0; dest = Set_lcu; data = imm }) in
  let out = Isa.encode (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }) in
  let pull = Isa.encode (Isa.Pull { delay_side = 0; if_empty = false; block = false }) in
  let outs at = List.map (fun c -> c, Case.Instr_write (0, out)) at in
  let events =
    [ 0, Case.Lcu_write (0, 0, lcfg)
    ; 12, Case.Instr_write (0, set (if phase2 then 4 else 6))
    ; 25, Case.Tx_push (0, if phase2 then 0xFFFF_FFFF else 0xAAAA_AAAA)
    ; 26, Case.Instr_write (0, pull) ]
    @ outs [ 30; 34; 38; 42 ]
    @ (if phase2
       then [ 50, Case.Instr_write (0, set 6) ] @ outs [ 54; 58; 62; 66; 70 ]
       else outs [ 46; 50; 54; 58 ])
  in
  Case.normalise
    { Case.num_sms = 1
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 3
    ; cycles = 120
    ; events
    }
;;

let directed_tx_run_gate () = directed_nrz_stuff ~phase2:true ~num_sms:1
let directed_stuff_osr () = directed_nrz_stuff ~phase2:false ~num_sms:1

(* Directed SE0 read timing (lcu.md 4.7, 3): RX_PIN 3 and RX_PIN+1 are driven low, then 4 high
   (cycles 10 to 19), then 3 high (30 to 39), with RX_SE0_EN, on SM0. Every cycle an in pins, 32
   instruction runs, so pin 24 as the instruction sees it is in ISR and dbg_word (dbg_sel 7) bit 28
   is compared with it. [bypass] sets the pins' sync bypass. *)
let directed_se0_read ~bypass : Case.t =
  let cfg = { Case.clkdiv = 0x10000; execctrl = 0x1F000; shiftctrl = 0x000C_0000; pinctrl = 0x1400_0000 } in
  let lcfg = lcu_cfg_word ~tx_code:0 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:0 ~stuff_same:0
      ~rx_code:0 ~se0:1 ~crc_dir:0 ~crc_w:32 ~refl:0 ~init_ones:0 ~resync:1 ~idle_bits:0 in
  let isr_in = Isa.encode (Isa.In { delay_side = 0; source = In_pins; bit_count = 32 }) in
  let pad_events =
    [ 0, Case.Ext_pins 0
    ; 10, Case.Ext_pins (1 lsl 4)
    ; 20, Case.Ext_pins 0
    ; 30, Case.Ext_pins (1 lsl 3)
    ; 40, Case.Ext_pins 0 ]
  in
  let instr = List.init 58 (fun k -> k + 2, Case.Instr_write (0, isr_in)) in
  Case.normalise
    { Case.num_sms = 1
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = (if bypass then 0xFFFF_FFFF else 0)
    ; cycles = 60
    ; events =
        [ 0, Case.Lcu_write (0, 0, lcfg); 1, Case.Lcu_write (0, 2, (512 lsl 8) lor 3) ]
        @ pad_events @ instr
    }
;;

(* Directed cases for block 5 (lcu.md 4.1, 4.3, ruling 9, ruling 18), on SM 0. Each sets its LCU
   with LCU_CFG and LCU_RXCFG writes and forced instructions, as the cases above do. *)
let directed_cfg ~shiftctrl =
  { Case.clkdiv = 0x10000; execctrl = 0x1F000; shiftctrl; pinctrl = 0x1400_0000 }

let directed_set imm = Isa.encode (Isa.Set { delay_side = 0; dest = Set_lcu; data = imm })
let directed_out = Isa.encode (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 })
let directed_pull = Isa.encode (Isa.Pull { delay_side = 0; if_empty = false; block = false })

(* Ruling 9 (lcu.md 4.4): a raw OUT PINS 1 with CRC_EN feeds the TX CRC when CRC_DIR = 0 and
   not when CRC_DIR = 1. The case sets LCU_POLY (normal form, the CRC-8, CRC-16 or CRC-32
   polynomial, left-aligned as §5 says) and a non-zero LCU_CRC (the host write takes the
   window), then 16 raw OUTs from an OSR loaded with 0xA5C30F5A (LSB first, out_right), then
   MOV ISR, CRC and PUSH to read the CRC back into the RX FIFO. Without a polynomial or a
   non-zero CRC, a feed cannot change the CRC, so the case must set both. *)
let directed_raw_out_crc ~crc_dir ~crc_w ~poly ~init : Case.t =
  let cfg = directed_cfg ~shiftctrl:0x000C_0000 in
  let lcfg =
    lcu_cfg_word ~tx_code:0 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:0 ~stuff_same:0
      ~rx_code:0 ~se0:0 ~crc_dir ~crc_w ~refl:0 ~init_ones:0 ~resync:0 ~idle_bits:0
  in
  let hw v = v lsl (32 - crc_w) in
  let mov_isr_crc = Isa.encode (Isa.Mov { delay_side = 0; dest = Mov_isr; op = Op_none; source = Ms_crc }) in
  let push = Isa.encode (Isa.Push { delay_side = 0; if_full = false; block = true }) in
  let outs = List.init 16 (fun k -> 6 + k, Case.Instr_write (0, directed_out)) in
  Case.normalise
    { Case.num_sms = 1
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 0
    ; cycles = 40
    ; events =
        [ 0, Case.Lcu_write (0, 0, lcfg)
        ; 1, Case.Lcu_write (0, 1, hw poly)
        ; 2, Case.Lcu_write (0, 3, hw init)
        ; 2, Case.Instr_write (0, directed_set 1)
        ; 3, Case.Tx_push (0, 0xA5C3_0F5A)
        ; 4, Case.Instr_write (0, directed_pull)
        ; 23, Case.Instr_write (0, mov_isr_crc)
        ; 24, Case.Instr_write (0, push)
        ; 26, Case.Rxf_sel 0 ]
        @ outs
    }
;;

(* IN LCU (lcu.md 4.3, autopush 4.3). A right or left ISR, autopush at [thresh]. Staging fills
   from a NRZ frame of 24 bits on pin 0 (one bit per 32 cycles, RX_EN with CLR), and an 8-bit IN
   lcu runs every cycle from cycle 40. The bits are not a palindrome per group of 8, so the two
   directions give different words. *)
let directed_in_lcu ~right ~thresh : Case.t =
  let shiftctrl = (if right then 0x000C_0000 else 0x0008_0000) lor (1 lsl 16) lor (thresh lsl 20) in
  let cfg = directed_cfg ~shiftctrl in
  let lcfg =
    lcu_cfg_word ~tx_code:0 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:0 ~stuff_same:0
      ~rx_code:0 ~se0:0 ~crc_dir:0 ~crc_w:32 ~refl:0 ~init_ones:0 ~resync:0 ~idle_bits:0
  in
  let bit_of i =
    let k = i mod 8 in
    if k = 0 || k = 1 || k = 3 || k = 7 then 1 else 0
  in
  let nbits = 24 in
  let in_lcu8 = Isa.encode (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }) in
  let cycles = 6 + (32 * nbits) + 40 in
  Case.normalise
    { Case.num_sms = 1
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 0
    ; cycles
    ; events =
        [ 0, Case.Lcu_write (0, 0, lcfg)
        ; 1, Case.Lcu_write (0, 2, 512 lsl 8)
        ; 2, Case.Instr_write (0, directed_set (8 lor 16)) ]
        @ List.init nbits (fun j -> 6 + (32 * j), Case.Ext_pins (bit_of j))
        @ List.init (cycles - 40) (fun k -> 40 + k, Case.Instr_write (0, in_lcu8))
    }
;;

let directed_in_autopush_threshold () = directed_in_lcu ~right:true ~thresh:8
let directed_in_lcu_left_order () = directed_in_lcu ~right:false ~thresh:8

(* Ruling 18 (lcu.md 4.1, engine.md H3): SM_RESTART in the same cycle as a set lcu keeps the set's
   enables and CLR, and H3 resets the OSR count. [imm] is 16 (CLR only) or 31 (CLR and the four
   enables). The restart is at cycle 10; coded OUTs run before and after it. *)
let directed_restart_set ~imm : Case.t =
  let cfg = directed_cfg ~shiftctrl:0x000C_0000 in
  let lcfg =
    lcu_cfg_word ~tx_code:2 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:1 ~stuff_same:0
      ~rx_code:0 ~se0:0 ~crc_dir:0 ~crc_w:8 ~refl:0 ~init_ones:0 ~resync:0 ~idle_bits:0
  in
  let outs = List.init 20 (fun k -> 6 + k, Case.Instr_write (0, directed_out)) in
  Case.normalise
    { Case.num_sms = 1
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 0
    ; cycles = 40
    ; events =
        [ 0, Case.Lcu_write (0, 0, lcfg)
        ; 2, Case.Instr_write (0, directed_set (1 lor 2 lor 4))
        ; 3, Case.Tx_push (0, 0xAAAA_0F0F)
        ; 4, Case.Instr_write (0, directed_pull)
        ; 10, Case.Sm_restart 1
        ; 10, Case.Instr_write (0, directed_set imm)
        ; 12, Case.Dbg_sel 8
        ; 20, Case.Dbg_sel 10 ]
        @ List.filter (fun (c, _) -> c <> 10) outs
    }
;;

(* Ruling 18 (lcu.md 4.4, 4.5): SM_RESTART in the same cycle as a coded OUT. The coded OUT's TX run,
   CRC and tx_half update stand; H3 resets the OSR count, so the OUTs after the restart stall
   until a PULL. Manchester coding with CRC_EN and STUFF_EN, restart at cycle 14. *)
let directed_restart_out () : Case.t =
  let cfg = directed_cfg ~shiftctrl:0x000C_0000 in
  let lcfg =
    lcu_cfg_word ~tx_code:2 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n:1 ~stuff_same:0
      ~rx_code:0 ~se0:0 ~crc_dir:0 ~crc_w:8 ~refl:0 ~init_ones:0 ~resync:0 ~idle_bits:0
  in
  let outs = List.init 24 (fun k -> 6 + k, Case.Instr_write (0, directed_out)) in
  Case.normalise
    { Case.num_sms = 1
    ; lcu = true
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 0
    ; cycles = 40
    ; events =
        [ 0, Case.Lcu_write (0, 0, lcfg)
        ; 2, Case.Instr_write (0, directed_set (1 lor 2 lor 4))
        ; 3, Case.Tx_push (0, 0xAAAA_0F0F)
        ; 4, Case.Instr_write (0, directed_pull)
        ; 14, Case.Sm_restart 1
        ; 16, Case.Dbg_sel 8
        ; 20, Case.Dbg_sel 10 ]
        @ List.filter (fun (c, _) -> c <> 14) outs
        @ [ 14, Case.Instr_write (0, directed_out) ]
    }
;;

(* An LCU case (lcu = true), with the LCU stimulus of [case_lcu_g]. *)
let generate_lcu_one ~seed i : Case.t =
  let random = Splittable_random.create (Base.Random.State.make [| seed; i; 0x1C0 |]) in
  Case.normalise (G.generate case_lcu_g ~size:(i mod 31) ~random)
;;

let generate_raw ~seed i : Case.t =
  let random = Splittable_random.create (Base.Random.State.make [| seed; i |]) in
  Case.normalise (G.generate generator ~size:(i mod 31) ~random)
;;

(* Half the cases are steered toward live states (engine.md F7, F8; RX fills), see Retarget. *)
let generate_one ~seed i : Case.t =
  let c = generate_raw ~seed i in
  let rng = Random.State.make [| seed; i; 0x5EED |] in
  if Random.State.bool rng then Retarget.retarget ~rng c else c
;;

(* Generate [count] cases from [seed] and run [check] on each. On the first failure, shrink
   it and stop. [sms] pins num_sms when given. *)
let search ?(seed = 1) ?sms ?(shrink_limit = 4000) ~check ~count () : search_result =
  let random = Splittable_random.create (Base.Random.State.make [| seed |]) in
  let t0 = Sys.time () in
  let total_cycles = ref 0 in
  let rec loop i =
    if i >= count
    then Passed { count; total_cycles = !total_cycles; seconds = Sys.time () -. t0 }
    else (
      let c = G.generate generator ~size:(i mod 31) ~random in
      let c = match sms with Some n -> { c with Case.num_sms = n } | None -> c in
      let c = Case.normalise c in
      match check c with
      | Lockstep.Pass { cycles } ->
        total_cycles := !total_cycles + cycles;
        loop (i + 1)
      | Lockstep.Fail f ->
        let c', f', steps = shrink_failing ~check ~limit:shrink_limit c f in
        Failed { index = i; case = c'; failure = f'; shrink_steps = steps })
  in
  loop 0
;;

(* Generate [count] cases and run every one (no stop at the first failure). Returns the
   failing ones as (index, case, failure). *)
let search_all ?(seed = 1) ?sms ~check ~count () =
  let random = Splittable_random.create (Base.Random.State.make [| seed |]) in
  let fails = ref [] in
  let passed = ref 0 in
  let total_cycles = ref 0 in
  let t0 = Sys.time () in
  for i = 0 to count - 1 do
    let c = G.generate generator ~size:(i mod 31) ~random in
    let c = match sms with Some n -> { c with Case.num_sms = n } | None -> c in
    let c = Case.normalise c in
    match check c with
    | Lockstep.Pass { cycles } ->
      incr passed;
      total_cycles := !total_cycles + cycles
    | Lockstep.Fail f -> fails := (i, c, f) :: !fails
  done;
  !passed, List.rev !fails, !total_cycles, Sys.time () -. t0
;;

(* ------------------------------------------------------------------------------------ *)
(* HALT and STEP coverage (engine.md 10), counted from the inputs of each run cycle. A STEP
   presented in cycle k-1 is taken in cycle k when the SM is halted and enabled in k, and ignored
   otherwise (R16). *)

type debug_cov =
  { cases : int
  ; cases_halt_running : int (** a case where some SM is halted and enabled in a cycle *)
  ; steps_presented : int (** STEP bits presented, to a present SM *)
  ; steps_taken : int (** ticks given to a halted, enabled SM by a STEP *)
  ; steps_ignored : int (** STEP bits presented while the SM was not halted and enabled *)
  ; cases_steps_taken : int
  ; forced_while_halted : int (** forced instructions written to a halted SM *)
  ; cases_forced_while_halted : int
  }

let debug_cov_zero =
  { cases = 0
  ; cases_halt_running = 0
  ; steps_presented = 0
  ; steps_taken = 0
  ; steps_ignored = 0
  ; cases_steps_taken = 0
  ; forced_while_halted = 0
  ; cases_forced_while_halted = 0
  }
;;

let debug_cov_of_case (c : Case.t) : debug_cov =
  let dense = Case.dense c in
  let prev_step = ref 0 in
  let halt_running = ref false and taken = ref 0 and ignored = ref 0 and presented = ref 0 in
  let forced = ref 0 in
  for n = Case.load_cycles to Array.length dense - 1 do
    let i = dense.(n) in
    if i.Ports.rst_n
    then (
      let present = (1 lsl c.Case.num_sms) - 1 in
      let running = i.Ports.halt land i.Ports.sm_enable land present in
      if running <> 0 then halt_running := true;
      let st = !prev_step land present in
      presented := !presented + popcount st;
      taken := !taken + popcount (st land running);
      ignored := !ignored + popcount (st land lnot running);
      (match i.Ports.instr_write with
       | Some (sm, _) when sm < c.Case.num_sms && (i.Ports.halt lsr sm) land 1 = 1 -> incr forced
       | _ -> ());
      prev_step := i.Ports.step)
    else prev_step := 0
  done;
  { cases = 1
  ; cases_halt_running = (if !halt_running then 1 else 0)
  ; steps_presented = !presented
  ; steps_taken = !taken
  ; steps_ignored = !ignored
  ; cases_steps_taken = (if !taken > 0 then 1 else 0)
  ; forced_while_halted = !forced
  ; cases_forced_while_halted = (if !forced > 0 then 1 else 0)
  }
;;

let debug_cov_add a b =
  { cases = a.cases + b.cases
  ; cases_halt_running = a.cases_halt_running + b.cases_halt_running
  ; steps_presented = a.steps_presented + b.steps_presented
  ; steps_taken = a.steps_taken + b.steps_taken
  ; steps_ignored = a.steps_ignored + b.steps_ignored
  ; cases_steps_taken = a.cases_steps_taken + b.cases_steps_taken
  ; forced_while_halted = a.forced_while_halted + b.forced_while_halted
  ; cases_forced_while_halted = a.cases_forced_while_halted + b.cases_forced_while_halted
  }
;;
