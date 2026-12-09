(* Block 4 checks of pgsim: HALT and STEP (engine.md section 10, R16). The expectations are the
   consequences R16 lists, worked out by hand from the contract, not read off the model. *)

module Isa = Polyglot_isa.Isa
module C = Pgsim.Config
module H = Pgsim.Host_op

let enc = Isa.encode
let set_pins ?(ds = 0) d = enc (Isa.Set { delay_side = ds; dest = Set_pins; data = d })
let jmp a = enc (Isa.Jmp { delay_side = 0; cond = Isa.Always; addr = a })
let forced_set_pins d = enc (Isa.Set { delay_side = 0; dest = Set_pins; data = d })
let check name cond = if not cond then failwith ("FAILED: " ^ name)
let checki name got exp = if got <> exp then failwith (Printf.sprintf "FAILED: %s: got %d (0x%x), expected %d (0x%x)" name got got exp exp)

(* SM0 enabled at reset, with the program in IMEM. [halt] is the initial HALT level of SM0. *)
let mk ?(cfgs = []) ?(en = [ 0 ]) ?(halt = 0) words =
  let t = Pgsim.create () in
  Pgsim.load_program t words;
  List.iter (fun (i, c) -> Pgsim.set_config t i c) cfgs;
  List.iter (fun i -> Pgsim.set_enabled t i true) en;
  Pgsim.set_halt t halt;
  t
;;

let s ?host t = ignore (Pgsim.step_ex ?host t)
let pc t i = (Pgsim.debug t i).Pgsim.pc
let pin0 t = Pgsim.pins_out t land 1
let step0 = [ H.Step 1 ]
let div2 = { C.reset with clkdiv_int = 2 } (* divisor 2.0: a tick every other cycle *)

(* R16: the divider runs while halted, and its phase is what a running SM's would be. *)
let divider_runs_while_halted () =
  let a = mk ~cfgs:[ 0, div2 ] ~halt:0 [ set_pins 1; set_pins 0 ] in
  let b = mk ~cfgs:[ 0, div2 ] ~halt:1 [ set_pins 1; set_pins 0 ] in
  for k = 1 to 40 do
    s a;
    s b;
    checki (Printf.sprintf "phase equal at cycle %d" k) (Pgsim.debug b 0).Pgsim.acc (Pgsim.debug a 0).Pgsim.acc;
    checki (Printf.sprintf "halted SM does not run at cycle %d" k) (pc b 0) 0
  done;
  check "running SM did run" (pc a 0 <> 0 || pin0 a = 1)
;;

(* R16: one STEP is one tick, in cycle k+1 for a STEP presented in cycle k. *)
let one_step_one_tick () =
  let t = mk ~halt:1 [ set_pins 1; set_pins 0 ] in
  s ~host:step0 t;
  checki "no tick in the cycle the STEP is presented" (pc t 0) 0;
  checki "pin not yet set" (pin0 t) 0;
  s t;
  checki "the tick is in the next cycle" (pc t 0) 1;
  checki "the instruction ran" (pin0 t) 1;
  s t;
  checki "no further tick without a STEP" (pc t 0) 1
;;

(* R16: a delay of d takes 1 + d steps; a stalled instruction is attempted once per step. *)
let instruction_takes_one_plus_delay_steps () =
  let t = mk ~halt:1 [ set_pins ~ds:3 1; set_pins 0 ] in
  let pcs = List.init 5 (fun _ ->
    s ~host:step0 t;
    pc t 0)
  in
  (* Presented in cycles 0 to 4, the ticks fall in cycles 1 to 5. The first instruction runs on
     the first tick and its delay takes the next three. *)
  check "pc after each presented step" (pcs = [ 0; 1; 1; 1; 1 ]);
  s t;
  checki "the fifth tick runs word 1" (pc t 0) 2
;;

(* R16: a STEP while the SM is not halted does nothing extra. *)
let step_ignored_when_running () =
  let a = mk ~cfgs:[ 0, div2 ] ~halt:0 [ set_pins 1; set_pins 0; jmp 0 ] in
  let b = mk ~cfgs:[ 0, div2 ] ~halt:0 [ set_pins 1; set_pins 0; jmp 0 ] in
  for k = 1 to 30 do
    s a;
    s ~host:step0 b;
    checki (Printf.sprintf "running SM with STEP: pc at cycle %d" k) (pc b 0) (pc a 0);
    checki (Printf.sprintf "running SM with STEP: phase at cycle %d" k) (Pgsim.debug b 0).Pgsim.acc (Pgsim.debug a 0).Pgsim.acc
  done
;;

(* R16: a STEP has no effect if HALT is 0 in cycle k+1. The pulse is not kept for a later halt. *)
let step_lost_when_released () =
  let t = mk ~halt:1 [ set_pins 1; set_pins 0; set_pins 0 ] in
  s ~host:step0 t;
  Pgsim.set_halt t 0;
  s t;
  let pc_after_release = pc t 0 in
  Pgsim.set_halt t 1;
  s t;
  checki "no tick from a STEP lost to the release" (pc t 0) pc_after_release
;;

(* R16: a STEP has no effect if sm_enable is 0 in cycle k+1. *)
let step_lost_when_disabled () =
  let t = mk ~halt:1 [ set_pins 1; set_pins 0 ] in
  s ~host:step0 t;
  Pgsim.set_enabled t 0 false;
  s t;
  checki "disabled SM does not tick" (pc t 0) 0;
  checki "disabled SM pin" (pin0 t) 0
;;

(* R16: a forced instruction runs while halted, without a tick, and uses up a step tick that falls
   in its cycle. The forced SET is latched in cycle k with the STEP, so it runs in cycle k+1. *)
let forced_uses_up_step () =
  let t = mk ~halt:1 [ set_pins 0; set_pins 0 ] in
  s ~host:[ H.Step 1; H.Instr_write { sm = 0; data = forced_set_pins 1 } ] t;
  s t;
  checki "forced SET ran in cycle k+1" (pin0 t) 1;
  checki "forced SET does not move the PC" (pc t 0) 0;
  s t;
  checki "the step tick was used up, no tick in k+2" (pc t 0) 0
;;

(* R16: a forced instruction runs while the SM is halted, with no STEP at all. *)
let forced_runs_halted () =
  let t = mk ~halt:1 [ set_pins 0 ] in
  s ~host:[ H.Instr_write { sm = 0; data = forced_set_pins 1 } ] t;
  s t;
  checki "forced SET runs halted" (pin0 t) 1;
  checki "halted SM with no STEP does not move" (pc t 0) 0
;;

(* R16: SM_RESTART and CLKDIV_RESTART do not touch HALT or the stored STEP pulse. *)
let restart_keeps_halt_and_step () =
  let check_restart name host_restart =
    let t = mk ~halt:1 [ set_pins 1; set_pins 0; set_pins 0 ] in
    (* STEP and the restart in the same cycle: the restart does not cancel the tick of cycle k+1. *)
    s ~host:(H.Step 1 :: host_restart) t;
    s t;
    checki (name ^ ": tick after restart") (pc t 0) 1;
    s t;
    checki (name ^ ": still halted") (pc t 0) 1;
    s ~host:step0 t;
    s t;
    checki (name ^ ": still steps") (pc t 0) 2
  in
  check_restart "SM_RESTART" [ H.Sm_restart 1 ];
  check_restart "CLKDIV_RESTART" [ H.Clkdiv_restart 1 ];
  (* And a restart in cycle k+1 itself, with the STEP presented in k. *)
  let t = mk ~halt:1 [ set_pins 1; set_pins 0; set_pins 0 ] in
  s ~host:step0 t;
  s ~host:[ H.Sm_restart 1; H.Clkdiv_restart 1 ] t;
  checki "restart in the tick cycle does not stop the tick" (pc t 0) 1;
  s t;
  checki "halt survives the restart" (pc t 0) 1
;;

(* R16: HALT is per SM. SM1 runs normally while SM0 is halted. *)
let halt_is_per_sm () =
  let t = mk ~en:[ 0; 1 ] ~halt:1 [ set_pins 1; set_pins 0; set_pins 0 ] in
  for _ = 1 to 6 do
    s t
  done;
  checki "halted SM0 stays at 0" (pc t 0) 0;
  check "running SM1 advanced" (pc t 1 > 0)
;;

let () =
  divider_runs_while_halted ();
  one_step_one_tick ();
  instruction_takes_one_plus_delay_steps ();
  step_ignored_when_running ();
  step_lost_when_released ();
  step_lost_when_disabled ();
  forced_uses_up_step ();
  forced_runs_halted ();
  restart_keeps_halt_and_step ();
  halt_is_per_sm ();
  print_endline "block 4 pgsim checks (R16): passed"
;;
