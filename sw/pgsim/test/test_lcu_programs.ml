(* Loopback tests of the LCU protocol programs in programs/ (own programs, NOTES.md in each).

   Each pair runs on one pgsim block. The TX program drives pin 11 (uo_out[3]); the test wires
   it to the RX program's RX_PIN (pin 20, ui_in[4]) through the external pad vector.
   The test can invert that wire for one bit time to check the CRC indication.

   Checks, per frame:
   - the bits on the TX wire, decoded from the line code, equal the frame bits (the sync, the
     length, the payload and the CRC, which is zlib.crc32 for CRC-32);
   - the RX FIFO gives the payload bytes and then status 1 (CRC good);
   - with one bit inverted on the RX side, the status is 0 (CRC bad). *)

let base = "../../../programs"
(* The TX line of the Manchester pair: uo_out[3] (pin 11). Pin 14 is HOST_IRQ when HOSTIRQ_EN
   is set (chip.md 8.3), so the pair does not use it. *)
let tx_pin = 11
let nchecks = ref 0
let failures = ref 0

let check name cond =
  incr nchecks;
  if not cond
  then (
    incr failures;
    Printf.printf "FAILED: %s\n%!" name)
;;

let file n ext = Printf.sprintf "%s/%s/%s%s" base n n ext

(* clkdiv, execctrl, shiftctrl, pinctrl and the page of a config.json (hex strings). *)
let read_cfg n =
  let j = Yojson.Safe.from_file (file n ".config.json") in
  let open Yojson.Safe.Util in
  let hex k = int_of_string (to_string (member k j)) in
  hex "clkdiv", hex "execctrl", hex "shiftctrl", hex "pinctrl", to_int (member "page" j)
;;

(* The LCU register values of a pgasm JSON: LCU_CFG, LCU_POLY, LCU_RXCFG. *)
let read_lcu n =
  let j = Yojson.Safe.from_file (file n ".json") in
  let open Yojson.Safe.Util in
  let l = j |> member "programs" |> index 0 |> member "lcu" in
  to_int (member "LCU_CFG" l), to_int (member "LCU_POLY" l), to_int (member "LCU_RXCFG" l)
;;

let words n = (Pioasm_json.load (file n ".json")).Pioasm_json.words

(* A pgsim block with the two programs loaded: [tx] in SM [stx] and [rx] in SM [srx], each at
   the page of its config.json (page 0 is IMEM 0 to 31, page 1 is 32 to 63). *)
let setup ~tx ~rx ~stx ~srx =
  let p = Pgsim.create ~lcu:true () in
  (* The pad vector is the external one: the test wires the TX pin (11) to pin 20 (see run_frame). *)
  p.Pgsim.pads_given <- true;
  let place n sm =
    let cd, ex, sh, pc, page = read_cfg n in
    List.iteri (fun i w -> Pgsim.write_imem p ((32 * page) + i) w) (words n);
    Pgsim.set_page p sm page;
    Pgsim.set_config
      p
      sm
      (Pgsim.Config.of_registers ~clkdiv:cd ~execctrl:ex ~shiftctrl:sh ~pinctrl:pc);
    let cfg, poly, rxcfg = read_lcu n in
    List.iter
      (fun (reg, data) ->
        ignore (Pgsim.step ~host:[ Pgsim.Host_op.Lcu_write { mask = 1 lsl sm; reg; data } ] p))
      [ 0, cfg; 1, poly; 2, rxcfg ]
  in
  place tx stx;
  place rx srx;
  p
;;

let txfull p sm = (Pgsim.fstat p lsr (16 + sm)) land 1 = 1
let rxempty p sm = (Pgsim.fstat p lsr (8 + sm)) land 1 = 1

(* One frame through the loopback. [inv ~t0 c] says whether the RX side sees the wire inverted
   at cycle [c], where [t0] is the frame start: the frame's first bit is 0 (the 0xAA preamble),
   which is high then low, so the first high is the frame start, t0 = -1 until the wire has gone high. Returns the TX wire levels per cycle and
   the RX FIFO words. *)
let run_frame p ~stx ~srx ~tx_words ~cycles ~inv =
  Pgsim.set_enabled p stx true;
  Pgsim.set_enabled p srx true;
  let pend = ref tx_words in
  let wire = Array.make cycles 0 in
  let rx_out = ref [] in
  let rx_pad = ref 0 in
  let t0 = ref (-1) in
  for c = 0 to cycles - 1 do
    (match !pend with
     | w :: rest when not (txfull p stx) ->
       Pgsim.write_tx p stx w;
       pend := rest
     | _ -> ());
    p.Pgsim.ext <- !rx_pad;
    ignore (Pgsim.step p);
    let lvl = (Pgsim.pins_out p lsr tx_pin) land 1 in
    wire.(c) <- lvl;
    if !t0 < 0 && lvl = 1 then t0 := c;
    rx_pad := (lvl lxor if inv ~t0:!t0 c then 1 else 0) lsl 20;
    if not (rxempty p srx)
    then (
      match Pgsim.read_rx p srx with
      | Some w -> rx_out := w :: !rx_out
      | None -> ())
  done;
  wire, List.rev !rx_out
;;

(* Bits of bytes, LSB first in each byte. *)
let lsb_bits bytes = List.concat_map (fun b -> List.init 8 (fun i -> (b lsr i) land 1)) bytes

(* Bytes packed 4 per word, the first in [7:0] (the host's pack_bytes). *)
let pack_bytes bytes =
  let rec go = function
    | [] -> []
    | l ->
      let w = ref 0 in
      List.iteri (fun j b -> if j < 4 then w := !w lor (b lsl (8 * j))) l;
      let rest = List.filteri (fun j _ -> j >= 4) l in
      !w :: go rest
  in
  go bytes
;;

(* ---- Manchester (lcu_manch_tx, lcu_manch_rx) ----

   IEEE 802.3 polarity, 1 Mbit/s: a bit is 60 cycles, two halves of 30. A 1 is low then high,
   so the second half carries the bit. The first high of the wire is the second half of the
   first bit (a 1), so the frame's bit k is in the half that starts 60k cycles after
   [t0 = first high - 30]; sample each bit at its second half's middle. The frame's segment
   changes add a few cycles of drift, which the sample point tolerates. *)

let decode_manchester wire ~nbits =
  let first_high =
    let r = ref (-1) in
    Array.iteri (fun i v -> if !r < 0 && v = 1 then r := i) wire;
    !r
  in
  let t0 = first_high in  (* the first bit is 0: high first, so the frame starts at the high *)
  List.init nbits (fun k -> wire.(t0 + (60 * k) + 45))
;;

(* The preamble byte is 0xAA: its first bit, sent first, is 0, as pico-examples' manchester_rx
   init assumes (manchester_encoding.pio.c-sdk.h: "first transmitted bit is 0"). *)
let preamble = List.init 7 (fun _ -> 0xAA) @ [ 0xD5 ]

(* The RX words of an l-byte payload (the host's parse_words): the autopushed words (4 bytes
   each), the flush word with the l mod 4 partial bytes at the top ([31:32-8k]), then the CRC
   register. Returns (payload bytes, CRC register). *)
let manch_split l rx =
  let arr = Array.of_list rx in
  let nw = (l / 4) + 2 in
  if Array.length arr <> nw
  then [], -1
  else (
    let stream = Array.make l 0 in
    for i = 0 to (l / 4) - 1 do
      for j = 0 to 3 do
        stream.((4 * i) + j) <- (arr.(i) lsr (8 * j)) land 0xFF
      done
    done;
    let k = l mod 4 in
    for j = 0 to k - 1 do
      stream.((4 * (l / 4)) + j) <- (arr.(nw - 2) lsr (32 - (8 * k) + (8 * j))) land 0xFF
    done;
    Array.to_list stream, arr.(nw - 1))
;;

(* One frame: payload [pl] with the zlib FCS [fcs] (LSB first, as sent). [flip] is the frame
   bit index to invert on the RX side, or None. *)
let manch_frame ~name ~pl ~fcs ~flip =
  let l = List.length pl in
  let n_raw = 8 in
  let n_crc = 1 + l in
  (* header: the raw bit count - 1 in [15:0], the CRC-covered bit count - 1 in [31:16] *)
  let header = ((8 * n_raw) - 1) lor (((8 * n_crc) - 1) lsl 16) in
  let tx_words = header :: pack_bytes (preamble @ [ l ] @ pl) in
  let p = setup ~tx:"lcu_manch_tx" ~rx:"lcu_manch_rx" ~stx:0 ~srx:1 in
  let cycles = (60 * 8 * (n_raw + n_crc + 4)) + 4000 in
  (* bit k of the frame is inverted on the RX side for its 60 cycles *)
  let inv ~t0 c =
    match flip with
    | None -> false
    | Some k -> t0 >= 0 && c >= t0 + (60 * k) && c < t0 + (60 * k) + 60
  in
  let wire, rx = run_frame p ~stx:0 ~srx:1 ~tx_words ~cycles ~inv in
  let expect_bits = lsb_bits (preamble @ [ l ] @ pl @ fcs) in
  let got = decode_manchester wire ~nbits:(List.length expect_bits) in
  check (name ^ ": TX wire bits equal the frame (sync, length, payload, CRC-32)") (got = expect_bits);
  (* RX FIFO: the payload packed 4 per word, a flush word, then the CRC register (the residue
     when good) *)
  let payload_back, crc_reg = manch_split l rx in
  match flip with
  | None ->
    check (name ^ ": payload comes back exactly") (payload_back = pl && List.length rx = (l / 4) + 2);
    check (name ^ ": CRC-32 register is the residue (good)") (crc_reg = 0xDEBB20E3)
  | Some _ ->
    check (name ^ ": one inverted bit gives CRC bad (register not the residue)") (crc_reg <> 0xDEBB20E3);
    check (name ^ ": the payload has the inverted bit") (payload_back <> pl)
;;

(* The CRC covers the length byte and the payload: zlib.crc32 (bytes [L] + payload). *)
let manch_vectors =
  [ "one byte", [ 0x01 ], 0x2fc51328
  ; "four bytes", [ 0x12; 0x34; 0x56; 0x78 ], 0x58ef8059
  ; "sixteen bytes", List.init 16 (fun i -> i), 0xfccbc11d
  ; ( "thirty-three bytes"
    , [ 147; 191; 214; 141; 169; 12; 123; 98; 98; 117; 126; 80; 134; 93; 219; 22; 140; 202
      ; 223; 128; 210; 138; 122; 216; 77; 228; 57; 51; 108; 193; 157; 18; 29 ]
    , 0x3e6fdf00 )
  ; "seven bytes", [ 0x58; 0x04; 0x36; 0x60; 0xae; 0x61; 0xbd ], 0xebdb6c2e
  ]
;;

let manch_tests () =
  List.iter
    (fun (name, pl, crc) ->
      let fcs = List.init 4 (fun i -> (crc lsr (8 * i)) land 0xFF) in
      manch_frame ~name:("manchester " ^ name) ~pl ~fcs ~flip:None;
      (* bit 3 of payload byte 0: frame bits 0 to 63 are the preamble and SFD, 64 to 71 the
         length, so payload byte 0 starts at 72 *)
      manch_frame ~name:("manchester " ^ name ^ " (one bit inverted)") ~pl ~fcs ~flip:(Some (72 + 3)))
    manch_vectors
;;

(* ---- Loopback harness (USB and CAN): the TX drives the pads, the RX reads them ----

   [bus po] gives the external pad vector for the RX from the TX output [po] (pins_out). With
   [flip t0 c] the RX sees the bus inverted in cycle [c], where [t0] is the cycle where the wire
   first goes high (-1 until then). The wire levels are returned per cycle, and the RX words. *)
let run_bus p ~stx ~srx ~tx_words ~rx_words ~cycles ~bus ?(flip = fun _ _ -> false) () =
  Pgsim.set_enabled p stx true;
  Pgsim.set_enabled p srx true;
  let ptx = ref tx_words and prx = ref rx_words in
  let wire = Array.make cycles 0 in
  let rx_out = ref [] in
  let t0 = ref (-1) in
  for c = 0 to cycles - 1 do
    (match !ptx with
     | w :: rest when not (txfull p stx) ->
       Pgsim.write_tx p stx w;
       ptx := rest
     | _ -> ());
    (match !prx with
     | w :: rest when not (txfull p srx) ->
       Pgsim.write_tx p srx w;
       prx := rest
     | _ -> ());
    p.Pgsim.ext <- bus (Pgsim.pins_out p) lxor (if flip !t0 c then 0x30 else 0);
    ignore (Pgsim.step p);
    let po = Pgsim.pins_out p in
    wire.(c) <- po;
    if !t0 < 0 && (po lsr 4) land 1 = 1 then t0 := c;
    if not (rxempty p srx)
    then (
      match Pgsim.read_rx p srx with
      | Some w -> rx_out := w :: !rx_out
      | None -> ())
  done;
  wire, List.rev !rx_out
;;

(* ---- USB low-speed packets (lcu_usb_tx, lcu_usb_rx) ----

   1.5 Mbit/s at 60 MHz: one bit is 40 cycles. D+ is pin 4 and D- is pin 5 (uio[4], uio[5]).
   The TX drives both (TX_DIFF); the RX reads D+ as RX_PIN 4 and SE0 from pins 4 and 5. J is
   D+ 0, D- 1; K is D+ 1, D- 0; SE0 is both 0. NRZI: a 0 toggles, a 1 keeps the level. The
   wire is J at idle; each stuffed bit is one 40-cycle symbol. *)

(* CRC-16/USB, bit-serial and independent of the LCU: reflected, poly 0xA001, init ones, final
   XOR ones. The check value for "123456789" is 0xB4C8. *)
let usb_crc16 bytes =
  let c = ref 0xFFFF in
  List.iter
    (fun b ->
      for i = 0 to 7 do
        let d = (b lsr i) land 1 in
        let fb = d lxor (!c land 1) in
        c := !c lsr 1;
        if fb = 1 then c := !c lxor 0xA001
      done)
    bytes;
  !c lxor 0xFFFF
;;

(* The LCU CRC register after a good packet, without the final XOR: the residue. *)
let usb_residue = 0xB001

(* USB stuffing: after six 1s in a row a 0 is inserted before the next bit, and one is inserted
   at the end of the packet if the run is six. *)
let usb_stuff bits =
  let out = ref [] and run = ref 0 in
  List.iter
    (fun b ->
      if !run >= 6
      then (
        out := 0 :: !out;
        run := 0);
      out := b :: !out;
      run := if b = 1 then !run + 1 else 0)
    bits;
  if !run >= 6 then out := 0 :: !out;
  List.rev !out
;;

(* NRZI from J: a 0 toggles the level, and the level (1 = K) is the symbol on D+. *)
let usb_levels bits =
  let l = ref 0 in
  List.map
    (fun b ->
      if b = 0 then l := 1 - !l;
      !l)
    bits
;;

(* A DATA packet: sync 0x80, the PID, the payload and its CRC-16 (low byte first). The sync
   and the PID are coded like the rest, so the stuffing counts them. *)
let usb_packet_bits ~pid ~payload =
  let crc = usb_crc16 payload in
  usb_stuff (lsb_bits ([ 0x80; pid ] @ payload @ [ crc land 0xFF; crc lsr 8 ]))
;;

(* The TX FIFO words: the header (payload bits - 1, shifted left: bit 0 is the idle 0), then the
   sync byte, the PID and the payload, packed 4 per word. *)
let usb_tx_words ~pid ~payload =
  let header = (8 * List.length payload - 1) lsl 1 in
  header :: pack_bytes ([ 0x80; pid ] @ payload)
;;

(* The bus for the USB pair: D+ and D- as the TX drives them, read back by the RX. A pin the TX
   does not drive (its output enable is 0) is held by the pull-up on D-: D+ reads 0 and D- reads
   1, so a released bus is J. *)
let usb_bus po oe =
  let dp = if oe land 0x10 <> 0 then (po lsr 4) land 1 else 0 in
  let dm = if oe land 0x20 <> 0 then (po lsr 5) land 1 else 1 in
  (dp lsl 4) lor (dm lsl 5)
;;

(* One DATA packet through the loopback. Returns the wire and the RX words. *)
(* The TX's output enables (uio_oe) per cycle of the last usb_run, for the wire check. *)
let usb_oe = ref [||]

let usb_run ?(flip = fun _ _ -> false) ~payload ~pid () =
  let p = setup ~tx:"lcu_usb_tx" ~rx:"lcu_usb_rx" ~stx:0 ~srx:1 in
  let nsym = List.length (usb_packet_bits ~pid ~payload) in
  let cycles = (40 * (nsym + 12)) + 600 in
  let bus_log = Array.make cycles 0 in
  let bus_k = ref 0 in
  let oe_log = Array.make cycles 0 in
  usb_oe := oe_log;
  let wire, rx =
    run_bus
      p
      ~stx:0
      ~srx:1
      ~tx_words:(usb_tx_words ~pid ~payload)
      ~rx_words:[ List.length payload + 2 ]
      ~cycles
      ~bus:(fun po ->
        let v = usb_bus po (Pgsim.pins_oe p) in
        if !bus_k < cycles then oe_log.(!bus_k) <- Pgsim.pins_oe p;
        bus_log.(!bus_k) <- v;
        incr bus_k;
        v)
      ~flip
      ()
  in
  (* after the EOP the TX releases D+ and D-: no output enable, and the bus the RX sees is J *)
  check ("usb " ^ "released after the EOP: TX drives neither line (uio_oe[5:4] = 00)") (Pgsim.pins_oe p land 0x30 = 0);
  let tail = Array.sub bus_log (cycles - 200) 200 in
  check "usb: after the release the RX sees J (D+ 0, D- 1), not SE0" (Array.for_all (fun v -> v = 0x20) tail);
  wire, rx
;;

(* The RX words of a packet: the packed bytes (PID, payload, 2 CRC bytes) as full words from the
   autopush, then one flush word whose k = (n + 3) mod 4 partial bytes sit at the top ([31:32-8k],
   stale when k = 0), then the CRC register and the end-of-packet pins. Returns (pid, payload, CRC
   register, EOP word) or None if the count is wrong. *)
let usb_split n rx =
  let nw = ((n + 3) / 4) + 3 in
  if List.length rx <> nw
  then None
  else (
    let arr = Array.of_list rx in
    let stream = Array.make (n + 3) 0 in
    let full = (n + 3) / 4 in
    for i = 0 to full - 1 do
      for j = 0 to 3 do
        stream.((4 * i) + j) <- (arr.(i) lsr (8 * j)) land 0xFF
      done
    done;
    let k = (n + 3) mod 4 in
    for j = 0 to k - 1 do
      stream.((4 * full) + j) <- (arr.(nw - 3) lsr (32 - (8 * k) + (8 * j))) land 0xFF
    done;
    Some
      ( stream.(0)
      , List.init n (fun i -> stream.(i + 1))
      , arr.(nw - 2) land 0xFFFF
      , arr.(nw - 1) ))
;;

(* The TX wire against the expected symbols. The first high of D+ is the first K (sync bit 0 is
   0, so it is the first symbol); symbol k lasts 40 cycles from there. Each symbol is sampled at
   its middle, and SE0 follows the last one for two bit times. *)
let usb_check_wire name wire stuffed =
  let levels = usb_levels stuffed in
  let first =
    let r = ref (-1) in
    Array.iteri (fun i v -> if !r < 0 && (v lsr 4) land 1 = 1 then r := i) wire;
    !r
  in
  let ok = ref (first >= 0) in
  List.iteri
    (fun k lvl ->
      let c = first + (40 * k) + 20 in
      if c >= Array.length wire
      then ok := false
      else (
        let dp = (wire.(c) lsr 4) land 1 and dm = (wire.(c) lsr 5) land 1 in
        if dp <> lvl || dm <> 1 - lvl then ok := false))
    levels;
  (* The EOP: SE0 (both lines low) starts within a few cycles of the last symbol's end and lasts
     2 bit times (80 cycles), with a tolerance of 70 to 90 cycles; then the bus is J. *)
  let end_ = first + (40 * List.length levels) in
  let n = Array.length wire in
  let se0 c = wire.(c) land 0x30 = 0 in
  let s = ref (-1) in
  for c = max 0 (end_ - 10) to min (n - 1) (end_ + 15) do
    if !s < 0 && se0 c then s := c
  done;
  if !s < 0
  then ok := false
  else (
    let c = ref !s in
    while !c < n && se0 !c do
      incr c
    done;
    let len = !c - !s in
    if len < 70 || len > 90 then ok := false;
    if !c >= n || wire.(!c) land 0x30 <> 0x20 then ok := false;
    (* the TX drives both lines (oe 11) through the SE0 and the 40-cycle J bit, then releases
       them (oe 00) within a few cycles of the bit's end *)
    let oe = !usb_oe in
    let driven c = c < Array.length oe && oe.(c) land 0x30 = 0x30 in
    for c = !s to !s + len + 39 do
      if not (driven c) then ok := false
    done;
    if oe.(!s + len + 40 + 4) land 0x30 <> 0 then ok := false);
  check (name ^ ": TX wire is the expected NRZI symbols with stuffing, then SE0") !ok
;;

let usb_cases () =
  [ "one byte", [ 0xA5 ]
  ; "ones run (stuffing)", [ 0xFF; 0xFF; 0x3F ]
  ; "sixteen bytes", List.init 16 (fun i -> (i * 37) land 0xFF)
  ]
  @ List.init 4 (fun k ->
        let st = Random.State.make [| k |] in
        ( Printf.sprintf "random %d" k
        , List.init (1 + Random.State.int st 12) (fun _ -> Random.State.int st 256) ))
;;

let usb_tests () =
  check
    "usb reference: CRC-16/USB check value 0xB4C8"
    (usb_crc16 (List.init 9 (fun i -> Char.code "123456789".[i])) = 0xB4C8);
  List.iter
    (fun (name, payload) ->
      let n = List.length payload in
      let stuffed = usb_packet_bits ~pid:0xC3 ~payload in
      let wire, rx = usb_run ~payload ~pid:0xC3 () in
      usb_check_wire ("usb " ^ name) wire stuffed;
      match usb_split n rx with
      | Some (pid, got, crc_w, eop_w) ->
        check ("usb " ^ name ^ ": PID comes back (DATA0)") (pid = 0xC3);
        check ("usb " ^ name ^ ": payload comes back exactly") (got = payload);
        check ("usb " ^ name ^ ": CRC register is the residue 0xB001 (good)") (crc_w = usb_residue);
        check ("usb " ^ name ^ ": end of packet sees SE0 (pin 24)") (eop_w land (1 lsl 24) <> 0);
        check ("usb " ^ name ^ ": no ERR (pin 26)") (eop_w land (1 lsl 26) = 0)
      | None -> check ("usb " ^ name ^ ": the RX words have the packet shape") false)
    (usb_cases ());
  (* one corrupted symbol: the first payload symbol (after 16 sync and PID symbols; no stuffing
     falls in them for DATA0) is inverted on the RX side, so the CRC register must not be the
     residue *)
  let payload = [ 0x12; 0x34; 0x56 ] in
  let flip t0 c = t0 >= 0 && c >= t0 + (40 * 16) && c < t0 + (40 * 17) in
  let _, rx = usb_run ~flip ~payload ~pid:0xC3 () in
  match usb_split (List.length payload) rx with
  | Some (_, _, crc_w, _) -> check "usb corrupted symbol: CRC register is not the residue" (crc_w <> usb_residue)
  | None -> check "usb corrupted symbol: the RX words have the packet shape" false
;;

(* --trace NAME: the TX pin transitions of a one-byte frame of NAME ("manch"), one "cycle
   level" line per change, then the RX FIFO words. The committed .trace is checked by dune. *)
let trace name =
  if name <> "manch" then failwith "unknown trace";
  let pl = [ 0x01 ] in
  let fcs = [ 0x28; 0x13; 0xC5; 0x2F ] in
  let l = List.length pl in
  let header = (8 * 8 - 1) lor (((8 * (1 + l)) - 1) lsl 16) in
  let tx_words = header :: pack_bytes (preamble @ [ l ] @ pl) in
  let p = setup ~tx:"lcu_manch_tx" ~rx:"lcu_manch_rx" ~stx:0 ~srx:1 in
  let cycles = (60 * 8 * (8 + 1 + l + 4)) + 4000 in
  let wire, rx = run_frame p ~stx:0 ~srx:1 ~tx_words ~cycles ~inv:(fun ~t0:_ _ -> false) in
  ignore fcs;
  let prev = ref (-1) in
  Array.iteri
    (fun c v ->
      if v <> !prev
      then (
        Printf.printf "%d %d\n" c v;
        prev := v))
    wire;
  Printf.printf "rx %s\n" (String.concat " " (List.map (Printf.sprintf "%08x") rx))
;;

(* --trace usb: the bus (D+ and D-) transitions of a one-byte DATA0 packet, then the RX words. *)
let trace_usb () =
  let wire, rx = usb_run ~payload:[ 0xA5 ] ~pid:0xC3 () in
  let prev = ref (-1) in
  Array.iteri
    (fun c po ->
      let v = (po lsr 4) land 3 in
      if v <> !prev
      then (
        Printf.printf "%d dp=%d dm=%d\n" c (v land 1) ((v lsr 1) land 1);
        prev := v))
    wire;
  Printf.printf "rx %s\n" (String.concat " " (List.map (Printf.sprintf "%08x") rx))
;;

(* ---- CAN 2.0A data frames (lcu_can_tx, lcu_can_rx) ----

   500 kbit/s at 60 MHz: one bit is 120 cycles. The TX drives pin 11 and the RX reads pin 20, so
   the wire is pin 11 looped to pin 20 (recessive 1 when the TX is not started). NRZ, stuffing
   after five equal bits (STUFF_SAME), CRC-15/CAN over SOF to the last data bit. The reference
   below is bit-serial and independent of the LCU. *)

let bits_msb v k = List.init k (fun i -> (v lsr (k - 1 - i)) land 1)

(* SOF, the 11-bit identifier, RTR, IDE, r0 (0), the DLC, then the data bytes, MSB first. *)
let can_pre_bits ~ident ~data =
  [ 0 ] @ bits_msb ident 11 @ [ 0; 0; 0 ] @ bits_msb (List.length data) 4
  @ List.concat_map (fun b -> bits_msb b 8) data
;;

(* CRC-15/CAN, MSB first, init 0, no reflection, no final XOR (CAN 2.0 section 3.2.8). *)
let crc15 bits =
  let crc = ref 0 in
  List.iter
    (fun b ->
      let fb = ((!crc lsr 14) land 1) lxor b in
      crc := (!crc lsl 1) land 0x7FFF;
      if fb = 1 then crc := !crc lxor 0x4599)
    bits;
  !crc
;;

(* Stuffing: after five equal bits an opposite bit goes in, and the stuff bit starts the next
   run (CAN counts it). A run of five at the end is stuffed too. *)
let can_stuff bits =
  let out = ref [] and last = ref (-1) and run = ref 0 in
  let emit b =
    out := b :: !out;
    if b = !last
    then incr run
    else (
      last := b;
      run := 1)
  in
  List.iter
    (fun b ->
      if !run = 5 then emit (1 - !last);
      emit b)
    bits;
  if !run = 5 then emit (1 - !last);
  List.rev !out
;;

(* The wire of a frame: the stuffed SOF..CRC, then the CRC delimiter, the ACK slot, the ACK
   delimiter and the seven EOF bits, all recessive. *)
let can_wire ~ident ~data =
  let pre = can_pre_bits ~ident ~data in
  let crc = crc15 pre in
  can_stuff (pre @ bits_msb crc 15) @ List.init 13 (fun _ -> 1)
;;

(* The TX FIFO words: the header (SOF..last data bit, minus 1), then the bits packed LSB first.
   The count is 19 + 8n, which is odd, so the last word is never full and no filler is needed. *)
let can_tx_words ~ident ~data =
  let pre = can_pre_bits ~ident ~data in
  let n = List.length pre in
  let arr = Array.of_list pre in
  let nw = (n + 31) / 32 in
  let words =
    List.init nw (fun k ->
      let w = ref 0 in
      for j = 0 to 31 do
        let i = (32 * k) + j in
        if i < n then w := !w lor (arr.(i) lsl j)
      done;
      !w)
  in
  (n - 1) :: words
;;

(* One frame through the loopback: the TX on SM 0, the RX on SM 1 with the count of the frame's
   bits (19 + 8n + 15). The pin 11 level goes to pin 20 once the TX has driven it. *)
let can_run ~ident ~data =
  let p = setup ~tx:"lcu_can_tx" ~rx:"lcu_can_rx" ~stx:0 ~srx:1 in
  let n = List.length data in
  let nsym = List.length (can_wire ~ident ~data) in
  let cycles = (120 * (nsym + 16)) + 2000 in
  let seen = ref false in
  let bus po =
    if (po lsr 11) land 1 = 1
    then (
      seen := true;
      1 lsl 20)
    else if !seen
    then 0
    else 1 lsl 20
  in
  let wire, rx =
    run_bus
      p
      ~stx:0
      ~srx:1
      ~tx_words:(can_tx_words ~ident ~data)
      ~rx_words:[ 19 + (8 * n) + 15 ]
      ~cycles
      ~bus
      ()
  in
  wire, rx
;;

(* The pin 11 wire, sampled at the middle of each nominal bit from the SOF edge, must be the
   reference wire. The TX's boundaries add a few cycles, far less than the half bit. *)
let can_check_wire name wire ~ident ~data =
  (* The SOF is the first falling edge after the line has gone recessive (before the TX starts,
     pin 11 reads 0). *)
  let high = ref (-1) and c0 = ref (-1) in
  Array.iteri
    (fun c po ->
      let v = (po lsr 11) land 1 in
      if !c0 < 0
      then
        if !high < 0
        then (if v = 1 then high := c)
        else if v = 0
        then c0 := c)
    wire;
  let expect = can_wire ~ident ~data in
  let got =
    List.mapi (fun k _ -> (wire.(!c0 + 60 + (120 * k)) lsr 11) land 1) expect
  in
  let ok = !c0 >= 0 && got = expect in
  check name ok;
  if not ok
  then (
    Printf.printf "  expected %s\n  got      %s\n" (String.concat "" (List.map string_of_int expect))
      (String.concat "" (List.map string_of_int got)))
;;

(* The RX words: the N bits (19 + 8n + 15) packed LSB first into N / 32 full words, then the
   last N mod 32 bits right-aligned in one word, then the CRC register (0 for a good frame), then
   the pins (ERR is bit 26). Checks the bits against the reference and the residue and ERR. *)
let can_rx_check name rx ~ident ~data =
  let n = List.length data in
  let nb = 19 + (8 * n) + 15 in
  let q = nb / 32 and k = nb mod 32 in
  check (name ^ ": word count") (List.length rx = q + 3);
  if List.length rx = q + 3
  then (
    let arr = Array.of_list rx in
    let bits = ref [] in
    for j = 0 to q - 1 do
      for i = 0 to 31 do
        bits := ((arr.(j) lsr i) land 1) :: !bits
      done
    done;
    for i = 0 to k - 1 do
      bits := ((arr.(q) lsr (32 - k + i)) land 1) :: !bits
    done;
    let bits = List.rev !bits in
    let want = can_pre_bits ~ident ~data @ bits_msb (crc15 (can_pre_bits ~ident ~data)) 15 in
    check (name ^ ": bits") (bits = want);
    check (name ^ ": CRC residue 0") (arr.(q + 1) = 0);
    check (name ^ ": no ERR") ((arr.(q + 2) lsr 26) land 1 = 0))
;;

(* Two frames back to back through one TX. The first frame's transitions are on the 120-cycle grid
   from its SOF; the recessive tail after its last CRC bit is 13 bits (delimiter, ACK slot, ACK
   delimiter, EOF, intermission) plus at most 40 cycles before the next SOF; the second frame is
   on its own grid. Catches a 10-bit tail, 119-cycle tail bits and a wrong CAN TX wrap. *)
let can_back_to_back () =
  let f1 = (0x123, [ 0xA5 ]) and f2 = (0x456, [ 0x5A; 0x33 ]) in
  let n1 = List.length (can_wire ~ident:(fst f1) ~data:(snd f1)) in
  let n2 = List.length (can_wire ~ident:(fst f2) ~data:(snd f2)) in
  let p = setup ~tx:"lcu_can_tx" ~rx:"lcu_can_rx" ~stx:0 ~srx:1 in
  let seen = ref false in
  let bus po =
    if (po lsr 11) land 1 = 1
    then (
      seen := true;
      1 lsl 20)
    else if !seen
    then 0
    else 1 lsl 20
  in
  let cycles = (120 * (n1 + n2 + 16)) + 2000 in
  let tx_words = can_tx_words ~ident:(fst f1) ~data:(snd f1) @ can_tx_words ~ident:(fst f2) ~data:(snd f2) in
  let wire, _ = run_bus p ~stx:0 ~srx:1 ~tx_words ~rx_words:[] ~cycles ~bus () in
  let bit c = (wire.(c) lsr 11) land 1 in
  let rec first_from c v = if c >= cycles then -1 else if bit c = v then c else first_from (c + 1) v in
  let r = first_from 0 1 in
  let sof1 = if r < 0 then -1 else first_from r 0 in
  let last_crc = sof1 + (120 * (n1 - 13)) in
  let sof2 = if sof1 < 0 then -1 else first_from (last_crc + 1) 0 in
  let on_grid from upto =
    let ok = ref true in
    for c = from + 1 to upto - 1 do
      if bit c <> bit (c - 1) && (c - from) mod 120 <> 0 then ok := false
    done;
    !ok
  in
  check "can back to back: the SOF is found" (sof1 >= 0 && sof2 >= 0);
  if sof1 >= 0 && sof2 >= 0
  then (
    check "can back to back: first frame on the 120-cycle grid from its SOF" (on_grid sof1 last_crc);
    let tail = sof2 - last_crc in
    (* exact: the tail is 13 bits of 120 cycles, and the next SOF is at 30 cycles past its end
       (the SOF start path); a 119-cycle tail bit or a 10-bit tail moves it *)
    check
      (Printf.sprintf "can back to back: SOF 2 at exactly 13 bits + 30 cycles after the tail start (%d)" tail)
      (tail = (13 * 120) + 30);
    check "can back to back: the tail is recessive" (List.for_all (fun c -> bit c = 1) (List.init (sof2 - last_crc) (fun i -> last_crc + i)));
    check "can back to back: second frame on its grid" (on_grid sof2 (sof2 + (120 * (n2 - 13)))))
;;

(* ---- the shipped chip's receiver: pico-examples manchester_rx, paired with lcu_manch_tx ----
   The program is the corpus copy of pico-examples' manchester_encoding.pio (not edited); its six
   words are from the corpus pioasm hex (manchester_encoding.pio.manchester_rx.hex). The start is
   the pico-examples C init (manchester_encoding.pio.c-sdk.h, manchester_rx_program_init): the SM
   starts at offset 0 (pio_sm_init with offset), then the forced instructions set x, 1; set y, 0;
   wait 1 pin 0 [2], then it is enabled. clkdiv 5: 12 PIO cycles per bit at 60 MHz is 60 cycles,
   the 1 Mbit/s of lcu_manch_tx. The pads loop the TX pin (11) to pin 20, as in run_frame. *)

let pico_rx_words = [| 0x2020; 0x4841; 0x00C0; 0x20A0; 0x4821; 0x00C0 |]

(* set x, 1 (0xE021); set y, 0 (0xE040); wait 1 pin 0 with delay 2 (0x20A0 lor 2 lsl 8) *)
let pico_init_instrs = [ 0xE021; 0xE040; 0x20A0 lor (2 lsl 8) ]

(* An RX SM for the pico program: page 1, the words at offset 0 of that page, the C init's
   forced instructions, and the config (wrap 5 top, 3 bottom, JMP pin 20, IN base 20, IN right,
   autopush at 32). The SM is enabled by run_frame, after the init, as in the C init. *)
let pico_setup ~stx ~srx =
  let p = setup ~tx:"lcu_manch_tx" ~rx:"lcu_manch_rx" ~stx ~srx in
  Pgsim.set_page p srx 1;
  Array.iteri (fun i w -> Pgsim.write_imem p (32 + i) w) pico_rx_words;
  let execctrl = (5 lsl 12) lor (3 lsl 7) lor (20 lsl 24) in
  let shiftctrl = 0x50000 in
  let pinctrl = 20 lsl 15 in
  Pgsim.set_config
    p
    srx
    (Pgsim.Config.of_registers ~clkdiv:(5 lsl 16) ~execctrl ~shiftctrl ~pinctrl);
  List.iter
    (fun w -> ignore (Pgsim.step ~host:[ Pgsim.Host_op.Instr_write { sm = srx; data = w } ] p))
    pico_init_instrs;
  p
;;

(* The TX words of a frame with [pad] extra 0xAA preamble bytes before the SFD (the same frame
   as lcu_manch_tx's frame_words in its host script). *)
let pico_tx_words ~pad pl =
  let n = List.length pl in
  let pre = List.init (7 + pad) (fun _ -> 0xAA) @ [ 0xD5 ] in
  let header = (8 * (8 + pad) - 1) lor (((8 * (1 + n)) - 1) lsl 16) in
  header :: pack_bytes (pre @ [ n ] @ pl)
;;

(* The received bits: the RX words, first bit in bit 0 (the RX shifts right). *)
let pico_bits rx =
  List.concat_map (fun w -> List.init 32 (fun i -> (w lsr i) land 1)) rx
;;

(* Decode as the host does: the SFD is the first 0xD5 (LSB first) in the bits; the length byte,
   the payload, then the 32-bit CRC LSB first. Returns (payload, crc register value). *)
let pico_decode bits =
  let arr = Array.of_list bits in
  let sfd = List.init 8 (fun i -> (0xD5 lsr i) land 1) in
  let idx = ref (-1) in
  (* the SFD follows the preamble's last 1, so the first match with a 1 before it is the SFD:
     the 0xAA preamble ends in 1, and 1010101 1 also occurs inside the preamble's alternation *)
  for i = Array.length arr - 8 downto 1 do
    if arr.(i - 1) = 1 && List.init 8 (fun k -> arr.(i + k)) = sfd then idx := i
  done;
  if !idx < 0
  then None
  else (
    let byte pos = List.fold_left (fun acc i -> acc lor (arr.(pos + i) lsl i)) 0 (List.init 8 Fun.id) in
    let pos = !idx + 8 in
    let n = byte pos in
    let payload = List.init n (fun k -> byte (pos + 8 + (8 * k))) in
    let cpos = pos + 8 + (8 * n) in
    let crc = List.fold_left (fun acc i -> acc lor (arr.(cpos + i) lsl i)) 0 (List.init 32 Fun.id) in
    Some (payload, crc))
;;

let pico_tests () =
  let cases =
    [ "3 bytes (128 bits, 4 RX words)", [ 0x42; 0x13; 0x77 ], 0, 0xEF618C51
    ; "1 byte, pad 2 (128 bits)", [ 0x5A ], 2, 0xD37C9B54
    ; "7 bytes (160 bits, 5 RX words)", [ 0x58; 0x04; 0x36; 0x60; 0xAE; 0x61; 0xBD ], 0, 0xEBDB6C2E
    ]
  in
  List.iter
    (fun (name, pl, pad, fcs) ->
      let tx_words = pico_tx_words ~pad pl in
      let bits = (8 * (8 + pad)) + (8 * (1 + List.length pl)) + 32 in
      let p = pico_setup ~stx:0 ~srx:1 in
      let cycles = (60 * (bits + 60)) + 2000 in
      let _wire, rx = run_frame p ~stx:0 ~srx:1 ~tx_words ~cycles ~inv:(fun ~t0:_ _ -> false) in
      check (Printf.sprintf "pico RX %s: %d words, want %d" name (List.length rx) (bits / 32))
        (List.length rx = bits / 32);
      match pico_decode (pico_bits rx) with
      | None -> check (Printf.sprintf "pico RX %s: SFD found" name) false
      | Some (got, crc) ->
        check (Printf.sprintf "pico RX %s: payload comes back exactly" name) (got = pl);
        check (Printf.sprintf "pico RX %s: CRC-32 is zlib's 0x%08x" name fcs) (crc = fcs))
    cases
;;

let can_tests () =
  can_back_to_back ();
  let cases =
    [ "id 0x123 one byte", 0x123, [ 0xA5 ]
    ; "id 0 no data", 0x000, []
    ; "id 0x7FF eight bytes (stuffing)", 0x7FF, [ 0xFF; 0x00; 0xFF; 0x00; 0xFF; 0x00; 0xFF; 0x00 ]
    ; "id 0x555 two bytes", 0x555, [ 0x55; 0xAA ]
    ; "id 0x2AB three bytes", 0x2AB, [ 0x12; 0x34; 0x56 ]
    ]
  in
  List.iter
    (fun (name, ident, data) ->
      let wire, rx = can_run ~ident ~data in
      can_check_wire (name ^ ": TX wire") wire ~ident ~data;
      can_rx_check (name ^ ": RX") rx ~ident ~data)
    cases
;;

(* --trace can: the pin 11 transitions of the one-byte frame, then the RX words. *)
let trace_can () =
  let wire, rx = can_run ~ident:0x123 ~data:[ 0xA5 ] in
  let prev = ref (-1) in
  Array.iteri
    (fun c po ->
      let v = (po lsr 11) land 1 in
      if v <> !prev
      then (
        Printf.printf "%d %d\n" c v;
        prev := v))
    wire;
  Printf.printf "rx %s\n" (String.concat " " (List.map (Printf.sprintf "%08x") rx))
;;

let () =
  match Sys.argv with
  | [| _; "--trace"; "usb" |] -> trace_usb ()
  | [| _; "--trace"; "can" |] -> trace_can ()
  | [| _; "--trace"; name |] -> trace name
  | _ ->
    manch_tests ();
    pico_tests ();
    usb_tests ();
    can_tests ();
    Printf.printf "lcu programs: %d checks, %d failures\n%!" !nchecks !failures;
    if !failures > 0 then exit 1
;;
