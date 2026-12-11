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
let make ?(lcu = true) ?(period_bits = 20) ?(manch_rx = true) () =
  let b =
    make_box
      (Polyglot_hw.Pio_block.circuit_with_cut
         ~lcu
         ~lcu_period_bits:period_bits
         ~lcu_manch_rx:manch_rx
         ~lcu_sms:1
         ~num_sms:1
         ~imem_depth:32)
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

(* HWCFG (lcu.md 1 and 9, chip.md 8.1): version 3 in every build; bit 24 is lcu, bit 26 is
   cut 1 (PERIOD 12.4) and bit 27 is cut 2 (no Manchester RX). The shipped chip (3 SMs,
   64 words, cuts 1 and 2) reads 0x3D400304; the full LCU 0x31400304; lcu = false 0x30400304. *)
let test_hwcfg () =
  Printf.printf "HWCFG: the shipped, full-LCU and lcu = false values, and the cut bits\n%!";
  let hw ~lcu ~lcu_period_bits ~lcu_manch_rx ~num_sms ~imem_depth =
    Polyglot_hw.Regs.hwcfg_value
      ~num_sms
      ~imem_depth
      ~sram:false
      ~lcu
      ~lcu_period_bits
      ~lcu_manch_rx
  in
  let shipped = hw ~lcu:true ~lcu_period_bits:16 ~lcu_manch_rx:false ~num_sms:3 ~imem_depth:64 in
  let full = hw ~lcu:true ~lcu_period_bits:20 ~lcu_manch_rx:true ~num_sms:3 ~imem_depth:64 in
  let off = hw ~lcu:false ~lcu_period_bits:20 ~lcu_manch_rx:true ~num_sms:3 ~imem_depth:64 in
  expect_int "H1 the shipped chip reads 0x3D400304" shipped 0x3D400304;
  expect_int "H2 the full LCU reads 0x31400304" full 0x31400304;
  expect_int "H3 lcu = false reads 0x30400304" off 0x30400304;
  (* The cut bits are 0 without an LCU, whatever the cut parameters say. *)
  expect_int
    "H4 lcu = false ignores the cut parameters"
    (hw ~lcu:false ~lcu_period_bits:16 ~lcu_manch_rx:false ~num_sms:3 ~imem_depth:64)
    0x30400304;
  (* Other fields are unchanged by the cuts: 4 SMs, 64 words, the full LCU. *)
  expect_int
    "H5 lcu = true, 4 SMs, 64 words, full LCU"
    (hw ~lcu:true ~lcu_period_bits:20 ~lcu_manch_rx:true ~num_sms:4 ~imem_depth:64)
    0x31400404
;;

(* Cut 1 (lcu.md 9): LCU_RXCFG writes mask 0x00FFFF1F, so PERIOD is 12.4 in [23:8] and
   [27:24] read 0. Checked on the shipped circuit. *)
let test_cut1_rxcfg () =
  Printf.printf "cut 1: LCU_RXCFG mask 0x00FFFF1F, [27:24] read 0\n%!";
  let b = make ~period_bits:16 ~manch_rx:false () in
  ignore (cycle b);
  lcu_wr b 2 0xFFFFFFFF;
  expect_int "C1 LCU_RXCFG reads back 0x00FFFF1F with every bit written" (lcu_rd b 9) 0x00FFFF1F
;;

(* Cut 2 (lcu.md 9): RX_CODE 2 decodes exactly as NRZ, with rx_level following the sample,
   and the Manchester state stays at reset (T = 0, armed = 1, viol = 0). *)
let test_cut2_rx () =
  Printf.printf "cut 2: RX_CODE 2 decodes as NRZ; the Manchester state stays at reset\n%!";
  let data = [ 1; 1; 1; 1; 1; 1; 1; 0; 1; 0; 0; 1; 1; 1; 1; 1; 1; 1; 1; 1; 0; 0 ] in
  let frame code =
    let b = make ~period_bits:16 ~manch_rx:false () in
    ignore (cycle b);
    lcu_wr b 2 ((8 * 16) lsl 8);
    lcu_wr b 0 (cfg ~rx:code ~stuff_n:6 ~resync:1 ());
    force b (set_lcu (clr lor en_stuff lor en_rx));
    level b "pins_in" 1;
    (* NRZ: the line level is the bit. The sync 0 comes first, then the stuffed data. *)
    drive b (stuff6 (0 :: data)) ~period:8 ~jitter:false;
    for _ = 1 to 3 * 8 do ignore (cycle b) done;
    let outs = cycle b in
    let stg, cnt = staged outs in
    let n = List.length data + 1 in
    let got = List.init (min cnt n) (fun k -> (stg lsr k) land 1) in
    outs, cnt >= n && got = 0 :: data, stg, cnt
  in
  let _, nrz_ok, nrz_stg, nrz_cnt = frame 0 in
  let outs, code2_ok, code2_stg, code2_cnt = frame 2 in
  expect_bool "C2 RX_CODE 0 (NRZ) stages the frame" nrz_ok true;
  expect_bool "C2 RX_CODE 2 decodes as NRZ: the frame is staged" code2_ok true;
  expect_int "C2 RX_CODE 2 stages exactly the bits RX_CODE 0 stages" code2_stg nrz_stg;
  expect_int "C2 RX_CODE 2 stages the same count as RX_CODE 0" code2_cnt nrz_cnt;
  let flags = out_of outs "dbg_lcu_flags0" in
  expect_int "C3 rx_level follows the last sample (the frame ends in 0)" ((flags lsr 18) land 1) 0;
  expect_int "C3 T stays 0" (out_of outs "dbg_lcu_t0") 0;
  expect_int "C3 armed stays 1" ((flags lsr 20) land 1) 1;
  expect_int "C3 viol stays 0" ((flags lsr 21) land 1) 0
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

(* ---------- Directed tests for the checker's mutants (each one fails a check here) ---------- *)

let flags_of o = out_of o "dbg_lcu_flags0"
let count_of o = flags_of o land 0x3F
let tx_len_of o = (flags_of o lsr 10) land 7
let viol_of o = (flags_of o lsr 21) land 1
let err_of o = (flags_of o lsr 23) land 1
let lcu_cfg_word o = out_of o "dbg_word0"

(* Every cycle of [n] with dbg_sel 7 (LCU_CFG), returned as outputs. *)
let run_sel7 b n =
  level b "dbg_sel" 7;
  Array.init n (fun _ -> cycle b)

(* A PERIOD of [cycles] cycles, in LCU_RXCFG units. *)
let period_word cycles = (cycles * 16) lsl 8

(* Stage [data] by NRZI RX: a sync 0 first (it resyncs the DPLL), then [data], at PERIOD 8.
   RX is turned off right after the last bit, so no later sample is staged. *)
let rx_stage data =
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 (period_word 8);
  lcu_wr b 0 (cfg ~rx:1 ~resync:1 ());
  force b (set_lcu (clr lor en_rx));
  level b "pins_in" 1;
  drive b (nrzi_levels 1 (0 :: data)) ~period:8 ~jitter:false;
  force b (set_lcu 0);
  b
;;

let rx_data_31 = [ 1; 0; 1; 1; 0; 0; 1; 0; 1; 1; 1; 0; 0; 0; 1; 0; 1; 0; 0; 1; 1; 0; 1; 0; 0; 0; 1; 1; 0; 1; 0 ]

(* IDLE (lcu.md 4.7 pin 27, 4.6 idle count): IDLE is 1 exactly when I >= (IDLE_BITS+1)*2,
   for every IDLE_BITS from 0 to 7. With the line steady there are no edges, so I counts the
   DPLL wraps (one per 8 cycles at PERIOD 8.0). *)
let test_idle_threshold () =
  Printf.printf "IDLE: pin 27 is 1 exactly when I >= 2*(IDLE_BITS+1), IDLE_BITS 0 to 7\n%!";
  for bits = 0 to 7 do
    let b = make () in
    ignore (cycle b);
    lcu_wr b 2 (period_word 8);
    lcu_wr b 0 (cfg ~rx:1 ~idle:bits ());
    force b (set_lcu (clr lor en_rx));
    level b "pins_in" 1;
    let want = 2 * (bits + 1) in
    let outs = run_sel7 b (8 * (want + 3)) in
    let bad = ref 0 and seen = ref false in
    Array.iter
      (fun o ->
         let i = out_of o "dbg_lcu_i0" in
         let idle_pin = (lcu_cfg_word o lsr 31) land 1 in
         if i >= want then seen := true;
         if idle_pin <> Bool.to_int (i >= want) then incr bad)
      outs;
    expect_int (Printf.sprintf "I1 IDLE pin = (I >= %d) at IDLE_BITS %d" want bits) !bad 0;
    expect_bool (Printf.sprintf "I1 IDLE reached at IDLE_BITS %d" bits) !seen true
  done
;;

(* The shared rotate: [in lcu, n] keeps the staged bits above n exactly (lcu.md 4.3), at every
   n and in both shift directions. The staged word is W = sync 0 then 31 data bits. *)
let test_consume_every_n () =
  Printf.printf "staging: in lcu at every n, both directions, staged bits above n kept\n%!";
  let w = List.fold_left (fun (acc, k) d -> acc lor (d lsl k), k + 1) (0, 1) rx_data_31 |> fst in
  let bad = ref 0 in
  for n = 1 to 31 do
    List.iter
      (fun shiftctrl ->
         let b = rx_stage rx_data_31 in
         ignore (cycle b);
         level b "shiftctrl0" shiftctrl;
         force b (0x4080 lor n);
         ignore (cycle b);
         let o = cycle b in
         let stg = out_of o "dbg_lcu_stage0" and count = count_of o in
         if stg <> w lsr n || count <> 32 - n then incr bad)
      [ 0x000C0000 (* IN right *); 0x00080000 (* IN left *) ]
  done;
  expect_int "I2 in lcu, n keeps the staged bits above n, n = 1 to 31, both directions" !bad 0
;;

(* DPLL sample at PERIOD 40.0 (lcu.md 4.6): with RX_RESYNC an edge restarts the phase, and the
   sample is the first cycle with phase >= PERIOD/2 = 20 cycles after the edge. The staged count
   goes to 1 in cycle (edge seen) + 21, so it reads 1 from the cycle after. *)
let test_dpll_sample_cycle () =
  Printf.printf "DPLL: the sample is taken 20 cycles after an edge at PERIOD 40.0\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 (period_word 40);
  lcu_wr b 0 (cfg ~rx:1 ~resync:1 ());
  force b (set_lcu (clr lor en_rx));
  (* The edge: the pin rises in cycle x, and the LCU sees it in cycle x+1 (one input register). *)
  let x = 1 in
  let counts = Array.make 30 0 in
  let flips = Array.make 30 0 in
  for k = 0 to 29 do
    if k = x then level b "pins_in" 1;
    let o = cycle b in
    counts.(k) <- count_of o;
    flips.(k) <- (flags_of o lsr 22) land 1
  done;
  let first_change = ref (-1) in
  Array.iteri (fun k f -> if k > 0 && f = 1 && flips.(k - 1) = 0 && !first_change < 0 then first_change := k) flips;
  expect_int "I3 the edge reaches rx_prev one cycle after it is presented" !first_change (x + 2);
  let first_count = ref (-1) in
  Array.iteri (fun k c -> if c = 1 && !first_count < 0 then first_count := k) counts;
  (* Edge seen in x+1, so the sample is in x+1+20 = x+21 and the count reads 1 in x+22. *)
  expect_int "I3 the first staged bit is visible 21 cycles after the edge is seen" !first_count (x + 22)
;;

(* The DPLL wrap at exactly PERIOD (lcu.md 4.6): with no edges a wrap comes every 8 cycles at
   PERIOD 8.0, so I is 1 exactly 8 cycles after RX_EN is seen. *)
let test_dpll_wrap_exact () =
  Printf.printf "DPLL: a wrap happens at exactly PERIOD (8.0) cycles\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 (period_word 8);
  lcu_wr b 0 (cfg ~rx:1 ~resync:0 ());
  force b (set_lcu (clr lor en_rx));
  let outs = run_sel7 b 20 in
  let en_at =
    let r = ref (-1) in
    Array.iteri (fun k o -> if !r < 0 && (lcu_cfg_word o lsr 27) land 1 = 1 then r := k) outs;
    !r
  in
  expect_bool "I4 RX_EN is visible in this run" (en_at >= 0) true;
  if en_at >= 0 then begin
    let i_at k = out_of outs.(k) "dbg_lcu_i0" in
    expect_int "I4 I is still 0 seven cycles after RX_EN" (i_at (en_at + 7)) 0;
    expect_int "I4 I is 1 eight cycles after RX_EN" (i_at (en_at + 8)) 1
  end
;;

(* CAN stuffing (STUFF_SAME 1, lcu.md 4.5): the stuff bit is the complement of the run. With
   N = 3 and eight 1s the line is 1 1 1 0 1 1 1 0. *)
let test_can_stuff_value () =
  Printf.printf "TX: CAN stuff bit is the complement of the run value\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~tx:0 ~stuff_n:3 ~stuff_same:1 ());
  force b (set_lcu (clr lor en_stuff lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" 0x000C0000;
  load_osr b 0xFF;
  let line = tx_bits b (List.init 8 (fun _ -> 1)) in
  expect_ints "I5 CAN line 1 1 1 0 1 1 1 0 (stuff bit 0)" line [ 1; 1; 1; 0; 1; 1; 1; 0 ]
;;

(* A coded stuff OUT never shifts the OSR (lcu.md 4.4, ruling 3): OSR 0xFF, three data OUTs
   give 0x1F, and the stuff OUT leaves it at 0x1F. *)
let test_stuff_out_keeps_osr () =
  Printf.printf "TX: a stuff-bit OUT does not shift the OSR\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~tx:0 ~stuff_n:3 ~stuff_same:1 ());
  force b (set_lcu (clr lor en_stuff lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" 0x000C0000;
  load_osr b 0xFF;
  let osr_after_out () =
    force b out_pins1;
    ignore (cycle b);
    out_of (cycle b) "dbg_osr0"
  in
  let got = List.init 4 (fun _ -> osr_after_out ()) in
  expect_ints "I6 OSR after three data OUTs and then the stuff OUT"
    got [ 0x7F; 0x3F; 0x1F; 0x1F ]
;;

(* TX run advances on the second Manchester half only (lcu.md 4.4, 4.5). *)
let test_tx_run_manchester () =
  Printf.printf "TX: the stuffing run of a Manchester bit advances on its second half\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 0 (cfg ~tx:2 ~stuff_n:6 ~stuff_same:0 ());
  force b (set_lcu (clr lor en_stuff lor en_txcode));
  ignore (cycle b);
  level b "shiftctrl0" 0x000C0000;
  load_osr b 0x1;
  force b out_pins1;
  ignore (cycle b);
  let after_first = tx_len_of (cycle b) in
  force b out_pins1;
  ignore (cycle b);
  let after_second = tx_len_of (cycle b) in
  expect_int "I7 run length 0 after the first half" after_first 0;
  expect_int "I7 run length 1 after the second half" after_second 1
;;

(* Manchester accept at 64T > 3P (lcu.md 4.6). PERIOD 4.0 cycles is 64 in LCU_RXCFG units, so
   3P/64 = 3 cycles and 5P/64 = 5 cycles exactly. An edge
   3 cycles after an accepted edge is a boundary edge and is ignored, so the staged count
   stays 1. Exactly 4 would accept it. *)
let test_manchester_accept_boundary () =
  Printf.printf "Manchester: an edge at T = 3 is ignored at PERIOD 4.0 (64T > 3P is strict)\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 (period_word 4);
  lcu_wr b 0 (cfg ~rx:2 ~manch_inv:0 ());
  force b (set_lcu (clr lor en_rx));
  for _ = 1 to 130 do ignore (cycle b) done;
  (* First edge (armed, so accepted). The pin rises in cycle x. *)
  level b "pins_in" 1;
  let counts = Array.make 12 0 in
  for k = 0 to 11 do
    if k = 3 then level b "pins_in" 0; (* edge at T = 3 after the accepted one *)
    let o = cycle b in
    counts.(k) <- count_of o
  done;
  expect_int "I8 one bit staged by the accepted edge" counts.(11) 1
;;

(* Manchester violation at 64T >= 5P (lcu.md 4.6): with PERIOD 4.0 and no edge after an
   accepted one, the violation is declared 5 cycles after it (T = 5). VIOL is visible one
   cycle later. *)
let test_manchester_violation_boundary () =
  Printf.printf "Manchester: the violation is declared at T = 5 (PERIOD 4.0)\n%!";
  let b = make () in
  ignore (cycle b);
  lcu_wr b 2 (period_word 4);
  lcu_wr b 0 (cfg ~rx:2 ~manch_inv:0 ());
  force b (set_lcu (clr lor en_rx));
  for _ = 1 to 130 do ignore (cycle b) done;
  level b "pins_in" 1;
  let v = Array.make 12 0 in
  for k = 0 to 11 do
    let o = cycle b in
    v.(k) <- viol_of o
  done;
  (* The edge is seen in cycle 1 (x = 0 presented, one cycle of input latency), so T = 5 is
     cycle 6 and VIOL is visible in cycle 7. *)
  let first = ref (-1) in
  Array.iteri (fun k f -> if f = 1 && !first < 0 then first := k) v;
  expect_int "I9 VIOL first visible 7 cycles after the accepted edge is presented" !first 7
;;

(* Overrun (lcu.md 4.6 step 3): exactly 32 staged bits give no ERR; the 33rd sets it. *)
let test_overrun_at_32 () =
  Printf.printf "staging: 32 staged bits give no ERR, the 33rd sets it\n%!";
  let d32 = rx_data_31 @ [ 1 ] in
  let b = rx_stage rx_data_31 in
  ignore (cycle b);
  let o = cycle b in
  expect_int "I10 32 staged bits: count 32" (count_of o) 32;
  expect_int "I10 32 staged bits: no ERR" (err_of o) 0;
  let b = rx_stage d32 in
  ignore (cycle b);
  let o = cycle b in
  expect_int "I10 33 bits: the count stays 32" (count_of o) 32;
  expect_int "I10 33 bits: ERR" (err_of o) 1
;;

let () =
  test_hwcfg ();
  test_cut1_rxcfg ();
  test_cut2_rx ();
  test_idle_threshold ();
  test_consume_every_n ();
  test_dpll_sample_cycle ();
  test_dpll_wrap_exact ();
  test_can_stuff_value ();
  test_stuff_out_keeps_osr ();
  test_tx_run_manchester ();
  test_manchester_accept_boundary ();
  test_manchester_violation_boundary ();
  test_overrun_at_32 ();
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
