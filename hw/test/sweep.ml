(* Directed lockstep cases that close the holes of the functional coverage (hw/test/coverage.ml,
   PLAN block 6, Model & tests A). Each one is deterministic and runs in lockstep like any case.

   exhaustive: every 16-bit word, one per cycle, as a host (INSTR) write, from the reset state.
   Every word then sees zero X, Y, ISR, OSR, pins and FIFOs, so a bug that only shows with data
   (MOV reverse of the OSR, say) cannot be seen (a reverse of zero is zero).

   varied: the same words, but each word runs from a state that is not zero. Per case, a random
   configuration (the registers of engine.md 1) and, with the LCU, random LCU registers and
   enables. Before each word, forced writes set X and Y to random values, push a random word into
   TX and pull it into the OSR, copy the OSR into the ISR, push the ISR into RX, and set random
   IRQ flags; the pins take a random level. Then the word is written, the pins and IRQ flags
   change, and the word is written again, so a stalled word sees its resolution (coverage.ml).
   Both runs are deterministic: the seeds are the case's LCU setting and first word.

   exec_stall: the stall reasons of a latched EXEC instruction. A forced OUT EXEC latches the low
   16 bits of the OSR, which a forced PULL block loads from TX. The SM is enabled after the latch,
   so the latched instruction stalls on each tick, and a release event clears the stall.

   vpin: the virtual pins 24 to 28 as JMP PIN and as WAIT GPIO, for each JMP_PIN value.

   vpin_lcu: the LCU's virtual pins 25 to 28 polled by WAIT GPIO on four SMs, released by an RX
   stream and a coded TX run.

   status: MOV from STATUS with STATUS_SEL = RX and STATUS_N = 0.

   [all] is the full set (coverage alias: the sweeps are long). [quick] is the default test's
   share: the first varied case at each LCU setting, and the directed cases. *)

module Isa = Polyglot_isa.Isa
module Config = Pgsim.Config

let enc = Isa.encode
let num_sms = 4

let regs_of (c : Config.t) : Case.sm_cfg =
  { Case.clkdiv = Config.clkdiv_register c
  ; execctrl = Config.execctrl_register c
  ; shiftctrl = Config.shiftctrl_register c
  ; pinctrl = Config.pinctrl_register c
  }
;;

let make ~lcu ~cfg ~cycles events : Case.t =
  Case.normalise
    { Case.num_sms
    ; imem = Array.make Case.imem_words 0
    ; initial = Array.make 4 cfg
    ; initial_sync = 0
    ; lcu
    ; cycles
    ; events
    }
;;

let exhaustive ~lcu ~lo ~n : Case.t =
  let events = List.init n (fun k -> k, Case.Instr_write (k mod num_sms, lo + k)) in
  make ~lcu ~cfg:(regs_of Config.reset) ~cycles:n events
;;

(* Draws. [pick] gives the two ends of a range as often as the middle, so each class of a bin
   (coverage.ml) gets its share. *)
let pick rng lo hi =
  match Random.State.int rng 4 with
  | 0 -> lo
  | 1 -> hi
  | _ -> lo + Random.State.int rng (hi - lo + 1)
;;

let rnd32 rng = (Random.State.bits rng lor (Random.State.bits rng lsl 30)) land 0xFFFF_FFFF
let rnd_bool rng = Random.State.bool rng

(* A configuration drawn from [rng], over every register field the engine reads (engine.md 1). *)
let random_config rng : Config.t =
  let sideset_count = pick rng 0 5 in
  let fj = Random.State.int rng 3 in
  { Config.reset with
    Config.wrap_top = pick rng 0 31
  ; wrap_bottom = pick rng 0 31
  ; side_en = sideset_count >= 1 && rnd_bool rng
  ; side_pindir = rnd_bool rng
  ; jmp_pin = pick rng 0 31
  ; out_sticky = rnd_bool rng
  ; status_rx = rnd_bool rng
  ; status_n = pick rng 0 15
  ; fjoin_rx = fj = 1
  ; fjoin_tx = fj = 2
  ; pull_thresh = pick rng 1 32
  ; push_thresh = pick rng 1 32
  ; out_right = rnd_bool rng
  ; in_right = rnd_bool rng
  ; autopull = rnd_bool rng
  ; autopush = rnd_bool rng
  ; sideset_count
  ; set_count = pick rng 0 5
  ; out_count = (match Random.State.int rng 4 with 0 -> 0 | 1 -> 1 | 2 -> 32 | _ -> pick rng 0 32)
  ; in_base = pick rng 0 31
  ; sideset_base = pick rng 0 31
  ; set_base = pick rng 0 31
  ; out_base = pick rng 0 31
  }
;;

(* Random LCU registers and enables (lcu.md 2 and 4.1): LCU_CFG (the fields of lcu.md 2), POLY,
   LCU_RXCFG (RX_PIN, PERIOD) and the SET LCU enables. *)
let random_lcu rng =
  let lcfg =
    pick rng 0 3
    lor (Random.State.int rng 2 lsl 2)
    lor (Random.State.int rng 2 lsl 3)
    lor (Random.State.int rng 2 lsl 4)
    lor (pick rng 0 7 lsl 5)
    lor (Random.State.int rng 2 lsl 8)
    lor (pick rng 0 3 lsl 9)
    lor (Random.State.int rng 2 lsl 11)
    lor (Random.State.int rng 2 lsl 12)
    lor (pick rng 0 31 lsl 13)
    lor (Random.State.int rng 2 lsl 18)
    lor (Random.State.int rng 2 lsl 19)
    lor (Random.State.int rng 2 lsl 20)
    lor (pick rng 0 7 lsl 21)
  in
  let poly =
    match Random.State.int rng 3 with
    | 0 -> 0
    | 1 -> 0xFFFF_FFFF
    | _ -> rnd32 rng
  in
  let period = match Random.State.int rng 3 with 0 -> 64 | 1 -> 320 | _ -> 16 + Random.State.int rng 2000 in
  let rxcfg = pick rng 0 31 lor (period lsl 8) in
  lcfg, poly, rxcfg, Random.State.int rng 16
;;

(* Words per varied case: 15 cycles each, after the LCU setup, inside the 20,000-cycle limit. *)
let varied_chunk = 1300
let lcu_setup_cycles = 16

let set_x v = enc (Isa.Set { delay_side = 0; dest = Set_x; data = v })
let set_y v = enc (Isa.Set { delay_side = 0; dest = Set_y; data = v })
let mov_isr_osr = enc (Isa.Mov { delay_side = 0; dest = Mov_isr; op = Op_none; source = Ms_osr })

(* [varied ~lcu ~lo ~n]: words lo to lo+n-1, each from a random state (see the header). *)
let varied ~lcu ~lo ~n : string * Case.t =
  let rng = Random.State.make [| 0x5eed; Bool.to_int lcu; lo |] in
  let cfg = random_config rng in
  let rnd5 () = Random.State.int rng 32 in
  let pull_nb = enc (Isa.Pull { delay_side = 0; if_empty = false; block = false }) in
  let push_nb = enc (Isa.Push { delay_side = 0; if_full = false; block = false }) in
  (* With the LCU: every SM gets the same random LCU registers, then its enables (SET LCU). The
     register writes take one per cycle. *)
  let setup, off =
    if not lcu
    then [], 0
    else (
      let lcfg, poly, rxcfg, en = random_lcu rng in
      let writes =
        List.concat_map
          (fun sm -> [ sm, 0, lcfg; sm, 1, poly; sm, 2, rxcfg ])
          (List.init num_sms Fun.id)
      in
      let reg_events = List.mapi (fun i (sm, reg, d) -> i, Case.Lcu_write (sm, reg, d)) writes in
      let set_events =
        List.init num_sms (fun sm ->
          12 + sm, Case.Instr_write (sm, enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = en })))
      in
      reg_events @ set_events, lcu_setup_cycles)
  in
  (* Pins reach the SM through the input synchroniser (two cycles), so a pin change is written
     two cycles before the word that should see it. IRQ flags are set and cleared directly. *)
  (* All SMs enabled: an EXEC latched by a forced MOV (or OUT) runs on the enabled SM, so the
     effect of an EXEC word is observed. IMEM is zero, so the SM otherwise runs JMP 0 (a forced
     word runs at once whatever the enable, datasheet 3.5.7). *)
  let enable = [ 0, Case.Sm_enable 0xF ] in
  let events =
    enable
    @ List.concat
      (List.init n (fun k ->
         let word = lo + k in
         let sm = word mod num_sms in
         let b = off + (15 * k) in
         [ b, Case.Ext_pins (rnd32 rng)
         ; b + 1, Case.Irq_clear 0xFF
         ; b + 2, Case.Irq_force (rnd32 rng land 0xFF)
         ; b + 3, Case.Instr_write (sm, set_x (rnd5 ()))
         ; b + 4, Case.Instr_write (sm, set_y (rnd5 ()))
         ; b + 5, Case.Tx_push (sm, rnd32 rng)
         ; b + 6, Case.Instr_write (sm, pull_nb)
         ; b + 7, Case.Instr_write (sm, mov_isr_osr)
         ; b + 8, Case.Instr_write (sm, push_nb)
         ; b + 9, Case.Rx_pop sm
         ; b + 10, Case.Instr_write (sm, word)
         ; b + 11, Case.Ext_pins (rnd32 rng)
         ; b + 12, Case.Irq_clear (rnd32 rng land 0xFF)
         ; b + 13, Case.Tx_push (sm, rnd32 rng)
         ; b + 14, Case.Instr_write (sm, word)
         ]))
  in
  ( Printf.sprintf "sweep varied words %d-%d lcu=%b" lo (lo + n - 1) lcu
  , make ~lcu ~cfg:(regs_of cfg) ~cycles:(off + (15 * n)) (setup @ events) )
;;

let pull_block = enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
let push_noblock = enc (Isa.Push { delay_side = 0; if_full = false; block = false })
let out_exec16 = enc (Isa.Out { delay_side = 0; dest = Out_exec; bit_count = 16 })

(* The latched instruction [word] (its low 16 bits) is run after RX is full and the SM enabled,
   with [cfg]. [release] clears the stall at cycle 12: the latched instruction then completes. *)
let exec_stall ?(cfg = Config.reset) ~name ~release word : string * Case.t =
  let v = word land 0xFFFF in
  let events =
    [ 0, Case.Instr_write (0, push_noblock)
    ; 1, Case.Instr_write (0, push_noblock)
    ; 2, Case.Instr_write (0, push_noblock)
    ; 3, Case.Instr_write (0, push_noblock)
    ; 4, Case.Tx_push (0, v)
    ; 5, Case.Instr_write (0, pull_block)
    ; 6, Case.Instr_write (0, out_exec16)
    ; 8, Case.Sm_enable 1
    ; 12, release
    ]
  in
  "exec stall " ^ name, make ~lcu:true ~cfg:(regs_of cfg) ~cycles:30 events
;;

let exec_stalls () =
  let w_gpio = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio 5 }) in
  let w_pin = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_pin 0 }) in
  let w_irq = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_irq { index = 0; rel = false } }) in
  let in_lcu = enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }) in
  let push_block = enc (Isa.Push { delay_side = 0; if_full = false; block = true }) in
  let irq_wait = enc (Isa.Irq { delay_side = 0; clear = false; wait = true; index = 0; rel = false }) in
  let out_pins1 = enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }) in
  (* An OUT latched with OSR count 16 at PULL_THRESH 16 under autopull: TX empty stalls it. *)
  let autopull = { Config.reset with Config.autopull = true; pull_thresh = 16 } in
  [ exec_stall ~name:"tx_empty" ~release:(Case.Tx_push (0, 0x1234)) pull_block
  ; exec_stall ~name:"rx_full" ~release:(Case.Rx_pop 0) push_block
  ; exec_stall ~name:"wait_gpio" ~release:(Case.Ext_pins (1 lsl 5)) w_gpio
  ; exec_stall ~name:"wait_pin" ~release:(Case.Ext_pins 1) w_pin
  ; exec_stall ~name:"wait_irq" ~release:(Case.Irq_force 1) w_irq
  ; exec_stall ~name:"lcu" ~release:(Case.Ext_pins 0) in_lcu
  ; exec_stall ~name:"irq_wait" ~release:(Case.Irq_clear 1) irq_wait
  ; exec_stall ~cfg:autopull ~name:"autopull" ~release:(Case.Tx_push (0, 0x1234)) out_pins1
  ]
;;

(* JMP PIN and WAIT GPIO on each virtual pin (lcu.md 4.7), with JMP_PIN set to that pin. *)
let vpins () =
  List.map
    (fun n ->
      let cfg = regs_of { Config.reset with Config.jmp_pin = n } in
      let jmp_pin = enc (Isa.Jmp { delay_side = 0; cond = Jmp_pin; addr = 0 }) in
      let wait_hi = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio n }) in
      let wait_lo = enc (Isa.Wait { delay_side = 0; polarity = false; source = Wsrc_gpio n }) in
      ( Printf.sprintf "vpin %d" n
      , make ~lcu:true ~cfg ~cycles:4
          [ 0, Case.Instr_write (0, jmp_pin)
          ; 1, Case.Instr_write (0, wait_hi)
          ; 2, Case.Instr_write (0, wait_lo)
          ] ))
    [ 24; 25; 26; 27; 28 ]
;;

(* The LCU's virtual pins 25 to 28 (lcu.md 4.7) by polling: WAIT GPIO n with polarity 1 is written
   every four cycles on its own SM, so a poll that stalls is followed by the completion once the
   pin rises. SMs 0 to 2 have the LCU receiving NRZ on pin 0 with STUFF_N 5 and STUFF_SAME 0: the
   stream is five 1s, a sixth 1 where the stuff bit must be 0 (a stuffing error, ERR, pin 26),
   then zeros (IDLE, pin 27), with BITRDY (pin 25) after the first staged bit. SM 3 transmits:
   polls on STUFF_DUE (pin 28) stall until a coded run of five 1s is due. *)
let vpin_lcu () =
  let rx_pin0_period64 = 64 lsl 8 in
  let rx_lcfg = 5 lsl 5 in (* STUFF_N 5, STUFF_SAME 0, RX_CODE 0, IDLE_BITS 0 *)
  let tx_lcfg = 5 lsl 5 in (* STUFF_N 5, TX_CODE 0 *)
  let set_lcu en = enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = en }) in
  let writes =
    List.concat_map
      (fun sm ->
        (* SM 0 has PERIOD 32.0 cycles, so its first sample comes PERIOD/2 after the receiver
           starts (lcu.md 4.1), after the WAIT 25 at cycle 12 has stalled on empty staging. *)
        let period = if sm = 0 then (32 lsl 4) lsl 8 else rx_pin0_period64 in
        [ sm, 2, period; sm, 0, rx_lcfg ])
      [ 0; 1; 2 ]
    @ [ 3, 0, tx_lcfg ]
  in
  let lcu_events =
    List.mapi (fun i (sm, reg, d) -> i, Case.Lcu_write (sm, reg, d)) writes
    @ List.mapi
        (fun i en -> 8 + i, Case.Instr_write (i, set_lcu en))
        [ 8 + 2 (* RX_EN and STUFF_EN *); 8 + 2; 8 + 2; 4 + 2 (* TXCODE_EN and STUFF_EN *) ]
  in
  let poll sm n cycles = List.map (fun c -> c, Case.Instr_write (sm, enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio n }))) cycles in
  let every a b = List.init (((b - a) / 4) + 1) (fun i -> a + (4 * i)) in
  (* Alternating bits first, so BITRDY rises; then the stuffing error; then idle. *)
  let bits = [ 1; 0; 1; 0; 1; 0; 1; 0; 0; 0; 0; 0; 1; 1; 1; 1; 1; 1 ] @ List.init 30 (fun _ -> 0) in
  let stream = List.mapi (fun i bit -> 16 + (4 * i), Case.Ext_pins bit) bits in
  let mov_ones = enc (Isa.Mov { delay_side = 0; dest = Mov_osr; op = Op_invert; source = Ms_null }) in
  let out1 = enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }) in
  (* Each forced instruction is written once, before its event, and never again while it stalls
     (engine.md H7: an INSTR write replaces a latched or stalled instruction). SM 3 sends a run of
     four 1s (STUFF_N 5, so no stuff bit is due), then WAITs on gpio 28 once; at cycle 100 the host
     lowers STUFF_N to 4 (LCU_CFG bits [7:5]), so the run of 4 is due (block 5 ruling 12) and the
     WAIT completes. *)
  let tx_run =
    [ 39, Case.Instr_write (3, mov_ones) ]
    @ List.init 4 (fun i -> 43 + (4 * i), Case.Instr_write (3, out1))
  in
  let tx_lcfg4 = 4 lsl 5 in
  let stuff_due_wait = [ 59, Case.Instr_write (3, enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio 28 })) ] in
  let stuff_due_release = [ 100, Case.Lcu_write (3, 0, tx_lcfg4) ] in
  ( "vpin lcu"
  , make ~lcu:true ~cfg:(regs_of Config.reset) ~cycles:160
      ((* The SMs run the forced instructions only when enabled (Sm_enable), before the first
          instruction write at cycle 8. Without this the set lcu, the polls and the TX run never
          execute, and the stream stages nothing (the open cause of vpin.wait_gpio.25 and 28). *)
       [ 7, Case.Sm_enable 0xF ]
       @ lcu_events
       @ stream
       @ [ 12, Case.Instr_write (0, enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio 25 })) ]
       @ poll 1 26 (every 17 150)
       @ poll 2 27 (every 18 150)
       @ tx_run
       @ stuff_due_wait
       @ stuff_due_release) )
;;

let status () =
  let cfg = regs_of { Config.reset with Config.status_rx = true; status_n = 0 } in
  let mov_status = enc (Isa.Mov { delay_side = 0; dest = Mov_x; op = Op_none; source = Ms_status }) in
  "status rx n0", make ~lcu:false ~cfg ~cycles:3 [ 0, Case.Instr_write (0, mov_status) ]
;;

(* OUT PINS 1 with OUT_BASE 31 and OUT_COUNT 1: the pin 31 write (cfg.outrange.base31.count1). *)
let outrange31 () =
  let out1 = enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 }) in
  let cfg = { Config.reset with Config.out_base = 31; out_count = 1 } in
  ( "cfg out base 31 count 1"
  , make ~lcu:false ~cfg:(regs_of cfg) ~cycles:8
      [ 0, Case.Tx_push (0, 0x8000_0000)
      ; 1, Case.Instr_write (0, pull_block)
      ; 3, Case.Instr_write (0, out1)
      ] )
;;

(* An EXEC-latched IN LCU, 8 on SM 2 that stalls with the staging short of 8 (stall reason lcu,
   lcu.md 4.3) and completes once the RX stream has staged 8 bits. SM 2 runs a SET LCU (RX_EN and
   STUFF_EN) first, from the TX FIFO through OUT EXEC, then the IN; each forced instruction is
   written once, before it runs, and none is written while the IN stalls (engine.md H7). *)
let exec_lcu_fill () =
  let set_lcu en = enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = en }) in
  let in_lcu8 = enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }) in
  let stream = List.mapi (fun i bit -> 40 + (4 * i), Case.Ext_pins bit) (List.init 16 (fun i -> i land 1)) in
  ( "exec stall lcu fill"
  , make ~lcu:true ~cfg:(regs_of Config.reset) ~cycles:120
      ([ 0, Case.Lcu_write (2, 2, 64 lsl 8)
       ; 1, Case.Lcu_write (2, 0, 5 lsl 5)
       ; 2, Case.Sm_enable 4
       ; 3, Case.Tx_push (2, set_lcu (8 + 2))
       ; 4, Case.Instr_write (2, pull_block)
       ; 8, Case.Instr_write (2, out_exec16)
       ; 12, Case.Tx_push (2, in_lcu8)
       ; 13, Case.Instr_write (2, pull_block)
       ; 17, Case.Instr_write (2, out_exec16)
       ]
       @ stream) )
;;

let directed () = exec_stalls () @ vpins () @ [ vpin_lcu (); exec_lcu_fill (); status (); outrange31 () ]

(* The full set (coverage alias): every exhaustive chunk of 16384 words at each LCU setting, the
   varied cases over all 65536 words at each LCU setting, and the directed cases. *)
let all () : (string * Case.t) list =
  let chunk = 16384 in
  let exh lcu =
    List.init (65536 / chunk) (fun i ->
      ( Printf.sprintf "sweep all words %d-%d lcu=%b" (i * chunk) (((i + 1) * chunk) - 1) lcu
      , exhaustive ~lcu ~lo:(i * chunk) ~n:chunk ))
  in
  let var lcu =
    List.init ((65536 + varied_chunk - 1) / varied_chunk) (fun i ->
      let lo = i * varied_chunk in
      varied ~lcu ~lo ~n:(min varied_chunk (65536 - lo)))
  in
  exh true @ exh false @ var true @ var false @ directed ()
;;

(* The default test's share: the first varied case at each LCU setting, and the directed cases. *)
let quick () : (string * Case.t) list =
  [ varied ~lcu:true ~lo:0 ~n:varied_chunk; varied ~lcu:false ~lo:0 ~n:varied_chunk ] @ directed ()
;;

(* What the RTL tests run: [quick] by default, [all] when LOCKSTEP_SWEEP=full (the @coverage
   alias sets it, see hw/test/rtl/tests/dune). *)
let for_run () : (string * Case.t) list =
  if Sys.getenv_opt "LOCKSTEP_SWEEP" = Some "full" then all () else quick ()
;;
