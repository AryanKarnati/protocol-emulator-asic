(* The .lcu directive: protocol parameters in, the three LCU register values out.

   The register layouts are docs/lcu.md 2 (LCU_CFG, LCU_POLY, LCU_RXCFG) and DESIGN.md 10.1.
   The CRC hardware form of lcu.md 5 is computed here from the catalogue polynomial, width,
   refin/refout and init: a reflected CRC takes the reversed polynomial right-aligned, a
   normal one takes the polynomial left-aligned. PERIOD is clock / bit rate in 16.4 fixed
   point, rounded to the nearest 1/16 cycle with ties up.

   The directive's keys are listed in docs/isa.md. Everything the hardware cannot do is an
   error here, with the key named and the location of the key. *)

open Core
open Pio_lex

type regs =
  { cfg : int (** LCU_CFG, bits 23:0 (the enable bits are never written from here) *)
  ; poly : int (** LCU_POLY, the hardware form of lcu.md 5 *)
  ; rxcfg : int (** LCU_RXCFG: RX_PIN in 4:0, PERIOD in 27:8 *)
  ; period : int (** PERIOD in 16.4, the field value *)
  ; period_rounded : bool (** clock / bit rate is not exactly a multiple of 1/16 cycle *)
  ; warnings : string list (** things that assemble but are probably wrong *)
  }

let keys =
  [ "tx"; "rx"; "nrzi_ones"; "manch_inv"; "tx_diff"; "stuff_n"; "stuff_same"; "se0"
  ; "crc_dir"; "crc_poly"; "crc_width"; "crc_refin"; "crc_refout"; "crc_init"; "rx_pin"
  ; "clock"; "bitrate"; "rx_resync"; "idle_bits"
  ]
;;

let crc_keys = [ "crc_poly"; "crc_width"; "crc_refin"; "crc_refout"; "crc_init"; "crc_dir" ]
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

(* A bit rate or clock: a plain integer, or with a k (x1000) or M (x1000000) suffix. *)
let parse_hz s : int option =
  let n = String.length s in
  let scale, digits =
    if n > 1 && Char.equal s.[n - 1] 'k'
    then 1_000, String.sub s ~pos:0 ~len:(n - 1)
    else if n > 1 && Char.equal s.[n - 1] 'M'
    then 1_000_000, String.sub s ~pos:0 ~len:(n - 1)
    else 1, s
  in
  if String.is_empty digits || not (String.for_all digits ~f:Char.is_digit)
  then None
  else (
    match Int.of_string_opt digits with
    | Some v when v <= 1_000_000_000_000 -> Some (v * scale)
    | _ -> None)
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
  let rx_pin = num "rx_pin" ~lo:0 ~hi:31 ~default:0 in
  (* CRC. Any CRC key needs crc_poly and crc_width, so the hardware form is defined. *)
  let crc_given = List.filter crc_keys ~f:(fun k -> Option.is_some (find k)) in
  let crc_dir, width_field, poly_hw, refin, init_ones =
    match crc_given with
    | [] -> 0, 0, 0, 0, 0
    | k0 :: _ ->
      let loc0 = fst (Option.value_exn (find k0)) in
      if Option.is_none (find "crc_poly") || Option.is_none (find "crc_width")
      then
        err
          loc0
          (sprintf ".lcu %s: the CRC keys need both crc_poly and crc_width" k0);
      let w = num "crc_width" ~lo:1 ~hi:32 ~default:0 in
      let poly =
        let loc, v = Option.value_exn (find "crc_poly") in
        match parse_uint v with
        | Some p when p lsr w = 0 -> p
        | Some p ->
          err
            loc
            (sprintf
               ".lcu crc_poly: 0x%X does not fit in crc_width %d bits"
               p
               w)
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
        if refin = 1 then reverse_bits poly w else (poly lsl (32 - w)) land u32_max
      in
      crc_dir, w - 1, poly_hw, refin, init_ones
  in
  (* Timing. PERIOD = clock / bit rate, in 16.4, rounded to the nearest 1/16 with ties up. *)
  let hz key =
    match find key with
    | None ->
      err
        first_loc
        (sprintf ".lcu: %s is required, because PERIOD is the bit time in clock cycles" key)
    | Some (loc, v) ->
      (match parse_hz v with
       | Some n when n > 0 -> n
       | _ -> key_error key loc (sprintf "'%s' must be a positive number of Hz or bit/s" v))
  in
  let clock = hz "clock" in
  let bitrate = hz "bitrate" in
  let period = ((32 * clock) + bitrate) / (2 * bitrate) in
  let period_rounded = (16 * clock) mod bitrate <> 0 in
  if period < 32 || period > 0xF_FFFF
  then
    err
      first_loc
      (sprintf
         ".lcu: PERIOD is %.4f cycles per bit (clock %d Hz, bitrate %d bit/s), outside \
          2.0 to 65535.9375 (the 16.4 range of LCU_RXCFG)"
         (Float.of_int period /. 16.0)
         clock
         bitrate);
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
  (* IDLE is 16*I >= (IDLE_BITS+1)*2*PERIOD (lcu.md 4.7), so its window is 2*(IDLE_BITS+1)
     bit times. With stuffing on, a run of STUFF_N equal bits can be that long without an
     edge, so a window no longer than STUFF_N fires in the middle of a frame (CAN with
     STUFF_N 5 and IDLE_BITS 1: 5 equal bits and a stuff bit). docs/isa.md 6.3. *)
  let window = 2 * (idle_bits + 1) in
  let warnings =
    if stuff_n > 0 && window <= stuff_n
    then
      [ sprintf
          "IDLE_BITS=%d gives an idle window of %d bit times, not longer than STUFF_N=%d, \
           so IDLE can assert in the middle of a stuffed frame (docs/isa.md 6.3)"
          idle_bits
          window
          stuff_n
      ]
    else []
  in
  { cfg
  ; poly = poly_hw
  ; rxcfg = rx_pin lor (period lsl 8)
  ; period
  ; period_rounded
  ; warnings
  }
;;
