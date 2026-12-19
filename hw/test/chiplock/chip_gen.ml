(* Random host operations as pin traces (docs/chip.md 6, 11). A case is a sequence of frames,
   idle gaps, external-pad changes, resets, and bursts. Every frame is clocked as a host clocks
   it: random SCK phases (even and uneven, 4 cycles and up, with breaches of 6.6), random CS_N
   setup and gap, random MOSI in the cycles where it may change, cut frames, resets inside frames,
   and the breaches of 6.6 themselves. Programs are legal pio_block programs (Gen), loaded through
   the host link, so the engines do work. *)

open Chip_case

(* Probes of the LCU profile (chip gate): a host read whose value the gate checks against the
   model. [at] is the index of the case cycle where the read's frame starts. *)
type probe_kind =
  | Crc_read of { addr : int; init : int }
  | Cfg_read of { addr : int; expect : int }

type probe = { at : int; sm : int; kind : probe_kind }

let st_of seed = Random.State.make [| seed; 0x9E37 |]

(* The RX bias (block 4, engine.md 10 and chip.md 8.3): host-forced feeds that push a word into a
   chosen SM's RX FIFO. false gives the block 3 generator's RX reads (for the before/after runs). *)
let rx_bias = ref true
module Isa = Polyglot_isa.Isa
let enc = Isa.encode

(* The RW registers of chip.md 8.1, for write-then-read-back. *)
let rw_regs =
  [ 0x008; 0x020; 0x024; 0x028; 0x038; 0x03C; 0x060 ]

let sm_rw_offsets = [ 0x00; 0x04; 0x08; 0x14; 0x18 ]

(* Register addresses the host touches (chip.md 8.1). *)
let reg_addrs =
  [ 0x000; 0x004; 0x008; 0x00C; 0x010; 0x014; 0x018; 0x01C; 0x020; 0x024; 0x028; 0x02C; 0x030
  ; 0x034; 0x038; 0x03C; 0x060 ]
;;

let sm_offsets = [ 0x00; 0x04; 0x08; 0x0C; 0x10; 0x14; 0x18; 0x2C; 0x30; 0x34; 0x38; 0x3C ]

(* The breaches of chip.md 6.6 a frame may carry (one per frame, when chosen). *)
type breach =
  | Mosi_at_rise
  | Csn_in_high
  | Sck_in_gap
  | Sck_rise_at_end
  | Sck_rise_at_start
  | Mosi_in_high
  | No_breach

(* [programs] are real programs (the corpus, say) that the host loads in place of the random legal
   programs of Gen. *)
(* The DBG window offsets of an SM block (engine.md 3: dbg_sel 1, 3, 4, 11 to 15 are the window words
   read here, and the others are read to cover the block). *)
let dbg_offsets = [ 0x00; 0x04; 0x08; 0x0C; 0x10; 0x14; 0x18; 0x2C; 0x30; 0x34; 0x38; 0x3C ]

(* [lcu] builds the chip with the LCU (block 5, chip.md 8.1 version 3): the SM LCU registers are
   written and read through the host link (+0x1C to +0x28 of each SM block), and the programs are
   LCU programs from Gen.generate_lcu_one. *)
let generate_full ?(target = 4000) ?(programs = [||]) ?(imem_depth = 64) ?(lcu = false)
    ?(lcu_profile = false) ?(cut = false) ?(lcu_segments = false) ~seed ~num_sms () : Chip_case.t * probe list =
  let st = st_of seed in
  let rint n = Random.State.int st n in
  (* A uniform 32-bit value (Random.State.int takes bounds below 2^30). *)
  let r32 () = (rint 0x10000 lsl 16) lor rint 0x10000 in
  let chance p = Random.State.float st 1.0 < p in
  let buf = ref [] in
  (* Mid-frame resets are injected by [frame] unless this is off (see clean_write). *)
  let rst_allowed = ref true in
  let len () = List.length !buf in
  let probes = ref [] in
  let probe sm kind = probes := { at = len (); sm; kind } :: !probes in
  let ext_ui = ref 0 and ext_uio = ref 0 in
  let emit ~csn ~mosi ~sck ~rst =
    let ui = (csn lsl 7) lor (mosi lsl 6) lor (sck lsl 5) lor (!ext_ui land 0x1F) in
    buf := { ui; uio = !ext_uio; rst } :: !buf
  in
  let rst_cycles n =
    for _ = 1 to n do
      emit ~csn:1 ~mosi:0 ~sck:0 ~rst:true
    done
  in
  (* CS_N high, SCK and MOSI low, out of reset: the idle cycles H-RST asks for after a reset. *)
  let idle n =
    for _ = 1 to n do
      emit ~csn:1 ~mosi:0 ~sck:0 ~rst:false
    done
  in
  (* One frame of [bits] (MSB first). SCK high and low phases are [hi] and [lo] cycles, equal in most
     frames and uneven in some. [breach] is one of the 6.6 breaches of the frame. *)
  let frame ?(breach = No_breach) bits =
    let even = chance 0.8 in
    let hi = if even then 2 + rint 3 else 1 + rint 5 in
    let lo = if even then hi else 1 + rint 5 in
    let setup = 1 + rint 5 and gap = if chance 0.8 then 2 + rint 4 else 1 + rint 2 in
    let n = Array.length bits in
    let first = if n > 0 then bits.(0) else 0 in
    (* Setup: CS_N low with SCK low; SCK high in the first cycle for the START breach. *)
    for k = 1 to setup do
      let sck = if breach = Sck_rise_at_start && k = 1 then 1 else 0 in
      emit ~csn:0 ~mosi:first ~sck ~rst:false
    done;
    (* A reset in the frame (rare): the frame is cut after [cut] bits, then reset with CS_N high
       and four idle CS_N-high cycles (H-RST, chip.md 6.6). *)
    let n0 = Array.length bits in
    let abort = !rst_allowed && chance (0.0003 *. float_of_int n0) in
    let cut = if abort then rint (max 1 n0) else n0 in
    Array.iteri
      (fun j b ->
        (* High phase: the rise is in the first cycle. *)
        for c = 0 to hi - 1 do
          let mosi = if breach = Mosi_at_rise && j = n / 2 && c = 0 then 1 - b else b in
          let mosi = if breach = Mosi_in_high && j = n / 3 && c = 1 then 1 - mosi else mosi in
          let csn = if breach = Csn_in_high && j = n / 2 && c = 1 then 1 else 0 in
          emit ~csn ~mosi ~sck:1 ~rst:false
        done;
        let next = if j + 1 < n then bits.(j + 1) else rint 2 in
        for _ = 1 to lo do
          emit ~csn:0 ~mosi:next ~sck:0 ~rst:false
        done)
      (Array.sub bits 0 cut);
    if abort
    then (
      rst_cycles (1 + rint 2);
      idle 4);
    (* Gap: CS_N high. SCK is high in the first gap cycle for the END breach, and random in the
       gap for the SCK-in-gap breach. *)
    for k = 1 to gap do
      let sck =
        if breach = Sck_rise_at_end && k = 1 then 1
        else if breach = Sck_in_gap then rint 2
        else 0
      in
      emit ~csn:1 ~mosi:(rint 2) ~sck ~rst:false
    done
  in
  let breach_g () =
    if chance 0.25
    then
      match rint 6 with
      | 0 -> Mosi_at_rise
      | 1 -> Csn_in_high
      | 2 -> Sck_in_gap
      | 3 -> Sck_rise_at_end
      | 4 -> Sck_rise_at_start
      | _ -> Mosi_in_high
    else No_breach
  in
  let word_bits w = Array.init 32 (fun k -> (w lsr (31 - k)) land 1) in
  let addr_bits a = Array.init 16 (fun k -> (a lsr (15 - k)) land 1) in
  let cmd_bits ~read ~fixed =
    [| (if read then 1 else 0); (if fixed then 1 else 0); 0; 0; 0; 0; 0; 0 |]
  in
  (* A write of data words from [addr]; [fixed] is F. Several words make a burst. *)
  let write_words ?(breach = No_breach) ~fixed addr words =
    frame ~breach
      (Array.concat (cmd_bits ~read:false ~fixed :: addr_bits addr :: List.map word_bits words))
  in
  (* SM register data stays inside the contract (engine.md 3, chip.md 8.2). *)
  let legal addr data =
    let sm_reg = addr >= 0x200 && addr < 0x300 in
    match addr land 0x3F with
    | 0x14 when sm_reg -> (data land 0x1FFF_FFFF) lor (min 5 ((data lsr 29) land 7) lsl 29)
    | 0x04 when sm_reg -> data land lnot (1 lsl 30)
    | 0x00 when sm_reg -> if (data lsr 16) land 0xFFFF = 0 then data land 0xFFFF_0000 else data
    | 0x08 when sm_reg -> if (data lsr 30) land 3 = 3 then data land lnot (1 lsl 30) else data
    | _ -> data
  in
  let write_op addr data =
    write_words ~breach:(breach_g ()) ~fixed:(chance 0.3) addr [ legal addr data ]
  in
  (* An IMEM image word written without a protocol breach: a breached frame drops the write, and
     the word would stay undefined (chip.md 10). Breaches stay in the run's own traffic. *)
  let clean_write addr data =
    (* No mid-frame reset: a reset drops the frame, and IMEM keeps its old word (chip.md 10). *)
    rst_allowed := false;
    write_words ~fixed:(chance 0.3) addr [ legal addr data ];
    rst_allowed := true
  in
  (* A read of [n] words from [addr], with [cut] bits removed from the end (a frame that ends
     before a commit, chip.md 6.4). *)
  let read_op ?(cut = 0) ~fixed addr n =
    let body = Array.init (32 * n) (fun _ -> rint 2) in
    let bits =
      Array.concat [ cmd_bits ~read:true ~fixed; addr_bits addr; Array.make 8 0; body ]
    in
    let keep = max 1 (Array.length bits - cut) in
    frame ~breach:(breach_g ()) (Array.sub bits 0 keep)
  in
  (* An SM slot for an operation: at fewer than 4 SMs, a quarter of the picks are absent SMs, whose
     blocks read 0 and ignore writes (chip.md 8.1), so the absent blocks are reached. *)
  let sm_pick () =
    if num_sms < 4 && chance 0.25 then num_sms + rint (4 - num_sms) else rint num_sms
  in
  (* Walk sweep (chip.md 8.1, the masks): one burst writes random data into consecutive RW
     registers of the top block or of one SM's block, and one burst reads them back. Each word
     is checked against its register's mask. *)
  let walk_sweep () =
    let base, n =
      if chance 0.5 then 0x000, 1 + rint 15 else 0x200 + (0x40 * sm_pick ()), 1 + rint 7
    in
    let base = if base >= 0x200 then base else base land lnot 0x3 in
    let data = List.init n (fun k -> legal (base + (4 * k)) (r32 ())) in
    write_words ~breach:(breach_g ()) ~fixed:false base data;
    read_op ~fixed:false base n
  in
  let rx_addr () = 0x050 + (4 * rint 4) in
  let txf_addr () = 0x040 + (4 * rint 4) in
  let any_addr () =
    let r = rint 100 in
    if r < 10 then 0x02C
    else if r < 40 then List.nth reg_addrs (rint (List.length reg_addrs))
    else if r < 55 then txf_addr ()
    else if r < 70 then rx_addr ()
    else if r < 80 then 0x100 + (4 * rint 64)
    else if r < 97 then 0x200 + (0x40 * sm_pick ()) + List.nth sm_offsets (rint (List.length sm_offsets))
    else rint 0x10000 land lnot 3
  in
  (* Burst of [n] TXF words into SM [sm], F as given: into a full FIFO too (chip.md 8.1, H1). *)
  let tx_burst () =
    let sm = sm_pick () in
    let n = 2 + rint 5 in
    write_words ~breach:(breach_g ()) ~fixed:(chance 0.6) (0x040 + (4 * sm)) (List.init n (fun _ -> r32 ()))
  in
  (* Address wrap (chip.md 6.3): a burst that starts near the top of the 16-bit address. *)
  let wrap_burst () =
    let start = if chance 0.5 then 0xFFF8 else 0xFFFC in
    let n = 2 + rint 3 in
    if chance 0.5
    then write_words ~fixed:false start (List.init n (fun _ -> r32 ()))
    else read_op ~fixed:false start n
  in
  (* Write-then-read-back of one RW register (the masks, chip.md 8.1). *)
  let rw_check () =
    let addr =
      if chance 0.5 then List.nth rw_regs (rint (List.length rw_regs))
      else 0x200 + (0x40 * sm_pick ()) + List.nth sm_rw_offsets (rint (List.length sm_rw_offsets))
    in
    write_op addr (r32 ());
    read_op ~fixed:false addr 1
  in
  (* A legal program from Gen, loaded through the host link: IMEM words, SM configuration and the
     enables (engine.md 3, chip.md 6). Returns the image's SM count and enable mask. *)
  let load_program seed' =
    let c =
      if Array.length programs > 0 && chance 0.8
      then programs.(rint (Array.length programs))
      else if lcu
      then Polyglot_lockstep.Gen.generate_lcu_one ~seed:seed' (rint 1000)
      else Polyglot_lockstep.Gen.generate_raw ~seed:seed' (rint 1000)
    in
    (* Every IMEM word the chip can fetch is written, zeros included: a word never written is not
       defined on silicon (chip.md 10), and a wrap or jump can reach any word of the depth. *)
    for k = 0 to imem_depth - 1 do
      let w = if k < Array.length c.Polyglot_lockstep.Case.imem then c.Polyglot_lockstep.Case.imem.(k) else 0 in
      clean_write (0x100 + (4 * k)) w
    done;
    for sm = 0 to num_sms - 1 do
      let s = c.Polyglot_lockstep.Case.initial.(sm) in
      let base = 0x200 + (0x40 * sm) in
      (* a fast divider most of the time, so the SMs do work within the case (chip.md 8.1) *)
      write_op base (if chance 0.8 then (1 + rint 3) lsl 16 else s.Polyglot_lockstep.Case.clkdiv);
      write_op (base + 4) s.execctrl;
      write_op (base + 8) s.shiftctrl;
      write_op (base + 0x14) s.pinctrl
    done;
    write_op 0x008 (if chance 0.8 then (1 lsl num_sms) - 1 else rint 16)
  in
  (* A pad test (chip.md 9.1): SM0 forces a SET of a pin and sets its direction, then the pad
     controls and the external levels change. The pins it drives reach the engines and PAD_IN. *)
  let pad_test () =
    let base = if chance 0.5 then rint 8 else rint 32 in
    write_op 0x214 ((1 lsl 26) lor (base lsl 5));
    write_op 0x210 (0xE000 lor (0 lsl 5) lor rint 2);
    write_op 0x210 (0xE000 lor (4 lsl 5) lor rint 2);
    write_op 0x024 (rint 256);
    write_op 0x020 (if chance 0.5 then 1 lsl rint 12 else rint 0x1000);
    ext_ui := rint 32;
    ext_uio := rint 256;
    read_op ~fixed:false 0x02C 1
  in
  (* FJOIN with data in the FIFOs (chip.md 8.2): SMs disabled so nothing pops, several TX words,
     then FJOIN changes (bit 30 alone, bit 31 alone, or both 00 to 10 as well), then enables. *)
  let fjoin_op () =
    let sm = sm_pick () in
    write_op 0x008 0;
    for _ = 1 to 1 + rint 3 do
      write_op (0x040 + (4 * sm)) (r32 ())
    done;
    let fj = match rint 4 with 0 -> 1 | 1 -> 2 | _ -> rint 3 in
    write_op (0x208 + (0x40 * sm)) ((fj lsl 30) lor (r32 () land 0x3FFF_0000));
    write_op 0x008 (rint 16)
  in
  (* EXECCTRL with bit 31 set: force a WAIT that stalls, then read EXECCTRL (engine.md F4). *)
  let stalled_read () =
    let sm = sm_pick () in
    write_op (0x210 + (0x40 * sm)) (0x20A0 lor rint 32);
    read_op ~fixed:false (0x204 + (0x40 * sm)) 1
  in
  (* RX reads: a burst with F = 1, or a read that ends before its commit (chip.md 6.4, 8.3). The
     cut read leaves the RX FIFO as it was, so the next read sees the same head. *)
  let rx_burst_or_cut () =
    let addr = 0x050 + (4 * sm_pick ()) in
    if chance 0.5
    then read_op ~fixed:true addr (2 + rint 3)
    else read_op ~cut:(if chance 0.7 then 32 else 31) ~fixed:false addr 1
  in
  (* RX feed: the host forces SET X, IN X,32 and PUSH into one SM (engine.md F1, H7). The forced
     instructions run whatever the SM's IMEM holds, so the loaded program is not disturbed, and the
     pushed word is in the RX FIFO for the host's next RXF read. *)
  let rx_feed () =
    let sm = sm_pick () in
    let base = 0x210 + (0x40 * sm) in
    write_op base (enc (Isa.Set { delay_side = 0; dest = Set_x; data = rint 32 }));
    write_op base (enc (Isa.In { delay_side = 0; source = In_x; bit_count = 32 }));
    write_op base (enc (Isa.Push { delay_side = 0; if_full = false; block = true }));
    sm
  in
  (* The feed, then the host's RXF read of the same SM: the read finds the word just pushed. *)
  let rx_feed_and_read () =
    let sm = rx_feed () in
    read_op ~fixed:(chance 0.5) (0x050 + (4 * sm)) (1 + rint 2)
  in
  (* HOST_IRQ and pin 14 (chip.md 9.2, 9.3): HOST_IRQ is high (irq 0 forced, enabled), and SM0
     waits on pin 14, which reads HOST_IRQ and not the pin's output (chip.md 9.1). *)
  let pin14_op () =
    write_op 0x01C 0x01;
    write_op 0x020 0x001;
    write_op 0x210 (0x20A0 lor 14);
    read_op ~fixed:false 0x20C 1
  in
  (* IRQ bit 7 forced, then cleared by a write of 0x80 (chip.md 8.1 mask: [7:0]). *)
  let irq_op () =
    write_op 0x01C 0x80;
    write_op 0x018 0x80;
    read_op ~fixed:false 0x018 1
  in
  (* PAGE change (engine.md F8): SMn_EXT with a random bit. *)
  let page_op () =
    let sm = sm_pick () in
    (* Page 1 is chosen in 70% of the switches (gap 2: SMs run from words 32 to 63 and switch while
       running). *)
    write_op (0x218 + (0x40 * sm)) (if chance 0.7 then 1 else 0)
  in
  let status_poll () = frame (Array.init 8 (fun _ -> rint 2)) in
  (* DBG_CTRL (chip.md 8.1, engine.md 10): HALT on a random set of SMs (bits of absent SMs are
     ignored), then STEP writes, forced instructions written to the halted SM's INSTR, and plain
     writes that keep HALT. A write of HALT with STEP steps each halted SM once. *)
  let debug_episode () =
    let hm = 1 + rint 15 in
    (* Half the episodes start from HALT 0 with one write that sets HALT and STEP together (chip.md
       8.1: the tick falls in the next cycle, and the SM is halted from then on). *)
    if chance 0.5 then write_op 0x060 (hm lor ((1 lsl rint 4) lsl 4)) else write_op 0x060 hm;
    for _ = 1 to 1 + rint 8 do
      match rint 12 with
      | r when r < 6 -> write_op 0x060 (hm lor ((1 + rint 15) lsl 4))
      | r when r < 8 -> write_op (0x210 + (0x40 * sm_pick ())) (rint 0x10000)
      | r when r < 9 -> write_op 0x060 ((1 + rint 15) lsl 4) (* STEP only: HALT released (8.1) *)
      | _ -> write_op 0x060 hm
    done;
    if chance 0.5 then write_op 0x060 0
  in
  (* PAD_INV (chip.md 8.1, 9.2): an OUT_INV or OE_INV bit, a whole random mask, or none, with PAD_OD
     set or not, then a read back. *)
  let pad_inv_op () =
    let same_pin = chance 0.4 in
    let v =
      match rint 4 with
      | 0 -> 0
      | 1 -> 1 lsl (if chance 0.5 then rint 15 else 16 + rint 8)
      | _ -> r32 () land 0x00FF_7FFF
    in
    (* Same pin: PAD_INV on uio bit i (OUT_INV i or OE_INV 16 + i) and PAD_OD on bit i (9.2). *)
    let i = rint 8 in
    let v = if same_pin then (1 lsl (if chance 0.5 then i else 16 + i)) lor v else v in
    write_op 0x03C (v land 0x00FF_7FFF);
    let od = if same_pin then 1 lsl i else if chance 0.5 then 0 else 1 lsl rint 8 in
    if same_pin || chance 0.5 then write_op 0x024 od;
    read_op ~fixed:false 0x03C 1
  in
  (* EXT at depth 32 (chip.md 8.1): write with bit 0 set, then read it back, which must be 0. *)
  let ext_check () =
    let addr = 0x218 + (0x40 * sm_pick ()) in
    write_op addr (r32 () lor 1);
    read_op ~fixed:false addr 1
  in
  (* Depth 32 (chip.md 8.1, engine.md 9): a write to word 32 or above, which has no effect, then a
     PAGE change, which has none either. Only used at depth 32. *)
  let imem_high_op () =
    let k = if chance 0.7 then rint 8 else rint 32 in
    write_op (0x100 + (4 * (32 + k))) (if chance 0.5 then 0xE000 lor rint 32 else r32 ());
    write_op (0x218 + (0x40 * sm_pick ())) (if chance 0.7 then 1 else 0)
  in
  (* Directed aliasing sequence (depth 32): a program in words 0 to 31, then SET PINS written to
     word 32+k for a low k, then idle cycles so the SMs run. An aliasing write would be fetched. *)
  let alias_seq () =
    for k = 0 to 7 do
      write_op (0x100 + (4 * (32 + k))) (0xE000 lor rint 32)
    done;
    let m = (1 lsl num_sms) - 1 in
    write_op 0x008 ((m lsl 4) lor m);
    for _ = 1 to 200 + rint 400 do
      emit ~csn:1 ~mosi:(rint 2) ~sck:0 ~rst:false
    done
  in
  (* Absent SM n >= num_sms (chip.md 8.1, 9.3): its block takes a write (ignored) and a read
     (0); its TXF takes a write (ignored) and its RXF a read (0). *)
  let absent_sm_op () =
    let sm = num_sms + rint (4 - num_sms) in
    let base = 0x200 + (0x40 * sm) in
    let off = List.nth sm_offsets (rint (List.length sm_offsets)) in
    if chance 0.5 then write_op (base + off) (r32 ()) else read_op ~fixed:false (base + off) 1;
    if chance 0.5
    then write_op (0x040 + (4 * sm)) (r32 ())
    else read_op ~fixed:(chance 0.5) (0x050 + (4 * sm)) (1 + rint 2)
  in
  (* Prefix: a legal program most of the time, an IMEM image otherwise, configurations and
     enables, as a host sets up a run. *)
  (* The run starts from reset (the lockstep resets first), so four idle CS_N-high cycles follow
     it before the first frame (H-RST). *)
  idle 4;
  if chance 0.7
  then load_program (rint 1_000_000)
  else (
    (* Every word of the depth, so the image defines every address an SM can fetch. *)
    for k = 0 to imem_depth - 1 do
      clean_write (0x100 + (4 * k)) (r32 ())
    done;
    for sm = 0 to num_sms - 1 do
      if chance 0.7
      then (
        write_op (0x200 + (0x40 * sm)) (((1 + rint 8) lsl 16) lor (rint 256 lsl 8));
        write_op (0x208 + (0x40 * sm)) ((rint 3 lsl 30) lor (r32 () land 0x3FFF_0000)));
      (* At 64 words, most SMs start from page 1 (SMn_EXT bit 0), where the program is loaded. *)
      if imem_depth = 64 && chance 0.7 then write_op (0x218 + (0x40 * sm)) 1
    done;
    write_op 0x008 (if chance 0.7 then 1 + rint 15 else 0xF));
  (* Gap 1 (chip.md 8.1): the DBG window of every absent SM is read at every offset in every case
     with an absent SM, and the RTL must read 0 there. *)
  if num_sms < 4
  then
    for sm = num_sms to 3 do
      List.iter (fun off -> read_op ~fixed:false (0x200 + (0x40 * sm) + off) 1) dbg_offsets
    done;
  if imem_depth = 32
  then (
    ext_check ();
    ext_check ();
    alias_seq ());
  if !rx_bias && chance 0.5 then rx_feed_and_read ();
  if chance 0.8 then pad_test ();
  if chance 0.3 then debug_episode ();
  if chance 0.4 then walk_sweep ();
  (* LCU register operations (block 5, chip.md 8.1): a write of random data, or a read, of one of
     the four SM LCU registers (CFG, POLY, RXCFG, CRC). The write may land in the same frame
     sequence as a SET LCU from a program, so host writes and program writes interleave. *)
  let lcu_op () =
    let sm = sm_pick () in
    let off = 0x1C + (4 * rint 4) in
    let addr = 0x200 + (0x40 * sm) + off in
    if chance 0.5 then write_op addr (r32 ()) else read_op ~fixed:(chance 0.5) addr (1 + rint 2)
  in
  (* The LCU setup of a case: each present SM gets a random CFG, POLY and RXCFG, and the chip's
     HWCFG is read (chip.md 8.1, version 3). *)
  if lcu
  then (
    for sm = 0 to num_sms - 1 do
      let base = 0x200 + (0x40 * sm) in
      write_op (base + 0x1C) (r32 ());
      write_op (base + 0x20) (r32 ());
      write_op (base + 0x24) (r32 ())
    done;
    read_op ~fixed:false 0x004 1);
  (* ---- LCU profile (ruling 19 chip coverage): every SM drives its coded line to uo_out[sm]
     (pin 8 + sm) and receives on ui_in[sm] (pin 16 + sm), with its own code, PERIOD, polynomial
     and CRC width. The SMs run one shared program (IMEM), from which the forced-set and CLR paths
     and the RX and TX loops follow. The host reads each SM's LCU registers and FIFOs, and writes
     the LCU registers in the middle of the run; the reads that the gate checks are recorded as
     probes. ---- *)
  let profile () =
    let stim_code code = if cut && code = 2 then 0 else code in
    let w_of = Array.init num_sms (fun _ -> [| 8; 16; 32 |].(rint 3)) in
    let poly_sw w = match w with 8 -> 0x07 | 16 -> 0x1021 | _ -> 0x04C1_1DB7 in
    let hw sm v = v lsl (32 - w_of.(sm)) in
    let rxcfg_mask = if cut then 0x00FF_FF1F else 0x0FFF_FF1F in
    (* PERIOD per 1/16 cycle (12.4 with cut 1). Most bits are 24 to 103 cycles; with [large],
       the cut config also runs bits of 400 to 2000 cycles, and the full LCU 200 to 600. *)
    let per16_of ~large =
      if large then 16 * (if cut then 400 + rint 1600 else 200 + rint 400) else 16 * (24 + rint 80)
    in
    let per16 = Array.make num_sms 0 in
    let rx_code = Array.make num_sms 0 in
    let nrzi = Array.make num_sms 0 and inv = Array.make num_sms 0 in
    let stuff_n = Array.make num_sms 1 and same = Array.make num_sms 0 in
    let set_rxcfg sm ~large =
      per16.(sm) <- per16_of ~large;
      (per16.(sm) lsl 8) lor (16 + sm)
    in
    let base sm = 0x200 + (0x40 * sm) in
    (* Roles, rotated with the seed and the SM, so that across 12 consecutive seeds every SM takes
       every role four times: 0 TX (coded OUT from a host-fed FIFO), 1 RX (frames on its pin, host
       reads of LCU_CRC), 2 mixed (register writes and random host operations). STUFF_EN is on in
       two cases of three; the program is shared, so the enables are per case. *)
    let role = Array.init num_sms (fun sm -> (seed + sm) mod 3) in
    let stuff_on = seed mod 3 <> 0 in
    for sm = 0 to num_sms - 1 do
      rx_code.(sm) <- (seed / 3 + sm) mod 3;
      nrzi.(sm) <- rint 2;
      inv.(sm) <- rint 2;
      stuff_n.(sm) <- 1 + rint 6;
      same.(sm) <- rint 2;
      (* TX SMs cycle through all three TX codes across their four TX cases, and send CRC_DIR 0
         (the raw OUT feeds the TX CRC) *)
      let tx_code = (seed + sm) mod 3 in
      (* CRC_DIR alternates per case (0 TX, 1 RX), so both the TX and the RX CRC reach the line *)
      let crc_dir = seed mod 2 in
      let cfg =
        Polyglot_lockstep.Gen.lcu_cfg_word ~tx_code ~nrzi_ones:nrzi.(sm) ~manch_inv:inv.(sm) ~tx_diff:0
          ~stuff_n:stuff_n.(sm) ~stuff_same:same.(sm) ~rx_code:rx_code.(sm) ~se0:0 ~crc_dir
          ~crc_w:w_of.(sm) ~refl:0 ~init_ones:1 ~resync:(rint 2) ~idle_bits:(rint 8)
      in
      let rxw = set_rxcfg sm ~large:(chance 0.25) in
      write_op (base sm + 0x1C) cfg;
      write_op (base sm + 0x20) (hw sm (poly_sw w_of.(sm)));
      write_op (base sm + 0x28) (hw sm ((1 lsl w_of.(sm)) - 1));
      write_op (base sm + 0x24) rxw;
      probe sm (Cfg_read { addr = base sm + 0x24; expect = rxw land rxcfg_mask });
      read_op ~fixed:false (base sm + 0x24) 1;
      probe sm (Cfg_read { addr = base sm + 0x20; expect = hw sm (poly_sw w_of.(sm)) });
      read_op ~fixed:false (base sm + 0x20) 1
    done;
    (* The shared program (IMEM words 0 to 10). *)
    let ins = Isa.encode in
    (* CLR with the enables first, so the CRC is at its init value at the start of each frame
       and holds the frame's bits for the rest of the loop (where the host reads it). *)
    (* STUFF_EN is on in the shared loop: its set lcu is re-issued every iteration, so the
       guaranteed segments that need stuffing could not hold it otherwise. *)
    let enables = 13 lor 2 in
    (* The shared loop (22 words). Every SM runs it, so every SM is TX and RX at once, and the
       TX line carries LCU state: the decoded RX bits (block A), the LCU virtual pins through
       IN_BASE 24 (block B, ERR, IDLE, SE0, STUFF_DUE, the RX level), the CRC (block C) and a run
       of ones or zeros (block D, long equal runs for stuffing). *)
    let null_op = if seed mod 2 = 0 then Isa.Op_invert else Isa.Op_none in
    let mov_osr source op = ins (Isa.Mov { delay_side = 0; dest = Isa.Mov_osr; op; source }) in
    let set_x data = ins (Isa.Set { delay_side = 0; dest = Isa.Set_x; data }) in
    let out1 = ins (Isa.Out { delay_side = 0; dest = Isa.Out_pins; bit_count = 1 }) in
    let jmp_x addr = ins (Isa.Jmp { delay_side = 0; cond = Isa.X_dec; addr }) in
    let prog =
      [| ins (Isa.Set { delay_side = 0; dest = Set_lcu; data = 16 lor enables })
       ; ins (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 })
       ; mov_osr Isa.Ms_isr Isa.Op_none
       ; set_x 7
       ; out1
       ; jmp_x 4
       ; mov_osr Isa.Ms_pins Isa.Op_none
       ; set_x 7
       ; out1
       ; jmp_x 8
       ; mov_osr Isa.Ms_crc Isa.Op_reverse
       ; set_x 15
       ; out1
       ; jmp_x 12
       ; mov_osr Isa.Ms_null null_op
       ; set_x 15
       ; out1
       ; jmp_x 16
       ; ins (Isa.Push { delay_side = 0; if_full = false; block = false })
       ; ins (Isa.Mov { delay_side = 0; dest = Mov_isr; op = Op_none; source = Ms_crc })
       ; ins (Isa.Push { delay_side = 0; if_full = false; block = false })
       ; ins (Isa.Jmp { delay_side = 0; cond = Always; addr = 1 })
      |]
    in
    Array.iteri (fun k w -> clean_write (0x100 + (4 * k)) w) prog;
    (* The rest of the depth is defined too (zeros), see load_program. *)
    for k = Array.length prog to imem_depth - 1 do
      clean_write (0x100 + (4 * k)) 0
    done;
    (* The random prefix may have halted SMs (DBG_CTRL) or left an SM on IMEM page 1 (SMn_EXT, see
       above), where the profile's program is not. Clear both, and the enables, before the setup. *)
    write_op 0x060 0;
    write_op 0x008 0;
    for sm = 0 to num_sms - 1 do
      let b = base sm in
      write_op (b + 0x18) 0;
      write_op b (0x10000 lor 0);
      write_op (b + 4) 0x1F000;
      (* autopush of the IN side at 8 bits (SHIFTCTRL bit 16, threshold [24:20] = 8), so the IN
         threshold is hit exactly (lcu_in_thresh) *)
      write_op (b + 8) 0x008D_0000;
      write_op (b + 0x14) ((24 lsl 15) lor (1 lsl 20) lor (8 + sm))
    done;
    write_op 0x008 ((1 lsl num_sms) - 1);
    (* RX: one frame per SM in a window. The bits are random, with a run of 6 or 7 equal bits in
       about a third of the frames (stuffing and stuffing-error material). *)
    let rx_window ?(run_p = 0.35) ?enc () =
      let rng = Random.State.make [| seed; len (); 0x5C |] in
      let evs = Array.make num_sms (1, []) in
      let wlen = ref 0 in
      for sm = 0 to num_sms - 1 do
        let n = 4 + rint 6 in
        (* enc (code, stuff_n) overrides the SM's own coding for an explicit segment (stuff_same 0) *)
        let code, sn, ss =
          match enc with
          | Some (c, k) -> (c, k, 0)
          | None -> (stim_code rx_code.(sm), (if stuff_on then stuff_n.(sm) else 0), same.(sm))
        in
        let bits = Array.init n (fun _ -> rint 2) in
        if chance run_p
        then (
          let s = rint (max 1 (n - 7)) and v = rint 2 in
          for k = 0 to 5 + rint 2 do
            if s + k < n then bits.(s + k) <- v
          done);
        let idle, segs =
          Polyglot_lockstep.Gen.lcu_frame_encode ~code ~nrzi_ones:nrzi.(sm)
            ~manch_inv:inv.(sm) ~stuff_n:sn ~stuff_same:ss
          (Array.to_list bits)
        in
        (* Manchester violations (full config, RX_CODE 2): in a third of the frames one bit has no
           mid-bit transition *)
        let segs =
          if (not cut) && code = 2 && chance 0.33
          then (
            let k = rint (max 1 (List.length segs)) in
            List.mapi (fun i sub -> match sub with [ a; _ ] when i = k -> [ a; a ] | _ -> sub) segs)
          else segs
        in
        let e =
          Polyglot_lockstep.Gen.lcu_frame_events ~pin:sm ~per16:per16.(sm) ~start:1
            ~code ~jit_p:0.1 ~rng (idle, segs)
        in
        evs.(sm) <- (idle, e);
        List.iter (fun (t, _) -> wlen := max !wlen (t + 1)) e;
        wlen := max !wlen ((2 * per16.(sm) / 16) + 2)
      done;
      let lvl = Array.init num_sms (fun _ -> Array.make !wlen 1) in
      Array.iteri
        (fun sm (idle, e) ->
          Array.fill lvl.(sm) 0 !wlen idle;
          List.iter
            (fun (t, ev) ->
              match ev with
              | Polyglot_lockstep.Case.Pin_set (_, l) ->
                for c = max 0 t to !wlen - 1 do
                  lvl.(sm).(c) <- l
                done
              | _ -> ())
            e)
        evs;
      let mask = (1 lsl num_sms) - 1 in
      for c = 0 to !wlen - 1 do
        let bits = ref 0 in
        for sm = 0 to num_sms - 1 do
          bits := !bits lor (lvl.(sm).(c) lsl sm)
        done;
        ext_ui := (!ext_ui land lnot mask) lor !bits;
        emit ~csn:1 ~mosi:0 ~sck:0 ~rst:false
      done
    in
    let sm_rand () = rint num_sms in
    let host_read sm =
      let b = base sm in
      match rint 5 with
      | 0 | 1 ->
        probe sm (Crc_read { addr = b + 0x28; init = hw sm ((1 lsl w_of.(sm)) - 1) });
        read_op ~fixed:(chance 0.5) (b + 0x28) 1
      | 2 -> read_op ~fixed:(chance 0.5) (b + 0x1C) 1
      | 3 -> read_op ~fixed:false (0x050 + (4 * sm)) 1
      | _ -> read_op ~fixed:false (b + 0x28) 1
    in
    let target_len = 16000 in
    let start = len () in
    (* Explicit LCU configuration per guaranteed segment (lcu.md 2 and 4). Each segment writes
       LCU_CFG, LCU_RXCFG (a short PERIOD on RX_PIN 16 + sm, the pin the frames drive) and the
       enables by a forced set lcu (imm5 bit 0 CRC_EN, 1 STUFF_EN, 2 TXCODE_EN, 3 RX_EN, 4 CLR). *)
    let seg_cfg sm ~tx_code ~rx_code ~stuff_n ~se0 ~idle_bits ~stuff_en ~txcode_en =
      let b = base sm in
      per16.(sm) <- 16 * (24 + rint 16);
      write_op (b + 0x1C)
        (Polyglot_lockstep.Gen.lcu_cfg_word ~tx_code ~nrzi_ones:nrzi.(sm) ~manch_inv:0 ~tx_diff:0
           ~stuff_n ~stuff_same:0 ~rx_code ~se0 ~crc_dir:1 ~crc_w:w_of.(sm) ~refl:0 ~init_ones:1
           ~resync:0 ~idle_bits);
      write_op (b + 0x24) ((per16.(sm) lsl 8) lor (16 + sm));
      write_op (b + 0x10)
        (ins
           (Isa.Set
              { delay_side = 0; dest = Set_lcu
              ; data = 16 lor 1 lor (if stuff_en then 2 else 0) lor (if txcode_en then 4 else 0) lor 8
              }))
    in
    let seg_all ~tx_code ~rx_code ~stuff_n ~se0 ~idle_bits ~stuff_en ~txcode_en =
      for sm = 0 to num_sms - 1 do
        seg_cfg sm ~tx_code ~rx_code ~stuff_n ~se0 ~idle_bits ~stuff_en ~txcode_en
      done
    in
    (* Pin levels on the host-driven pins 16 to 20 (ext_ui bits 0 to 4), held for n cycles. *)
    let set_pins levels n =
      for _ = 1 to n do
        List.iter
          (fun (bit, l) -> ext_ui := (!ext_ui land lnot (1 lsl bit)) lor (l lsl bit))
          levels;
        emit ~csn:1 ~mosi:0 ~sck:0 ~rst:false
      done
    in
    let crc_probe sm =
      let b = base sm in
      probe sm (Crc_read { addr = b + 0x28; init = hw sm ((1 lsl w_of.(sm)) - 1) });
      read_op ~fixed:false (b + 0x28) 1
    in
    let forced sm w = write_op (base sm + 0x10) w in
    let forced_osr sm ~ones =
      forced sm (mov_osr Isa.Ms_null (if ones then Isa.Op_invert else Isa.Op_none))
    in
    let forced_out sm n =
      for _ = 1 to n do
        forced sm out1
      done
    in
    (* rx_bits: 16 RX windows, NRZ with STUFF_N 3, frames stuffed the same way (no error). *)
    seg_all ~tx_code:0 ~rx_code:0 ~stuff_n:3 ~se0:0 ~idle_bits:0 ~stuff_en:true ~txcode_en:true;
    for _ = 1 to 16 do
      rx_window ~enc:(0, 3) ()
    done;
    for _ = 1 to 6 do
      for sm = 0 to num_sms - 1 do
        crc_probe sm
      done
    done;
    (* err_rise (lcu.md 4.6 step 1): STUFF_N 3, frames sent unstuffed, so each run of 6 or 7 equal
       bits has a wrong stuff bit on the fourth. 12 windows, a run in every frame. *)
    seg_all ~tx_code:0 ~rx_code:0 ~stuff_n:3 ~se0:0 ~idle_bits:0 ~stuff_en:true ~txcode_en:true;
    for _ = 1 to 12 do
      rx_window ~run_p:1.0 ~enc:(0, 0) ()
    done;
    (* stuff_sent (lcu.md 4.4, 4.5): NRZ with TXCODE_EN and STUFF_EN, STUFF_N 1, forced OUT of
       all-zero and all-one OSR (16 bits each, 4 rounds per SM). *)
    seg_all ~tx_code:0 ~rx_code:0 ~stuff_n:1 ~se0:0 ~idle_bits:0 ~stuff_en:true ~txcode_en:true;
    for sm = 0 to num_sms - 1 do
      for _ = 1 to 4 do
        forced_osr sm ~ones:false;
        forced_out sm 16;
        forced_osr sm ~ones:true;
        forced_out sm 16
      done
    done;
    (* tx_pin_changes: NRZI with TXCODE_EN, zero bits from OSR, so each coded OUT toggles the
       SM's own OUT pin (lcu.md 4.4). 40 bits per SM. *)
    seg_all ~tx_code:1 ~rx_code:0 ~stuff_n:0 ~se0:0 ~idle_bits:0 ~stuff_en:false ~txcode_en:true;
    for sm = 0 to num_sms - 1 do
      forced_osr sm ~ones:false;
      forced_out sm 40
    done;
    (* se0_rise (lcu.md 4.7 row 24): RX_SE0_EN, RX_PIN = 16 + sm; both pins low, release the upper
       one, repeat. Six rises per SM. *)
    for sm = 0 to num_sms - 1 do
      seg_cfg sm ~tx_code:0 ~rx_code:0 ~stuff_n:0 ~se0:1 ~idle_bits:0 ~stuff_en:true ~txcode_en:true;
      let p = per16.(sm) / 16 in
      for _ = 1 to 6 do
        set_pins [ sm, 0; sm + 1, 0 ] (2 * p);
        set_pins [ sm + 1, 1 ] p
      done
    done;
    (* idle_rise (lcu.md 4.7 row 27): IDLE_BITS 0, RX_EN; the pin is held for four bit periods
       and toggled, ten times per SM. *)
    for sm = 0 to num_sms - 1 do
      seg_cfg sm ~tx_code:0 ~rx_code:0 ~stuff_n:0 ~se0:0 ~idle_bits:0 ~stuff_en:true ~txcode_en:true;
      let p = per16.(sm) / 16 in
      for k = 1 to 10 do
        set_pins [ sm, k land 1 ] (4 * p)
      done
    done;
    for _ = 1 to 4 do
      for sm = 0 to num_sms - 1 do
        write_words ~fixed:false (0x040 + (4 * sm)) (List.init 4 (fun _ -> r32 ()))
      done
    done;
    (* Per-iteration traffic of the roles: a TX SM gets one FIFO word and a CRC read each
       iteration, so the FIFO stays fed and the CRC is read while bits are going out; an RX SM
       gets a frame window (half the time) and a CRC read. *)
    let role_steps () =
      if Array.exists (fun r -> r = 1) role && chance 0.5 then rx_window ();
      for sm = 0 to num_sms - 1 do
        match role.(sm) with
        | 0 ->
          read_op ~fixed:false (0x050 + (4 * sm)) 1;
          crc_probe sm
        | 1 -> crc_probe sm
        | _ -> ()
      done
    in
    while len () - start < target_len do
      role_steps ();
      let r = rint 100 in
      if r < 15
      then rx_window ()
      else if r < 30
      then (
        (* a forced set lcu on one SM (SMn INSTR, chip.md 8.2), with or without CLR, at a random
           point of the run *)
        let sm = sm_rand () in
        (* STUFF_EN is drawn again here, so it can go off and on mid-run with runs pending
           (lcu_tx_run_gate); the TXCODE_EN, CRC_EN and RX_EN enables stay on *)
        write_op (base sm + 0x10)
          (ins
             (Isa.Set
                { delay_side = 0; dest = Set_lcu
                ; data = (if chance 0.5 then 16 else 0) lor 13 lor (if chance 0.5 then 2 else 0) })))
      else if r < 62
      then host_read (sm_rand ())
      else if r < 68
      then (
        (* a mid-run RXCFG write (same RX pin), then read back *)
        let sm = sm_rand () in
        let large = chance 0.2 in
        let rxw = set_rxcfg sm ~large in
        write_op (base sm + 0x24) rxw;
        probe sm (Cfg_read { addr = base sm + 0x24; expect = rxw land rxcfg_mask });
        read_op ~fixed:false (base sm + 0x24) 1)
      else if r < 72
      then (
        (* a mid-run CRC host write, then the read *)
        let sm = sm_rand () in
        let init = hw sm ((1 lsl w_of.(sm)) - 1) in
        write_op (base sm + 0x28) init;
        probe sm (Crc_read { addr = base sm + 0x28; init });
        read_op ~fixed:false (base sm + 0x28) 1)
      else if r < 76
      then (
        (* a long idle stretch on every RX pin: IDLE, and the DPLL wraps *)
        for _ = 1 to 200 + rint 600 do
          emit ~csn:1 ~mosi:0 ~sck:0 ~rst:false
        done)
      else write_op (0x008) ((1 lsl num_sms) - 1)
    done
  in
  if lcu_profile then profile () else begin
  (* Random operations, until the target length after the prefix. *)
  let loop_start = len () in
  while len () - loop_start < target do
    let r = rint 100 in
    if lcu && chance 0.06
    then lcu_op ()
    else if imem_depth = 32 && chance 0.06
    then imem_high_op ()
    else if num_sms < 4 && chance 0.05
    then absent_sm_op ()
    else if imem_depth = 32 && chance 0.05
    then ext_check ()
    else if imem_depth = 32 && chance 0.03
    then alias_seq ()
    else if r < 14
    then write_op (any_addr ()) (r32 ())
    else if r < 26
    then read_op ~fixed:(chance 0.5) (if chance 0.3 then rx_addr () else any_addr ()) (1 + rint 3)
    else if r < 31
    then tx_burst ()
    else if r < 37
    then (if !rx_bias && chance 0.5 then rx_feed_and_read () else rx_burst_or_cut ())
    else if r < 39
    then (if chance 0.5 then wrap_burst () else walk_sweep ())
    else if r < 45
    then rw_check ()
    else if r < 47
    then pad_test ()
    else if r < 49
    then fjoin_op ()
    else if r < 51
    then stalled_read ()
    else if r < 53
    then page_op ()
    else if r < 55 && chance 0.1
    then load_program (rint 1_000_000)
    else if r < 58
    then frame ~breach:(breach_g ()) (Array.init (1 + rint 120) (fun _ -> rint 2))
    else if r < 65
    then for _ = 1 to 1 + rint 20 do emit ~csn:1 ~mosi:(rint 2) ~sck:0 ~rst:false done
    else if r < 71
    then (
      ext_ui := rint 32;
      ext_uio := rint 256)
    else if r < 72 && chance 0.2
    then (
      rst_cycles (1 + rint 2);
      idle 4)
    else if r < 74
    then pin14_op ()
    else if r < 76
    then irq_op ()
    else if r < 84
    then debug_episode ()
    else if r < 89
    then pad_inv_op ()
    else status_poll ()
  done
  end;
  (* Campaign segments (lcu.md 4.3, 4.4), when lcu_segments is set. Each SM gets a TX_DIFF segment
     (coded OUT with TX_DIFF = 1 at OUT_BASE (7 seed + 11 sm) mod 32, NRZ or NRZI by seed, mixed data)
     and an LCU IN segment (IN from the LCU with bit count 15 to 32 after a receive window has staged
     mixed bits, IN_SHIFTDIR by seed). Each segment writes its own LCU config first. *)
  if lcu_segments
  then (
    let sbase sm = 0x200 + (0x40 * sm) in
    let ins = Isa.encode in
    let out1 = ins (Isa.Out { delay_side = 0; dest = Isa.Out_pins; bit_count = 1 }) in
    let mov_null_osr inv =
      ins
        (Isa.Mov
           { delay_side = 0; dest = Isa.Mov_osr; op = (if inv then Isa.Op_invert else Isa.Op_none)
           ; source = Isa.Ms_null })
    in
    let set_lcu data = ins (Isa.Set { delay_side = 0; dest = Isa.Set_lcu; data }) in
    let cfg sm ~tx_code ~rx_code ~tx_diff ~crc_dir =
      clean_write (sbase sm + 0x1C)
        (Polyglot_lockstep.Gen.lcu_cfg_word ~tx_code ~nrzi_ones:0 ~manch_inv:0 ~tx_diff ~stuff_n:0
           ~stuff_same:0 ~rx_code ~se0:0 ~crc_dir ~crc_w:8 ~refl:0 ~init_ones:1 ~resync:0 ~idle_bits:0)
    in
    for sm = 0 to num_sms - 1 do
      let b = sbase sm in
      (* TX_DIFF: OUT_COUNT 1 at OUT_BASE, coded OUT with TXCODE_EN and TX_DIFF, mixed OSR bits *)
      let out_base = ((seed * 7) + (11 * sm)) mod 32 in
      cfg sm ~tx_code:(if seed land 1 = 1 then 1 else 0) ~rx_code:0 ~tx_diff:1 ~crc_dir:1;
      clean_write (b + 0x14) ((1 lsl 20) lor out_base);
      clean_write (b + 0x10) (set_lcu (16 lor 4 lor 8));
      for k = 0 to 15 do
        clean_write (b + 0x10) (mov_null_osr (k land 1 = 1));
        clean_write (b + 0x10) out1
      done;
      (* LCU IN: stage 48 mixed bits on the SM's RX pin (16 + sm, bit sm of ext_ui), 32 cycles each *)
      let n = 15 + ((seed + sm) mod 18) in
      let dir = (seed / 2) land 1 = 1 in
      cfg sm ~tx_code:0 ~rx_code:0 ~tx_diff:0 ~crc_dir:1;
      clean_write (b + 0x24) (((16 * 32) lsl 8) lor (16 + sm));
      clean_write (b + 0x10) (set_lcu (8 lor 16));
      clean_write (b + 8) (if dir then 0x000C_0000 else 0x0008_0000);
      for _ = 1 to 48 do
        let l = rint 2 in
        for _ = 1 to 32 do
          ext_ui := (!ext_ui land lnot (1 lsl sm)) lor (l lsl sm);
          emit ~csn:1 ~mosi:0 ~sck:0 ~rst:false
        done
      done;
      clean_write (b + 0x10) (ins (Isa.In { delay_side = 0; source = In_lcu; bit_count = n }))
    done);
  let cycles = Array.of_list (List.rev !buf) in
  ({ num_sms; imem_depth; lcu; cycles }, List.rev !probes)

(* The case of [generate_full] without its probes. *)
let generate ?target ?programs ?imem_depth ?lcu ?lcu_profile ?cut ?lcu_segments ~seed ~num_sms () : Chip_case.t =
  fst (generate_full ?target ?programs ?imem_depth ?lcu ?lcu_profile ?cut ?lcu_segments ~seed ~num_sms ())

(* The corpus through the host link (chip.md 11): each program is loaded as a host loads it, with
   IMEM writes, the SM configuration and the enable. It then runs for [cycles] cycles with CS_N
   high, in chunks: between chunks the pads change and the host reads back FSTAT, FLEVEL, an RX
   FIFO, SM0's DBG_X and STATUS, so the RX, STATUS and DBG registers are compared as they are
   used (chip.md 8.3). The pin events of the program are not driven (the chip has 16 external pads). *)
let corpus ?(cycles = 3000) ?(imem_depth = 64) ~num_sms (c : Polyglot_lockstep.Case.t) : Chip_case.t =
  let buf = ref [] in
  let ext_ui = ref 0 and ext_uio = ref 0 in
  let emit ~csn ~mosi ~sck =
    buf := { ui = (csn lsl 7) lor (mosi lsl 6) lor (sck lsl 5) lor (!ext_ui land 0x1F); uio = !ext_uio; rst = false } :: !buf
  in
  let frame bits =
    let h = 3 and setup = 4 and gap = 4 in
    let n = Array.length bits in
    for _ = 1 to setup do emit ~csn:0 ~mosi:(if n > 0 then bits.(0) else 0) ~sck:0 done;
    Array.iteri
      (fun j b ->
        for _ = 1 to h do emit ~csn:0 ~mosi:b ~sck:1 done;
        let next = if j + 1 < n then bits.(j + 1) else 0 in
        for _ = 1 to h do emit ~csn:0 ~mosi:next ~sck:0 done)
      bits;
    for _ = 1 to gap do emit ~csn:1 ~mosi:0 ~sck:0 done
  in
  let word_bits w = Array.init 32 (fun k -> (w lsr (31 - k)) land 1) in
  let addr_bits a = Array.init 16 (fun k -> (a lsr (15 - k)) land 1) in
  let write addr data = frame (Array.concat [ Array.make 8 0; addr_bits addr; word_bits data ]) in
  let read addr n =
    frame (Array.concat [ [| 1; 0; 0; 0; 0; 0; 0; 0 |]; addr_bits addr; Array.make 8 0; Array.make (32 * n) 0 ])
  in
  for k = 0 to imem_depth - 1 do
    write (0x100 + (4 * k)) (if k < Array.length c.Polyglot_lockstep.Case.imem then c.Polyglot_lockstep.Case.imem.(k) else 0)
  done;
  for sm = 0 to num_sms - 1 do
    let s = c.Polyglot_lockstep.Case.initial.(sm) in
    let base = 0x200 + (0x40 * sm) in
    write base s.Polyglot_lockstep.Case.clkdiv;
    write (base + 4) s.execctrl;
    write (base + 8) s.shiftctrl;
    write (base + 0x14) s.pinctrl
  done;
  let enable =
    List.fold_left
      (fun acc (_, ev) -> match ev with Polyglot_lockstep.Case.Sm_enable v -> v | _ -> acc)
      1 c.events
  in
  write 0x008 (enable land 0xF);
  let chunks = 4 in
  for k = 1 to chunks do
    for _ = 1 to cycles / chunks do emit ~csn:1 ~mosi:0 ~sck:0 done;
    ext_ui := (k * 7) land 0x1F;
    ext_uio := (k * 53) land 0xFF;
    read 0x00C 1;
    read 0x014 1;
    read 0x050 1;
    read 0x22C 1;
    read 0x050 2;
    frame (Array.init 8 (fun _ -> 0))
  done;
  { num_sms; imem_depth; lcu = false; cycles = Array.of_list (List.rev !buf) }


(* Coverage of a chip case (chip.md 11): the scenarios it reaches, from a replay on the model
   (bus pulses, pads, FIFO levels) and from the pin trace (frame gaps, SCK periods). Each is a
   boolean per case. *)
let chip_scenario_names =
  [ "bus write to IMEM"
  ; "bus write to an SM register"
  ; "bus write to TXFn"
  ; "bus read of RXFn with a word present"
  ; "bus read of RXFn while empty (RXUNDER)"
  ; "RXFn commit that pops"
  ; "burst read: two read pulses in one frame"
  ; "PAD_IN read while a pad is driven"
  ; "pad driven (uio_oe nonzero)"
  ; "HOST_IRQ asserted with HOSTIRQ_EN set"
  ; "reset cycle"
  ; "back-to-back frames at the minimum gap (2 cycles)"
  ; "frame gap of 3 or more cycles"
  ; "SCK period of exactly 4 cycles"
  ; "SCK breach: a high or low phase of 1 cycle"
  ; "external ui_in[4:0] nonzero"
  ; "bus write to IMEM at or above the IMEM depth"
  ; "bus write to an SM's EXT (PAGE)"
  ; "HALT on while an SM is enabled (DBG_CTRL, engine.md 10)"
  ; "STEP taken by a halted, enabled SM"
  ; "STEP ignored (SM not halted, or not enabled)"
  ; "forced instruction written to a halted SM"
  ; "PAD_INV non-zero with PAD_OD clear"
  ; "PAD_INV non-zero with PAD_OD set"
  ; "PAD_INV and PAD_OD on the same uio pin (OUT_INV or OE_INV)"
  ]
;;

(* The scenario flags of a case, and the cycles in which an enabled SM executes from page 1 (SMn_EXT
   bit 0 set at 64 words, engine.md F8): (cycles, all cycles). *)
let chip_scenarios_full (c : Chip_case.t) : (string * bool) list * (int * int) =
  let flag = Array.make (List.length chip_scenario_names) false in
  let ext_l = Array.make 4 0 and page1 = ref 0 in
  let set i = flag.(i) <- true in
  let m = Chip.create ~num_sms:c.Chip_case.num_sms ~imem_depth:c.Chip_case.imem_depth () in
  let cyc = c.Chip_case.cycles in
  let reads_in_frame = ref 0 in
  (* DBG_CTRL, CTRL and PAD_INV state as the replay sees it (applied at the end of each write cycle,
     chip.md 8.2), and the STEP pulse presented in the previous cycle (engine.md 10). *)
  let present = (1 lsl c.Chip_case.num_sms) - 1 in
  let halt_l = ref 0 and en_l = ref 0 and step_prev = ref 0 in
  let pad_inv = ref 0 and pad_od = ref 0 in
  Array.iteri
    (fun k (y : Chip_case.cyc) ->
      if y.Chip_case.rst
      then (
        set 10;
        halt_l := 0;
        en_l := 0;
        step_prev := 0;
        pad_inv := 0;
        pad_od := 0;
        Array.fill ext_l 0 4 0;
        Chip.reset m)
      else (
        let obs = Chip.observe m in
        let o = Chip.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio in
        let b = o.Chip.bus in
        let rx_level n = (List.assoc "dbg_flevel" obs lsr ((8 * n) + 4)) land 0xF in
        if y.Chip_case.ui land 0x1F <> 0 then set 15;
        if o.Chip.uio_oe <> 0 then set 8;
        if b.Chip.write
        then (
          let a = b.Chip.addr in
          if a >= 0x100 && a < 0x200 then set 0;
          if a >= 0x200 && a < 0x300 then set 1;
          if a >= 0x040 && a < 0x050 then set 2;
          if a >= 0x100 + (4 * c.Chip_case.imem_depth) && a < 0x200 then set 16;
          if a >= 0x200 && a < 0x300 && (a - 0x200) mod 0x40 = 0x18 then set 17);
        if b.Chip.read
        then (
          incr reads_in_frame;
          if !reads_in_frame >= 2 then set 6;
          if b.Chip.addr >= 0x050 && b.Chip.addr < 0x060
          then (
            let n = (b.Chip.addr - 0x50) / 4 in
            if n < c.Chip_case.num_sms && rx_level n > 0 then set 3 else set 4);
          if b.Chip.addr = 0x02C && o.Chip.uio_oe <> 0 then set 7);
        if b.Chip.commit
        then (
          let n = (b.Chip.addr - 0x50) / 4 in
          if n >= 0 && n < c.Chip_case.num_sms && rx_level n > 0 then set 5);
        (* HOST_IRQ: uo_out[6] high while pins_out[14] is low, so the pad is the flag (9.2). *)
        if (List.assoc "uo_out" obs lsr 6) land 1 = 1 && (List.assoc "dbg_pins_out" obs lsr 14) land 1 = 0
        then set 9;
        let running = !halt_l land !en_l land present in
        let st = !step_prev land present in
        if running <> 0 then set 18;
        if st land running <> 0 then set 19;
        if st land lnot running <> 0 then set 20;
        if !pad_inv <> 0 && !pad_od = 0 then set 22;
        if !pad_inv <> 0 && !pad_od <> 0 then set 23;
        if (!pad_od land 0xFF) land (((!pad_inv lsr 16) lor !pad_inv) land 0xFF) <> 0 then set 24;
        if List.exists (fun n -> (!en_l lsr n) land 1 = 1 && ext_l.(n) = 1) (List.init c.Chip_case.num_sms Fun.id)
        then incr page1;
        step_prev := 0;
        if b.Chip.write
        then (
          let a = b.Chip.addr and d = b.Chip.wdata in
          if a = 0x008 then en_l := d land 0xF land present
          else if a = 0x060
          then (
            halt_l := d land 0xF land present;
            step_prev := (d lsr 4) land 0xF land present)
          else if a = 0x03C then pad_inv := d land 0x00FF_7FFF
          else if a = 0x024 then pad_od := d land 0xFF
          else if a >= 0x200 && a < 0x300 && (a - 0x200) mod 0x40 = 0x18
          then (
            let n = (a - 0x200) / 0x40 in
            if n < 4 then ext_l.(n) <- (if c.Chip_case.imem_depth = 64 then d land 1 else 0))
          else if a >= 0x200 && a < 0x300 && (a - 0x200) mod 0x40 = 0x10
          then (
            let n = (a - 0x200) / 0x40 in
            if n < c.Chip_case.num_sms && (!halt_l lsr n) land 1 = 1 then set 21));
        ignore k))
    cyc;
  (* Frames and SCK phases from the pin trace. *)
  let n = Array.length cyc in
  let csn k = if k < n then cyc.(k).Chip_case.ui lsr 7 land 1 else 1 in
  let sck k = if k < n then cyc.(k).Chip_case.ui lsr 5 land 1 else 0 in
  (* Runs of equal CS_N and SCK. *)
  let runs f =
    let acc = ref [] and i = ref 0 in
    while !i < n do
      let v = f !i in
      let j = ref !i in
      while !j < n && f !j = v do
        incr j
      done;
      acc := (v, !j - !i, !i) :: !acc;
      i := !j
    done;
    List.rev !acc
  in
  let cs_runs = runs csn in
  let rec gaps = function
    | (1, len, _) :: rest when len >= 1 -> (
        (match rest with
         | (0, _, _) :: _ -> if len = 2 then set 11 else if len >= 3 then set 12
         | _ -> ());
        gaps rest)
    | _ :: rest -> gaps rest
    | [] -> ()
  in
  gaps cs_runs;
  let sck_runs = runs (fun k -> if csn k = 0 then sck k else 2) in
  List.iter
    (fun (v, len, _) ->
      if v = 1 && len = 2 then set 13;
      if v = 1 && len = 1 then set 14;
      if v = 0 && len = 1 then set 14)
    sck_runs;
  (List.mapi (fun k name -> name, flag.(k)) chip_scenario_names, (!page1, Array.length cyc))

let chip_scenarios (c : Chip_case.t) : (string * bool) list = fst (chip_scenarios_full c)
;;

(* RX reads of a case (chip.md 8.3): every bus read of an RXFn of a present SM, and how many of them
   found a word in the FIFO (the reads that pop). For the coverage report. *)
let rx_read_stats (c : Chip_case.t) : int * int =
  let m = Chip.create ~num_sms:c.Chip_case.num_sms ~imem_depth:c.Chip_case.imem_depth () in
  let reads = ref 0 and found = ref 0 in
  Array.iter
    (fun (y : Chip_case.cyc) ->
      if y.Chip_case.rst then Chip.reset m
      else (
        let obs = Chip.observe m in
        let o = Chip.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio in
        let b = o.Chip.bus in
        if b.Chip.read && b.Chip.addr >= 0x050 && b.Chip.addr < 0x060
        then (
          let n = (b.Chip.addr - 0x50) / 4 in
          if n < c.Chip_case.num_sms
          then (
            incr reads;
            if (List.assoc "dbg_flevel" obs lsr ((8 * n) + 4)) land 0xF > 0 then incr found))))
    c.Chip_case.cycles;
  !reads, !found
;;

(* Directed chip cases (block 4, chip.md 8.1, 9.2, engine.md 10). Each is a fixed host script, built
   with the same frame layout as [corpus]. They are run by [directed] in chip_cli and by the chip
   lockstep test. *)
module Directed = struct
  type b =
    { mutable buf : Chip_case.cyc list
    ; mutable ext_ui : int
    ; mutable ext_uio : int
    }

  let emit b ~csn ~mosi ~sck =
    b.buf <- { ui = (csn lsl 7) lor (mosi lsl 6) lor (sck lsl 5) lor (b.ext_ui land 0x1F); uio = b.ext_uio; rst = false } :: b.buf

  let frame b bits =
    let h = 3 and setup = 4 and gap = 4 in
    let n = Array.length bits in
    for _ = 1 to setup do emit b ~csn:0 ~mosi:(if n > 0 then bits.(0) else 0) ~sck:0 done;
    Array.iteri
      (fun j bit ->
        for _ = 1 to h do emit b ~csn:0 ~mosi:bit ~sck:1 done;
        let next = if j + 1 < n then bits.(j + 1) else 0 in
        for _ = 1 to h do emit b ~csn:0 ~mosi:next ~sck:0 done)
      bits;
    for _ = 1 to gap do emit b ~csn:1 ~mosi:0 ~sck:0 done
  ;;

  let word_bits w = Array.init 32 (fun k -> (w lsr (31 - k)) land 1)
  let addr_bits a = Array.init 16 (fun k -> (a lsr (15 - k)) land 1)
  let write b addr data = frame b (Array.concat [ Array.make 8 0; addr_bits addr; word_bits data ])

  let read b addr =
    frame b (Array.concat [ [| 1; 0; 0; 0; 0; 0; 0; 0 |]; addr_bits addr; Array.make 8 0; Array.make 32 0 ])
  ;;

  let idle b n = for _ = 1 to n do emit b ~csn:1 ~mosi:0 ~sck:0 done
  (* Every directed case starts after reset with four idle CS_N-high cycles (H-RST), then writes
     every IMEM word of the depth (zeros included), so no SM fetches an undefined word. *)
  let finish b ~num_sms ~imem_depth : Chip_case.t =
    let pre = { buf = []; ext_ui = 0; ext_uio = 0 } in
    idle pre 4;
    for k = 0 to imem_depth - 1 do
      write pre (0x100 + (4 * k)) 0
    done;
    { num_sms; imem_depth; lcu = false; cycles = Array.of_list (List.rev pre.buf @ List.rev b.buf) }
  ;;

  let start () = { buf = []; ext_ui = 0; ext_uio = 0 }

  (* PAD_INV across all bits, with PAD_OD off and on (chip.md 8.1, 9.2). SM0 drives pins 0 to 14 in
     three windows of five (SET count 5 at bases 0, 5 and 10), so every OUT_INV bit meets a driven
     level, and the uio pads 0 to 7 meet OE_INV in both directions. External levels vary per step. *)
  let pad_inv_all_bits ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    let pinctrl base = (5 lsl 26) lor base in
    let masks =
      [ 0 ] @ List.init 15 (fun i -> 1 lsl i) @ List.init 8 (fun i -> 1 lsl (16 + i))
      @ [ 0x00FF_7FFF; 0x5555_5555 land 0x00FF_7FFF; 0xAAAA_AAAA land 0x00FF_7FFF; 0 ]
    in
    write b 0x008 1;
    List.iter
      (fun base ->
        write b 0x214 (pinctrl base);
        write b 0x210 (enc (Isa.Set { delay_side = 0; dest = Set_pindirs; data = 0x1F }));
        write b 0x210 (enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 0x15 }));
        idle b 8;
        List.iteri
          (fun k m ->
            List.iter
              (fun od ->
                write b 0x03C m;
                write b 0x024 od;
                b.ext_uio <- (k * 37 + base * 11 + od) land 0xFF;
                b.ext_ui <- (k + base) land 0x1F;
                write b 0x210 (enc (Isa.Set { delay_side = 0; dest = Set_pins; data = (k + base) land 0x1F }));
                idle b 8;
                read b 0x02C;
                read b 0x03C)
              [ 0; 0xFF ])
          masks)
      [ 0; 5; 10 ];
    finish b ~num_sms ~imem_depth
  ;;

  (* HALT and STEP with a forced instruction in flight (chip.md 8.2, engine.md 10). A forced WAIT GPIO
     stalls on pin 5 and keeps retrying; a DBG_CTRL write presents HALT and STEP while it stalls. The
     step tick falls in a forced attempt, so it is used up; a second STEP then ticks the halted SM. The
     external pad 5 releases the WAIT, and HALT is released at the end. (A forced write and a DBG_CTRL
     write cannot share a cycle on the host link, so the same-cycle case is in the pio lockstep.) *)
  let halt_with_forced_wait ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    write b 0x008 1;
    write b 0x100 (enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 1 }));
    write b 0x104 (enc (Isa.Set { delay_side = 0; dest = Set_pins; data = 0 }));
    write b 0x210 (enc (Isa.Wait { delay_side = 0; polarity = true; source = Wsrc_gpio 5 }));
    idle b 20;
    write b 0x060 0x11;
    idle b 6;
    read b 0x20C;
    write b 0x060 0x01;
    write b 0x060 0x11;
    idle b 4;
    b.ext_uio <- 1 lsl 5;
    idle b 12;
    read b 0x20C;
    read b 0x030;
    write b 0x060 0x00;
    idle b 12;
    read b 0x20C;
    finish b ~num_sms ~imem_depth
  ;;

  (* A read burst of 6 words from 0xFFF0 with auto-increment: the address runs past 0xFFFC, so the
     bus wraps (chip.md 6.4) and the last words come from the bottom of the map. *)
  let bus_wrap_burst ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    write b 0x008 1;
    let n = 6 in
    frame b (Array.concat [ [| 1; 0; 0; 0; 0; 0; 0; 0 |]; addr_bits 0xFFF0; Array.make 8 0; Array.make (32 * n) 0 ]);
    idle b 4;
    read b 0x020;
    finish b ~num_sms ~imem_depth
  ;;

  (* HOSTIRQ_EN bit 11 (chip.md 9.2 mask 0x0FFF) written and read back, with the other low bits. *)
  let hostirq_en_bits ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    List.iter
      (fun v ->
        write b 0x020 v;
        read b 0x020)
      [ 0x0800; 0x0FFF; 0x0000; 0x0800 lor 0x0001; 0x0FFF lxor 0x0800 ];
    finish b ~num_sms ~imem_depth
  ;;

  (* The DBG window of each absent SM reads 0 (chip.md 8.1), at every offset. *)
  let absent_dbg_reads b ~num_sms =
    for sm = num_sms to 3 do
      List.iter (fun off -> read b (0x200 + (0x40 * sm) + off)) dbg_offsets
    done
  ;;

  (* X, Y, ISR and OSR of SM0 hold a 32-bit pattern, built by forced instructions: seven rounds of
     SET X, chunk and IN X,5 leave the pattern in ISR (the first round's chunk holds the top two
     bits). MOV X, ISR; MOV Y, ~ISR; MOV OSR, ISR. The windows are read back at every DBG offset.
     The patterns set and clear every bit between them (engine.md 3, chip.md 8.1). *)
  let dbg_window_values ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    write b 0x008 0;
    let patterns = [ 0xA5C3_0F96; 0x5A3C_F069; 0x8000_0001; 0x7FFF_FFFE ] in
    (* The first two are complements, so every bit is set in one and clear in the other. *)
    List.iter
      (fun v ->
        for k = 0 to 6 do
          let chunk = (v lsr (30 - (5 * k))) land 0x1F in
          write b 0x210 (enc (Isa.Set { delay_side = 0; dest = Set_x; data = chunk }));
          write b 0x210 (enc (Isa.In { delay_side = 0; source = In_x; bit_count = 5 }))
        done;
        write b 0x210 (enc (Isa.Mov { delay_side = 0; dest = Mov_x; op = Op_none; source = Ms_isr }));
        write b 0x210 (enc (Isa.Mov { delay_side = 0; dest = Mov_y; op = Op_invert; source = Ms_isr }));
        write b 0x210 (enc (Isa.Mov { delay_side = 0; dest = Mov_osr; op = Op_none; source = Ms_isr }));
        idle b 4;
        List.iter (fun off -> read b (0x200 + off)) dbg_offsets)
      patterns;
    finish b ~num_sms ~imem_depth
  ;;

  (* Config registers with high bits set (engine.md 2 and 4, chip.md 8.1): CLKDIV integer bits up to
     15 (never 0), EXECCTRL bits 30 and down, SHIFTCTRL thresholds 0 (= 32) and 31, PINCTRL counts at
     their maximum. Each is written and read back on every present SM. *)
  let high_bit_config ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    write b 0x008 0;
    let clk = [ 0xFFFF_FF00; 0x8000_0000; 0x4000_0100; 0x0001_0000 ] in
    let exe = [ 0xFFFF_FFFF; 0x4000_0000; 0x0000_0000; 0x7FFF_FFFE ] in
    let shc =
      [ (31 lsl 25) lor (31 lsl 20) lor 0xC0000
      ; 0
      ; (31 lsl 25)
      ; 31 lsl 20
      ]
    in
    let pin =
      [ (5 lsl 29) lor (5 lsl 26) lor (32 lsl 20) lor (31 lsl 15) lor (31 lsl 10) lor (31 lsl 5) lor 31
      ; 0
      ; 0xFFFF_FFFF
      ]
    in
    for sm = 0 to num_sms - 1 do
      let base = 0x200 + (0x40 * sm) in
      List.iteri
        (fun i c ->
          write b base c;
          read b base;
          let e = List.nth exe (i mod List.length exe) in
          write b (base + 4) e;
          read b (base + 4);
          let h = List.nth shc (i mod List.length shc) in
          write b (base + 8) h;
          read b (base + 8);
          let p = List.nth pin (i mod List.length pin) in
          write b (base + 0x14) p;
          read b (base + 0x14))
        clk
    done;
    finish b ~num_sms ~imem_depth
  ;;

  (* A slow CLKDIV (integer 0x4001: bit 14 set, period 16385) with HALT and STEP on SM0. The SM runs
     freely for one divider period, is halted, takes a STEP write (which ticks it without the
     divider, engine.md 10), is released, and runs again. *)
  let slow_clkdiv_halt ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    let period = 16385 in
    let set_pins d = enc (Isa.Set { delay_side = 0; dest = Set_pins; data = d }) in
    write b 0x008 0;
    write b 0x100 (set_pins 1);
    write b 0x104 (set_pins 0);
    write b 0x108 (enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 }));
    write b 0x200 (0x4001 lsl 16);
    write b 0x008 1;
    idle b (period + 8);
    write b 0x060 0x01;
    idle b 40;
    write b 0x060 0x10;
    idle b 40;
    read b 0x20C;
    write b 0x060 0x00;
    idle b (period + 8);
    write b 0x060 0x01;
    idle b 8;
    read b 0x20C;
    finish b ~num_sms ~imem_depth
  ;;

  (* Page 1 (words 32 to 63 of a 64-word chip, chip.md 8.3, engine.md F8): SM0 and SM1 run from page 1
     with SMn_EXT set, and the page is switched while they run and while HALT is set. At 32 words the
     page bit is stored as 0, so the case is still valid there. *)
  let page1_run ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    let set_pins d = enc (Isa.Set { delay_side = 0; dest = Set_pins; data = d }) in
    write b 0x008 0;
    write b 0x180 (set_pins 1);
    write b 0x184 (set_pins 0);
    write b 0x188 (set_pins 3);
    write b 0x18C (enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 }));
    write b 0x100 (set_pins 2);
    write b 0x104 (enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 0 }));
    for sm = 0 to min 1 (num_sms - 1) do
      write b (0x218 + (0x40 * sm)) 1
    done;
    write b 0x008 (if num_sms >= 2 then 3 else 1);
    idle b 40;
    write b 0x218 0;
    idle b 40;
    write b 0x218 1;
    idle b 30;
    write b 0x060 0x01;
    idle b 20;
    write b 0x218 0;
    write b 0x060 0x00;
    idle b 40;
    read b 0x20C;
    read b 0x24C;
    finish b ~num_sms ~imem_depth
  ;;

  (* Reset with CS_N low (chip.md 6.6: a frame in progress at reset is defined by 6.1 and 6.2). A
     write frame is cut by two rst_n-low cycles with CS_N low and SCK/MOSI in the frame; the bits
     go on after the release, and a second write follows the frame's gap. Both the model and the
     RTL reset in the reset cycles, so the frame continuation must agree. *)
  let reset_in_frame ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    let emit_rst b ~csn ~mosi ~sck =
      b.buf <- { ui = (csn lsl 7) lor (mosi lsl 6) lor (sck lsl 5); uio = 0; rst = true } :: b.buf
    in
    let bits = Array.concat [ Array.make 8 0; addr_bits 0x204; word_bits 0x0C40_0000 ] in
    let n = Array.length bits in
    for _ = 1 to 4 do emit b ~csn:0 ~mosi:bits.(0) ~sck:0 done;
    Array.iteri
      (fun j bit ->
        if j = 12
        then
          for _ = 1 to 2 do
            emit_rst b ~csn:0 ~mosi:1 ~sck:1
          done;
        for _ = 1 to 3 do emit b ~csn:0 ~mosi:bit ~sck:1 done;
        let next = if j + 1 < n then bits.(j + 1) else 0 in
        for _ = 1 to 3 do emit b ~csn:0 ~mosi:next ~sck:0 done)
      bits;
    for _ = 1 to 4 do emit b ~csn:1 ~mosi:0 ~sck:0 done;
    write b 0x204 0x0C40_0000;
    idle b 8;
    read b 0x204;
    finish b ~num_sms ~imem_depth
  ;;

  (* FJOIN with no reset after it (engine.md 111): SM0 joins its RX FIFO (FJOIN_RX), so its TX
     FIFO has capacity 0 and reads full and empty; SM1 joins its TX FIFO (FJOIN_TX), so its RX
     FIFO has capacity 0. Both stay for 120 cycles; FSTAT is read over the bus at the end. The
     lockstep compares dbg_fstat every cycle, so the capacity-0 status is compared on every SM. *)
  let fjoin_capacity ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    write b 0x208 0x800C0000;
    if num_sms >= 2 then write b 0x248 0x400C0000;
    idle b 120;
    (* Capacity-0 attempts (engine.md 3, the coverage bins fifo.cap0): a forced PULL on SM0, whose
       TX FIFO has capacity 0 (FJOIN_RX), and a forced PUSH on SM1, whose RX FIFO has capacity 0
       (FJOIN_TX). Both are non-blocking, so they do not stall the case. *)
    write b 0x210 (Isa.encode (Isa.Pull { delay_side = 0; if_empty = false; block = false }));
    if num_sms >= 2
    then write b 0x250 (Isa.encode (Isa.Push { delay_side = 0; if_full = false; block = false }));
    read b 0x00C;
    idle b 8;
    finish b ~num_sms ~imem_depth
  ;;

  (* SET with SET_BASE 0 and SET_COUNT 0 (coverage bin cfg.setrange.base0.count0): SM0's PINCTRL
     is zero (engine.md 3, chip.md 8.1), then a forced SET PINS, 1. The write has no pin effect, but
     the attempt is in the bin. *)
  let setrange_zero ~num_sms ~imem_depth : Chip_case.t =
    let b = start () in
    write b 0x214 0;
    write b 0x210 (Isa.encode (Isa.Set { delay_side = 0; dest = Set_pins; data = 1 }));
    idle b 8;
    finish b ~num_sms ~imem_depth
  ;;

  let all =
    [ "fjoin_capacity", fjoin_capacity
    ; "setrange_zero", setrange_zero
    ; "reset_in_frame", reset_in_frame
    ; "pad_inv_all_bits", pad_inv_all_bits
    ; "halt_with_forced_wait", halt_with_forced_wait
    ; "bus_wrap_burst", bus_wrap_burst
    ; "hostirq_en_bits", hostirq_en_bits
    ; "dbg_window_values", dbg_window_values
    ; "high_bit_config", high_bit_config
    ; "slow_clkdiv_halt", slow_clkdiv_halt
    ; "page1_run", page1_run
    ]
  ;;
end
