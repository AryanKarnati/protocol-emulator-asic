(* Cyclesim checks for the block 4 RTL: HALT and STEP (docs/engine.md section 10), the
   DBG_CTRL and PAD_INV registers and HWCFG version 2 (docs/chip.md sections 8.1 and 8.2),
   and the pad equations with PAD_INV (docs/chip.md section 9.2).

   Expected values are worked out by hand from the contracts. Cycle c is counted from the
   first cycle after reset, and the outputs of cycle c are read before its clock edge
   (engine.md section 5). A tick in cycle t changes the program counter, as read in
   cycle t + 1. *)

open Hardcaml

let failures = ref 0
let checks = ref 0

let fail what fmt =
  incr failures;
  Printf.printf ("FAIL %s: " ^^ fmt ^^ "\n%!") what
;;

let expect_int what got want =
  incr checks;
  if got <> want then fail what "got %d (0x%x), want %d (0x%x)" got got want want
;;

let expect_ints what got want =
  incr checks;
  if got <> want
  then
    fail
      what
      "got [%s], want [%s]"
      (String.concat "; " (List.map string_of_int got))
      (String.concat "; " (List.map string_of_int want))
;;

let expect_bool what got want = expect_int what (Bool.to_int got) (Bool.to_int want)

(* ---------- Cyclesim harness ---------- *)

let read_outs sim =
  List.map (fun (name, r) -> name, Bits.to_int !r) (Cyclesim.out_ports ~clock_edge:Before sim)
;;

let out_of outs name = List.assoc name outs

(* A circuit driven by named levels, with per-cycle pulses. A name in [pulses] is 0 in
   every cycle unless it is given in that cycle. Any other input keeps its level. *)
type box =
  { sim : Cyclesim.t_port_list
  ; levels : (string, int) Hashtbl.t
  ; pulses : string list
  ; mutable now : int
  }

let make_box circuit ~pulses =
  let sim = Cyclesim.create circuit in
  List.iter (fun (_, r) -> r := Bits.zero (Bits.width !r)) (Cyclesim.in_ports sim);
  (Cyclesim.in_port sim "rst_n") := Bits.of_int ~width:1 0;
  Cyclesim.reset sim;
  (Cyclesim.in_port sim "rst_n") := Bits.of_int ~width:1 1;
  { sim; levels = Hashtbl.create 32; pulses; now = 0 }
;;

let level b name v = Hashtbl.replace b.levels name v

(* One clock cycle. Returns every output, read before the clock edge. *)
let cycle ?(pulses = []) b =
  List.iter
    (fun (name, r) ->
       if name <> "clock" && name <> "rst_n"
       then (
         let v =
           match List.assoc_opt name pulses with
           | Some v -> v
           | None ->
             if List.mem name b.pulses
             then 0
             else (try Hashtbl.find b.levels name with Not_found -> 0)
         in
         r := Bits.of_int ~width:(Bits.width !r) v))
    (Cyclesim.in_ports b.sim);
  Cyclesim.cycle_before_clock_edge b.sim;
  let outs = read_outs b.sim in
  Cyclesim.cycle_at_clock_edge b.sim;
  Cyclesim.cycle_after_clock_edge b.sim;
  b.now <- b.now + 1;
  outs
;;

(* [n] cycles. [pulses c] gives the pulses of cycle c, counted from 0 in this call. *)
let run ?(pulses = fun _ -> []) b n = Array.init n (fun c -> cycle ~pulses:(pulses c) b)

(* ---------- Engine: HALT and STEP (engine.md section 10) ---------- *)

let pio_pulses =
  [ "sm_restart"; "clkdiv_restart"; "fifo_flush"; "irq_clear"; "irq_force"; "fdebug_clear"
  ; "fdebug_set"; "txf_push"; "rxf_pop"; "instr_write"; "imem_write"; "step" ]
;;

(* The block with IMEM depth 32 and every divider at INT 1 (a tick every cycle), and the
   reset values of the other per-SM registers. *)
let pio_make ?(num_sms = 3) () =
  let b =
    make_box
      (Polyglot_hw.Pio_block.circuit_with ~num_sms ~imem_depth:32)
      ~pulses:pio_pulses
  in
  for k = 0 to 3 do
    level b (Printf.sprintf "clkdiv%d" k) 0x00010000;
    level b (Printf.sprintf "execctrl%d" k) 0x0001F000;
    level b (Printf.sprintf "shiftctrl%d" k) 0x000C0000;
    level b (Printf.sprintf "pinctrl%d" k) 0x14000000
  done;
  b
;;

let pio_load ?(at = 0) b words =
  List.iteri
    (fun k w -> ignore (cycle b ~pulses:[ "imem_write", 1; "imem_addr", at + k; "imem_data", w ]))
    words
;;

let pc_of outs n = out_of outs (Printf.sprintf "dbg_pc%d" n)
let cnt_of outs n = out_of outs (Printf.sprintf "dbg_cnt%d" n)
let delay_of outs n = (cnt_of outs n lsr 16) land 0x1F
let stall_of outs n = (cnt_of outs n lsr 24) land 0xF
let pcs outs n = Array.to_list (Array.map (fun o -> pc_of o n) outs)

let test_engine () =
  Printf.printf "engine: HALT and STEP\n%!";
  (* E1. One STEP is one tick, in cycle k+1 for a STEP in cycle k. The program is
     set pins 1; set pins 0; jmp 0, so the pc runs 0, 1, 2, 0. Steps at 2, 4, 5 and 8
     tick in cycles 3, 5, 6 and 9. *)
  let b = pio_make () in
  pio_load b [ 0xE001; 0xE000; 0x0000 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let steps = [ 2; 4; 5; 8 ] in
  let outs = run b 14 ~pulses:(fun c -> if List.mem c steps then [ "step", 1 ] else []) in
  let ticks = List.map (fun k -> k + 1) steps in
  let want =
    List.init 14 (fun c -> List.length (List.filter (fun t -> t < c) ticks) mod 3)
  in
  expect_ints "E1 one tick per STEP, at k+1, on a halted SM" (pcs outs 0) want;
  (* E2. A delay-3 instruction takes 4 steps. set pins 1 [3] completes on the first step
     (tick 3). The delay then takes ticks 5, 6 and 7, and the next instruction is
     attempted on tick 8, the fifth step. *)
  let b = pio_make () in
  pio_load b [ 0xE301; 0xE000; 0x0000 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let steps = [ 2; 4; 5; 6; 7 ] in
  let outs = run b 11 ~pulses:(fun c -> if List.mem c steps then [ "step", 1 ] else []) in
  expect_ints
    "E2 delay 3 takes 4 steps: pc"
    (pcs outs 0)
    [ 0; 0; 0; 0; 1; 1; 1; 1; 1; 2; 2 ];
  expect_ints
    "E2 delay counter"
    (Array.to_list (Array.map (fun o -> delay_of o 0) outs))
    [ 0; 0; 0; 0; 3; 3; 2; 1; 0; 0; 0 ];
  (* E3. A stalled pull block stays stalled across steps, with stall reason 1 (TX empty),
     and completes on the step after a TX push. Steps at 2 and 3 are stalled attempts.
     The push is at 5, with a step at 5, so the pull completes on tick 6. *)
  let b = pio_make () in
  pio_load b [ 0x80A0; 0xE001; 0x0000 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let pulses c =
    (if c = 2 || c = 3 || c = 5 then [ "step", 1 ] else [])
    @ if c = 5 then [ "txf_push", 1; "txf_sm", 0; "txf_data", 0x55 ] else []
  in
  let outs = run b 12 ~pulses in
  expect_ints "E3 pull stalls, then completes on the step after the push: pc"
    (pcs outs 0)
    [ 0; 0; 0; 0; 0; 0; 0; 1; 1; 1; 1; 1 ];
  expect_ints
    "E3 stall reason 1 while stalled, 0 after completion"
    (Array.to_list (Array.map (fun o -> stall_of o 0) outs))
    [ 0; 0; 0; 0; 1; 1; 1; 0; 0; 0; 0; 0 ];
  (* E4. Side-set only on the first attempt (engine.md R11). pull block side 1, with one
     side-set bit, drives pin 0 on its first attempt (tick 3) and stalls. A forced set
     pins 0 at 5 runs at 6, and clears pin 0. The stalled pull is retried on tick 9 and
     must not set pin 0 again. The push at 10 lets it complete on tick 11. set pins 1 runs
     on tick 13. *)
  let b = pio_make () in
  level b "pinctrl0" 0x34000000;
  (* With one side-set bit, set pins 1 needs side 1 too: side-set beats SET on the same pin
     (engine.md R2), so a side 0 would hold pin 0 low. *)
  pio_load b [ 0x90A0; 0xF001; 0x0000 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let pulses c =
    (if List.mem c [ 2; 8; 10; 12 ] then [ "step", 1 ] else [])
    @ (if c = 5 then [ "instr_write", 1; "instr_sm", 0; "instr_data", 0xE000 ] else [])
    @ if c = 10 then [ "txf_push", 1; "txf_sm", 0; "txf_data", 0x55 ] else []
  in
  let outs = run b 15 ~pulses in
  expect_ints
    "E4 pin 0 after the first attempt, the forced clear, the retry, and set pins 1"
    (Array.to_list (Array.map (fun o -> out_of o "pins_out" land 1) outs))
    [ 0; 0; 0; 0; 1; 1; 1; 0; 0; 0; 0; 0; 0; 0; 1 ];
  expect_ints
    "E4 pc: the pull completes on tick 11"
    (pcs outs 0)
    [ 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1; 1; 2 ];
  (* E5. STEP is ignored while HALT is 0. The divider is slow (INT 0 is 65536 cycles), so
     no tick comes in these 50 cycles and the steps cannot be the only tick. Then with
     HALT 1 and the SM disabled, steps do nothing either. *)
  let b = pio_make () in
  level b "clkdiv0" 0;
  pio_load b [ 0xE001; 0xE000; 0x0000 ];
  level b "sm_enable" 1;
  let outs =
    run b 50 ~pulses:(fun c -> if List.mem c [ 10; 20; 30 ] then [ "step", 1 ] else [])
  in
  expect_ints "E5 STEP with HALT 0 does nothing" (pcs outs 0) (List.init 50 (fun _ -> 0));
  level b "halt" 1;
  level b "sm_enable" 0;
  let outs =
    run b 20 ~pulses:(fun c -> if List.mem c [ 5; 10 ] then [ "step", 1 ] else [])
  in
  expect_ints "E5 STEP with the SM disabled does nothing" (pcs outs 0) (List.init 20 (fun _ -> 0));
  (* E6. A forced INSTR write while halted runs, and the step in that cycle is used up.
     A forced jmp 5 is written at 20 with a step at 20. It runs on 21, so pc is 5 from 22
     and stays there: the step is spent. set x, 7 at 5 runs on the step at 30 (tick 31). *)
  let b = pio_make () in
  pio_load b [ 0xE001; 0xE000; 0x0000 ];
  pio_load b ~at:5 [ 0xE027 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let pulses c =
    (if c = 20
     then [ "instr_write", 1; "instr_sm", 0; "instr_data", 0x0005; "step", 1 ]
     else [])
    @ if c = 30 then [ "step", 1 ] else []
  in
  let outs = run b 33 ~pulses in
  expect_ints
    "E6 forced jmp 5 runs while halted, and the step in its cycle is used up"
    (pcs outs 0)
    (List.init 33 (fun c -> if c <= 21 then 0 else if c <= 31 then 5 else 6));
  expect_int "E6 set x, 7 runs on the step at 30" (out_of outs.(32) "dbg_x0") 7;
  expect_int "E6 x before the step" (out_of outs.(31) "dbg_x0") 0;
  (* E7. The divider keeps running while HALT is set, and releasing HALT resumes the SM on
     the next divider tick. With INT 2 the divider ticks in odd cycles (counted from
     reset). The phase is 0 in even cycles and 256 in odd ones. HALT is released at
     relative cycle 30. *)
  let b = pio_make () in
  level b "clkdiv0" 0x00020000;
  pio_load b [ 0xE001; 0xE000; 0x0000 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let a0 = b.now in
  let o1 = run b 30 in
  level b "halt" 0;
  let o2 = run b 12 in
  let outs = Array.append o1 o2 in
  expect_ints
    "E7 dbg_phase keeps advancing while halted"
    (Array.to_list
       (Array.mapi (fun c o -> out_of o "dbg_phase0" - (((a0 + c) land 1) * 256)) outs))
    (List.init 42 (fun _ -> 0));
  let release = a0 + 30 in
  let ticks =
    List.filter (fun n -> n land 1 = 1 && n >= release) (List.init 200 Fun.id)
  in
  let want =
    List.init 42 (fun c ->
      List.length (List.filter (fun t -> t < a0 + c) ticks) mod 3)
  in
  expect_ints "E7 resumes on the next divider tick after release" (pcs outs 0) want;
  (* E8. STEP bits of absent SMs are ignored. With one SM, the bits for SM 1 to 3 are set
     in HALT and STEP while SM 0 runs freely. The pc counts one per cycle. *)
  let b = pio_make ~num_sms:1 () in
  pio_load b [ 0xE001; 0xE000; 0x0000 ];
  level b "halt" 0xE;
  level b "sm_enable" 1;
  let outs =
    run b 16 ~pulses:(fun c -> if c = 3 || c = 7 then [ "step", 0xE ] else [])
  in
  expect_ints "E8 absent SM bits of HALT and STEP do nothing" (pcs outs 0)
    (List.init 16 (fun c -> c mod 3));
  expect_int "E8 absent SM 1 reads 0" (pc_of outs.(15) 1) 0;
  (* E9. SM_RESTART does not touch the stored STEP (engine.md R16). A step and a restart
     of SM 0 in the same cycle 2 give one tick in cycle 3, so pc becomes 1 from cycle 4. *)
  let b = pio_make () in
  pio_load b [ 0xE001; 0xE000; 0x0000 ];
  level b "halt" 1;
  level b "sm_enable" 1;
  let outs =
    run b 8 ~pulses:(fun c -> if c = 2 then [ "step", 1; "sm_restart", 1 ] else [])
  in
  expect_ints "E9 restart in the step cycle does not cancel the step tick"
    (pcs outs 0) [ 0; 0; 0; 0; 1; 1; 1; 1 ]
;;

(* Every num_sms and IMEM depth has the halt and step inputs (engine.md section 3). *)
let test_ports () =
  Printf.printf "engine: ports\n%!";
  List.iter
    (fun n ->
       List.iter
         (fun d ->
            let sim =
              Cyclesim.create (Polyglot_hw.Pio_block.circuit_with ~num_sms:n ~imem_depth:d)
            in
            let ins = Cyclesim.in_ports sim in
            let has name w =
              match List.assoc_opt name ins with
              | Some r -> Bits.width !r = w
              | None -> false
            in
            expect_bool
              (Printf.sprintf "halt[4] and step[4] present, %d SMs, depth %d" n d)
              (has "halt" 4 && has "step" 4)
              true)
         [ 32; 64 ])
    [ 1; 2; 3; 4 ]
;;

(* ---------- Register block (chip.md 8.1, 8.2) ---------- *)

let regs_box ~num_sms =
  make_box
    (Polyglot_hw.Regs.circuit ~num_sms ~imem_depth:32 ~sram:false)
    ~pulses:[ "bus_write"; "bus_read"; "bus_commit" ]
;;

let rd b addr = out_of (cycle ~pulses:[ "bus_addr", addr ] b) "rdata"

let wr b addr data =
  cycle ~pulses:[ "bus_write", 1; "bus_addr", addr; "bus_wdata", data ] b
;;

let test_regs () =
  Printf.printf "register block: DBG_CTRL, PAD_INV, HWCFG\n%!";
  let b = regs_box ~num_sms:3 in
  expect_int "R1 DBG_CTRL reset" (rd b 0x060) 0;
  expect_int "R1 PAD_INV reset" (rd b 0x03C) 0;
  expect_int "R1 HWCFG version 2, 3 SMs, 32 words" (rd b 0x004) 0x20200304;
  let o = wr b 0x060 0xFF in
  expect_int "R2 STEP write-1 pulse in the write cycle (3 SMs)" (out_of o "step") 0x7;
  let o = cycle b in
  expect_int "R2 HALT stored, present SMs only" (out_of o "halt") 0x7;
  expect_int "R2 DBG_CTRL reads HALT and 0 in STEP" (rd b 0x060) 0x07;
  expect_int "R2 STEP is a one-cycle pulse" (out_of (cycle b) "step") 0;
  (* DBG_CTRL is a plain register: a write sets all of HALT, so a STEP written without
     HALT bits releases the SM. This follows chip.md 8.1 as written. *)
  let o = wr b 0x060 0x10 in
  expect_int "R3 STEP alone gives a pulse" (out_of o "step") 0x1;
  let o = cycle b in
  expect_int "R3 a write sets HALT, so HALT is 0 after a STEP-only write" (out_of o "halt") 0;
  let b1 = regs_box ~num_sms:1 in
  ignore (wr b1 0x060 0xFF);
  let o = cycle b1 in
  expect_int "R4 one SM: HALT bits of absent SMs ignored" (out_of o "halt") 0x1;
  expect_int "R4 one SM: STEP bits of absent SMs ignored" (out_of o "step") 0;
  expect_int "R4 one SM: DBG_CTRL reads 0x01" (rd b1 0x060) 0x01;
  (* PAD_INV: RW, mask 0x00FF7FFF. *)
  ignore (wr b 0x03C 0xFFFFFFFF);
  let o = cycle b in
  expect_int "R5 PAD_INV write mask" (rd b 0x03C) 0xFF7FFF;
  expect_int "R5 pad_inv output" (out_of o "pad_inv") 0xFF7FFF;
  ignore (wr b 0x03C 0x00008000);
  expect_int "R5 bit 15 is not stored" (rd b 0x03C) 0;
  ignore (wr b 0x03C 0x00010000);
  expect_int "R5 OE_INV bit 16 is stored" (rd b 0x03C) 0x10000
;;

(* ---------- Pad block (chip.md 9.2) ---------- *)

module Pins_circuit = Circuit.With_interface (Polyglot_hw.Pins.I) (Polyglot_hw.Pins.O)

let pins_eval inputs =
  let sim =
    Cyclesim.create
      (Pins_circuit.create_exn ~name:"pins" (Polyglot_hw.Pins.create ~num_sms:3))
  in
  List.iter
    (fun (name, v) ->
       let r = Cyclesim.in_port sim name in
       r := Bits.of_int ~width:(Bits.width !r) v)
    inputs;
  Cyclesim.cycle_before_clock_edge sim;
  read_outs sim
;;

(* The pads from chip.md 9.2, written out from the contract. Returns uo_out, uio_out and
   uio_oe. With 3 SMs, fstat = 0x0F000F00 has TXNFULL 1 and RXNEMPTY 0 for SMs 0 to 2. *)
let expected ~pout ~poe ~pod ~pinv ~hen ~irq ~fstat ~miso =
  let lvl = pout lxor (pinv land 0x7FFF) in
  let oe = (poe lxor (pinv lsr 16)) land 0xFF in
  let txnfull = lnot (fstat lsr 16) land 0x7 in
  let rxnempty = lnot (fstat lsr 8) land 0x7 in
  let src = (irq land 0xF) lor (rxnempty lsl 4) lor (txnfull lsl 8) in
  let host_irq = hen land src <> 0 in
  let uo6 = if hen <> 0 then Bool.to_int host_irq else (lvl lsr 14) land 1 in
  let uo_out = (miso lsl 7) lor (uo6 lsl 6) lor ((lvl lsr 8) land 0x3F) in
  let uio_out = lvl land 0xFF land lnot pod land 0xFF in
  let uio_oe = oe land lnot (pod land lvl) land 0xFF in
  uo_out, uio_out, uio_oe
;;

let test_pins () =
  Printf.printf "pads: PAD_INV, PAD_OD and HOST_IRQ\n%!";
  let check ~name ~pout ~poe ~pod ~pinv ~hen ~irq ~fstat ~miso =
    let o =
      pins_eval
        [ "pins_out", pout
        ; "pins_oe", poe
        ; "pad_od", pod
        ; "pad_inv", pinv
        ; "hostirq_en", hen
        ; "irq", irq
        ; "fstat", fstat
        ; "miso", miso
        ]
    in
    let uo, uio, oe = expected ~pout ~poe ~pod ~pinv ~hen ~irq ~fstat ~miso in
    expect_int (name ^ " uo_out") (out_of o "uo_out") uo;
    expect_int (name ^ " uio_out") (out_of o "uio_out") uio;
    expect_int (name ^ " uio_oe") (out_of o "uio_oe") oe
  in
  (* Every OUT_INV bit (0 to 14) and every OE_INV bit (16 to 23), each with and without
     PAD_OD, over several levels and directions. The baseline PAD_INV = 0 is included. *)
  let bits = 0 :: List.filter (fun i -> i <> 15) (List.init 24 Fun.id) in
  List.iter
    (fun i ->
       List.iter
         (fun pout ->
            List.iter
              (fun poe ->
                 List.iter
                   (fun pod ->
                      List.iter
                        (fun miso ->
                           check
                             ~name:(Printf.sprintf "PAD_INV bit %d" i)
                             ~pout
                             ~poe
                             ~pod
                             ~pinv:(if i = 0 then 0 else 1 lsl i)
                             ~hen:0
                             ~irq:0
                             ~fstat:0
                             ~miso)
                        [ 0; 1 ])
                   [ 0; 0x0F; 0xFF ])
              [ 0; 0x55; 0xFF ])
         [ 0; 0x2A55; 0x7FFF ])
    bits;
  (* HOST_IRQ claims uo_out[6] while HOSTIRQ_EN is set, so PAD_INV bit 14 does not reach
     the pad then. Source 0 is irq[0]. *)
  List.iter
    (fun irq ->
       List.iter
         (fun pinv ->
            List.iter
              (fun pout ->
                 check
                   ~name:"HOST_IRQ claims uo_out[6]"
                   ~pout
                   ~poe:0
                   ~pod:0
                   ~pinv
                   ~hen:1
                   ~irq
                   ~fstat:0x0F000F00
                   ~miso:0)
              [ 0; 0x4000 ])
         [ 0; 0x4000 ])
    [ 0; 1 ];
  (* Without HOSTIRQ_EN, uo_out[6] is pins_out[14] inverted by PAD_INV. *)
  let o =
    pins_eval [ "pins_out", 0; "pad_inv", 0x4000; "hostirq_en", 0; "irq", 1; "fstat", 0x0F000F00 ]
  in
  expect_int "uo_out[6] is ~pins_out[14] when HOST_IRQ is off" ((out_of o "uo_out" lsr 6) land 1) 1
;;

(* ---------- Chip and top: the host link (chip.md 6, 8) ---------- *)

type pin =
  { sck : int
  ; mosi : int
  ; cs : int
  }

let idle = { sck = 0; mosi = 0; cs = 1 }
let gap n = List.init n (fun _ -> idle)

(* One frame from CS falling, as in block3_smoke: each bit has [lo] cycles of SCK low and
   [hi] high, and the RISE of bit j is at rises.(j). *)
let frame ?(setup = 4) ?(lo = 3) ?(hi = 3) bits =
  let pins = ref [] in
  let pos = ref 0 in
  let push p =
    pins := p :: !pins;
    incr pos
  in
  let rises = Array.make (List.length bits) 0 in
  for _ = 1 to setup do
    push { sck = 0; mosi = 0; cs = 0 }
  done;
  List.iteri
    (fun j b ->
       for _ = 1 to lo do
         push { sck = 0; mosi = b; cs = 0 }
       done;
       rises.(j) <- !pos;
       for _ = 1 to hi do
         push { sck = 1; mosi = b; cs = 0 }
       done)
    bits;
  for _ = 1 to lo do
    push { sck = 0; mosi = 0; cs = 0 }
  done;
  List.rev !pins, rises
;;

let bits_of v n = List.init n (fun k -> (v lsr (n - 1 - k)) land 1)
let header ~r ~f ~addr = [ r; f; 0; 0; 0; 0; 0; 0 ] @ bits_of addr 16

let write_frame ?(f = 0) ~addr words =
  header ~r:0 ~f ~addr @ List.concat_map (fun w -> bits_of w 32) words
;;

let read_frame ?(f = 0) ~addr n = header ~r:1 ~f ~addr @ List.init (8 + (32 * n)) (fun _ -> 0)

(* A host: the chip or the top, with its pads. [uio_ext] is the external level of uio. *)
type host =
  { hsim : Cyclesim.t_port_list
  ; uio_ext : int
  }

let host_make circuit =
  let sim = Cyclesim.create circuit in
  List.iter (fun (_, r) -> r := Bits.zero (Bits.width !r)) (Cyclesim.in_ports sim);
  (Cyclesim.in_port sim "rst_n") := Bits.of_int ~width:1 0;
  Cyclesim.reset sim;
  (Cyclesim.in_port sim "rst_n") := Bits.of_int ~width:1 1;
  { hsim = sim; uio_ext = 0 }
;;

let hset h name v =
  let r = Cyclesim.in_port h.hsim name in
  r := Bits.of_int ~width:(Bits.width !r) v
;;

(* One cycle with SCK, MOSI and CS_N. The uio pads follow the testbench rule (engine.md
   R1), as in block3_smoke. *)
let drive h ?(sck = 0) ?(mosi = 0) ?(cs = 1) () =
  hset h "ui_in" ((sck lsl 5) lor (mosi lsl 6) lor (cs lsl 7));
  hset h "uio_in" h.uio_ext;
  Cyclesim.cycle_before_clock_edge h.hsim;
  let oe = Bits.to_int !(Cyclesim.out_port ~clock_edge:Before h.hsim "uio_oe") in
  let out = Bits.to_int !(Cyclesim.out_port ~clock_edge:Before h.hsim "uio_out") in
  hset h "uio_in" ((out land oe) lor (h.uio_ext land lnot oe land 0xFF));
  Cyclesim.cycle_before_clock_edge h.hsim;
  let outs = read_outs h.hsim in
  Cyclesim.cycle_at_clock_edge h.hsim;
  Cyclesim.cycle_after_clock_edge h.hsim;
  outs
;;

let spi h (pins : pin list) =
  Array.of_list (List.map (fun (p : pin) -> drive h ~sck:p.sck ~mosi:p.mosi ~cs:p.cs ()) pins)
;;

let miso_of o = (out_of o "uo_out" lsr 7) land 1

let sample_word outs rises j0 =
  List.fold_left
    (fun acc k -> (acc lsl 1) lor miso_of outs.(3 + rises.(j0 + k)))
    0
    (List.init 32 Fun.id)
;;

let chip_read ?(f = 0) h ~addr n =
  let pins, rises = frame (read_frame ~f ~addr n) in
  let outs = spi h (gap 3 @ pins @ gap 4) in
  List.init n (fun m -> sample_word outs rises (32 + (32 * m)))
;;

let chip_write ?(f = 0) h ~addr words =
  let pins, _ = frame (write_frame ~f ~addr words) in
  ignore (spi h (gap 3 @ pins @ gap 4))
;;

(* The flattened top (chip.md section 10): the Tiny Tapeout ports, with the shipped 3 SMs and
   64 words. It is flattened so that Cyclesim can simulate it as one circuit. *)
module Top_circuit = Circuit.With_interface (Polyglot_hw.Top.I) (Polyglot_hw.Top.O)

let top_circuit () =
  let scope = Scope.create ~flatten_design:true () in
  Top_circuit.create_exn
    ~name:"polyglot"
    (Polyglot_hw.Top.create ~num_sms:3 ~imem_depth:64 ~sram:false scope)
;;

let test_chip () =
  Printf.printf "chip and top: HWCFG, DBG_CTRL, PAD_IN\n%!";
  (* The 3/32 chip used by the checks below. The shipped chip is 3/64 (see C1). *)
  let chip () =
    host_make (Polyglot_hw.Chip.circuit ~num_sms:3 ~imem_depth:32 ~sram:false)
  in
  (* C1. HWCFG on the shipped top and on the shipped chip under it (3 SMs, 64 words). *)
  let top = host_make (top_circuit ()) in
  expect_int
    "C1 HWCFG reads 0x20400304 on the shipped top"
    (List.hd (chip_read top ~addr:0x004 1))
    0x20400304;
  let h =
    host_make (Polyglot_hw.Chip.circuit ~num_sms:3 ~imem_depth:64 ~sram:false)
  in
  expect_int
    "C1 HWCFG reads 0x20400304 on the chip"
    (List.hd (chip_read h ~addr:0x004 1))
    0x20400304;
  (* C2. One write of HALT = 1 and STEP = 1 (0x11) to a running SM. The program is set
     pins 1; set pins 0; jmp 0, and the SM ticks every cycle. The write is seen in cycle t
     (dbg_bus_write), so the SM ticks once more in t+1, and then stops. *)
  let h = chip () in
  chip_write h ~addr:0x100 [ 0xE001; 0xE000; 0x0000 ];
  chip_write h ~addr:0x008 [ 0x1 ];
  ignore (spi h (gap 10));
  let pins, _ = frame (write_frame ~addr:0x060 [ 0x11 ]) in
  let outs = spi h (gap 3 @ pins @ gap 16) in
  let t =
    let r = ref (-1) in
    Array.iteri
      (fun i o -> if !r < 0 && out_of o "dbg_bus_write" = 1 then r := i)
      outs;
    !r
  in
  expect_bool "C2 the DBG_CTRL write is on the bus" (t >= 0) true;
  if t >= 0
  then (
    let p i = pc_of outs.(i) 0 in
    expect_bool "C2 running: one tick per cycle before the write" (p (t + 1) = (p t + 1) mod 3) true;
    expect_bool "C2 one tick for the STEP, in t+1" (p (t + 2) = (p (t + 1) + 1) mod 3) true;
    expect_ints
      "C2 halted after that tick"
      (List.init 12 (fun k -> p (t + 2 + k)))
      (List.init 12 (fun _ -> p (t + 2))));
  expect_int "C2 DBG_CTRL reads HALT 1" (List.hd (chip_read h ~addr:0x060 1)) 0x01;
  (* C3. PAD_INV through the pads and PAD_IN. PAD_INV = 0x4100 inverts pins 8 and 14. Their
     pads read 1 (pins_out is 0), so PAD_IN bits 8 and 14 read the inverted pad level. *)
  let h = chip () in
  chip_write h ~addr:0x03C [ 0x4100 ];
  let v = List.hd (chip_read h ~addr:0x02C 1) in
  expect_int "C3 PAD_IN pins 8 to 14 show the inverted pad level" ((v lsr 8) land 0x7F) 0x41;
  expect_int "C3 PAD_IN pins 0 to 7 are the uio pads" (v land 0xFF) 0;
  let o = spi h (gap 2) in
  expect_int "C3 uo_out[0] is the inverted pin 8" (out_of o.(1) "uo_out" land 1) 1;
  expect_int "C3 uo_out[6] is the inverted pin 14" ((out_of o.(1) "uo_out" lsr 6) land 1) 1
;;

let () =
  test_engine ();
  test_ports ();
  test_regs ();
  test_pins ();
  test_chip ();
  Printf.printf "checks: %d, failures: %d\n" !checks !failures;
  if !failures > 0 then exit 1
;;
