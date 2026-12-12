(* Directed lockstep cases that close the holes of the functional coverage (hw/test/coverage.ml,
   PLAN block 6, Model & tests A). Each one is deterministic and runs in lockstep like any case.

   exhaustive: every 16-bit word, one per cycle, as a host (INSTR) write. Forced writes run whatever
   the SM's enable, so each word is attempted once with the configuration of the case. A stalled
   word stays latched until the next write replaces it. The sweep is run with the LCU off (the
   reserved encodings, engine.md 9.1) and on (the LCU words, the LCU registers at reset).

   exec_stall: the six stall reasons of a latched EXEC instruction. A forced OUT EXEC latches the
   low 16 bits of the OSR, which a forced PULL block loads from TX. The SM is enabled after the
   latch, so the latched instruction stalls on each tick.

   vpin: the virtual pins 24 to 28 as JMP PIN and as WAIT GPIO, for each JMP_PIN value.

   status: MOV from STATUS with STATUS_SEL = RX and STATUS_N = 0. *)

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

let pull_block = enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
let push_noblock = enc (Isa.Push { delay_side = 0; if_full = false; block = false })
let out_exec16 = enc (Isa.Out { delay_side = 0; dest = Out_exec; bit_count = 16 })

(* The latched instruction [word] (its low 16 bits) is run after RX is full and the SM enabled. *)
let exec_stall ~name word : string * Case.t =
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
    ]
  in
  "exec stall " ^ name, make ~lcu:true ~cfg:(regs_of Config.reset) ~cycles:30 events
;;

let exec_stalls () =
  let w_gpio = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio 5 }) in
  let w_pin = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_pin 0 }) in
  let w_irq = enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_irq { index = 0; rel = false } }) in
  let in_lcu = enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }) in
  let push_block = enc (Isa.Push { delay_side = 0; if_full = false; block = true }) in
  [ exec_stall ~name:"tx_empty" pull_block
  ; exec_stall ~name:"rx_full" push_block
  ; exec_stall ~name:"wait_gpio" w_gpio
  ; exec_stall ~name:"wait_pin" w_pin
  ; exec_stall ~name:"wait_irq" w_irq
  ; exec_stall ~name:"lcu" in_lcu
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

let status () =
  let cfg = regs_of { Config.reset with Config.status_rx = true; status_n = 0 } in
  let mov_status = enc (Isa.Mov { delay_side = 0; dest = Mov_x; op = Op_none; source = Ms_status }) in
  "status rx n0", make ~lcu:false ~cfg ~cycles:3 [ 0, Case.Instr_write (0, mov_status) ]
;;

(* Every case of the sweep, with its name. The exhaustive words are 16384 per case (the
   normalised cycle limit is 20,000). *)
let all () : (string * Case.t) list =
  let chunk = 16384 in
  let exh lcu =
    List.init (65536 / chunk) (fun i ->
      ( Printf.sprintf "sweep all words %d-%d lcu=%b" (i * chunk) (((i + 1) * chunk) - 1) lcu
      , exhaustive ~lcu ~lo:(i * chunk) ~n:chunk ))
  in
  exh true @ exh false @ exec_stalls () @ vpins () @ [ status () ]
;;
