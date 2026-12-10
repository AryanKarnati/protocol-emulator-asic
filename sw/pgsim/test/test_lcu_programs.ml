(* Loopback tests of the LCU protocol programs in programs/ (own programs, NOTES.md in each).

   Each pair runs on one pgsim block. The TX program drives pin 11 (uo_out[3]); the test wires
   it to pin 23 (ui_in[7]), which is the RX program's RX_PIN, through the external pad vector.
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
  (* The pad vector is the external one: the test wires the TX pin (11) to pin 23 (see run_frame). *)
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
   at cycle [c], where [t0] is the frame start: the first high of a Manchester frame is at
   t0 + 30, so t0 = -1 until the wire has gone high. Returns the TX wire levels per cycle and
   the RX FIFO words. *)
let run_frame p ~stx ~srx ~tx_words ~residue ~cycles ~inv =
  Pgsim.set_enabled p stx true;
  Pgsim.set_enabled p srx true;
  Pgsim.write_tx p srx residue;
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
    if !t0 < 0 && lvl = 1 then t0 := c - 30;
    rx_pad := (lvl lxor if inv ~t0:!t0 c then 1 else 0) lsl 23;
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
  let t0 = first_high - 30 in
  List.init nbits (fun k -> wire.(t0 + (60 * k) + 45))
;;

let preamble = List.init 7 (fun _ -> 0x55) @ [ 0xD5 ]

(* One frame: payload [pl] with the zlib FCS [fcs] (LSB first, as sent). [flip] is the frame
   bit index to invert on the RX side, or None. *)
let manch_frame ~name ~pl ~fcs ~flip =
  let l = List.length pl in
  let n_raw = 8 in
  let n_crc = 1 + l in
  (* header: the raw bit count - 1 in [15:0], the CRC-covered bit count - 1 in [31:16] *)
  let header = ((8 * n_raw) - 1) lor (((8 * n_crc) - 1) lsl 16) in
  let tx_words = (header :: preamble) @ [ l ] @ pl in
  let p = setup ~tx:"lcu_manch_tx" ~rx:"lcu_manch_rx" ~stx:0 ~srx:1 in
  let cycles = (60 * 8 * (n_raw + n_crc + 4)) + 4000 in
  (* bit k of the frame is inverted on the RX side for its 60 cycles *)
  let inv ~t0 c =
    match flip with
    | None -> false
    | Some k -> t0 >= 0 && c >= t0 + (60 * k) && c < t0 + (60 * k) + 60
  in
  let wire, rx = run_frame p ~stx:0 ~srx:1 ~tx_words ~residue:0xDEBB20E3 ~cycles ~inv in
  let expect_bits = lsb_bits (preamble @ [ l ] @ pl @ fcs) in
  let got = decode_manchester wire ~nbits:(List.length expect_bits) in
  check (name ^ ": TX wire bits equal the frame (sync, length, payload, CRC-32)") (got = expect_bits);
  (* RX FIFO: the payload bytes in bits [31:24], then the status word (1 good, 0 bad) *)
  let payload_back = List.map (fun w -> (w lsr 24) land 0xFF) (List.filteri (fun i _ -> i < l) rx) in
  let status = List.nth_opt rx l in
  match flip with
  | None ->
    check (name ^ ": payload comes back exactly") (payload_back = pl && List.length rx = l + 1);
    check (name ^ ": CRC-32 good (status 1)") (status = Some 1)
  | Some _ ->
    check (name ^ ": one inverted bit gives CRC bad (status 0)") (status = Some 0);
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

(* --trace NAME: the TX pin transitions of a one-byte frame of NAME ("manch"), one "cycle
   level" line per change, then the RX FIFO words. The committed .trace is checked by dune. *)
let trace name =
  if name <> "manch" then failwith "unknown trace";
  let pl = [ 0x01 ] in
  let fcs = [ 0x28; 0x13; 0xC5; 0x2F ] in
  let l = List.length pl in
  let header = (8 * 8 - 1) lor (((8 * (1 + l)) - 1) lsl 16) in
  let tx_words = (header :: preamble) @ [ l ] @ pl in
  let p = setup ~tx:"lcu_manch_tx" ~rx:"lcu_manch_rx" ~stx:0 ~srx:1 in
  let cycles = (60 * 8 * (8 + 1 + l + 4)) + 4000 in
  let wire, rx = run_frame p ~stx:0 ~srx:1 ~tx_words ~residue:0xDEBB20E3 ~cycles ~inv:(fun ~t0:_ _ -> false) in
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

let () =
  match Sys.argv with
  | [| _; "--trace"; name |] -> trace name
  | _ ->
    manch_tests ();
    Printf.printf "lcu programs: %d checks, %d failures\n%!" !nchecks !failures;
    if !failures > 0 then exit 1
;;
