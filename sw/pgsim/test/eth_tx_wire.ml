(* The TD+ and TD- wire of programs/eth_udp_tx, cycle by cycle, from pgsim (docs/protocols.md 3).

   usage: eth_tx_wire.exe FRAMES
   FRAMES is a text file. Line 1 is the number of cycles to run. Each further line is one frame:
   the TX FIFO words in hex, the header first, then the stream (preamble, SFD, frame), packed 4
   bytes per word, first byte in [7:0], and one dummy word when the stream is a whole number of
   words (ethernet.tx_words adds it). The host's job is modelled: frame k+1 is sent (its LCU_CRC
   preset is written and its words are pushed) once the program has executed its done IRQ, which
   is the instruction after `irq set 0` (pc 30 in the current program). The IRQ is read here as
   the pc, since pgsim does not expose the IRQ flags; sw/host reads the real flag.

   Output (stdout): "P <cycle> <frame index>" when a frame's header is pushed, then
   "C <cycle> <tdp> <tdm>" for each cycle in which the pair changes, starting at cycle 0. The pair
   is read from pgsim's output pins 6 and 7 after the cycle's step.

   The CRC preset (the LCU_CRC value) is derived here from the first 8 bytes of each frame, the
   preamble and SFD, by running the reflected CRC-32 steps backwards from all ones. That is the
   same rule as ethernet.crc_preset in sw/host; the decoder in sw/host/test checks the FCS with
   zlib, so a wrong preset fails there. *)

let base = "../../../programs"
let poly = 0xEDB88320
let mask32 = 0xFFFFFFFF

let read_lines path =
  let ic = open_in path in
  let rec go acc =
    match input_line ic with
    | l -> go (l :: acc)
    | exception End_of_file ->
      close_in ic;
      List.rev acc
  in
  go []
;;

let parse_hex s = int_of_string ("0x" ^ String.trim s)

let words_of_line l =
  String.split_on_char ' ' l
  |> List.filter (fun s -> String.trim s <> "")
  |> List.map parse_hex
;;

(* The 64 preamble and SFD bits, LSB first in each byte, from the first two stream words. *)
let preamble_bits words =
  match words with
  | _hdr :: w0 :: w1 :: _ ->
    let bytes = [ w0 land 0xFF; (w0 lsr 8) land 0xFF; (w0 lsr 16) land 0xFF; (w0 lsr 24) land 0xFF
                ; w1 land 0xFF; (w1 lsr 8) land 0xFF; (w1 lsr 16) land 0xFF; (w1 lsr 24) land 0xFF ] in
    List.concat_map (fun b -> List.init 8 (fun i -> (b lsr i) land 1)) bytes
  | _ -> failwith "a frame needs a header and two preamble words"
;;

let inv_step crc d =
  let fb = (crc lsr 31) land 1 in
  let t = crc lxor (if fb = 1 then poly else 0) in
  (((t lsl 1) land mask32) lor (fb lxor d)) land mask32
;;

let preset words =
  List.fold_left inv_step mask32 (List.rev (preamble_bits words))
;;

(* clkdiv 1.0, the shiftctrl of autopull at 32 bits with right shifts, and the pinctrl of OUT and
   SET on pins 6 and 7 (OUT_COUNT 1, SET_COUNT 2). *)
let clkdiv = 0x00010000
let shiftctrl = 0x000E0000
let pinctrl = 0x081000C6

(* The program's done IRQ: `irq set 0` is at address 29, so the host may act from pc 30. *)
let done_pc = 30

let read_lcu () =
  let j = Yojson.Safe.from_file (base ^ "/eth_udp_tx/eth_udp_tx.json") in
  let open Yojson.Safe.Util in
  let l = j |> member "programs" |> index 0 |> member "lcu" in
  to_int (member "LCU_CFG" l), to_int (member "LCU_POLY" l), to_int (member "LCU_RXCFG" l)
;;

let () =
  let frames_path = Sys.argv.(1) in
  let lines = read_lines frames_path in
  let cycles, frames =
    match lines with
    | n :: rest -> int_of_string (String.trim n), List.map words_of_line (List.filter (fun l -> String.trim l <> "") rest)
    | [] -> failwith "empty frames file"
  in
  let p = Pgsim.create ~lcu:true () in
  let prog = Pioasm_json.load (base ^ "/eth_udp_tx/eth_udp_tx.json") in
  List.iteri (fun i w -> Pgsim.write_imem p i w) prog.Pioasm_json.words;
  let base_cfg = Pioasm_json.apply_to_config prog Pgsim.Config.reset in
  (* pgsim's JSON loader does not apply movStatus, so STATUS_N = 1 (TX level below 1, the
     program's `.mov_status txfifo < 1`) is OR-ed into EXECCTRL here. *)
  let execctrl = Pgsim.Config.execctrl_register base_cfg lor 1 in
  Pgsim.set_config
    p
    0
    (Pgsim.Config.of_registers ~clkdiv ~execctrl ~shiftctrl ~pinctrl);
  let cfg, lcu_poly, rxcfg = read_lcu () in
  (* One LCU write per cycle, as the model requires. *)
  List.iter
    (fun (reg, data) ->
      ignore (Pgsim.step ~host:[ Pgsim.Host_op.Lcu_write { mask = 1; reg; data } ] p))
    [ 0, cfg; 1, lcu_poly; 2, rxcfg ];
  Pgsim.set_enabled p 0 true;
  let pend = ref [] in
  let next = ref frames in
  let idx = ref 0 in
  let ready = ref true in
  let prev = ref (-1) in
  let buf = Buffer.create 65536 in
  for c = 0 to cycles - 1 do
    let host = ref [] in
    if !pend = [] && !next <> [] && !ready
    then (
      match !next with
      | f :: rest ->
        next := rest;
        pend := f;
        host := [ Pgsim.Host_op.Lcu_write { mask = 1; reg = 3; data = preset f } ];
        Buffer.add_string buf (Printf.sprintf "P %d %d\n" c !idx);
        incr idx;
        ready := false
      | [] -> ());
    (match !pend with
     | w :: rest when (Pgsim.fstat p lsr 16) land 1 = 0 ->
       Pgsim.write_tx p 0 w;
       pend := rest
     | _ -> ());
    ignore (Pgsim.step ~host:!host p);
    let pins = Pgsim.pins_out p in
    let tdp = (pins lsr 6) land 1 and tdm = (pins lsr 7) land 1 in
    if (Pgsim.debug p 0).Pgsim.pc = done_pc then ready := true;
    let v = (tdp * 2) + tdm in
    if v <> !prev
    then (
      Buffer.add_string buf (Printf.sprintf "C %d %d %d\n" c tdp tdm);
      prev := v)
  done;
  print_string (Buffer.contents buf)
;;
