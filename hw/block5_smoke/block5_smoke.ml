(* Cyclesim checks for the block 5 RTL (docs/lcu.md), written from the contract. Expected
   values come from the contract (the reveng check values of lcu.md section 5, the wire
   forms of USB, CAN and IEEE 802.3, and the hand-worked timings of sections 4.6 and 4.7),
   never from the RTL.

   Engine: one SM (SM 0) with its LCU, IMEM depth 32, the LCU as lcu = true. Forced
   instructions (engine.md F1) drive the SM: a write to SMn_INSTR in cycle c runs in cycle
   c + 1, and its pins are visible in cycle c + 2. *)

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

let expect_bool what got want = expect_int what (Bool.to_int got) (Bool.to_int want)

(* ---------- Cyclesim harness (as block4_smoke) ---------- *)

type box =
  { sim : Cyclesim.t_port_list
  ; levels : (string, int) Hashtbl.t
  ; pulses : string list
  }

let make_box circuit ~pulses =
  let sim = Cyclesim.create circuit in
  List.iter (fun (_, r) -> r := Bits.zero (Bits.width !r)) (Cyclesim.in_ports sim);
  (Cyclesim.in_port sim "rst_n") := Bits.of_int ~width:1 0;
  Cyclesim.reset sim;
  (Cyclesim.in_port sim "rst_n") := Bits.of_int ~width:1 1;
  { sim; levels = Hashtbl.create 32; pulses }
;;

let level b name v = Hashtbl.replace b.levels name v

(* One clock cycle; returns every output, read before the clock edge. *)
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
  let outs =
    List.map (fun (name, r) -> name, Bits.to_int !r) (Cyclesim.out_ports ~clock_edge:Before b.sim)
  in
  Cyclesim.cycle_at_clock_edge b.sim;
  Cyclesim.cycle_after_clock_edge b.sim;
  outs
;;

let out_of outs name = List.assoc name outs

let pulse_names =
  [ "lcu_write"; "instr_write"; "txf_push"; "rxf_pop"; "step"; "sm_restart"; "clkdiv_restart"
  ; "fifo_flush"; "irq_clear"; "irq_force"; "fdebug_clear"; "fdebug_set"; "imem_write" ]
;;

(* One SM with its LCU, and the register levels of a running SM. *)
let make ?(lcu = true) () =
  let b =
    make_box
      (Polyglot_hw.Pio_block.circuit_with_lcu ~lcu ~num_sms:1 ~imem_depth:32)
      ~pulses:pulse_names
  in
  level b "clkdiv0" 0x00010000;
  level b "execctrl0" 0x0001F000;
  level b "shiftctrl0" 0x000C0000;
  level b "pinctrl0" (0x14000000 lor (1 lsl 20)) (* OUT_COUNT 1, OUT_BASE 0 *);
  level b "sync_bypass" 0xFFFFFFFF;
  level b "pins_in" 0;
  b
;;

(* A forced instruction, in its own cycle. *)
let force b instr = ignore (cycle b ~pulses:[ "instr_write", 1; "instr_data", instr ])

(* Host write to an LCU register of SM 0 (lcu.md 2, 3). *)
let lcu_wr b reg v =
  ignore (cycle b ~pulses:[ "lcu_write", 1; "lcu_reg", reg; "lcu_wdata", v ])
;;

(* Read an LCU register through dbg_word0 (dbg_sel 7 to 10). *)
let lcu_rd b sel =
  level b "dbg_sel" sel;
  let outs = cycle b in
  level b "dbg_sel" 0;
  out_of outs "dbg_word0"
;;

let set_lcu imm = 0xE060 lor imm (* SET dst 011 *)
let out_pins1 = 0x6001
let pull_block = 0x80A0
let in_pins = 0x4000 (* IN PINS, 32 bits *)


(* The LCU_CFG word (lcu.md 2, DESIGN 10.1). *)
let cfg ?(tx = 0) ?(nrzi_ones = 0) ?(manch_inv = 0) ?(tx_diff = 0) ?(stuff_n = 0)
    ?(stuff_same = 0) ?(rx = 0) ?(se0 = 0) ?(crc_dir = 0) ?(crc_w = 1) ?(refl = 0)
    ?(init_ones = 0) ?(resync = 0) ?(idle = 0) () =
  tx lor (nrzi_ones lsl 2) lor (manch_inv lsl 3) lor (tx_diff lsl 4) lor (stuff_n lsl 5)
  lor (stuff_same lsl 8) lor (rx lsl 9) lor (se0 lsl 11) lor (crc_dir lsl 12)
  lor ((crc_w - 1) lsl 13) lor (refl lsl 18) lor (init_ones lsl 19) lor (resync lsl 20)
  lor (idle lsl 21)
;;

(* Enable bits of set lcu (lcu.md 4.1). *)
let en_crc = 1
let en_stuff = 2
let en_txcode = 4
let en_rx = 8
let clr = 0x10

(* Reads the staging register and count (dbg_lcu_stage0 and the count in flags). *)
let staged outs = out_of outs "dbg_lcu_stage0", out_of outs "dbg_lcu_flags0" land 0x3F
let flag_err outs = (out_of outs "dbg_lcu_flags0" lsr 23) land 1

(* ---------- Registers (lcu.md 2) ---------- *)

let test_registers () =
  Printf.printf "registers: LCU_CFG, LCU_POLY, LCU_RXCFG, LCU_CRC masks and read-back\n%!";
  let b = make () in
  ignore (cycle b);
  (* R1. Reset values are 0, and the CRC reads 0. *)
  expect_int "R1 LCU_CFG resets to 0" (lcu_rd b 7) 0;
  expect_int "R1 LCU_POLY resets to 0" (lcu_rd b 8) 0;
  expect_int "R1 LCU_RXCFG resets to 0" (lcu_rd b 9) 0;
  expect_int "R1 LCU_CRC resets to 0" (lcu_rd b 10) 0;
  (* R2. LCU_CFG writes mask 0x00FFFFFF; the enable bits and the pins are not written. *)
  lcu_wr b 0 0xFFFFFFFF;
  expect_int "R2 LCU_CFG keeps [23:0] only" (lcu_rd b 7 land 0xFFFFFF) 0xFFFFFF;
  expect_int "R2 enable bits [27:24] stay 0 after a host write" ((lcu_rd b 7 lsr 24) land 0xF) 0;
  (* R3. LCU_POLY is a full 32-bit register. *)
  lcu_wr b 1 0xEDB88320;
  expect_int "R3 LCU_POLY stores all 32 bits" (lcu_rd b 8) 0xEDB88320;
  (* R4. LCU_RXCFG: RX_PIN [4:0] and PERIOD [27:8]; the mask is 0x0FFFFF1F. *)
  lcu_wr b 2 0xFFFFFFFF;
  expect_int "R4 LCU_RXCFG mask 0x0FFFFF1F" (lcu_rd b 9) 0x0FFFFF1F;
  (* R5. LCU_CRC writes are ANDed with the window (CRC_WIDTH 5, reflected: bits 4:0). *)
  lcu_wr b 0 (cfg ~crc_w:5 ~refl:1 ());
  lcu_wr b 3 0xFFFFFFFF;
  expect_int "R5 LCU_CRC masked to the 5-bit window" (lcu_rd b 10) 0x1F;
  (* R6. Normal form, 15 bits: the window is [31:17]. *)
  lcu_wr b 0 (cfg ~crc_w:15 ~refl:0 ());
  lcu_wr b 3 0xFFFFFFFF;
  expect_int "R6 LCU_CRC normal form window" (lcu_rd b 10) 0xFFFE0000;
  (* R7. Enable bits come only from set lcu, and LCU_CFG[31:28] shows the pins. *)
  force b (set_lcu 0xF);
  ignore (cycle b);
  ignore (cycle b);
  expect_int "R7 set lcu 0xF sets the four enable bits" ((lcu_rd b 7 lsr 24) land 0xF) 0xF;
  (* R8. The register block's HWCFG is checked in block5 chip tests of Regs (not here). *)
  ()
;;

(* ---------- CRC (lcu.md 5): the check values, fed through the RTL ---------- *)

(* The 9 bytes "123456789", in the order the CRC takes them (LSB first when reflected). *)
let check_bytes = [ 0x31; 0x32; 0x33; 0x34; 0x35; 0x36; 0x37; 0x38; 0x39 ]

let crc_row ~name ~width ~poly ~refl ~init_ones ~invert ~check =
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~crc_w:width ~refl ~init_ones ~crc_dir:0 ());
  lcu_wr b 1 poly;
  (* Shift the OSR the right way for the form: right when reflected, left otherwise. *)
  (* SHIFTCTRL bit 19 is OUT_SHIFTDIR (1 = right). The default 0x000C0000 has it set. *)
  level b "shiftctrl0" (0x000C0000 land lnot (1 lsl 19) lor if refl = 1 then 1 lsl 19 else 0);
  (* CLR loads the initial value, and CRC_EN starts the TX steps. *)
  force b (set_lcu (clr lor en_crc));
  (* Words of up to 4 bytes, packed in the order of the stream. *)
  let pack bytes =
    List.fold_left
      (fun (acc, i) by ->
         let sh = if refl = 1 then 8 * i else 24 - (8 * i) in
         acc lor (by lsl sh), i + 1)
      (0, 0)
      bytes
    |> fst
  in
  let rec chunks = function
    | [] -> []
    | l ->
      let rec take n l acc = if n = 0 || l = [] then List.rev acc, l else take (n - 1) (List.tl l) (List.hd l :: acc) in
      let c, rest = take 4 l [] in
      c :: chunks rest
  in
  let cs = chunks check_bytes in
  List.iter (fun c -> ignore (cycle b ~pulses:[ "txf_push", 1; "txf_data", pack c ])) cs;
  List.iter
    (fun c ->
       force b pull_block;
       let bits = 8 * List.length c in
       for _ = 1 to bits do
         force b out_pins1
       done)
    cs;
  ignore (cycle b);
  ignore (cycle b);
  let crc = lcu_rd b 10 in
  let mask = (1 lsl width) - 1 in
  let value = if refl = 1 then crc land mask else (crc lsr (32 - width)) land mask in
  let value = if invert then value lxor mask else value in
  expect_int (Printf.sprintf "CRC %s check value" name) value check
;;

let test_crc () =
  Printf.printf "CRC: check values of lcu.md 5, fed through the RTL\n%!";
  crc_row ~name:"CRC-5/USB" ~width:5 ~poly:(0x14 lsl 0) ~refl:1 ~init_ones:1 ~invert:true ~check:0x19;
  crc_row ~name:"CRC-16/USB" ~width:16 ~poly:0xA001 ~refl:1 ~init_ones:1 ~invert:true ~check:0xB4C8;
  crc_row ~name:"CRC-32/ISO-HDLC" ~width:32 ~poly:0xEDB88320 ~refl:1 ~init_ones:1 ~invert:true
    ~check:0xCBF43926;
  crc_row ~name:"CRC-15/CAN" ~width:15 ~poly:(0x4599 lsl 17) ~refl:0 ~init_ones:0 ~invert:false
    ~check:0x059E;
  crc_row ~name:"CRC-7/MMC" ~width:7 ~poly:(0x09 lsl 25) ~refl:0 ~init_ones:0 ~invert:false
    ~check:0x75
;;

(* ---------- TX (lcu.md 4.4, 4.5) ---------- *)

(* Drive [n] coded OUT PINS, 1 with the given OSR bits and record the pin 0 level after each. *)
let tx_bits b bits =
  let outs = ref [] in
  List.iter
    (fun _ ->
       let o = cycle b ~pulses:[ "instr_write", 1; "instr_data", out_pins1 ] in
       outs := o :: !outs)
    bits;
  let outs = Array.of_list (List.rev !outs) in
  (* Written in cycle c, attempted in c+1, on the pins in c+2. *)
  let n = Array.length outs in
  let extra = Array.init 2 (fun _ -> cycle b) in
  let all = Array.append outs extra in
  List.init (min n (Array.length all - 2)) (fun k ->
    (out_of all.(k + 2) "pins_out") land 1)
;;

let load_osr b word =
  ignore (cycle b ~pulses:[ "txf_push", 1; "txf_data", word ]);
  force b pull_block
;;

let test_tx () =
  Printf.printf "TX: NRZ with stuffing, NRZI, Manchester, TX_DIFF, virtual pin 28\n%!";
  (* T1. NRZ, USB stuffing (N = 6, STUFF_SAME 0), coded. Eight 1s: the seventh OUT is the
     stuff bit (0) and does not use the OSR, so the line is 1 1 1 1 1 1 0 1. *)
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~stuff_n:6 ~tx:0 ());
  force b (set_lcu (clr lor en_stuff lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" 0x000C0000 (* OUT_SHIFTDIR left, 0 *);
  level b "shiftctrl0" (0x000C0000 lor (1 lsl 19)) (* right: LSB first *);
  load_osr b 0xFF;
  let line = tx_bits b (List.init 8 (fun _ -> 1)) in
  expect_int "T1 NRZ USB: stuff bit after six 1s" (List.nth line 6) 0;
  expect_int "T1 NRZ USB: the data bit after the stuff bit" (List.nth line 7) 1;
  (* T2. Virtual pin 28 (STUFF_DUE) and the final stuff bit: with six 1s in the run, pin
     28 reads 1 and an IN PINS shows it at bit 28. *)
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~stuff_n:6 ~tx:0 ());
  force b (set_lcu (clr lor en_stuff lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" (0x000C0000 lor (1 lsl 19));
  load_osr b 0x3F;
  ignore (tx_bits b (List.init 6 (fun _ -> 1)));
  force b in_pins;
  ignore (cycle b);
  let outs = cycle b in
  let isr = out_of outs "dbg_isr0" in
  expect_int "T2 pin 28 (STUFF_DUE) reads 1 after six 1s" ((isr lsr 28) land 1) 1;
  (* T3. NRZI with NRZI_ONES = 0: a 0 toggles the line. Bits 0 0 1 0 from level 1. *)
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~tx:1 ~nrzi_ones:0 ());
  force b (set_lcu (clr lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" (0x000C0000 lor (1 lsl 19));
  load_osr b 0b0100;
  (* OSR LSB first: bits 0,0,1,0. *)
  let line = tx_bits b [ 1; 1; 1; 1 ] in
  expect_int "T3 NRZI: first bit 0 toggles 1 to 0" (List.nth line 0) 0;
  expect_int "T3 NRZI: second bit 0 toggles back to 1" (List.nth line 1) 1;
  expect_int "T3 NRZI: third bit 1 leaves 1" (List.nth line 2) 1;
  expect_int "T3 NRZI: fourth bit 0 toggles to 0" (List.nth line 3) 0;
  (* T4. Manchester, MANCH_INV 0: bit 1 is low then high, bit 0 high then low. Bits 1, 0. *)
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~tx:2 ~manch_inv:0 ());
  force b (set_lcu (clr lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" (0x000C0000 lor (1 lsl 19));
  load_osr b 0b01;
  let line = tx_bits b [ 1; 2; 3; 4 ] in
  expect_int "T4 Manchester bit 1, first half low" (List.nth line 0) 0;
  expect_int "T4 Manchester bit 1, second half high" (List.nth line 1) 1;
  expect_int "T4 Manchester bit 0, first half high" (List.nth line 2) 1;
  expect_int "T4 Manchester bit 0, second half low" (List.nth line 3) 0;
  (* T5. TX_DIFF: pin 1 carries the complement of pin 0 in the same write. *)
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~tx:0 ~tx_diff:1 ());
  force b (set_lcu (clr lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" (0x000C0000 lor (1 lsl 19));
  load_osr b 0b1;
  force b out_pins1;
  ignore (cycle b);
  let outs = cycle b in
  let pins = out_of outs "pins_out" in
  expect_int "T5 TX_DIFF: pin 0 is the level 1" (pins land 1) 1;
  expect_int "T5 TX_DIFF: pin 1 is the complement 0" ((pins lsr 1) land 1) 0
;;

(* ---------- RX (lcu.md 4.6) ---------- *)

(* Data bits to the wire of USB low speed: a stuff 0 after six 1s, then NRZI (a 0 toggles). *)
let stuff6 data =
  let rec go run acc = function
    | [] -> List.rev acc
    | d :: rest ->
      let acc = d :: acc in
      let run = if d = 1 then run + 1 else 0 in
      if run = 6 then go 0 (0 :: acc) rest else go run acc rest
  in
  go 0 [] data
;;

let nrzi_levels start bits =
  let lvl = ref start in
  List.map
    (fun d ->
       if d = 0 then lvl := 1 - !lvl;
       !lvl)
    bits
;;

(* Hold each wire level for [period] cycles, with a one-cycle stretch on every third bit. *)
let drive b levels ~period ~jitter =
  List.iteri
    (fun i l ->
       let d = period + if jitter && i mod 3 = 1 then 1 else 0 in
       for _ = 1 to d do
         level b "pins_in" l;
         ignore (cycle b)
       done)
    levels
;;

let rx_frame ~period ~jitter data =
  let b = make () in
  ignore (cycle b);
  (* RX_CODE NRZI, RX_RESYNC, USB stuffing. PERIOD in 16.4 is period * 16. The frame starts
     with a sync 0 (a toggle), which resyncs the DPLL before any data is sampled. Samples
     taken on the idle line before it would be staged as 1s, so the frame starts at once. *)
  lcu_wr b 2 ((period * 16) lsl 8);
  lcu_wr b 0 (cfg ~rx:1 ~stuff_n:6 ~resync:1 ());
  force b (set_lcu (clr lor en_stuff lor en_rx));
  level b "pins_in" 1;
  let wire = nrzi_levels 1 (stuff6 (0 :: data)) in
  drive b wire ~period ~jitter;
  for _ = 1 to 3 * period do
    ignore (cycle b)
  done;
  let outs = cycle b in
  let n = List.length data + 1 in
  let stg, cnt = staged outs in
  let got = List.init (min cnt n) (fun k -> (stg lsr k) land 1) in
  let want = 0 :: data in
  let ok = cnt >= n && got = want in
  expect_bool
    (Printf.sprintf "RX NRZI period %d%s: staged bits" period (if jitter then " jitter" else ""))
    ok true;
  if not ok
  then Printf.printf "  staged 0x%x (count %d), want %d bits\n%!" stg cnt n
;;

let test_rx () =
  Printf.printf "RX: NRZI with RX_RESYNC at several PERIODs, with jitter, and stuffing\n%!";
  let data = [ 1; 1; 1; 1; 1; 1; 1; 0; 1; 0; 0; 1; 1; 1; 1; 1; 1; 1; 1; 1; 0; 1 ] in
  List.iter (fun period -> rx_frame ~period ~jitter:false data; rx_frame ~period ~jitter:true data)
    [ 6; 8; 13 ]
;;

(* Manchester RX (lcu.md 4.6), with a violation at the end of the frame (IDLE, not ERR). *)
let test_manchester () =
  Printf.printf "RX: Manchester at PERIOD 6, the violation sets IDLE and not ERR\n%!";
  let period = 6 in
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 ((period * 16) lsl 8);
  lcu_wr b 0 (cfg ~rx:2 ~manch_inv:0 ());
  force b (set_lcu (clr lor en_rx));
  level b "pins_in" 0;
  for _ = 1 to 2 * period do
    ignore (cycle b)
  done;
  let data = [ 1; 0; 1; 1; 0 ] in
  let halves =
    List.concat_map (fun d -> if d = 1 then [ 0; 1 ] else [ 1; 0 ]) data
  in
  drive b halves ~period:(period / 2) ~jitter:false;
  (* Hold the last level: no edge, so the violation comes 8 cycles after the last edge. *)
  let outs = ref (cycle b) in
  for _ = 1 to 12 do
    outs := cycle b
  done;
  let stg, cnt = staged !outs in
  let got = List.init (min cnt 5) (fun k -> (stg lsr k) land 1) in
  expect_int "MAN staged count" cnt 5;
  expect_bool "MAN decoded bits" (got = data) true;
  expect_int "MAN code violation leaves ERR 0" (flag_err !outs) 0;
  (* IDLE is pin 27, read through IN PINS. *)
  force b in_pins;
  ignore (cycle b);
  let outs = cycle b in
  expect_int "MAN violation asserts IDLE (pin 27)" ((out_of outs "dbg_isr0" lsr 27) land 1) 1
;;

(* SE0 (lcu.md 4.7): RX_SE0_EN, with pins RX_PIN and RX_PIN+1 both low. *)
let test_se0 () =
  Printf.printf "virtual pins: SE0 (pin 24) with RX_SE0_EN\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~se0:1 ~rx:1 ());
  lcu_wr b 2 0;
  let read_pin24 pins =
    level b "pins_in" pins;
    ignore (cycle b);
    force b in_pins;
    ignore (cycle b);
    let outs = cycle b in
    (out_of outs "dbg_isr0" lsr 24) land 1
  in
  expect_int "SE0 with both lines low" (read_pin24 0) 1;
  expect_int "SE0 with D+ high" (read_pin24 1) 0;
  expect_int "SE0 with D- high (RX_PIN+1)" (read_pin24 2) 0
;;

(* Staging overrun drops the bit and sets ERR; CLR clears it (lcu.md 4.6, rulings 6). *)
let test_overrun_clr () =
  Printf.printf "staging: overrun sets ERR, CLR in mid-frame clears staging and ERR\n%!";
  let period = 8 in
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 ((period * 16) lsl 8);
  lcu_wr b 0 (cfg ~rx:1 ~resync:1 ());
  force b (set_lcu (clr lor en_rx));
  level b "pins_in" 1;
  for _ = 1 to 3 * period do
    ignore (cycle b)
  done;
  let data = List.init 33 (fun k -> k land 1) in
  drive b (nrzi_levels 1 (List.map (fun d -> 1 - d) data)) ~period ~jitter:false;
  for _ = 1 to 3 * period do
    ignore (cycle b)
  done;
  let outs = cycle b in
  let _, cnt = staged outs in
  expect_int "overrun keeps 32 staged bits" cnt 32;
  expect_int "overrun sets ERR" (flag_err outs) 1;
  force b (set_lcu clr);
  ignore (cycle b);
  ignore (cycle b);
  let outs = cycle b in
  let _, cnt = staged outs in
  expect_int "CLR empties the staging register" cnt 0;
  expect_int "CLR clears ERR" (flag_err outs) 0
;;

(* A host LCU_CRC write in the cycle of CLR wins over the CRC (lcu.md 4.0, 2). *)
let test_priority () =
  Printf.printf "priority: a host LCU_CRC write in the cycle of CLR wins\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~crc_w:32 ~refl:1 ~init_ones:1 ());
  lcu_wr b 1 0xEDB88320;
  (* The set lcu (CLR, CRC_EN) runs in cycle c+1, and the write is presented in c+1. *)
  force b (set_lcu (clr lor en_crc));
  ignore (cycle b ~pulses:[ "lcu_write", 1; "lcu_reg", 3; "lcu_wdata", 0x12345678 ]);
  ignore (cycle b);
  expect_int "write beats CLR in the same cycle" (lcu_rd b 10) 0x12345678;
  (* Without a write, CLR loads the initial value (all ones for a 32-bit window). *)
  force b (set_lcu (clr lor en_crc));
  ignore (cycle b);
  ignore (cycle b);
  expect_int "CLR alone loads the initial value" (lcu_rd b 10) 0xFFFFFFFF
;;

(* HWCFG (lcu.md 1, chip.md 8.1): version 3 in every build; bit 24 is lcu. *)
let test_hwcfg () =
  Printf.printf "HWCFG: version 3 in every build, bit 24 is lcu\n%!";
  let hw ~num_sms ~imem_depth ~lcu =
    Polyglot_hw.Regs.hwcfg_value ~num_sms ~imem_depth ~sram:false ~lcu
  in
  expect_int "H1 lcu=false, 3 SMs, 32 words reads version 3" (hw ~num_sms:3 ~imem_depth:32 ~lcu:false) 0x30200304;
  expect_int "H2 lcu=true, 3 SMs, 32 words" (hw ~num_sms:3 ~imem_depth:32 ~lcu:true) 0x31200304;
  expect_int "H3 lcu=true, 4 SMs, 64 words" (hw ~num_sms:4 ~imem_depth:64 ~lcu:true) 0x31400404
;;

(* Virtual pins 24 to 31 read 0 with lcu = false, for every pin read (lcu.md 1, 4.7). *)
let test_pins_lcu_off () =
  Printf.printf "pins: virtual pins 24 to 31 read 0 with lcu = false\n%!";
  let b = make ~lcu:false () in
  ignore (cycle b);
  level b "pins_in" 0xFF000001;
  ignore (cycle b);
  force b in_pins;
  ignore (cycle b);
  let outs = cycle b in
  expect_int "P1 pins 24 to 31 read 0 in IN PINS" (out_of outs "dbg_isr0" land 0xFF000000) 0;
  expect_int "P2 pin 0 still reads its level" (out_of outs "dbg_isr0" land 1) 1
;;

let () =
  test_hwcfg ();
  test_pins_lcu_off ();
  test_registers ();
  test_crc ();
  test_tx ();
  test_rx ();
  test_manchester ();
  test_se0 ();
  test_overrun_clr ();
  test_priority ();
  Printf.printf "block5: %d checks, failures: %d\n%!" !checks !failures;
  if !failures > 0 then exit 1
