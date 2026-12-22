(* Block 7 survivor cases, round 2: chip-level counterparts of the pio-level groups of surv.ml
   (Model-A lane, .claude/orchestrator/b7surv/requests.md). Only the polyglot top's pins are judged
   (uo_out, uio_out, uio_oe), so every effect is put on a pin: by the SM itself (MOV/OUT/SET PINS,
   side-set, pindirs) or by a host read over MISO.

   The main tool is the EXEC sweep. An SM runs a small loop from IMEM that holds an instruction word
   in X, executes it with MOV EXEC, X, shows ISR (and OSR) on pins 0 to 14, and decrements X by one
   until it equals Y. So one launch runs every instruction word of a range: a field sweep (all bit
   counts and sources of IN, all MOV dest/op/source words, ...) at about 10 cycles a word, without
   one host frame per word. X, Y and the OSR pattern are loaded by the host through the TX FIFO and
   forced PULL / MOV X,OSR (chip.md 8.1, engine.md F1), so the SMs run ordinary legal programs.

   Pads: pins 0 to 7 uio, 8 to 14 uo_out[6:0], 15 MISO, 16 to 20 ui_in[4:0], 21 to 23 SCK, MOSI, CS_N
   (chip.md 9.1). *)

module Isa = Polyglot_isa.Isa
module S = Chip_surv

let enc = Isa.encode

(* A builder with write coalescing: consecutive writes to one address become one fixed-address
   burst frame (chip.md 6.3 CMD F), so a run of forced instructions or FIFO pushes costs 4 cycles a
   bit and no frame overhead. *)
type c =
  { b : S.b
  ; mutable pend : (int * int list) option
  }

let mk () = { b = S.mk (); pend = None }

let fl c =
  match c.pend with
  | None -> ()
  | Some (a, ws) ->
    c.pend <- None;
    let ws = List.rev ws in
    S.frame c.b
      (Array.concat
         ([ [| 0; 1; 0; 0; 0; 0; 0; 0 |]; S.abits a ] @ List.map S.wbits ws))
;;

let wr c addr w =
  match c.pend with
  | Some (a, ws) when a = addr -> c.pend <- Some (a, w :: ws)
  | _ ->
    fl c;
    c.pend <- Some (addr, [ w ])
;;

(* An incrementing write burst. *)
let wburst c addr ws = fl c; S.write_burst c.b addr ws

(* A read of [n] words from one address (fixed) or consecutive addresses. *)
let rd ?(fixed = false) c addr n =
  fl c;
  S.frame c.b
    (Array.concat
       [ [| 1; (if fixed then 1 else 0); 0; 0; 0; 0; 0; 0 |]; S.abits addr; Array.make 8 0; Array.make (32 * n) 0 ])
;;

let idle c n = fl c; S.idle c.b n
let pads c ~uio ~ui5 = fl c; c.b.S.uio <- uio; c.b.S.ui5 <- ui5
let raw c ~csn ~mosi ~sck n = fl c; S.raw c.b ~csn ~mosi ~sck n

let finish c : Chip_case.t = fl c; S.finish c.b
let sm_base = S.sm_base
let txf sm = 0x040 + (4 * sm)
let rxf sm = 0x050 + (4 * sm)
let instr sm = sm_base sm + 0x10
let ctrl = 0x008
let forced c sm w = wr c (instr sm) w
let m32 = 0xFFFF_FFFF
let clkdiv_r sm = sm_base sm
let execctrl_r sm = sm_base sm + 4
let shiftctrl_r sm = sm_base sm + 8
let pinctrl_r sm = sm_base sm + 0x14

(* ---- instruction words ---- *)
let mov ?(op = Isa.Op_none) dest source = enc (Isa.Mov { delay_side = 0; dest; op; source })
let jmp cond addr = enc (Isa.Jmp { delay_side = 0; cond; addr })
let set dest data = enc (Isa.Set { delay_side = 0; dest; data })
let in_ source n = enc (Isa.In { delay_side = 0; source; bit_count = n })
let out_ dest n = enc (Isa.Out { delay_side = 0; dest; bit_count = n })
let pull_b = enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
let push_nb = enc (Isa.Push { delay_side = 0; if_full = false; block = false })
let pinctrl = Polyglot_lockstep.Surv.pinctrl
let shiftctrl = Polyglot_lockstep.Surv.shiftctrl
let execctrl ?(wrap_top = 31) ?(wrap_bottom = 0) ?(sticky = 0) ?(jmp_pin = 0) ?(side_pindir = 0)
    ?(side_en = 0) ?(status_n = 0) () =
  status_n lor (wrap_bottom lsl 7) lor (wrap_top lsl 12) lor (sticky lsl 17) lor (jmp_pin lsl 24)
  lor (side_pindir lsl 29) lor (side_en lsl 30)
;;

(* ---- the EXEC sweep programs, at IMEM word [a] ---- *)

(* One pass: ISR is reloaded from the OSR pattern, the word in X runs, ISR and OSR go to pins 0 to
   14 (low bits, then the reversed high bits), and X steps down to Y. 9 words. *)
let sweep_once a =
  [ mov Isa.Mov_isr Isa.Ms_osr
  ; mov Isa.Mov_exec Isa.Ms_x
  ; mov Isa.Mov_pins Isa.Ms_isr
  ; mov ~op:Isa.Op_reverse Isa.Mov_pins Isa.Ms_isr
  ; mov Isa.Mov_pins Isa.Ms_osr
  ; mov ~op:Isa.Op_reverse Isa.Mov_pins Isa.Ms_osr
  ; jmp Isa.X_ne_y (a + 8)
  ; jmp Isa.Always (a + 7)
  ; jmp Isa.X_dec a
  ]
;;

(* The same without the emit, restarting from the OSR (which holds the top word): it runs for ever,
   so the host can change the configuration while it sweeps. 5 words. *)
let sweep_loop a =
  [ mov Isa.Mov_exec Isa.Ms_x
  ; jmp Isa.X_ne_y (a + 4)
  ; mov Isa.Mov_x Isa.Ms_osr
  ; jmp Isa.Always a
  ; jmp Isa.X_dec a
  ]
;;

(* Load X, Y and the OSR of [sm] and start it at [pc]. The SM must be disabled. *)
let launch c ~sm ~x ~y ~pat ~pc =
  wr c (txf sm) x;
  wr c (txf sm) y;
  wr c (txf sm) pat;
  forced c sm pull_b;
  forced c sm (mov Isa.Mov_x Isa.Ms_osr);
  forced c sm pull_b;
  forced c sm (mov Isa.Mov_y Isa.Ms_osr);
  forced c sm pull_b;
  forced c sm (jmp Isa.Always pc)
;;

(* Run the SMs in [mask] for [cycles], read PC and X of the lowest (MISO), stop them. *)
let run c ~mask ~cycles =
  wr c ctrl mask;
  idle c cycles;
  let sm = if mask land 1 = 1 then 0 else if mask land 2 = 2 then 1 else 2 in
  rd c (sm_base sm + 0x0C) 1;
  rd c (sm_base sm + 0x2C) 1;
  wr c ctrl 0
;;

let pat1 = 0xC2B2_AE35
let pat2 = 0x9E37_79B1

(* ---------------------------------------------------------------------------------------- *)
(* IN sweep: IN pins, x, y, null, isr, osr, status (lcu, source 4, is left out: it stalls without a
   frame) with every bit count 1 to 32 (isa.md IN), the ISR shifting right or left, on SM [sm].
   Requests 38 97 84 66 103 8 186 127 and the IN part of 24 49 81 171 193. *)
let in_sweep ~sm : Chip_case.t =
  let c = mk () in
  wburst c 0x100 (sweep_once 0);
  List.iter
    (fun right ->
      wr c (shiftctrl_r sm) (shiftctrl ~in_right:(if right then 1 else 0) ());
      wr c (pinctrl_r sm) (pinctrl ~out_base:0 ~out_count:15 ~in_base:(3 * sm) ());
      wr c (execctrl_r sm) (execctrl ~status_n:2 ());
      pads c ~uio:0x96 ~ui5:0x0A;
      (* sources 7, 6, 5 (osr, isr, status) then 3, 2, 1, 0 (null, y, x, pins) *)
      List.iter
        (fun (x, y) ->
          launch c ~sm ~x ~y ~pat:pat1 ~pc:0;
          run c ~mask:(1 lsl sm) ~cycles:(((x - y + 1) * 11) + 40))
        [ 0x40FF, 0x40A0; 0x407F, 0x4000 ])
    [ true; false ];
  finish c
;;

let in_sweeps () = List.init 3 (fun sm -> Printf.sprintf "chip_in_sweep_sm%d" sm, in_sweep ~sm)

(* ---------------------------------------------------------------------------------------- *)
(* MOV sweep: every MOV word (dest, op, source) for dest pins, reserved 3, isr, osr (x, y, exec, pc
   would clobber the sweep), on each SM, with LCU_CRC loaded (source crc) and STATUS. Requests
   24 49 81 171 193, 124 270 296 273 (decode and datapath arms), 227 (op 3 and dest 3 are reserved). *)
let mov_sweep () : Chip_case.t =
  let c = mk () in
  wburst c 0x100 (sweep_once 0);
  for sm = 0 to 2 do
    wr c (sm_base sm + 0x1C) (S.lcu_cfg ());
    wr c (sm_base sm + 0x28) (0x5A3C_96E1 + sm);
    wr c (pinctrl_r sm) (pinctrl ~out_base:0 ~out_count:15 ~in_base:(5 * sm) ());
    wr c (execctrl_r sm) (execctrl ~status_n:3 ());
    wr c (shiftctrl_r sm) (shiftctrl ~in_right:(sm land 1) ());
    pads c ~uio:(0x5A lxor sm) ~ui5:(0x13 lxor sm);
    List.iter
      (fun (x, y) ->
        launch c ~sm ~x ~y ~pat:(pat2 + sm) ~pc:0;
        run c ~mask:(1 lsl sm) ~cycles:(((x - y + 1) * 11) + 40))
      [ 0xA01F, 0xA000 (* dest pins *)
      ; 0xA07F, 0xA060 (* dest 3: reserved *)
      ; 0xA0DF, 0xA0C0 (* dest isr *)
      ; 0xA0FF, 0xA0E0 (* dest osr *)
      ]
  done;
  finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* OUT sweep: OUT pins, null, pindirs and isr with every bit count 1 to 32 (isa.md OUT), for the
   OUT_BASE/OUT_COUNT and shift direction of each configuration, with autopull from words the host
   pushes while the SM runs (R5). Observed: the pins the OUT writes (OUT_COUNT pins from OUT_BASE,
   the uio_oe of pins 0 to 7 for pindirs) and ISR on pins 0 to 14.
   Requests 222 258 192 144 169 181 66 103 and the OUT part of 24 49 81 171 193. *)
let out_run c ~sm ~x ~y ~ob ~oc ~right =
  wr c (pinctrl_r sm) (pinctrl ~out_base:ob ~out_count:oc ());
  for _ = 1 to 5 do forced c sm (enc (Isa.Pull { delay_side = 0; if_empty = false; block = false })) done;
  (* autopull only after the launch: a PULL under autopull is a no-op on a full OSR (R4) *)
  launch c ~sm ~x ~y ~pat:(0x6D5B_A3C9 lxor (ob * 0x01010101)) ~pc:0;
  wr c (shiftctrl_r sm) (shiftctrl ~out_right:(if right then 1 else 0) ~autopull:1 ~pull_th:0 ());
  wr c ctrl (1 lsl sm);
  for r = 0 to 5 do
    for j = 0 to 3 do
      wr c (txf sm) (0xA5C3_0F96 lxor (((r * 4) + j) * 0x0123_4567) lxor (ob lsl 20))
    done;
    idle c 120
  done;
  idle c (((x - y + 1) * 14) + 100);
  rd c (sm_base sm + 0x0C) 1;
  wr c ctrl 0;
  wr c (shiftctrl_r sm) (shiftctrl ())
;;

let out_configs = [ 0, 15, true; 0, 5, false; 3, 5, true; 7, 8, false; 10, 5, true; 30, 5, false; 31, 15, true; 14, 1, false ]

let out_sweep ~name ~ranges ~configs : string * Chip_case.t =
  let c = mk () in
  wburst c 0x100 (sweep_once 0);
  pads c ~uio:0x00 ~ui5:0x00;
  List.iteri
    (fun i (ob, oc, right) ->
      List.iter (fun (x, y) -> out_run c ~sm:(i mod 3) ~x ~y ~ob ~oc ~right) ranges)
    configs;
  name, finish c
;;

let out_sweeps () =
  [ out_sweep ~name:"chip_out_sweep_pins" ~ranges:[ 0x601F, 0x6000 ] ~configs:out_configs
  ; out_sweep ~name:"chip_out_sweep_pindirs" ~ranges:[ 0x609F, 0x6080 ] ~configs:out_configs
  ; out_sweep ~name:"chip_out_sweep_isr_null" ~ranges:[ 0x60DF, 0x60C0; 0x607F, 0x6060 ]
      ~configs:[ 0, 15, true; 0, 15, false; 0, 15, true ]
  ]
;;

(* ---------------------------------------------------------------------------------------- *)
(* SET sweep: SET PINS and SET PINDIRS with every 5-bit datum, looped for ever by the EXEC
   sweep, while the host steps SET_BASE and SET_COUNT of the three SMs (windows 5 apart). The
   mask is count pins from the base (wrapping at 32); the pins that reach a pad are 0 to 14
   (levels) and 0 to 7 (uio_oe). Requests 222 258 144 169 181 192 and 215 (sticky record). *)
let set_sweep ~name ~top ~bot ~configs : string * Chip_case.t =
  let c = mk () in
  wburst c (0x100 + 64) (sweep_loop 16);
  pads c ~uio:0x00 ~ui5:0x00;
  for sm = 0 to 2 do
    wr c (execctrl_r sm) (execctrl ~wrap_top:20 ~wrap_bottom:16 ());
    launch c ~sm ~x:top ~y:bot ~pat:top ~pc:16
  done;
  wr c ctrl 7;
  List.iter
    (fun (b, cnt, step) ->
      for sm = 0 to 2 do
        wr c (pinctrl_r sm) (pinctrl ~set_base:((b + (step * sm)) land 31) ~set_count:cnt ())
      done;
      idle c 300)
    configs;
  idle c 100;
  wr c ctrl 0;
  name, finish c
;;

let set_sweeps () =
  let lev =
    List.concat_map (fun b -> List.map (fun cnt -> b, cnt, 5) [ 5; 1; 2; 3; 4 ]) [ 0; 1; 2; 3; 4; 29; 31 ]
  in
  let dir =
    List.concat_map (fun b -> List.map (fun cnt -> b, cnt, 2) [ 5; 1; 3 ]) [ 0; 1; 2; 3; 4; 5; 6; 7; 28; 30; 31 ]
  in
  [ set_sweep ~name:"chip_set_sweep_pins" ~top:0xE01F ~bot:0xE000 ~configs:lev
  ; set_sweep ~name:"chip_set_sweep_pindirs" ~top:0xE09F ~bot:0xE080 ~configs:dir
  ]
;;

(* ---------------------------------------------------------------------------------------- *)
(* Side-set sweep: a NOP (MOV Y, Y) whose delay/side-set field takes every value (bits 12:8), looped,
   with SIDESET_COUNT 1 to 5, SIDE_EN 0 and 1 and SIDE_PINDIR 0 or 1, at two SIDESET_BASEs per SM.
   Requests 306 175 (levels on pins 0 to 14), 236 292 (SIDE_PINDIR: uio_oe of pins 0 to 7). *)
let side_sweep ~name ~pd ~bases ~step : string * Chip_case.t =
  let c = mk () in
  wburst c (0x100 + 64) (sweep_loop 16);
  pads c ~uio:0x00 ~ui5:0x00;
  let top = 0xA042 lor 0x1F00 and bot = 0xA042 in
  for sm = 0 to 2 do
    wr c (execctrl_r sm) (execctrl ~wrap_top:20 ~wrap_bottom:16 ());
    launch c ~sm ~x:top ~y:bot ~pat:top ~pc:16
  done;
  wr c ctrl 7;
  List.iter
    (fun b ->
      List.iter
        (fun (sc, en) ->
          for sm = 0 to 2 do
            wr c (execctrl_r sm) (execctrl ~wrap_top:20 ~wrap_bottom:16 ~side_en:en ~side_pindir:pd ());
            wr c (pinctrl_r sm) (pinctrl ~side_base:((b + (step * sm)) land 31) ~set_count:0 ~side_count:sc ())
          done;
          idle c 500)
        [ 1, 0; 2, 0; 3, 0; 5, 0; 1, 1; 2, 1; 3, 1; 4, 1; 5, 1 ])
    bases;
  wr c ctrl 0;
  name, finish c
;;

let side_sweeps () =
  [ side_sweep ~name:"chip_side_sweep_levels" ~pd:0 ~bases:[ 0; 3 ] ~step:5
  ; side_sweep ~name:"chip_side_sweep_dirs" ~pd:1 ~bases:[ 0; 3 ] ~step:2
  ]
;;

(* ---------------------------------------------------------------------------------------- *)
(* Counter programs: the SM counts what it completes on pins 0 to 14 (MOV PINS, ~Y after
   JMP Y--), so a stall shows as the count where it stopped.
   push: IN NULL, 1 with autopush; the count at the stall is capacity x threshold.
   pull: OUT NULL, 1 with autopull from a TX FIFO that holds a few words.
   pullb: PULL block; the count is the TX FIFO capacity. *)
let counter_prog a body =
  [ body
  ; jmp Isa.Y_dec (a + 2)
  ; mov ~op:Isa.Op_invert Isa.Mov_pins Isa.Ms_y
  ; jmp Isa.Always a
  ]
;;

let push_prog a = counter_prog a (in_ Isa.In_null 1)
let pull_prog a = counter_prog a (out_ Isa.Out_null 1)
let pullb_prog a = counter_prog a pull_b
let counters_image () = push_prog 0 @ [ 0; 0; 0; 0 ] @ pull_prog 8 @ [ 0; 0; 0; 0 ] @ pullb_prog 16
let start_at c sm pc = forced c sm (set Isa.Set_y 0); forced c sm (jmp Isa.Always pc)

let thresholds = [ 1; 2; 4; 8; 16; 0; 3; 5; 6; 7; 9; 15; 17; 24; 31; 12 ]

(* Autopush thresholds 0 (= 32) to 31 (R6, engine.md 3) on SM [sm]: IN NULL, 1 until the RX FIFO
   (4 words) is full and the next push stalls the IN. The count at the stall, FSTAT and FLEVEL, and
   the popped words show the threshold and the FIFO level. Requests 100, 106. *)
let thresh_push ~sm : Chip_case.t =
  let c = mk () in
  wburst c 0x100 (counters_image ());
  wr c (pinctrl_r sm) (pinctrl ~out_base:0 ~out_count:15 ());
  List.iteri
    (fun i t ->
      let t' = if t = 0 then 32 else t in
      wr c ctrl 0;
      wr c (shiftctrl_r sm) (shiftctrl ~autopush:1 ~push_th:t ~in_right:(i land 1) ());
      start_at c sm 0;
      wr c ctrl ((1 lsl sm) lor (1 lsl (4 + sm)));
      idle c ((4 * ((4 * t') + 4)) + 60);
      rd c 0x00C 1;
      rd c 0x014 1;
      rd ~fixed:true c (rxf sm) 5;
      idle c 20;
      rd c 0x00C 1;
      wr c ctrl 0;
      rd ~fixed:true c (rxf sm) 2)
    thresholds;
  finish c
;;

(* Autopull thresholds: OUT NULL, 1 until the three pushed words are used up and the refill stalls
   the OUT. Requests 100, 106. *)
let thresh_pull ~sm : Chip_case.t =
  let c = mk () in
  wburst c 0x100 (counters_image ());
  wr c (pinctrl_r sm) (pinctrl ~out_base:0 ~out_count:15 ());
  List.iteri
    (fun i t ->
      let t' = if t = 0 then 32 else t in
      wr c ctrl 0;
      wr c (shiftctrl_r sm) (shiftctrl ~autopull:1 ~pull_th:t ~out_right:(i land 1) ());
      start_at c sm 8;
      for j = 0 to 2 do wr c (txf sm) (0xA5C3_0F96 lxor (j * 0x1111_1111)) done;
      wr c ctrl ((1 lsl sm) lor (1 lsl (4 + sm)));
      idle c ((4 * ((3 * t') + 6)) + 60);
      rd c 0x00C 1;
      rd c 0x014 1;
      wr c ctrl 0)
    thresholds;
  finish c
;;

(* FIFO join (engine.md 3, chip.md 8.2): FJOIN none, TX and RX on every SM. The TX capacity is the
   count of blocking PULLs that complete from 12 pushed words (4, 8 or 0); the RX capacity the count
   of autopush INs before the stall (4, 0 or 8). FSTAT, FLEVEL and the popped words are read.
   Requests 223 257 (and 106). *)
let fifo_join () : Chip_case.t =
  let c = mk () in
  wburst c 0x100 (counters_image ());
  for sm = 0 to 2 do
    wr c (pinctrl_r sm) (pinctrl ~out_base:0 ~out_count:15 ());
    for mode = 0 to 2 do
      let sh = shiftctrl ~autopush:1 ~push_th:1 ~fjoin_tx:(if mode = 1 then 1 else 0) ~fjoin_rx:(if mode = 2 then 1 else 0) () in
      wr c ctrl 0;
      wr c (shiftctrl_r sm) sh;
      for j = 0 to 11 do wr c (txf sm) (0x1000_0000 + (sm lsl 16) + j) done;
      rd c 0x00C 1;
      rd c 0x014 1;
      start_at c sm 16;
      wr c ctrl ((1 lsl sm) lor (1 lsl (4 + sm)));
      idle c 160;
      rd c 0x00C 1;
      rd c 0x014 1;
      wr c ctrl 0;
      start_at c sm 0;
      wr c ctrl ((1 lsl sm) lor (1 lsl (4 + sm)));
      idle c 200;
      rd c 0x00C 1;
      rd c 0x014 1;
      rd ~fixed:true c (rxf sm) 9;
      wr c ctrl 0;
      rd ~fixed:true c (rxf sm) 2
    done
  done;
  finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* OUT_STICKY (engine.md 6): the SM re-asserts its last OUT, SET or MOV pin write in every cycle it
   makes none, so a side-set value on the same pins lasts one instruction. Programs: an OUT PINS, 15
   (A), a SET PINS (B) and a MOV PINS (C) write, then NOPs with the side-set value 31 and 0 on 5 pins
   from SIDESET_BASE. SM k runs with OUT_STICKY on; every third run has it off (control). Request 215. *)
let sticky () : Chip_case.t =
  let c = mk () in
  let nop = mov Isa.Mov_x Isa.Ms_x in
  let side v = (nop lor (v lsl 8)) in
  let prog a w =
    [ w; side 31; nop; side 0; nop; nop; jmp Isa.Always a ]
  in
  let progA = prog 0 (out_ Isa.Out_pins 15) in
  let progB = prog 8 (set Isa.Set_pins 0x15) in
  let progC = prog 16 (mov Isa.Mov_pins Isa.Ms_y) in
  (* A and C reload the OSR / use Y: A needs the OSR pattern back each pass *)
  let progA = [ mov Isa.Mov_osr Isa.Ms_y; out_ Isa.Out_pins 15; side 31; nop; side 0; nop; jmp Isa.Always 0 ] |> fun l -> ignore progA; l in
  wburst c 0x100 (progA @ [ 0 ] @ progB @ [ 0 ] @ progC);
  let i = ref 0 in
  List.iter
    (fun (prog_a, pat) ->
      List.iter
        (fun b ->
          let sm = !i mod 3 in
          let sticky = if !i mod 4 = 3 then 0 else 1 in
          incr i;
          wr c ctrl 0;
          wr c (execctrl_r sm) (execctrl ~sticky ~wrap_top:(prog_a + 6) ~wrap_bottom:prog_a ());
          wr c (pinctrl_r sm)
            (pinctrl ~out_base:0 ~out_count:15 ~set_base:b ~set_count:5 ~side_base:b ~side_count:5 ());
          launch c ~sm ~x:0 ~y:pat ~pat ~pc:prog_a;
          wr c ctrl (1 lsl sm);
          idle c 90;
          rd c (sm_base sm + 0x0C) 1;
          wr c ctrl 0)
        [ 0; 5; 10 ])
    [ 0, 0x5555; 8, 0x2AAA; 16, 0x5555; 0, 0x7FFF; 8, 0x0A0A; 16, 0x2AAA ];
  finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* IMEM (chip.md 8.1, engine.md 9): every word is SET PINS (hash) so the pads show which word ran.
   Writes go one frame per word in descending order (and again ascending with a different hash, then
   word 57 and its neighbours alone), and each SM runs all 64 words (two pages of 32) after each pass.
   Requests 55 (word 57 write decode), 300 (IMEM read mux, via the fetch of each word). *)
let imem_walk ~name ~order ~hashes ~words_alone : string * Chip_case.t =
  let c = mk () in
  let setw h w = set Isa.Set_pins ((((w * h) + (w lsr 2)) lxor (w lsr 4)) land 31) in
  let run_all () =
    for sm = 0 to 2 do
      wr c (pinctrl_r sm) (pinctrl ~set_base:(5 * sm) ~set_count:5 ());
      wr c (execctrl_r sm) (execctrl ~wrap_top:31 ());
      for page = 0 to 1 do
        wr c (sm_base sm + 0x18) page;
        forced c sm (jmp Isa.Always 0);
        wr c ctrl (1 lsl sm);
        idle c 45;
        wr c ctrl 0
      done;
      wr c (sm_base sm + 0x18) 0;
      forced c sm (jmp Isa.Always 0)
    done
  in
  List.iter
    (fun h ->
      List.iter (fun w -> wburst c (0x100 + (4 * w)) [ setw h w ]) order;
      run_all ())
    hashes;
  List.iter
    (fun (w, v) ->
      wburst c (0x100 + (4 * w)) [ set Isa.Set_pins v ];
      run_all ())
    words_alone;
  name, finish c
;;

let desc = List.init 64 (fun i -> 63 - i)
let asc = List.init 64 (fun i -> i)

let imem_walks () =
  [ imem_walk ~name:"chip_imem_walk_desc" ~order:desc ~hashes:[ 3; 5 ]
      ~words_alone:[ 57, 0x15; 57, 0x0A; 25, 0x1F; 56, 1; 58, 2; 41, 4; 9, 8; 49, 16 ]
  ; imem_walk ~name:"chip_imem_walk_asc" ~order:asc ~hashes:[ 7; 11 ]
      ~words_alone:[ 57, 0x1B; 25, 0x04; 61, 0x11; 59, 0x0E; 53, 0x07; 63, 0x1D; 33, 0x13; 1, 0x1E ]
  ]
;;

(* ---------------------------------------------------------------------------------------- *)
(* Legality (isa.md): each run of reserved encodings that the field sweep finds (WAIT 0x2048 to
   0x207F, 0x20C8 to 0x20FF; PUSH/PULL with the reserved low bits; MOV dest 3, bit 3 of the op;
   IRQ and SET reserved fields) is executed through MOV EXEC, then PC and X are read. The
   sweep must go on as after a NOP. Requests 227, 124. *)
let illegal_runs =
  [ 0x2048, 0x204f; 0x2058, 0x207f; 0x20c8, 0x20cf; 0x20d8, 0x20ff
  ; 0x8001, 0x801f; 0x8021, 0x803f; 0x8041, 0x805f; 0x8061, 0x807f
  ; 0x8081, 0x809f; 0x80a1, 0x80bf; 0x80c1, 0x80df; 0x80e1, 0x80ff
  ; 0xa018, 0xa01f; 0xa038, 0xa03f; 0xa058, 0xa07f; 0xa098, 0xa09f; 0xa0b8, 0xa0bf
  ; 0xa0d8, 0xa0df; 0xa0f8, 0xa0ff; 0xc008, 0xc00f; 0xc018, 0xc01f; 0xc028, 0xc02f
  ; 0xc038, 0xc03f; 0xc048, 0xc04f; 0xc058, 0xc05f; 0xc068, 0xc06f; 0xc078, 0xc0ff
  ; 0xe0a0, 0xe0ff ]
;;

let legality ~part : string * Chip_case.t =
  let c = mk () in
  wburst c 0x100 (sweep_once 0);
  wr c (pinctrl_r 0) (pinctrl ~out_base:0 ~out_count:15 ());
  pads c ~uio:0x00 ~ui5:0x00;
  List.iteri
    (fun i (lo, hi) ->
      if i land 1 = part
      then (
        launch c ~sm:0 ~x:hi ~y:lo ~pat:pat1 ~pc:0;
        run c ~mask:1 ~cycles:(((hi - lo + 1) * 11) + 40);
        rd c (sm_base 0 + 0x2C) 5))
    illegal_runs;
  Printf.sprintf "chip_legality_%d" part, finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* Readback with real bits in every lane (request 72): the debug registers after loads of all-ones
   and alternating patterns, DBG_CNT with the shift counts and a delay in progress, EXECCTRL while
   stalled (bit 31), LCU_CFG with the flags up (set lcu 15), STATUS and EXT. *)
let readback2 () : Chip_case.t =
  let c = mk () in
  for sm = 0 to 2 do
    List.iteri
      (fun k pat ->
        wr c (txf sm) pat;
        forced c sm pull_b;
        forced c sm (mov Isa.Mov_x Isa.Ms_osr);
        forced c sm (mov Isa.Mov_y Isa.Ms_osr);
        forced c sm (mov ~op:Isa.Op_invert Isa.Mov_isr Isa.Ms_x);
        forced c sm (in_ Isa.In_x (1 + (k * 5)));
        wr c (txf sm) (lnot pat land m32);
        forced c sm pull_b;
        forced c sm (out_ Isa.Out_null (1 + (k * 4)));
        forced c sm (mov ~op:Isa.Op_reverse Isa.Mov_x Isa.Ms_isr);
        rd c (sm_base sm + 0x2C) 5;
        rd c (sm_base sm + 0x04) 1;
        rd c (sm_base sm + 0x1C) 1;
        rd c (sm_base sm + 0x0C) 2)
      [ 0xFFFF_FFFF; 0x5555_5555; 0xAAAA_AAAA; 0x8000_0001; 0x0F0F_0F0F; 0xF0F0_F0F0; 0x1234_5678 ];
    (* a delay in progress: SET X,31 [31] read the cycle after; stalls: WAIT never, PULL block *)
    forced c sm (set Isa.Set_x 31 lor 0x1F00);
    rd c (sm_base sm + 0x3C) 1;
    rd c (sm_base sm + 0x04) 1;
    forced c sm (set Isa.Set_lcu 15);
    rd c (sm_base sm + 0x1C) 1;
    forced c sm (set Isa.Set_lcu 0);
    rd c (sm_base sm + 0x1C) 1;
    (* stalls *)
    for w = 0 to 5 do
      forced c sm (0x2000 lor (w lsl 5) lor (3 * w));
      rd c (sm_base sm + 0x04) 1;
      rd c (sm_base sm + 0x3C) 1;
      wr c ctrl 0
    done;
    forced c sm (pull_b);
    rd c (sm_base sm + 0x04) 1;
    rd c (sm_base sm + 0x3C) 1;
    forced c sm (0x8000 lor 0x0020);
    rd c (sm_base sm + 0x04) 1;
    rd c (sm_base sm + 0x3C) 1
  done;
  rd c 0x014 1;
  rd c 0x018 1;
  rd c 0x00C 1;
  finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* Divider compare and HALT/STEP (request 245): CLKDIV INT in 1, 2, 3, 5, 8, 13, 16, 31 and FRAC in the
   single bits and some sums, SET PINS toggles on pads 8 to 10 (SM k on pin 8 + k), the SMs stepped
   by the 3-bit mask of DBG_CTRL. *)
let clkdiv_sets () : (string * Chip_case.t) list =
  let d i f = (i lsl 16) lor (f lsl 8) in
  let sets =
    [ [ 1, 0x01; 1, 0x02; 1, 0x04 ]; [ 1, 0x08; 1, 0x10; 1, 0x20 ]; [ 1, 0x40; 1, 0x80; 1, 0xC0 ]
    ; [ 2, 0x01; 2, 0x03; 2, 0x07 ]; [ 3, 0x20; 3, 0x30; 3, 0x38 ]; [ 5, 0x0F; 5, 0xF0; 5, 0xFF ]
    ; [ 8, 0x10; 13, 0x40; 16, 0x01 ]; [ 31, 0x80; 16, 0x80; 7, 0xA5 ] ]
  in
  List.mapi
    (fun i divs ->
      let c = mk () in
      wburst c 0x100
        [ set Isa.Set_pins 1; set Isa.Set_pins 0; jmp Isa.Always 0 ];
      List.iteri
        (fun sm (n, f) ->
          wburst c (sm_base sm) [ d n f; execctrl ~wrap_top:2 () ];
          wr c (pinctrl_r sm) (pinctrl ~set_base:(8 + sm) ~set_count:1 ()))
        divs;
      wr c ctrl 7;
      idle c 700;
      wr c ctrl (7 lor (7 lsl 8));
      idle c 300;
      Printf.sprintf "chip_clkdiv2_%d" i, finish c)
    sets
;;

let halt_step () : string * Chip_case.t =
  let c = mk () in
  wburst c 0x100 [ set Isa.Set_pins 1; set Isa.Set_pins 0; jmp Isa.Always 0 ];
  for sm = 0 to 2 do
    wburst c (sm_base sm) [ (1 + sm) lsl 16; execctrl ~wrap_top:2 () ];
    wr c (pinctrl_r sm) (pinctrl ~set_base:(8 + sm) ~set_count:1 ())
  done;
  wr c ctrl 7;
  idle c 40;
  for halt = 0 to 7 do
    wr c 0x060 halt;
    idle c 20;
    for st = 0 to 7 do
      wr c 0x060 ((st lsl 4) lor halt);
      idle c 14
    done
  done;
  wr c 0x060 0;
  idle c 60;
  "chip_halt_step", finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* Pin reads at the chip: IN PINS, 32 from every IN_BASE (0 to 31) on each SM alone, the pads in
   eight patterns, with the two-flop synchroniser and with INPUT_SYNC_BYPASS (chip.md 8.1), shown on pads
   8 to 14 (low 7 bits of ISR; the reversed top 7 bits on SM1). JMP PIN for every pin, and WAIT 1/0 GPIO
   and PIN for every index. Requests 8 186 127 84 (pin input path) and 169 181. *)
let pin_pats =
  [ 0x00, 0x00; 0xFF, 0x1F; 0x55, 0x15; 0xAA, 0x0A; 0x0F, 0x1C; 0xF0, 0x03; 0x69, 0x16; 0x96, 0x09 ]
;;

let inbase_case ~name ~bypass : string * Chip_case.t =
  let c = mk () in
  wburst c 0x100
    [ in_ Isa.In_pins 32; mov Isa.Mov_pins Isa.Ms_isr; jmp Isa.Always 0
    ; in_ Isa.In_pins 32; mov ~op:Isa.Op_reverse Isa.Mov_pins Isa.Ms_isr; jmp Isa.Always 4 ];
  wr c 0x028 bypass;
  for sm = 0 to 2 do
    wr c (shiftctrl_r sm) (shiftctrl ~in_right:(sm land 1) ());
    wr c (execctrl_r sm) (execctrl ~wrap_top:2 ~wrap_bottom:0 ());
    forced c sm (jmp Isa.Always (if sm = 1 then 3 else 0));
    if sm = 1 then wr c (execctrl_r sm) (execctrl ~wrap_top:5 ~wrap_bottom:3 ())
  done;
  for sm = 0 to 2 do
    for ib = 0 to 31 do
      wr c (pinctrl_r sm) (pinctrl ~out_base:8 ~out_count:7 ~in_base:ib ());
      wr c ctrl (1 lsl sm);
      List.iteri
        (fun k (u, e) ->
          pads c ~uio:(u lxor (ib * 0x1D land 0xFF) land (if k land 1 = 0 then 0xFF else 0x7E)) ~ui5:(e lxor (ib land 0x1F));
          idle c 11)
        pin_pats;
      wr c ctrl 0
    done
  done;
  name, finish c
;;

let jmp_wait () : string * Chip_case.t =
  let c = mk () in
  let toggle j n =
    for k = 0 to n do
      let lv = k land 1 in
      let u, e = (if j < 8 then (lv lsl j, 0) else if j >= 16 && j < 21 then (0, lv lsl (j - 16)) else (0, 0)) in
      pads c ~uio:u ~ui5:e;
      idle c 25
    done;
    pads c ~uio:0 ~ui5:0
  in
  wburst c (0x100)
    [ jmp Isa.Jmp_pin 3; set Isa.Set_pins 0; jmp Isa.Always 0; set Isa.Set_pins 1; jmp Isa.Always 0 ];
  wr c (execctrl_r 0) (execctrl ~wrap_top:4 ());
  wr c (pinctrl_r 0) (pinctrl ~set_base:8 ~set_count:1 ());
  for j = 0 to 31 do
    wr c (execctrl_r 0) (execctrl ~wrap_top:4 ~jmp_pin:j ());
    forced c 0 (jmp Isa.Always 0);
    wr c ctrl 1;
    toggle j 3;
    wr c ctrl 0
  done;
  (* WAIT: pol, src (0 gpio, 1 pin, 2 irq), index *)
  List.iter
    (fun src ->
      for j = 0 to 31 do
        let w pol = 0x2000 lor (pol lsl 7) lor (src lsl 5) lor j in
        wburst c 0x100 [ w 1; set Isa.Set_pins 1; w 0; set Isa.Set_pins 0; jmp Isa.Always 0 ];
        wr c (execctrl_r 0) (execctrl ~wrap_top:4 ());
        wr c (pinctrl_r 0) (pinctrl ~set_base:8 ~set_count:1 ~in_base:(if src = 1 then 5 else 0) ());
        forced c 0 (jmp Isa.Always 0);
        wr c ctrl 1;
        toggle (if src = 1 then (j + 5) land 31 else j) 3;
        wr c ctrl 0
      done)
    [ 0; 1 ];
  "chip_jmp_wait_pins", finish c
;;

(* ---------------------------------------------------------------------------------------- *)
(* The LCU at the pads, second pass (lcu.md 4.6, 4.7; 3 SMs): with the input synchroniser bypassed
   (0xFFFFFF, 0x555555, 0xAAAAAA) and not; random pad levels at each step; RX frames with the CRC on
   or off, either CRC direction, stuffed and not, NRZ and NRZI, back to back, with an SE0 starting
   mid-frame on the pin and its neighbour; SE0_EN on. The SMs read the decoded bit (IN LCU), the SE0
   flag (IN PINS from pin 24) and BITRDY/ERR/IDLE/STUFF_DUE (pins 25 to 28) on pads 8 to 14. *)
let lcu_probe =
  [ in_ Isa.In_lcu 1; mov Isa.Mov_pins Isa.Ms_isr; jmp Isa.Always 0 ]
;;

let se0_pass ~name ~bypass ~seed : string * Chip_case.t =
  let c = mk () in
  let rng = Random.State.make [| seed; 99 |] in
  wr c 0x028 bypass;
  wburst c 0x100 [ in_ Isa.In_pins 5; mov Isa.Mov_pins Isa.Ms_isr; jmp Isa.Always 0 ];
  for sm = 0 to 2 do
    wburst c (sm_base sm + 0x04) [ execctrl ~wrap_top:2 (); shiftctrl ~in_right:0 () ];
    wr c (pinctrl_r sm) (pinctrl ~in_base:24 ~out_base:(8 + (sm * 2)) ~out_count:2 ());
    wr c (sm_base sm + 0x1C) (S.lcu_cfg ~se0:1 ());
    wr c (sm_base sm + 0x24) (64 lsl 8)
  done;
  wr c ctrl 7;
  for i = 0 to 24 do
    for sm = 0 to 2 do
      wr c (sm_base sm + 0x24) ((64 lsl 8) lor List.nth S.ext_pins ((i + (5 * sm)) land 15))
    done;
    for _ = 1 to 12 do
      pads c ~uio:(Random.State.int rng 256) ~ui5:(Random.State.int rng 32);
      let n = 1 + Random.State.int rng 7 in
      raw c ~csn:1 ~mosi:(Random.State.int rng 2) ~sck:(Random.State.int rng 2) n
    done
  done;
  pads c ~uio:0 ~ui5:0;
  idle c 10;
  name, finish c
;;

let lcu_cfg_full ~tx_code ~stuff_n ~rx_code ~se0 ~crc_dir ~crc_w ~refl ~init_ones ~resync =
  Polyglot_lockstep.Gen.lcu_cfg_word ~tx_code ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n ~stuff_same:0
    ~rx_code ~se0 ~crc_dir ~crc_w ~refl ~init_ones ~resync ~idle_bits:0
;;

let rx_pass ~name ~bypass ~seed ~se0_mid ~back2back : string * Chip_case.t =
  let c = mk () in
  let rng = Random.State.make [| seed; 7 |] in
  wr c 0x028 bypass;
  wburst c 0x100 lcu_probe;
  wburst c 0x108
    [ in_ Isa.In_pins 5; mov Isa.Mov_pins Isa.Ms_isr; jmp Isa.Always 2 ];
  for sm = 0 to 2 do
    wburst c (sm_base sm + 0x04) [ execctrl ~wrap_top:2 (); shiftctrl ~in_right:0 () ];
    wr c (pinctrl_r sm) (pinctrl ~in_base:25 ~out_base:(8 + (sm * 2)) ~out_count:2 ());
    wr c (sm_base sm + 0x20) (0x07 lsl 24);
    wr c (sm_base sm + 0x28) 0
  done;
  wr c ctrl 7;
  let pin_of sm i = List.nth S.ext_pins ((i + (5 * sm)) land 15) in
  let setpin lv p =
    if p < 8 then c.b.S.uio <- (c.b.S.uio land lnot (1 lsl p)) lor (lv lsl p)
    else if p >= 16 && p < 21 then c.b.S.ui5 <- (c.b.S.ui5 land lnot (1 lsl (p - 16))) lor (lv lsl (p - 16))
  in
  for i = 0 to 15 do
    let code sm = (i + sm) land 1 and stuff sm = if (i + sm) mod 3 = 0 then 5 else if (i + sm) mod 3 = 1 then 0 else 4 in
    for sm = 0 to 2 do
      wr c (sm_base sm + 0x1C)
        (lcu_cfg_full ~tx_code:0 ~stuff_n:(stuff sm) ~rx_code:(code sm) ~se0:(if se0_mid then 1 else (i lsr 1) land 1)
           ~crc_dir:((i lsr 2) land 1) ~crc_w:(if i land 8 = 0 then 8 else 16) ~refl:((i lsr 1) land 1)
           ~init_ones:(i land 1) ~resync:1);
      wr c (sm_base sm + 0x24) ((64 lsl 8) lor pin_of sm i);
      wr c (sm_base sm + 0x20) (if i land 1 = 0 then 0x07 lsl 24 else 0x1021 lsl 16)
    done;
    let mkf sm =
      let one () =
        [ 1; 1; 1; 1; 1; 1; 1; 0 ] @ List.init (10 + (i mod 6)) (fun _ -> Random.State.int rng 2)
        @ (if stuff sm > 0 then List.init 7 (fun _ -> 1) else [])
        @ [ 1; 1; 1; 1; 1; 1; 0 ]
      in
      if back2back then one () @ one () else one ()
    in
    let enc_f sm =
      Polyglot_lockstep.Gen.lcu_frame_encode ~code:(code sm) ~nrzi_ones:0 ~manch_inv:0 ~stuff_n:(stuff sm) ~stuff_same:0 (mkf sm)
    in
    let frames = Array.init 3 (fun sm -> enc_f sm) in
    for sm = 0 to 2 do setpin (fst frames.(sm)) (pin_of sm i) done;
    idle c (8 + (i mod 5));
    for sm = 0 to 2 do
      forced c sm (set Isa.Set_lcu ((if i land 2 = 0 then 16 lor 8 lor 1 else 16 lor 8 lor 4 lor 1) lor (if stuff sm > 0 then 2 else 0)))
    done;
    idle c (4 + (i mod 4));
    let n = Array.fold_left (fun a (_, f) -> max a (List.length f)) 0 frames in
    for j = 0 to n - 1 do
      for sm = 0 to 2 do
        match List.nth_opt (snd frames.(sm)) j with
        | Some [ lv ] ->
          setpin lv (pin_of sm i);
          if se0_mid && j >= n / 2 && j < (n / 2) + 3 then (
            setpin 0 (pin_of sm i);
            setpin 0 ((pin_of sm i) + 1))
        | _ -> ()
      done;
      idle c (4 + (if bypass <> 0 && j mod 5 = 0 then 1 else 0))
    done;
    idle c 12;
    for sm = 0 to 2 do rd c (sm_base sm + 0x28) 1; rd c (sm_base sm + 0x1C) 1 done
  done;
  name, finish c
;;

let lcu_passes () =
  [ se0_pass ~name:"chip_se0_pass_sync" ~bypass:0 ~seed:1
  ; se0_pass ~name:"chip_se0_pass_byp_all" ~bypass:0xFFFFFF ~seed:2
  ; se0_pass ~name:"chip_se0_pass_byp_55" ~bypass:0x555555 ~seed:3
  ; se0_pass ~name:"chip_se0_pass_byp_aa" ~bypass:0xAAAAAA ~seed:4
  ; rx_pass ~name:"chip_rx_pass_sync" ~bypass:0 ~seed:1 ~se0_mid:false ~back2back:false
  ; rx_pass ~name:"chip_rx_pass_byp_all" ~bypass:0xFFFFFF ~seed:2 ~se0_mid:false ~back2back:true
  ; rx_pass ~name:"chip_rx_pass_byp_55" ~bypass:0x555555 ~seed:3 ~se0_mid:true ~back2back:false
  ; rx_pass ~name:"chip_rx_pass_byp_aa" ~bypass:0xAAAAAA ~seed:4 ~se0_mid:true ~back2back:true
  ]
;;

(* ---------------------------------------------------------------------------------------- *)
(* LCU TX at the chip (lcu.md 4.1 to 4.5, 5): OUT PINS, 1 for 24 bits through every TX_CODE, stuffing
   rule, CRC direction and width, NRZI/Manchester option and TX_DIFF, with the CRC of the frame
   pushed to the RX FIFO and read back. The coded bits are on the SM's two output pads (8 to 13).
   Requests 189 207 218 242 244 284 (LCU internal), 63 92 101 (via the CRC state). *)
let lcu_tx_chip ~name ~codes : string * Chip_case.t =
  let c = mk () in
  wburst c 0x100 [ out_ Isa.Out_pins 1; jmp Isa.X_dec 0; mov Isa.Mov_isr Isa.Ms_crc; push_nb; jmp Isa.Always 4 ];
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
                  let sm = !i mod 3 in
                  let nrzi_ones = !i land 1 and manch_inv = (!i lsr 1) land 1 and tx_diff = (!i lsr 2) land 1 in
                  let cfgw =
                    Polyglot_lockstep.Gen.lcu_cfg_word ~tx_code ~nrzi_ones ~manch_inv ~tx_diff ~stuff_n ~stuff_same
                      ~rx_code:0 ~se0:0 ~crc_dir ~crc_w ~refl:((!i lsr 3) land 1) ~init_ones:((!i lsr 4) land 1)
                      ~resync:0 ~idle_bits:0
                  in
                  wr c ctrl 0;
                  wr c (execctrl_r sm) (execctrl ~wrap_top:4 ());
                  wr c (pinctrl_r sm) (pinctrl ~out_base:(8 + (2 * sm)) ~out_count:2 ());
                  wr c (shiftctrl_r sm) (shiftctrl ~out_right:1 ());
                  wr c (sm_base sm + 0x1C) cfgw;
                  wr c (sm_base sm + 0x20) ([| 0x07; 0x1021; 0x04C1_1DB7 |].(min 2 (crc_w / 16)) lsl (32 - crc_w));
                  wr c (sm_base sm + 0x28) 0x5A5A_C3C3;
                  forced c sm (set Isa.Set_lcu (16 lor 7));
                  wr c (txf sm) (0xFF00_F0F7 lxor (!i * 0x0101));
                  forced c sm pull_b;
                  forced c sm (set Isa.Set_x 23);
                  forced c sm (jmp Isa.Always 0);
                  wr c ctrl (1 lsl sm);
                  idle c 110;
                  rd c (rxf sm) 1;
                  wr c ctrl 0)
                [ 8; 16; 32 ])
            [ 0; 1 ])
        [ 0, 0; 5, 0; 4, 1 ])
    codes;
  name, finish c
;;

let all () : (string * Chip_case.t) list =
  in_sweeps () @ [ "chip_mov_sweep", mov_sweep () ] @ out_sweeps () @ set_sweeps () @ side_sweeps ()
  @ List.init 3 (fun sm -> Printf.sprintf "chip_thresh_push_sm%d" sm, thresh_push ~sm)
  @ List.init 3 (fun sm -> Printf.sprintf "chip_thresh_pull_sm%d" sm, thresh_pull ~sm)
  @ [ "chip_fifo_join", fifo_join (); "chip_sticky", sticky () ]
  @ imem_walks () @ [ legality ~part:0; legality ~part:1; "chip_readback2", readback2 () ]
  @ clkdiv_sets () @ [ halt_step () ]
  @ [ inbase_case ~name:"chip_inbase_sync" ~bypass:0; inbase_case ~name:"chip_inbase_bypass" ~bypass:0xFFFFFF; jmp_wait () ]
  @ lcu_passes ()
  @ [ lcu_tx_chip ~name:"chip_lcu_tx_01" ~codes:[ 0; 1 ]; lcu_tx_chip ~name:"chip_lcu_tx_23" ~codes:[ 2; 3 ] ]
;;
