(* Directed lockstep cases: scenarios that random generation has not reached.

   restart_clears_latch_irq: SM_RESTART clears the latched instruction's IRQ wait (H3).
     A forced IRQ-with-wait (index 3) stalls and sets flag 3. A restart clears the latch,
     and a host clear drops flag 3. Then the program's OUT EXEC latches the same IRQ-with-wait
     word. On its first attempt it must set flag 3 and stall (R15). If the old wait slot had
     survived the restart, the EXEC would complete at once and flag 3 would stay 0. *)

module Isa = Polyglot_isa.Isa

let enc = Isa.encode

let restart_clears_latch_irq () : Case.t =
  let irq_wait3 = enc (Isa.Irq { delay_side = 0; clear = false; wait = true; index = 3; rel = false }) in
  let pull = enc (Isa.Pull { delay_side = 0; if_empty = false; block = true }) in
  let out_exec = enc (Isa.Out { delay_side = 0; dest = Out_exec; bit_count = 16 }) in
  let imem = Array.make 32 0 in
  imem.(0) <- pull;
  imem.(1) <- out_exec;
  Case.normalise
    { Case.num_sms = 1
    ; imem
    ; initial = Array.make 4 Case.default_cfg
    ; initial_sync = 0
    ; lcu = false
    ; cycles = 20
    ; events =
        [ 0, Case.Sm_enable 1
        ; 0, Case.Instr_write (0, irq_wait3)
        ; 2, Case.Sm_restart 1
        ; 3, Case.Irq_clear 0xFF
        ; 5, Case.Tx_push (0, irq_wait3) (* OUT shifts right by default: the low 16 bits *)
        ]
    }
;;

let all = [ "restart_clears_latch_irq", restart_clears_latch_irq ]

(* Block 4 directed cases (engine.md 10, R16). They are not in [all]: that list is for the
   restart mutant, and these check HALT and STEP, which the reference must pass as well. *)

(* HALT on a running program, then STEPs with gaps: each STEP is one tick, the delayed instruction
   takes 1 + d steps, a forced instruction runs while halted and uses up the step tick in its cycle,
   and a release lets the program run on its own. *)
let halt_steps () : Case.t =
  let set_pins ?(ds = 0) d = enc (Isa.Set { delay_side = ds; dest = Set_pins; data = d }) in
  let imem = Array.make 32 0 in
  imem.(0) <- set_pins ~ds:2 1;
  imem.(1) <- set_pins 0;
  imem.(2) <- set_pins ~ds:1 1;
  imem.(3) <- Isa.encode (Isa.Jmp { delay_side = 0; cond = Isa.Always; addr = 0 });
  Case.normalise
    { Case.num_sms = 2
    ; imem
    ; initial = Array.make 4 Case.default_cfg
    ; initial_sync = 0
    ; lcu = false
    ; cycles = 60
    ; events =
        [ 0, Case.Sm_enable 3
        ; 0, Case.Halt 1
        ; 3, Case.Step 1
        ; 4, Case.Step 1
        ; 5, Case.Step 1
        ; 6, Case.Step 1
        ; 7, Case.Step 2 (* SM1 is not halted: ignored *)
        ; 9, Case.Step 1
        ; 10, Case.Instr_write (0, set_pins 0)
        ; 11, Case.Step 1
        ; 13, Case.Halt 3
        ; 15, Case.Step 2
        ; 16, Case.Step 3
        ; 20, Case.Halt 0
        ; 25, Case.Step 1
        ; 30, Case.Halt 0
        ]
    }
;;

(* HALT rises in cycle k+1 with the STEP in cycle k (engine.md 10: the STEP has effect because halt[n]
   is 1 in k+1). The SM runs freely before it, so the tick at k+1 is a STEP tick, and the next STEP
   after the release is ignored. *)
let halt_rise_k1 () : Case.t =
  let set_pins ?(ds = 0) d = enc (Isa.Set { delay_side = ds; dest = Set_pins; data = d }) in
  let imem = Array.make 32 0 in
  imem.(0) <- set_pins 1;
  imem.(1) <- set_pins ~ds:1 0;
  imem.(2) <- set_pins 1;
  imem.(3) <- Isa.encode (Isa.Jmp { delay_side = 0; cond = Isa.Always; addr = 0 });
  Case.normalise
    { Case.num_sms = 1
    ; imem
    ; initial = Array.make 4 Case.default_cfg
    ; initial_sync = 0
    ; lcu = false
    ; cycles = 30
    ; events =
        [ 0, Case.Sm_enable 1
        ; 4, Case.Step 1
        ; 5, Case.Halt 1
        ; 6, Case.Step 1
        ; 9, Case.Halt 0
        ; 10, Case.Step 1
        ; 12, Case.Halt 1
        ; 13, Case.Step 1
        ]
    }
;;

let halt_all = [ "halt_steps", halt_steps; "halt_rise_k1", halt_rise_k1 ]
