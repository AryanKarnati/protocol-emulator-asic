(* Block 7 survivor cases at the chip (Model-A lane, .claude/orchestrator/b7surv/requests.md).

   Pin traces of the shipped chip (3 SMs, 64 words, LCU, cuts 1 and 2), built from the specs
   (docs/chip.md 6, 8, 9; docs/lcu.md 4.6, 4.7; docs/engine.md 9, R10, 10), with host frames at 4
   cycles a bit (the fastest chip.md 6.6 allows). The effect of a wrong value has to reach a
   chip pin: the SMs run small programs that put what they read on pads 8 to 10 (uo_out[2:0]) or
   0 and 1 (uio), and the host reads registers over MISO.

   Pads. Pins 0 to 7 are uio (external when the chip does not drive them), 8 to 15 are this
   cycle's uo_out, 16 to 20 are ui_in[4:0], 21 to 23 are SCK, MOSI and CS_N (chip.md 9.1). A test
   of RX_PIN 21 to 23 drives SCK, MOSI and CS_N directly: while CS_N is high a toggling SCK or
   MOSI is not a frame (chip.md 6.2), and a CS_N low with no SCK rise is an empty frame. RX_PIN 8 to
   14 are read from the chip's own outputs: SM2 drives pins 8 to 14 with OUT PINS, 7 and the
   receivers (SM0, SM1) read them back. Pins 15 (MISO) and 24 to 31 are not drivable. *)

open Chip_case
module Isa = Polyglot_isa.Isa

let enc = Isa.encode

type b =
  { mutable buf : cyc list
  ; mutable ui5 : int (* ext ui_in[4:0] *)
  ; mutable uio : int
  }

let mk () = { buf = []; ui5 = 0; uio = 0 }
let emit b ~csn ~mosi ~sck = b.buf <- { ui = (csn lsl 7) lor (mosi lsl 6) lor (sck lsl 5) lor (b.ui5 land 0x1F); uio = b.uio; rst = false } :: b.buf
let idle b n = for _ = 1 to n do emit b ~csn:1 ~mosi:0 ~sck:0 done
let raw b ~csn ~mosi ~sck n = for _ = 1 to n do emit b ~csn ~mosi ~sck done

let frame b bits =
  let n = Array.length bits in
  for _ = 1 to 3 do emit b ~csn:0 ~mosi:(if n > 0 then bits.(0) else 0) ~sck:0 done;
  Array.iteri
    (fun j bit ->
      for _ = 1 to 2 do emit b ~csn:0 ~mosi:bit ~sck:1 done;
      let next = if j + 1 < n then bits.(j + 1) else 0 in
      for _ = 1 to 2 do emit b ~csn:0 ~mosi:next ~sck:0 done)
    bits;
  for _ = 1 to 3 do emit b ~csn:1 ~mosi:0 ~sck:0 done
;;

let wbits w = Array.init 32 (fun k -> (w lsr (31 - k)) land 1)
let abits a = Array.init 16 (fun k -> (a lsr (15 - k)) land 1)

(* A write burst of consecutive registers from [addr]. *)
let write_burst b addr words =
  frame b (Array.concat ([ Array.make 8 0; abits addr ] @ List.map wbits words))
;;

let write b addr w = write_burst b addr [ w ]

(* A read burst of [n] consecutive registers from [addr]. *)
let read_burst b addr n =
  frame b (Array.concat [ [| 1; 0; 0; 0; 0; 0; 0; 0 |]; abits addr; Array.make 8 0; Array.make (32 * n) 0 ])
;;

let read b addr = read_burst b addr 1
let sm_base n = 0x200 + (0x40 * n)
let m32 = 0xFFFF_FFFF

let finish ?(num_sms = 3) b : Chip_case.t =
  let pre = mk () in
  idle pre 4;
  { num_sms; imem_depth = 64; lcu = true; cycles = Array.of_list (List.rev pre.buf @ List.rev b.buf) }
;;

let pinctrl ?(out_base = 0) ?(set_base = 0) ?(in_base = 0) ?(out_count = 0) ?(set_count = 0) () =
  out_base lor (set_base lsl 5) lor (in_base lsl 15) lor (out_count lsl 20) lor (set_count lsl 26)
;;

let shiftctrl ?(in_right = 1) ?(out_right = 1) ?(autopull = 0) () =
  (autopull lsl 17) lor (in_right lsl 18) lor (out_right lsl 19)
;;

let execctrl ?(wrap_top = 31) ?(wrap_bottom = 0) () = (wrap_bottom lsl 7) lor (wrap_top lsl 12)
let lcu_cfg ?(rx_code = 0) ?(se0 = 0) ?(resync = 1) ?(stuff_n = 0) ?(stuff_same = 0) () =
  Polyglot_lockstep.Gen.lcu_cfg_word ~tx_code:0 ~nrzi_ones:0 ~manch_inv:0 ~tx_diff:0 ~stuff_n ~stuff_same
    ~rx_code ~se0 ~crc_dir:1 ~crc_w:8 ~refl:0 ~init_ones:0 ~resync ~idle_bits:0
;;

let forced b sm w = write b (sm_base sm + 0x10) w

(* ---------------------------------------------------------------------------------------- *)
(* Register readback (chip.md 8.1, 8.3: reads; request 72): every readable bit of every register
   of the map, from a write of each of four patterns (the write masks apply), SM blocks 0 to 3
   (SM3 is absent: it reads 0). *)

let readback () : Chip_case.t =
  let b = mk () in
  let safe_clkdiv p = if (p lsr 16) land 0xFFFF = 0 then p lor 0x10000 else p in
  let safe_shift p = p land lnot 0x4000_0000 in
  List.iter
    (fun p ->
      write_burst b 0x020 (List.init 8 (fun _ -> p));
      read_burst b 0x000 16;
      read_burst b 0x038 2;
      for sm = 0 to 3 do
        write_burst b (sm_base sm) [ safe_clkdiv p; p; safe_shift p ];
        write_burst b (sm_base sm + 0x14) [ p; p; p; p; p; p ];
        read_burst b (sm_base sm) 16
      done)
    [ m32; 0x5555_5555; 0xAAAA_AAAA; 0xA5C3_0F96 ];
  write_burst b 0x020 (List.init 8 (fun _ -> 0));
  for sm = 0 to 3 do
    write_burst b (sm_base sm) [ 0x10000; 0; 0 ];
    write_burst b (sm_base sm + 0x14) [ 0; 0; 0; 0; 0; 0 ];
    read_burst b (sm_base sm) 16
  done;
  finish b
;;

(* ---------------------------------------------------------------------------------------- *)
(* IMEM (chip.md 8.1, engine.md 9; requests 55, 300). All 64 words are written with distinct
   patterns by one write burst (words with all bits, walking bits), then, per SM, selected
   words are read back through SMn_INSTR (page by SMn_EXT, PC by a forced JMP). Then SM0 to SM2
   run words 24 to 26 of page 1 (words 56, 57, 58) as SET PINS programs on pads. *)

let imem_words () =
  Array.init 64 (fun w ->
    match w with
    | 56 -> enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 1 })
    | 57 -> enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 6 })
    | 58 -> enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 31 })
    | 59 -> enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 24 })
    | _ -> ((w * 0x2F1B) lxor 0xC3A5) land 0xFFFF)
;;

let imem_case () : Chip_case.t =
  let b = mk () in
  write_burst b 0x100 (Array.to_list (imem_words ()));
  for sm = 0 to 2 do
    List.iter
      (fun w ->
        write b (sm_base sm + 0x18) (w lsr 5);
        forced b sm (enc (Isa.Jmp { delay_side = 0; cond = Always; addr = w land 31 }));
        read_burst b (sm_base sm + 0x0C) 2)
      [ 0; 1; 16; 31; 32; 33; 48; 56; 57; 58; 59; 63 ]
  done;
  for sm = 0 to 2 do
    write b (sm_base sm + 0x18) 1;
    write b (sm_base sm + 0x14) (pinctrl ~set_base:(5 * sm) ~set_count:5 ());
    write b (sm_base sm + 0x04) (execctrl ~wrap_bottom:(24 + sm) ~wrap_top:(if sm = 2 then 26 else 25) ());
    forced b sm (enc (Isa.Set { delay_side = 0; dest = Set_pindirs; data = 31 }));
    forced b sm (enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 24 + sm }))
  done;
  write b 0x008 7;
  idle b 60;
  for sm = 0 to 2 do read b (sm_base sm + 0x0C) done;
  write b 0x218 0;
  idle b 30;
  write b 0x008 0;
  finish b
;;

(* ---------------------------------------------------------------------------------------- *)
(* SE0 and RX at the pads (lcu.md 4.6, 4.7; requests: the SE0 and RX sample groups). *)

let probe_prog =
  [ enc (Isa.In { delay_side = 0; source = In_pins; bit_count = 1 })
  ; enc (Isa.Mov { delay_side = 0; dest = Mov_pins; op = Op_none; source = Ms_isr })
  ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 })
  ]
;;

let rx_prog =
  [ enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 1 })
  ; enc (Isa.Mov { delay_side = 0; dest = Mov_pins; op = Op_none; source = Ms_isr })
  ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 })
  ]
;;

(* Driveable RX pins from the host. *)
let ext_pins = List.init 8 (fun i -> i) @ List.init 8 (fun i -> 16 + i)

let setup_probe b ~prog ~in_base ~out_base ~lcfg =
  write_burst b 0x100 prog;
  for sm = 0 to 2 do
    write_burst b (sm_base sm + 0x04) [ execctrl ~wrap_top:2 (); shiftctrl ~in_right:0 () ];
    write b (sm_base sm + 0x14) (pinctrl ~in_base ~out_base:(out_base sm) ~out_count:1 ());
    write b (sm_base sm + 0x1C) lcfg;
    write b (sm_base sm + 0x24) ((64 lsl 8) lor 0)
  done
;;

(* SM k reads RX_PIN = ext_pins[(i + 5 k) mod 16] in round i, so each SM meets all 16 pins; SE0_EN
   on. Pad patterns (uio and ui_in[4:0]) and the SCK, MOSI, CS_N states are stepped; the SMs put
   pin 24 (SE0) of their own LCU on pads 8, 9, 10 by IN PINS (IN_BASE 24) and MOV PINS. *)
let se0_ext () : Chip_case.t =
  let b = mk () in
  setup_probe b ~prog:probe_prog ~in_base:24 ~out_base:(fun sm -> 8 + sm) ~lcfg:(lcu_cfg ~se0:1 ());
  write b 0x008 7;
  let spi = [ 1, 0, 0; 1, 1, 0; 1, 0, 1; 1, 1, 1; 1, 0, 0; 0, 0, 0; 0, 1, 0; 0, 0, 0; 1, 0, 0 ] in
  for i = 0 to 15 do
    for sm = 0 to 2 do
      write b (sm_base sm + 0x24) ((64 lsl 8) lor List.nth ext_pins ((i + (5 * sm)) land 15))
    done;
    List.iter
      (fun (u, e) ->
        b.uio <- u;
        b.ui5 <- e;
        List.iter (fun (csn, mosi, sck) -> raw b ~csn ~mosi ~sck 5) spi)
      [ 0x00, 0x00; 0xFF, 0x1F; 0x55, 0x15; 0xAA, 0x0A; 0x0F, 0x1C; 0xF0, 0x03; 0x33, 0x13; 0xCC, 0x0C ]
  done;
  b.uio <- 0;
  b.ui5 <- 0;
  idle b 10;
  finish b
;;

(* A frame on each SM's RX_PIN: NRZ (SM0), NRZI (SM1), NRZ with stuffing (SM2), RESYNC, PERIOD 4
   cycles. Round i uses pin ext_pins[(i + 5 k) mod 16] for SM k; the host drives the pads from
   the encoded frame; the SMs put the decoded bits on pads 8 to 10 (IN LCU, 1; MOV PINS). Each
   round ends with a read of LCU_CRC of each SM. *)
let rx_ext () : Chip_case.t =
  let b = mk () in
  let code sm = if sm = 1 then 1 else 0 in
  let stuff sm = if sm = 2 then 5 else 0 in
  setup_probe b ~prog:rx_prog ~in_base:0 ~out_base:(fun sm -> 8 + sm) ~lcfg:0;
  for sm = 0 to 2 do
    write b (sm_base sm + 0x1C) (lcu_cfg ~rx_code:(code sm) ~stuff_n:(stuff sm) ());
    write b (sm_base sm + 0x20) (0x07 lsl 24)
  done;
  write b 0x008 7;
  for i = 0 to 15 do
    let pin sm = List.nth ext_pins ((i + (5 * sm)) land 15) in
    for sm = 0 to 2 do
      write b (sm_base sm + 0x24) ((64 lsl 8) lor pin sm)
    done;
    let frame sm =
      let rng = Random.State.make [| i; sm; 5 |] in
      [ 1; 1; 1; 1; 1; 1; 1; 0 ] @ List.init 14 (fun _ -> Random.State.int rng 2) @ [ 1; 1; 1; 1; 1; 1; 0 ]
    in
    let enc_f sm =
      Polyglot_lockstep.Gen.lcu_frame_encode ~code:(code sm) ~nrzi_ones:0 ~manch_inv:0 ~stuff_n:(stuff sm) ~stuff_same:0 (frame sm)
    in
    let setpin level p =
      if p < 8 then b.uio <- (b.uio land lnot (1 lsl p)) lor (level lsl p)
      else b.ui5 <- (b.ui5 land lnot (1 lsl (p - 16))) lor (level lsl (p - 16))
    in
    for sm = 0 to 2 do setpin (fst (enc_f sm)) (pin sm) done;
    idle b 12;
    for sm = 0 to 2 do forced b sm (enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = 16 lor 8 lor 1 lor (if stuff sm > 0 then 2 else 0) })) done;
    idle b 8;
    let frames = Array.init 3 (fun sm -> snd (enc_f sm)) in
    let n = Array.fold_left (fun a f -> max a (List.length f)) 0 frames in
    for j = 0 to n - 1 do
      for sm = 0 to 2 do
        match List.nth_opt frames.(sm) j with
        | Some [ lv ] -> setpin lv (pin sm)
        | _ -> ()
      done;
      idle b 4
    done;
    idle b 12;
    for sm = 0 to 2 do read b (sm_base sm + 0x28) done
  done;
  finish b
;;

(* Receivers SM0 and SM1 read RX_PIN 8 to 14 from the chip's own pads, driven by SM2: OUT PINS, 7 [3]
   from a pattern word in Y, so pin 8 + j gets bit j of each 7-bit chunk every 4 cycles. SM0 and SM1
   report on pads 0 and 1 (uio, direction set by SET PINDIRS). [mode] is SE0 (pin 24, IN PINS) or the
   RX decode (IN LCU). *)
let loopback ~mode : Chip_case.t =
  let b = mk () in
  let drv =
    [ enc (Isa.Mov { delay_side = 0; dest = Mov_osr; op = Op_none; source = Ms_y })
    ; enc (Isa.Out { delay_side = 3; dest = Out_pins; bit_count = 7 })
    ; enc (Isa.Out { delay_side = 3; dest = Out_pins; bit_count = 7 })
    ; enc (Isa.Out { delay_side = 3; dest = Out_pins; bit_count = 7 })
    ; enc (Isa.Out { delay_side = 3; dest = Out_pins; bit_count = 7 })
    ; enc (Isa.Mov { delay_side = 0; dest = Mov_y; op = Op_reverse; source = Ms_y })
    ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 })
    ]
  in
  let prog = if mode = `Se0 then probe_prog else rx_prog in
  write_burst b 0x100 (prog @ [ 0 ] @ []);
  write_burst b 0x120 drv;
  (* SM2: driver, program at word 8 (0x120 = IMEM[8]). Y gets the pattern from the TX FIFO. *)
  write b (sm_base 2 + 0x04) (execctrl ~wrap_top:14 ~wrap_bottom:8 ());
  write b (sm_base 2 + 0x14) (pinctrl ~out_base:8 ~out_count:7 ());
  write b 0x048 0xA5C3_0F96;
  forced b 2 (enc (Isa.Pull { delay_side = 0; if_empty = false; block = true }));
  forced b 2 (enc (Isa.Mov { delay_side = 0; dest = Mov_y; op = Op_none; source = Ms_osr }));
  forced b 2 (enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 8 }));
  for sm = 0 to 1 do
    write_burst b (sm_base sm + 0x04) [ execctrl ~wrap_top:2 (); shiftctrl ~in_right:0 () ];
    write b (sm_base sm + 0x14)
      (pinctrl ~in_base:(if mode = `Se0 then 24 else 0) ~out_base:sm ~out_count:1 ~set_base:0 ~set_count:2 ());
    forced b sm (enc (Isa.Set { delay_side = 0; dest = Set_pindirs; data = 3 }));
    write b (sm_base sm + 0x1C) (lcu_cfg ~se0:(if mode = `Se0 then 1 else 0) ~rx_code:sm ());
    write b (sm_base sm + 0x20) (0x07 lsl 24)
  done;
  write b 0x008 4;
  for i = 0 to 6 do
    for sm = 0 to 1 do
      write b (sm_base sm + 0x24) ((64 lsl 8) lor (8 + ((i + (3 * sm)) mod 7)))
    done;
    if mode <> `Se0
    then
      for sm = 0 to 1 do
        forced b sm (enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = 16 lor 8 lor 1 }))
      done;
    write b 0x008 (if i = 0 then 7 else 7);
    idle b 200;
    for sm = 0 to 1 do read b (sm_base sm + 0x28) done
  done;
  finish b
;;

(* ---------------------------------------------------------------------------------------- *)
(* The divider and STEP at the chip (request 245; chip.md 8.1, engine.md R10, 10). Three SMs run
   SET PINS 1, SET PINS 0, JMP 0 on pads 8 to 10 with CLKDIV (INT, FRAC) = one of the sets, then
   CLKDIV_RESTART, HALT with STEPs from DBG_CTRL. *)
let clkdiv_case ~divs : Chip_case.t =
  let b = mk () in
  write_burst b 0x100
    [ enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 1 })
    ; enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 0 })
    ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 })
    ];
  for sm = 0 to 2 do
    write_burst b (sm_base sm) [ divs.(sm); execctrl ~wrap_top:2 () ];
    write b (sm_base sm + 0x14) (pinctrl ~set_base:(8 + sm) ~set_count:1 ())
  done;
  write b 0x008 7;
  idle b 200;
  write b 0x008 (7 lor (7 lsl 8));
  idle b 100;
  write b 0x060 7;
  idle b 10;
  for _ = 1 to 6 do
    write b 0x060 0x77;
    idle b 12
  done;
  write b 0x060 0;
  idle b 100;
  finish b
;;

let clkdiv_cases () =
  let d i f = (i lsl 16) lor (f lsl 8) in
  List.mapi
    (fun i divs -> Printf.sprintf "chip_clkdiv_%d" i, clkdiv_case ~divs)
    [ [| d 2 0; d 3 0; d 4 0 |]; [| d 2 0x80; d 3 0x80; d 5 0 |]; [| d 3 0x55; d 2 0xAA; d 6 0xFF |] ]
;;

let all () : (string * Chip_case.t) list =
  [ "chip_readback", readback ()
  ; "chip_imem", imem_case ()
  ; "chip_se0_ext", se0_ext ()
  ; "chip_rx_ext", rx_ext ()
  ; "chip_loopback_se0", loopback ~mode:`Se0
  ; "chip_loopback_rx", loopback ~mode:`Rx
  ]
  @ clkdiv_cases ()
;;
