(* The .lcu directive: protocol parameters in, the three LCU register values out.

   The register layouts are docs/lcu.md 2 (LCU_CFG, LCU_POLY, LCU_RXCFG) and DESIGN.md 10.1.
   The CRC hardware form of lcu.md 5 is computed here from the catalogue polynomial, width,
   refin/refout and init: a reflected CRC takes the reversed polynomial right-aligned, a
   normal one takes it left-aligned. PERIOD is clock / bit rate in 16.4 fixed point, rounded
   to the nearest 1/16 cycle with ties up.

   The keys are documented in docs/isa.md 6. Everything the hardware cannot do is an error
   here, with the key named and the location of the key. Things that assemble but are almost
   certainly wrong are warnings (or notes, for IDLE, which cannot be relied on). *)

open Core
open Pio_lex

type regs =
  { cfg : int (** LCU_CFG, bits 23:0 (the enable bits are never written from here) *)
  ; poly : int (** LCU_POLY, the hardware form of lcu.md 5 *)
  ; rxcfg : int (** LCU_RXCFG: RX_PIN in 4:0, PERIOD in 27:8 *)
  ; period : int (** PERIOD in 16.4, the field value *)
  ; period_rounded : bool (** clock / bit rate is not exactly a multiple of 1/16 cycle *)
  ; warnings : string list (** assembles, but probably wrong *)
  ; notes : string list (** receive configurations where a feature cannot be relied on *)
  }

let keys =
  [ "tx"; "rx"; "nrzi_ones"; "manch_inv"; "tx_diff"; "stuff_n"; "stuff_same"; "se0"
  ; "crc_dir"; "crc_poly"; "crc_poly_hw"; "crc_width"; "crc_refin"; "crc_refout"; "crc_init"; "rx_pin"
  ; "clock"; "bitrate"; "rx_resync"; "idle_bits"
  ]
;;

let crc_keys =
  [ "crc_poly"; "crc_poly_hw"; "crc_width"; "crc_refin"; "crc_refout"; "crc_init"; "crc_dir" ]

let err loc msg = raise (Error (loc, msg))
let mask w = (1 lsl w) - 1
let u32_max = 0xFFFF_FFFF

(* Unsigned decimal, 0x hex or 0b binary, up to 32 bits. *)
let parse_uint s : int option =
  let lw = String.lowercase s in
  let all p str = (not (String.is_empty str)) && String.for_all str ~f:p in
  let is_hex c = Char.is_digit c || Char.between c ~low:'a' ~high:'f' in
  let v =
    if String.is_prefix lw ~prefix:"0x"
    then (
      let d = String.drop_prefix lw 2 in
      if all is_hex d then Int.of_string_opt ("0x" ^ d) else None)
    else if String.is_prefix lw ~prefix:"0b"
    then (
      let d = String.drop_prefix lw 2 in
      if all (fun c -> Char.equal c '0' || Char.equal c '1') d
      then Int.of_string_opt ("0b" ^ d)
      else None)
    else if all Char.is_digit lw
    then Int.of_string_opt lw
    else None
  in
  match v with
  | Some n when n >= 0 && n <= u32_max -> Some n
  | _ -> None
;;

(* Clock and bit rate. Units of 1e-6 Hz, so that a fraction stays exact:
   - decimal digits with an optional fraction of 1 to 6 digits ("60", "1.5", "60.000001"),
     with an optional suffix k (x 1e3) or M (x 1e6): "1500k", "1.5M";
   - or a 0x hexadecimal integer, without a suffix.
   Up to 1e9 Hz. Returns None for anything else. docs/isa.md 6 states the same. *)
let micro_max = 1_000_000_000_000_000 (* 1e9 Hz in micro-Hz *)

let parse_hz s : int option =
  let lw = String.lowercase s in
  if String.is_prefix lw ~prefix:"0x"
  then (
    let d = String.drop_prefix lw 2 in
    let is_hex c = Char.is_digit c || Char.between c ~low:'a' ~high:'f' in
    if (not (String.is_empty d)) && String.for_all d ~f:is_hex
    then (
      match Int.of_string_opt ("0x" ^ d) with
      | Some n when n >= 1 && n <= 1_000_000_000 -> Some (n * 1_000_000)
      | _ -> None)
    else None)
  else (
    let n = String.length s in
    let mult, body =
      if n > 1 && Char.equal s.[n - 1] 'k'
      then 1_000, String.sub s ~pos:0 ~len:(n - 1)
      else if n > 1 && Char.equal s.[n - 1] 'M'
      then 1_000_000, String.sub s ~pos:0 ~len:(n - 1)
      else 1, s
    in
    let int_part, frac =
      match String.lsplit2 body ~on:'.' with
      | Some (i, f) -> i, Some f
      | None -> body, None
    in
    let digits str = (not (String.is_empty str)) && String.for_all str ~f:Char.is_digit in
    if not (digits int_part)
    then None
    else (
      let frac_ok =
        match frac with
        | None -> true
        | Some f -> digits f && String.length f <= 6
      in
      match Int.of_string_opt int_part with
      | Some i when frac_ok && i <= 1_000_000_000 ->
        let frac_u =
          match frac with
          | None -> 0
          | Some f -> Int.of_string (f ^ String.make (6 - String.length f) '0')
        in
        let micro = ((i * 1_000_000) + frac_u) * mult in
        if micro >= 1 && micro <= micro_max then Some micro else None
      | _ -> None))
;;

(* Reverse the low [w] bits of [x]. *)
let reverse_bits x w =
  let r = ref 0 in
  for i = 0 to w - 1 do
    if (x lsr i) land 1 = 1 then r := !r lor (1 lsl (w - 1 - i))
  done;
  !r
;;

let line_code_names = "nrz, nrzi or manchester"

let compile (kvs : (loc * string * string) list) : regs =
  let first_loc =
    match kvs with
    | (l, _, _) :: _ -> l
    | [] -> failwith "Pio_lcu.compile: no keys"
  in
  let tbl : (loc * string) String.Table.t = String.Table.create () in
  List.iter kvs ~f:(fun (loc, k, v) ->
    let key = String.lowercase k in
    if not (List.mem keys key ~equal:String.equal)
    then
      err
        loc
        (sprintf ".lcu: unknown key '%s' (keys: %s)" k (String.concat ~sep:", " keys));
    match Hashtbl.find tbl key with
    | Some (oloc, _) ->
      err loc (sprintf ".lcu: key '%s' is given twice (first at %s)" key (loc_to_string oloc))
    | None -> Hashtbl.set tbl ~key ~data:(loc, v));
  let find key = Hashtbl.find tbl key in
  let given key = Option.is_some (find key) in
  let key_error key loc what = err loc (sprintf ".lcu %s: %s" key what) in
  (* A number from lo to hi, or the default when the key is absent. *)
  let num key ~lo ~hi ~default =
    match find key with
    | None -> default
    | Some (loc, v) ->
      (match parse_uint v with
       | Some n when n >= lo && n <= hi -> n
       | _ -> key_error key loc (sprintf "'%s' must be a number from %d to %d" v lo hi))
  in
  let bit key = num key ~lo:0 ~hi:1 ~default:0 in
  let enum key =
    match find key with
    | None -> 0
    | Some (loc, v) ->
      (match String.lowercase v with
       | "nrz" -> 0
       | "nrzi" -> 1
       | "manchester" | "manch" -> 2
       | _ -> key_error key loc (sprintf "'%s' must be %s" v line_code_names))
  in
  let tx = enum "tx" in
  let rx = enum "rx" in
  let nrzi_ones = bit "nrzi_ones" in
  let manch_inv = bit "manch_inv" in
  let tx_diff = bit "tx_diff" in
  let stuff_n = num "stuff_n" ~lo:0 ~hi:7 ~default:0 in
  let stuff_same = bit "stuff_same" in
  let se0 = bit "se0" in
  let rx_resync = bit "rx_resync" in
  let idle_bits = num "idle_bits" ~lo:0 ~hi:7 ~default:0 in
  (* RX_PIN 24 to 31 are virtual pins that read 0: the receiver cannot read them (lcu.md 4.6). *)
  let rx_pin =
    match find "rx_pin" with
    | None -> 0
    | Some (loc, v) ->
      (match parse_uint v with
       | Some n when n >= 0 && n <= 23 -> n
       | Some n when n >= 24 && n <= 31 ->
         key_error
           "rx_pin"
           loc
           (sprintf "%d is a virtual pin, which reads 0 (docs/lcu.md 4.6), so it cannot be the receive pin" n)
       | _ -> key_error "rx_pin" loc (sprintf "'%s' must be a number from 0 to 31" v))
  in
  (* CRC. Any CRC key needs crc_poly and crc_width, so the hardware form is defined. *)
  let crc_given = List.filter crc_keys ~f:given in
  let crc_dir, width_field, poly_hw, refin, init_ones =
    match crc_given with
    | [] -> 0, 0, 0, 0, 0
    | k0 :: _ ->
      let loc0 = fst (Option.value_exn (find k0)) in
      if given "crc_poly" && given "crc_poly_hw"
      then
        err
          (fst (Option.value_exn (find "crc_poly_hw")))
          (sprintf ".lcu: give crc_poly or crc_poly_hw, not both");
      if (not (given "crc_poly")) && (not (given "crc_poly_hw")) || Option.is_none (find "crc_width")
      then
        err
          loc0
          (sprintf ".lcu %s: the CRC keys need crc_poly (or crc_poly_hw) and crc_width" k0);
      let w = num "crc_width" ~lo:1 ~hi:32 ~default:0 in
      (* crc_poly is the normal polynomial; crc_poly_hw is the exact LCU_POLY field value
         (lcu.md 5), which the caller has already reflected or aligned. *)
      let poly_hw_given =
        match find "crc_poly_hw" with
        | None -> None
        | Some (loc, v) ->
          (match parse_uint v with
           | Some p when p lsr 32 = 0 -> Some (loc, p)
           | Some _ -> err loc (sprintf ".lcu crc_poly_hw: '%s' does not fit in 32 bits" v)
           | None -> key_error "crc_poly_hw" loc (sprintf "'%s' is not a number" v))
      in
      let poly () =
        let loc, v = Option.value_exn (find "crc_poly") in
        match parse_uint v with
        | Some p when p lsr w = 0 -> p
        | Some p ->
          err loc (sprintf ".lcu crc_poly: 0x%X does not fit in crc_width %d bits" p w)
        | None -> key_error "crc_poly" loc (sprintf "'%s' is not a number" v)
      in
      let refin = bit "crc_refin" in
      let refout = bit "crc_refout" in
      if refin <> refout
      then (
        let loc = match find "crc_refout" with Some (l, _) -> l | None -> loc0 in
        err
          loc
          (sprintf
             ".lcu crc_refin=%d and crc_refout=%d differ: the LCU has one reflect bit \
              (docs/lcu.md 5), so refin must equal refout"
             refin
             refout));
      let init_ones =
        match find "crc_init" with
        | None -> 0
        | Some (loc, v) ->
          if String.equal (String.lowercase v) "ones"
          then 1
          else (
            match parse_uint v with
            | Some 0 -> 0
            | Some n when n = mask w -> 1
            | _ ->
              key_error
                "crc_init"
                loc
                (sprintf
                   "'%s' is neither 0 nor all ones within crc_width %d bits (docs/lcu.md 5)"
                   v
                   w))
      in
      let crc_dir =
        match find "crc_dir" with
        | None -> 0
        | Some (loc, v) ->
          (match String.lowercase v with
           | "tx" -> 0
           | "rx" -> 1
           | _ -> key_error "crc_dir" loc (sprintf "'%s' must be tx or rx" v))
      in
      (* The reflected form takes the reversed polynomial right-aligned, and the normal
         form takes it left-aligned (lcu.md 5). *)
      let poly_hw =
        match poly_hw_given with
        | Some (loc, p) ->
          (* Given as the register value: it must sit where the reflect bit puts it. *)
          let fits =
            if refin = 1 then p lsr w = 0 else p land ((1 lsl (32 - w)) - 1) = 0
          in
          if fits
          then p
          else
            err
              loc
              (sprintf
                 ".lcu crc_poly_hw: 0x%X does not fit crc_width %d with crc_refin=%d (%s)"
                 p
                 w
                 refin
                 (if refin = 1
                  then "reflected: right-aligned in the low crc_width bits"
                  else "normal: left-aligned in the top crc_width bits"))
        | None ->
          let poly = poly () in
          if refin = 1 then reverse_bits poly w else (poly lsl (32 - w)) land u32_max
      in
      crc_dir, w - 1, poly_hw, refin, init_ones
  in
  (* Timing. PERIOD = clock / bit rate, in 16.4, rounded to the nearest 1/16 with ties up.
     Both are in micro-Hz, which cancels in the ratio. *)
  let hz key =
    match find key with
    | None ->
      err
        first_loc
        (sprintf ".lcu: %s is required, because PERIOD is the bit time in clock cycles" key)
    | Some (loc, v) ->
      (match parse_hz v with
       | Some n -> n
       | None ->
         key_error
           key
           loc
           (sprintf
              "'%s' must be a positive number of Hz or bit/s: decimal with an optional \
               fraction of up to 6 digits and an optional k or M suffix, or 0x hex; at most 1e9"
              v))
  in
  let clock = hz "clock" in
  let bitrate = hz "bitrate" in
  let period = ((32 * clock) + bitrate) / (2 * bitrate) in
  let period_rounded = (16 * clock) mod bitrate <> 0 in
  if period < 32 || period > 0xFFFF
  then
    err
      first_loc
      (sprintf
         ".lcu: PERIOD is %.4f cycles per bit (clock %g Hz, bitrate %g bit/s), outside \
          2.0 to 4095.9375 (the 12.4 PERIOD field of LCU_RXCFG, lcu.md section 9 cut 1)"
         (Float.of_int period /. 16.0)
         (Float.of_int clock /. 1e6)
         (Float.of_int bitrate /. 1e6));
  let cfg =
    tx
    lor (nrzi_ones lsl 2)
    lor (manch_inv lsl 3)
    lor (tx_diff lsl 4)
    lor (stuff_n lsl 5)
    lor (stuff_same lsl 8)
    lor (rx lsl 9)
    lor (se0 lsl 11)
    lor (crc_dir lsl 12)
    lor (width_field lsl 13)
    lor (refin lsl 18)
    lor (init_ones lsl 19)
    lor (rx_resync lsl 20)
    lor (idle_bits lsl 21)
  in
  (* Warnings and notes (docs/isa.md 6.3, 6.4). *)
  let line_name = function
    | 0 -> "nrz"
    | 1 -> "nrzi"
    | _ -> "manchester"
  in
  (* IDLE. It asserts after W = 2*(IDLE_BITS+1) DPLL wraps (bit periods) with no edge (lcu.md
     4.7). The gap is the longest legal run of bit times without an edge in the received
     line code: None when unbounded. A window that is no longer than the gap plus a margin can
     assert in the middle of a frame. The margin is 0 with RX_RESYNC (the count is then exact)
     and 1 without (the phase runs free, so IDLE can come up to one bit early). Only receive
     configurations are checked. *)
  let crc_rx =
    match find "crc_dir" with
    | Some (_, v) -> String.equal (String.lowercase v) "rx"
    | None -> false
  in
  let receives =
    given "idle_bits" || given "rx" || given "se0" || given "rx_resync" || crc_rx
  in
  let gap =
    (* Manchester has an edge in every bit, stuffed or not. *)
    if rx = 2
    then Some 1
    else if stuff_n = 0
    then None
    else if rx = 1
    then
      if stuff_same = 1 || nrzi_ones = 0 then Some (stuff_n + 1) else None
    else if stuff_same = 1
    then Some stuff_n
    else None
  in
  let margin = if rx_resync = 1 then 0 else 1 in
  let window = 2 * (idle_bits + 1) in
  let idle_warnings, idle_notes =
    if not receives
    then [], []
    else (
      match gap with
      | None ->
        ( []
        , [ sprintf
              "IDLE cannot be relied on: rx=%s with stuff_n=%d has no bound on the run \
               without an edge (docs/isa.md 6.3)"
              (line_name rx)
              stuff_n
          ] )
      | Some g when window <= g + margin ->
        ( [ sprintf
              "IDLE_BITS=%d gives an idle window of %d bit times, not longer than the \
               longest run without an edge (%d bit times for rx=%s, stuff_n=%d, stuff_same=%d%s) \
               plus the margin of %d, so IDLE can assert in the middle of a frame (docs/isa.md 6.3)"
              idle_bits
              window
              g
              (line_name rx)
              stuff_n
              stuff_same
              (if rx = 1 then sprintf ", nrzi_ones=%d" nrzi_ones else "")
              margin
          ]
        , [] )
      | Some _ -> [], [])
  in
  let other_warnings =
    List.concat
      [ (if se0 = 1 && rx_pin = 23
         then
           [ "rx_pin 23 with se0=1: the SE0 partner is pin 24, a virtual pin that reads 0, \
              so SE0 never asserts (docs/isa.md 6.4)"
           ]
         else [])
      ; (if given "stuff_same" && stuff_n = 0
         then [ "stuff_same has no effect when stuff_n is 0" ]
         else [])
      ; (if given "nrzi_ones" && tx <> 1 && rx <> 1
         then [ "nrzi_ones has no effect: neither tx nor rx is nrzi" ]
         else [])
      ; (match find "crc_poly" with
         | Some (_, v) when Option.equal Int.equal (parse_uint v) (Some 0) ->
           [ "crc_poly 0: the CRC has no feedback taps and is a plain shift register" ]
         | _ -> [])
      ; (match find "crc_poly_hw" with
         | Some (_, v) when Option.equal Int.equal (parse_uint v) (Some 0) ->
           [ "crc_poly_hw 0: the CRC has no feedback taps and is a plain shift register" ]
         | _ -> [])
      ]
  in
  { cfg
  ; poly = poly_hw
  ; rxcfg = rx_pin lor (period lsl 8)
  ; period
  ; period_rounded
  ; warnings = idle_warnings @ other_warnings
  ; notes = idle_notes
  }
;;
