(* pgasm tests for the Polyglot extensions (docs/isa.md): the encodings of in lcu, mov crc,
   set lcu; .page; .lcu with the five CRC rows of docs/lcu.md 5; the disassembly round trip;
   and the errors. Run with: opam exec --switch=polyglot -- dune test --root . *)

open Core
open Pgasm_lib

let failures = ref 0
let checks = ref 0

let fail fmt =
  Printf.ksprintf
    (fun s ->
      incr failures;
      Stdlib.print_endline ("FAIL: " ^ s))
    fmt
;;

let check name cond =
  incr checks;
  if not cond then fail "%s" name
;;

let assemble text = Pio_asm.assemble ~file:"t.pio" text

(* The single program of [text], as its out_prog. *)
let one text =
  match assemble text with
  | [ p ], _ -> p
  | _ -> failwith "expected one program"
;;

let words_of text = (one text).words

(* One program with the given body lines. *)
let prog lines = ".program t\n" ^ String.concat ~sep:"\n" lines ^ "\n"

let error_of text =
  match assemble text with
  | exception Pio_lex.Error (loc, msg) -> Some (loc, msg)
  | _ -> None
;;

(* The message must contain [sub]. *)
let expect_error name text sub =
  match error_of text with
  | Some (_, msg) when String.is_substring msg ~substring:sub -> check name true
  | Some (_, msg) -> fail "%s: message is '%s', wanted '%s'" name msg sub
  | None -> fail "%s: accepted, wanted an error containing '%s'" name sub
;;

let expect_error_at name text ~line ~sub =
  match error_of text with
  | Some (loc, msg) ->
    check (name ^ " (line)") (loc.Pio_lex.line = line);
    if not (String.is_substring msg ~substring:sub)
    then fail "%s: message is '%s', wanted '%s'" name msg sub
    else check name true
  | None -> fail "%s: accepted, wanted an error" name
;;

(* ---------- 1. Encodings ---------- *)

let encodings =
  [ "in lcu, 3", 0x4083
  ; "in lcu, 1", 0x4081
  ; "in lcu, 32", 0x4080
  ; "mov x, crc", 0xA024
  ; "mov x, ~crc", 0xA02C
  ; "mov x, !crc", 0xA02C
  ; "mov x, ::crc", 0xA034
  ; "mov osr, crc [1]", 0xA1E4
  ; "mov osr, ~crc", 0xA0EC
  ; "set lcu, 0", 0xE060
  ; "set lcu, 31", 0xE07F
  ; "set lcu, crc | stuff | tx | rx | clr", 0xE07F
  ; "set lcu, crc|rx", 0xE069
  ; "set lcu, clr", 0xE070
  ; "set lcu, 1 | 2", 0xE063
  ; "set lcu, stuff | tx [3]", 0xE066 lor (3 lsl 8)
  ]
;;

let () =
  List.iter encodings ~f:(fun (src, want) ->
    if String.is_substring src ~substring:"side"
    then ()
    else (
      match words_of (prog [ "    " ^ src ]) with
      | [ w ] -> check (sprintf "encoding of '%s' is 0x%04X, got 0x%04X" src want w) (w = want)
      | _ -> fail "encoding of '%s': not one word" src))
;;

(* Every extension word disassembles to text that assembles back to the same word. *)
let () =
  List.iter encodings ~f:(fun (src, _) ->
    if not (String.is_substring src ~substring:"side")
    then (
      let w = List.hd_exn (words_of (prog [ "    " ^ src ])) in
      let text = Polyglot_isa.Isa.to_string (Polyglot_isa.Isa.decode w) in
      match words_of (prog [ "    " ^ text ]) with
      | [ w' ] -> check (sprintf "round trip of '%s' via '%s'" src text) (w' = w)
      | _ -> fail "round trip of '%s': not one word" src))
;;

(* Delay and side-set are kept: a delayed extension, with a side-set declared. *)
let () =
  let p = one ".program t\n.side_set 1 opt\nin lcu, 3 side 1 [2]\nset lcu, crc side 0\n" in
  (match p.words with
   | [ a; b ] ->
     check "in lcu with side and delay" (a = 0x5A83);
     check "set lcu with side" (b = 0xF061)
   | _ -> fail "side-set program: wrong word count");
  check
    "JSON text of in lcu"
    (String.is_substring (Pio_out.to_json [ p ] []) ~substring:"\"instruction\": \"in     lcu, 3")
;;

(* Words of extension instructions in a .word line are still reserved for pioasm. *)
let () =
  let p = one ".program t\n.word 0x4083\n" in
  check "a .word 0x4083 stays 'reserved' in the JSON text"
    (String.is_substring (Pio_out.to_json [ p ] []) ~substring:"\"instruction\": \"reserved\"")
;;

(* ---------- 2. Errors in the instructions ---------- *)

let () =
  expect_error "set lcu bit twice" (prog [ "set lcu, crc | crc" ]) "'crc' is given twice";
  expect_error "set lcu name then number" (prog [ "set lcu, crc | 4" ]) "expected a set lcu bit name";
  expect_error "set lcu out of range" (prog [ "set lcu, 32" ]) "'set' bit count must be";
  expect_error "in lcu count 0" (prog [ "in lcu, 0" ]) "'in' bit count must be >= 1";
  expect_error "in lcu count 33" (prog [ "in lcu, 33" ]) "'in' bit count must be >= 1 and <= 32";
  expect_error "in lcu needs a count" (prog [ "in lcu" ]) "syntax error";
  expect_error "mov crc needs a destination" (prog [ "mov crc, x" ]) "syntax error";
  expect_error "set lcu needs a value" (prog [ "set lcu," ]) "syntax error";
  expect_error_at
    "set lcu error position"
    (prog [ "nop"; "set lcu, crc | 4" ])
    ~line:3
    ~sub:"expected a set lcu bit name"
;;

(* ---------- 3. .page ---------- *)

let () =
  let p = one ".program t\n.page 1\nnop\n" in
  check ".page 1 is recorded" (Option.equal Int.equal p.page (Some 1));
  let json = Pio_out.to_json [ p ] [] in
  check "JSON has \"page\": 1" (String.is_substring json ~substring:"\"page\": 1,");
  check "words do not depend on the page" (List.equal Int.equal p.words [ 0xA042 ]);
  let q = one ".program t\nnop\n" in
  check "no .page: no page" (Option.is_none q.page);
  check
    "no .page: no page key"
    (not (String.is_substring (Pio_out.to_json [ q ] []) ~substring:"\"page\""));
  let z = one ".program t\n.page 0\nnop\n" in
  check "explicit .page 0 is written" (String.is_substring (Pio_out.to_json [ z ] []) ~substring:"\"page\": 0,");
  expect_error ".page 2" (prog [ ".page 2" ]) ".page must be 0 or 1, not 2";
  expect_error "two .page" (prog [ ".page 0"; ".page 1" ]) ".page was already specified";
  expect_error "page after instruction" (prog [ "nop"; ".page 1" ]) "must precede any program instructions";
  expect_error "page outside a program" ".page 1\n" "invalid outside of a program"
;;

(* ---------- 4. .lcu: the five rows of docs/lcu.md 5 ---------- *)

type row =
  { name : string
  ; w : int
  ; poly : int (** catalogue polynomial, without the implicit top bit *)
  ; refin : bool
  ; init_ones : bool
  ; xorout : int
  ; check : int (** reveng check value of "123456789" *)
  ; table_poly : int (** POLY column of lcu.md 5, hardware form *)
  }

let rows =
  [ { name = "CRC-5/USB"; w = 5; poly = 0x05; refin = true; init_ones = true; xorout = 0x1F
    ; check = 0x19; table_poly = 0x14 }
  ; { name = "CRC-16/USB"; w = 16; poly = 0x8005; refin = true; init_ones = true
    ; xorout = 0xFFFF; check = 0xB4C8; table_poly = 0xA001 }
  ; { name = "CRC-32/ISO-HDLC"; w = 32; poly = 0x04C1_1DB7; refin = true; init_ones = true
    ; xorout = 0xFFFF_FFFF; check = 0xCBF4_3926; table_poly = 0xEDB8_8320 }
  ; { name = "CRC-15/CAN"; w = 15; poly = 0x4599; refin = false; init_ones = false; xorout = 0
    ; check = 0x059E; table_poly = 0x4599 lsl 17 }
  ; { name = "CRC-7/MMC"; w = 7; poly = 0x09; refin = false; init_ones = false; xorout = 0
    ; check = 0x75; table_poly = 0x09 lsl 25 }
  ]
;;

let msg = "123456789"

(* The textbook (reveng) model: the catalogue parameters, bit by bit, no hardware form. *)
let reveng r =
  let mask = (1 lsl r.w) - 1 in
  let init = if r.init_ones then mask else 0 in
  let crc = ref init in
  String.iter msg ~f:(fun ch ->
    let byte = Char.to_int ch in
    for k = 0 to 7 do
      let bit = if r.refin then (byte lsr k) land 1 else (byte lsr (7 - k)) land 1 in
      let top = (!crc lsr (r.w - 1)) land 1 in
      crc := (!crc lsl 1) land mask;
      if top lxor bit = 1 then crc := !crc lxor r.poly
    done);
  (* refout = refin for every row here, so the reflected output is taken by the model *)
  let out =
    if r.refin
    then (
      let x = ref 0 in
      for i = 0 to r.w - 1 do
        if (!crc lsr i) land 1 = 1 then x := !x lor (1 lsl (r.w - 1 - i))
      done;
      !x)
    else !crc
  in
  out lxor r.xorout
;;

(* The hardware LFSR of lcu.md 5 on the bits of "123456789", with the table's POLY, then the
   program's final XOR (a mov ~crc). This is what the RTL computes. *)
let hardware r ~poly =
  let w = r.w in
  let window = if r.refin then (1 lsl w) - 1 else ((1 lsl w) - 1) lsl (32 - w) in
  let init = if r.init_ones then window else 0 in
  let crc = ref init in
  String.iter msg ~f:(fun ch ->
    let byte = Char.to_int ch in
    for k = 0 to 7 do
      let d = if r.refin then (byte lsr k) land 1 else (byte lsr (7 - k)) land 1 in
      if r.refin
      then (
        let fb = d lxor (!crc land 1) in
        crc := (!crc lsr 1) lxor (if fb = 1 then poly else 0);
        crc := !crc land window)
      else (
        let fb = d lxor ((!crc lsr 31) land 1) in
        crc := ((!crc lsl 1) land 0xFFFF_FFFF) lxor (if fb = 1 then poly else 0);
        crc := !crc land window)
    done);
  let value = if r.refin then !crc else !crc lsr (32 - w) in
  value lxor r.xorout
;;

let lcu_line r =
  let base =
    sprintf "clock=60M bitrate=1500k crc_poly=0x%X crc_width=%d crc_refin=%d crc_refout=%d"
      r.poly
      r.w
      (if r.refin then 1 else 0)
      (if r.refin then 1 else 0)
  in
  if r.init_ones then base ^ " crc_init=ones" else base ^ " crc_init=0"
;;

let () =
  List.iter rows ~f:(fun r ->
    check (r.name ^ ": reveng model gives its check value") (reveng r = r.check);
    check
      (sprintf "%s: hardware LFSR with the table POLY gives 0x%X" r.name r.check)
      (hardware r ~poly:r.table_poly = r.check);
    let p = one (".program t\n.lcu " ^ lcu_line r ^ "\nnop\n") in
    match p.lcu with
    | None -> fail "%s: no LCU registers" r.name
    | Some regs ->
      check
        (sprintf "%s: LCU_POLY is 0x%X, got 0x%X" r.name r.table_poly regs.poly)
        (regs.poly = r.table_poly);
      let width_field = (regs.cfg lsr 13) land 0x1F in
      let refl = (regs.cfg lsr 18) land 1 in
      let init_bit = (regs.cfg lsr 19) land 1 in
      check (r.name ^ ": CRC_WIDTH-1") (width_field = r.w - 1);
      check (r.name ^ ": CRC_REFLECT") (refl = if r.refin then 1 else 0);
      check (r.name ^ ": CRC_INIT_ONES") (init_bit = if r.init_ones then 1 else 0))
;;

(* The table's check values are reproduced by the hardware form, for the POLY the assembler
   wrote (not only the table's): this is the POLY that goes into LCU_POLY. *)
let () =
  List.iter rows ~f:(fun r ->
    let p = one (".program t\n.lcu " ^ lcu_line r ^ "\nnop\n") in
    match p.lcu with
    | Some regs -> check (r.name ^ ": LFSR over assembler POLY") (hardware r ~poly:regs.poly = r.check)
    | None -> fail "%s: no LCU registers" r.name)
;;

(* A worked configuration: USB low speed TX, NRZI, stuffing after 6 ones, RX on pin 2. *)
let () =
  let p =
    one
      ".program usb\n\
       .lcu tx=nrzi nrzi_ones=0 stuff_n=6 stuff_same=0 crc_poly=0x8005 crc_width=16 \
       crc_refin=1 crc_refout=1 crc_init=ones clock=60M bitrate=1500k rx_pin=2 ; USB\n\
       nop\n"
  in
  match p.lcu with
  | None -> fail "usb: no LCU"
  | Some r ->
    (* TX=1 at bit 0, STUFF_N=6 at [7:5], CRC_WIDTH-1=15 at [17:13], REFLECT bit 18, INIT
       ones bit 19 *)
    check "usb LCU_CFG" (r.cfg = 1 + (6 lsl 5) + (15 lsl 13) + (1 lsl 18) + (1 lsl 19));
    check "usb LCU_CFG value" (r.cfg = 909505);
    check "usb LCU_POLY" (r.poly = 0xA001);
    (* PERIOD 40.0 = 640 in 16.4, RX_PIN 2 in [4:0] *)
    check "usb LCU_RXCFG" (r.rxcfg = (640 lsl 8) lor 2);
    check "usb JSON" (String.is_substring (Pio_out.to_json [ p ] []) ~substring:"\"LCU_CFG\": 909505, \"LCU_POLY\": 40961, \"LCU_RXCFG\": 163842")
;;

(* Fields of LCU_CFG, one by one, and the remaining keys. *)
let () =
  let cfg text =
    match (one (".program t\n.lcu " ^ text ^ "\nnop\n")).lcu with
    | Some r -> r.cfg
    | None -> failwith "no lcu"
  in
  let base = "clock=60M bitrate=10M" in
  check "tx=nrz is 0" (cfg ("tx=nrz " ^ base) = 0);
  check "tx=nrzi is 1" (cfg ("tx=nrzi " ^ base) = 1);
  check "rx=manchester is bits 9:10 value 2" (cfg ("rx=manchester " ^ base) = 2 lsl 9);
  check "manch alias" (cfg ("rx=manch " ^ base) = 2 lsl 9);
  check "nrzi_ones bit 2" (cfg ("nrzi_ones=1 " ^ base) = 4);
  check "manch_inv bit 3" (cfg ("manch_inv=1 " ^ base) = 8);
  check "tx_diff bit 4" (cfg ("tx_diff=1 " ^ base) = 16);
  check "stuff_n 7 at [7:5]" (cfg ("stuff_n=7 " ^ base) = 7 lsl 5);
  check "stuff_same bit 8" (cfg ("stuff_same=1 " ^ base) = 256);
  check "se0 bit 11" (cfg ("se0=1 " ^ base) = 2048);
  check "crc_dir=rx bit 12" (cfg ("crc_dir=rx crc_poly=1 crc_width=1 " ^ base) land 4096 = 4096);
  check "crc_dir=tx bit 12 clear" (cfg ("crc_dir=tx crc_poly=1 crc_width=1 " ^ base) land 4096 = 0);
  check "rx_resync bit 20" (cfg ("rx_resync=1 " ^ base) = 1 lsl 20);
  check "idle_bits 7 at [23:21]" (cfg ("idle_bits=7 " ^ base) = 7 lsl 21);
  check "enable bits are never written" (cfg ("stuff_n=7 tx=manchester " ^ base) land (0xF lsl 24) = 0)
;;

(* PERIOD: clock / bit rate in 16.4, nearest with ties up. *)
let period text =
  match (one (".program t\n.lcu " ^ text ^ "\nnop\n")).lcu with
  | Some r -> r.rxcfg lsr 8, r.period_rounded
  | None -> failwith "no lcu"
;;

let () =
  let check_period name text want_raw want_rounded =
    let raw, rounded = period text in
    check (sprintf "%s: PERIOD raw %d, got %d" name want_raw raw) (raw = want_raw);
    check (sprintf "%s: rounded %b" name want_rounded) (Bool.equal rounded want_rounded)
  in
  check_period "USB low speed 1.5 Mbit/s at 60 MHz" "clock=60M bitrate=1500k" 640 false;
  check_period "10BASE-T 10 Mbit/s at 60 MHz" "clock=60M bitrate=10M" 96 false;
  check_period "2.0 cycles per bit (lower limit)" "clock=2 bitrate=1" 32 false;
  check_period "ties up: 16*81/32 = 40.5" "clock=81 bitrate=32" 41 true;
  check_period "10/3 = 3.333 cycles, 53.33 sixteenths" "clock=10 bitrate=3" 53 true;
  check_period "clock as a plain integer" "clock=60000000 bitrate=1500000" 640 false;
  check_period "k suffix" "clock=60M bitrate=1500k" 640 false;
  check_period "upper limit 65535.9375" "clock=1048575 bitrate=16" 1048575 false
;;

(* ---------- 5. .lcu errors ---------- *)

let lcu_ok = "clock=60M bitrate=1500k"

let () =
  let e name text sub = expect_error name (prog [ text ]) sub in
  e "unknown key" (".lcu foo=1 " ^ lcu_ok) "unknown key 'foo'";
  e "duplicate key" (".lcu tx=nrz tx=nrzi " ^ lcu_ok) "'tx' is given twice";
  e "no key=value" ".lcu" "expected key=value after .lcu";
  e "key without =" ".lcu tx nrz" "syntax error";
  e "missing clock" ".lcu bitrate=1500k" "clock is required";
  e "missing bitrate" ".lcu clock=60M" "bitrate is required";
  e "zero bitrate" ".lcu clock=60M bitrate=0" "'0' must be a positive number";
  e "bad line code" (".lcu tx=foo " ^ lcu_ok) "must be nrz, nrzi or manchester";
  e "rx_pin 32" (".lcu rx_pin=32 " ^ lcu_ok) "'32' must be a number from 0 to 31";
  e "stuff_n 8" (".lcu stuff_n=8 " ^ lcu_ok) "'8' must be a number from 0 to 7";
  e "idle_bits 8" (".lcu idle_bits=8 " ^ lcu_ok) "'8' must be a number from 0 to 7";
  e "bit flag 2" (".lcu nrzi_ones=2 " ^ lcu_ok) "'2' must be a number from 0 to 1";
  e "crc_width 33"
    (".lcu crc_poly=1 crc_width=33 " ^ lcu_ok)
    "'33' must be a number from 1 to 32";
  e "crc_width 0"
    (".lcu crc_poly=1 crc_width=0 " ^ lcu_ok)
    "'0' must be a number from 1 to 32";
  e "poly wider than width"
    (".lcu crc_poly=0x1FFFF crc_width=16 crc_init=0 " ^ lcu_ok)
    "does not fit in crc_width 16 bits";
  e "refin differs from refout"
    (".lcu crc_poly=0x8005 crc_width=16 crc_refin=1 crc_refout=0 crc_init=ones " ^ lcu_ok)
    "crc_refin=1 and crc_refout=0 differ";
  e "init neither 0 nor ones"
    (".lcu crc_poly=0x8005 crc_width=16 crc_init=0x1234 " ^ lcu_ok)
    "neither 0 nor all ones within crc_width 16 bits";
  e "init 0x1F on width 16"
    (".lcu crc_poly=0x8005 crc_width=16 crc_init=0x1F " ^ lcu_ok)
    "neither 0 nor all ones";
  e "crc key without crc_width"
    (".lcu crc_poly=0x8005 crc_init=0 " ^ lcu_ok)
    "need both crc_poly and crc_width";
  e "crc_refin alone"
    (".lcu crc_refin=1 " ^ lcu_ok)
    "need both crc_poly and crc_width";
  e "crc_dir bad"
    (".lcu crc_dir=both crc_poly=1 crc_width=1 " ^ lcu_ok)
    "must be tx or rx";
  e "period too slow (under 2.0 cycles)"
    ".lcu clock=1k bitrate=1M"
    "outside 2.0 to 65535.9375";
  e "period too fast (over 65535.9375 cycles)"
    ".lcu clock=60M bitrate=1"
    "outside 2.0 to 65535.9375";
  e "a value that is not a number" (".lcu stuff_n=six " ^ lcu_ok) "'six' must be a number";
  e "bad clock suffix" ".lcu clock=60G bitrate=1500k" "'60G' must be a positive number";
  expect_error "lcu outside a program" ".lcu clock=60M bitrate=1500k\n" "invalid outside of a program"
;;

(* .lcu lines accumulate, and a comment after them is ignored. *)
let () =
  let p = one (".program t\n.lcu tx=nrzi\n.lcu clock=60M ; comment\n.lcu bitrate=1500k // c\nnop\n") in
  check "two .lcu lines accumulate" (Option.is_some p.lcu);
  match p.lcu with
  | Some r -> check "accumulated lcu has PERIOD 40.0" (r.rxcfg lsr 8 = 640)
  | None -> ()
;;

(* IDLE_BITS against STUFF_N: the idle window is 2*(IDLE_BITS+1) bit times. *)
let () =
  let warns text =
    match (one (".program t\n.lcu " ^ text ^ "\nnop\n")).lcu with
    | Some r -> r.warnings
    | None -> failwith "no lcu"
  in
  let base = "clock=60M bitrate=1500k" in
  check "CAN idle_bits=1 with stuff_n=5 warns" (List.length (warns ("stuff_n=5 idle_bits=1 " ^ base)) = 1);
  check "CAN idle_bits=0 with stuff_n=5 warns" (List.length (warns ("stuff_n=5 idle_bits=0 " ^ base)) = 1);
  check "CAN idle_bits=2 (window 6) does not warn" (List.is_empty (warns ("stuff_n=5 idle_bits=2 " ^ base)));
  check "idle_bits=1 without stuffing does not warn" (List.is_empty (warns ("idle_bits=1 " ^ base)));
  check "USB idle_bits=2 (window 6, stuff_n 6) warns" (List.length (warns ("stuff_n=6 idle_bits=2 " ^ base)) = 1);
  check "USB idle_bits=3 (window 8) does not warn" (List.is_empty (warns ("stuff_n=6 idle_bits=3 " ^ base)))
;;

(* ---------- 6. A program with no extensions, and the word of the pioasm corpus ---------- *)

let () =
  let p = one ".program t\nset pins, 1\nout pins, 1\n" in
  check "no extension: no page" (Option.is_none p.page);
  check "no extension: no lcu" (Option.is_none p.lcu);
  let json = Pio_out.to_json [ p ] [] in
  check "no extension: no page or lcu keys"
    (not (String.is_substring json ~substring:"\"page\"") && not (String.is_substring json ~substring:"\"lcu\""))
;;

let () =
  if !failures > 0
  then (
    printf "ext: %d failure(s) in %d checks\n" !failures !checks;
    Stdlib.exit 1)
  else printf "ext: %d checks pass (encodings, .page, .lcu, errors, round trip)\n" !checks
;;
