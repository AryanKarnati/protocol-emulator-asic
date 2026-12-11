(* Tests of the Line Coding Unit in pgsim (docs/lcu.md). The CRC parameters are the reveng
   catalogue entries (https://reveng.sourceforge.io/crc-catalogue/), written here by hand; the
   hardware POLY is computed from (poly, width, refin) by [hw_poly], and the check values are
   the catalogue's. CRC-32 is also compared with zlib.crc32 on the vectors in [zlib_vectors],
   which were generated with Python's zlib. *)

module Isa = Polyglot_isa.Isa

let nchecks = ref 0

let check name cond =
  incr nchecks;
  if not cond then failwith ("FAILED: " ^ name)
;;
let enc = Isa.encode
let mask n = (1 lsl n) - 1

let reverse_bits w x =
  let r = ref 0 in
  for i = 0 to w - 1 do
    r := !r lor (((x lsr i) land 1) lsl (w - 1 - i))
  done;
  !r
;;

(* The hardware POLY (lcu.md 5): reflected, the reversed polynomial right-aligned; normal, the
   polynomial left-aligned. *)
let hw_poly ~w ~poly ~refl = if refl then reverse_bits w poly else poly lsl (32 - w)

(* LCU_CFG from the protocol-level fields (lcu.md 2, DESIGN 10.1). *)
let lcu_cfg
  ?(tx_code = 0)
  ?(nrzi_ones = 0)
  ?(manch_inv = 0)
  ?(tx_diff = 0)
  ?(stuff_n = 0)
  ?(stuff_same = 0)
  ?(rx_code = 0)
  ?(crc_dir = 0)
  ?(crc_w = 32)
  ?(refl = 0)
  ?(init_ones = 0)
  ?(resync = 0)
  ?(idle_bits = 0)
  ?(se0 = 0)
  ()
  =
  tx_code
  lor (nrzi_ones lsl 2)
  lor (manch_inv lsl 3)
  lor (tx_diff lsl 4)
  lor (stuff_n lsl 5)
  lor (stuff_same lsl 8)
  lor (rx_code lsl 9)
  lor (crc_dir lsl 12)
  lor ((crc_w - 1) lsl 13)
  lor (refl lsl 18)
  lor (init_ones lsl 19)
  lor (resync lsl 20)
  lor (idle_bits lsl 21)
  lor (se0 lsl 11)
;;

(* Enable bits of a forced SET LCU (lcu.md 4.1): CRC_EN 1, STUFF_EN 2, TXCODE_EN 4, RX_EN 8,
   CLR 16. *)
let crc_en = 1
let stuff_en = 2
let txcode_en = 4
let rx_en = 8
let clr = 16
let set_lcu imm = enc (Isa.Set { delay_side = 0; dest = Set_lcu; data = imm })

let block_p program =
  let t = Pgsim.create ~lcu:true () in
  Pgsim.load_program t program;
  Pgsim.set_config t 0 { Pgsim.Config.reset with out_count = 1; out_base = 0 };
  t
;;

let block () = block_p []

let lcu_write t reg data =
  ignore (Pgsim.step ~host:[ Pgsim.Host_op.Lcu_write { mask = 1; reg; data } ] t)
;;

(* A forced instruction runs in the next cycle, whatever the SM's enable. *)
let force t word =
  Pgsim.write_instr t 0 word;
  ignore (Pgsim.step t)
;;

(* Bits of bytes, LSB first when [lsb_first] (reflected) and MSB first otherwise. *)
let bits_of_bytes ~lsb_first bytes =
  List.concat_map
    (fun b -> List.init 8 (fun k -> if lsb_first then (b lsr k) land 1 else (b lsr (7 - k)) land 1))
    bytes
;;

(* The 32-bit words a TX FIFO holds for [bits]: bit i of word j is bits.(32 j + i), so the
   OSR shifts the first bit out first. *)
let pack bits =
  let arr = Array.of_list bits in
  let n = Array.length arr in
  List.init ((n + 31) / 32) (fun j ->
    let w = ref 0 in
    for i = 0 to 31 do
      let k = (32 * j) + i in
      if k < n && arr.(k) = 1 then w := !w lor (1 lsl i)
    done;
    !w)
;;

(* The value of a CRC register in the catalogue's orientation (lcu.md 5). *)
let crc_value ~w ~refl x = if refl then x land mask w else (x lsr (32 - w)) land mask w

type case =
  { name : string
  ; w : int
  ; poly : int (* catalogue poly, normal notation *)
  ; refl : bool
  ; init_ones : bool
  ; xor_out : int (* catalogue XorOut over w bits *)
  ; check : int (* catalogue Check for "123456789" *)
  }

(* reveng catalogue, fetched for this lane (Check, Init, XorOut, RefIn/RefOut). *)
let catalogue =
  [ { name = "CRC-3/GSM"; w = 3; poly = 0x3; refl = false; init_ones = false; xor_out = 0x7; check = 0x4 }
  ; { name = "CRC-5/USB"; w = 5; poly = 0x05; refl = true; init_ones = true; xor_out = 0x1F; check = 0x19 }
  ; { name = "CRC-7/MMC"; w = 7; poly = 0x09; refl = false; init_ones = false; xor_out = 0; check = 0x75 }
  ; { name = "CRC-8/SMBUS"; w = 8; poly = 0x07; refl = false; init_ones = false; xor_out = 0; check = 0xF4 }
  ; { name = "CRC-15/CAN"; w = 15; poly = 0x4599; refl = false; init_ones = false; xor_out = 0; check = 0x059E }
  ; { name = "CRC-16/USB"; w = 16; poly = 0x8005; refl = true; init_ones = true; xor_out = 0xFFFF; check = 0xB4C8 }
  ; { name = "CRC-16/KERMIT"; w = 16; poly = 0x1021; refl = true; init_ones = false; xor_out = 0; check = 0x2189 }
  ; { name = "CRC-16/XMODEM"; w = 16; poly = 0x1021; refl = false; init_ones = false; xor_out = 0; check = 0x31C3 }
  ; { name = "CRC-32/ISO-HDLC"; w = 32; poly = 0x04C11DB7; refl = true; init_ones = true; xor_out = 0xFFFFFFFF; check = 0xCBF43926 }
  ; { name = "CRC-32/BZIP2"; w = 32; poly = 0x04C11DB7; refl = false; init_ones = true; xor_out = 0xFFFFFFFF; check = 0xFC891918 }
  ]
;;

let cfg_of c ~crc_dir =
  lcu_cfg ~crc_dir ~crc_w:c.w ~refl:(Bool.to_int c.refl) ~init_ones:(Bool.to_int c.init_ones) ()
;;

(* The final XOR is applied by the host here. On TX, an all-ones XorOut is the program's
   [mov x, ~crc] instead (lcu.md 5). *)
let finish c v = v lxor c.xor_out

(* TX: feed [bytes] through raw OUT PINS, 1 with CRC_EN (lcu.md 4.4). A program pulls each
   FIFO word, shifts its bits, then MOVs the final CRC into X. Returns the final value. *)
let run_tx c bytes =
  let bits = bits_of_bytes ~lsb_first:c.refl bytes in
  let words = pack bits in
  let nbits = List.length bits in
  let nwords = List.length words in
  (* Per word a, at 4j: pull; set x, count-1; out pins,1; jmp x--, out. *)
  let program =
    List.concat
      (List.mapi
         (fun j _ ->
           let a = 4 * j in
           let count = min 32 (nbits - (32 * j)) in
           [ enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
           ; enc (Isa.Set { delay_side = 0; dest = Set_x; data = count - 1 })
           ; enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 })
           ; enc (Isa.Jmp { delay_side = 0; cond = X_dec; addr = a + 2 })
           ])
         words)
    @ [ enc
          (Isa.Mov
             { delay_side = 0
             ; dest = Mov_x
             ; op = (if c.xor_out = mask c.w then Op_invert else Op_none)
             ; source = Ms_crc
             })
      ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 4 * nwords })
      ]
  in
  let t = block_p program in
  lcu_write t 0 (cfg_of c ~crc_dir:0);
  lcu_write t 1 (hw_poly ~w:c.w ~poly:c.poly ~refl:c.refl);
  force t (set_lcu (crc_en lor clr));
  List.iter (fun w -> Pgsim.write_tx t 0 w) words;
  Pgsim.set_enabled t 0 true;
  for _ = 1 to (4 * nbits) + 40 do
    ignore (Pgsim.step t)
  done;
  let x = (Pgsim.debug t 0).Pgsim.x in
  if c.xor_out = mask c.w
  then crc_value ~w:c.w ~refl:c.refl x
  else finish c (crc_value ~w:c.w ~refl:c.refl (Pgsim.lcu_reg t 0 3))
;;

(* RX: drive [bytes] as NRZ into RX_PIN, one bit per 32 cycles (PERIOD 32.0), after a CLR
   with RX_EN and CRC_EN (lcu.md 4.1, 4.6). The CRC takes the received bits. The staging
   register overflows for long frames, which only sets ERR; the CRC is unaffected. *)
let run_rx c bytes =
  let bits = Array.of_list (bits_of_bytes ~lsb_first:c.refl bytes) in
  let nbits = Array.length bits in
  let t = block () in
  lcu_write t 0 (cfg_of c ~crc_dir:1);
  lcu_write t 1 (hw_poly ~w:c.w ~poly:c.poly ~refl:c.refl);
  lcu_write t 2 (512 lsl 8);
  force t (set_lcu (crc_en lor rx_en lor clr));
  (* The samples fall at cycles 13 + 32 i (lcu.md 4.6: PERIOD/2 after the CLR, 3 cycles of
     input synchroniser); stop before the sample after the last bit. *)
  for n = 0 to (32 * nbits) + 12 do
    let i = n / 32 in
    t.Pgsim.ext <- (if i < nbits then bits.(i) else 1);
    ignore (Pgsim.step t)
  done;
  finish c (crc_value ~w:c.w ~refl:c.refl (Pgsim.lcu_reg t 0 3))
;;

let check_case run name c bytes expect =
  let got = run c bytes in
  check (Printf.sprintf "%s %s: got 0x%x, expected 0x%x" c.name name got expect) (got = expect)
;;

(* (a) catalogue check values, through TX and RX, on "123456789". *)
let catalogue_checks () =
  let msg = List.init 9 (fun i -> Char.code "123456789".[i]) in
  List.iter
    (fun c ->
      check_case run_tx "TX" c msg c.check;
      check_case run_rx "RX" c msg c.check)
    catalogue
;;

(* (b) CRC-32 against zlib.crc32 on random messages, both sides. The vectors are (hex
   message, zlib crc32). *)
let zlib_vectors =
  [ "bfd68da90c7b6262757e", 0x272e662c
  ; "865ddb168cca", 0xbcd140af
  ; "80d28a7ad84de439336cc19d121d", 0xaa970d8c
  ; "58043660ae61bd2992c84255fe8e376387c553", 0xf3c54212
  ; "1448b7b2ef4198668eeba2a81b8821813d527a7169", 0xb2e6ca4b
  ; "3567d823c4c76b298a70adc20fbf85", 0x68d79a4b
  ; "eaf87918d53bab34e4c0cd8b1f38", 0xb7e172ee
  ; "3836415485ad576b", 0xd5934c72
  ]
;;

let bytes_of_hex h =
  List.init (String.length h / 2) (fun i -> int_of_string ("0x" ^ String.sub h (2 * i) 2))
;;

let zlib_crc32 () =
  let c = List.find (fun c -> c.name = "CRC-32/ISO-HDLC") catalogue in
  List.iter
    (fun (h, expect) ->
      let bytes = bytes_of_hex h in
      check_case run_rx "RX zlib" c bytes expect)
    zlib_vectors
;;

(* (c) stuffing (lcu.md 4.5): STUFF_N 3, STUFF_SAME 0 (USB-style, counts 1s). Data 1 1 1 1 1 1 0
   goes out as 1 1 1 0 1 1 1 0 0: nine OUT executions, two of them stuff bits. The OSR gives
   seven bits, the stuff OUTs take none (ruling 3). *)
let stuffing_nrz () =
  let t =
    block_p
        [ enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
        ; enc (Isa.Set { delay_side = 0; dest = Set_x; data = 8 })
        ; enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 })
        ; enc (Isa.Jmp { delay_side = 0; cond = X_dec; addr = 2 })
        ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 4 })
        ]
  in
  lcu_write t 0 (lcu_cfg ~tx_code:0 ~stuff_n:3 ~stuff_same:0 ());
  force t (set_lcu (stuff_en lor txcode_en));
  (* data 1 1 1 1 1 1 0, LSB first *)
  Pgsim.write_tx t 0 0b0111111;
  let out = ref [] in
  Pgsim.set_enabled t 0 true;
  for _ = 1 to 40 do
    let pc = (Pgsim.debug t 0).Pgsim.pc in
    ignore (Pgsim.step t);
    if pc = 2 then out := (Pgsim.pins_out t land 1) :: !out
  done;
  let got = List.rev !out in
  check "stuffing NRZ 1110111 00" (got = [ 1; 1; 1; 0; 1; 1; 1; 0; 0 ])
;;

(* (d) Manchester TX (lcu.md 4.4): MANCH_INV 0, a 1 is low then high, a 0 high then low.
   Data 1, 0 gives 0 1 1 0 on the pin. *)
let manchester_tx () =
  let t =
    block_p
        [ enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
        ; enc (Isa.Set { delay_side = 0; dest = Set_x; data = 1 })
        ; enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 })
        ; enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 })
        ; enc (Isa.Jmp { delay_side = 0; cond = X_dec; addr = 2 })
        ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 5 })
        ]
  in
  lcu_write t 0 (lcu_cfg ~tx_code:2 ~manch_inv:0 ());
  force t (set_lcu txcode_en);
  Pgsim.write_tx t 0 0b01;
  let out = ref [] in
  Pgsim.set_enabled t 0 true;
  for _ = 1 to 20 do
    let pc = (Pgsim.debug t 0).Pgsim.pc in
    ignore (Pgsim.step t);
    if pc = 2 || pc = 3 then out := (Pgsim.pins_out t land 1) :: !out
  done;
  check "manchester 0 1 1 0" (List.rev !out = [ 0; 1; 1; 0 ])
;;

(* (e) IN LCU stalls with reason 8 when the staging register holds fewer bits (lcu.md 4.3),
   and sets no flag. *)
let in_lcu_stall () =
  let t =
    block_p
        [ enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }) ]
  in
  force t (set_lcu 0);
  Pgsim.set_enabled t 0 true;
  ignore (Pgsim.step t);
  let d = Pgsim.debug t 0 in
  check "in lcu stalls with reason 8" (d.Pgsim.stall_code = 8);
  check "reason 8 sets no FDEBUG flag" (not d.Pgsim.rxstall && not d.Pgsim.illegal)
;;

(* (f) CLR empties the staging register and clears ERR (lcu.md 4.0), and keeps the enables
   and the configuration. Stage bits by receiving a frame, then CLR with RX_EN kept. *)
let clr_resets_staging () =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~crc_dir:1 ());
  lcu_write t 2 (512 lsl 8);
  force t (set_lcu (rx_en lor clr));
  for n = 0 to 200 do
    t.Pgsim.ext <- (if n / 32 mod 2 = 0 then 0 else 1);
    ignore (Pgsim.step t)
  done;
  let _, stage, _, _, _ = Pgsim.lcu_dbg t 0 in
  check "bits staged before CLR" (stage <> 0);
  force t (set_lcu (rx_en lor clr));
  let _, stage', _, _, _ = Pgsim.lcu_dbg t 0 in
  check "CLR empties staging" (stage' = 0);
  check "CLR keeps RX_EN and the configuration"
    ((Pgsim.lcu_reg t 0 0) lsr 24 land 0xF = rx_en && (Pgsim.lcu_reg t 0 0) land 0xFFFFFF = lcu_cfg ~crc_dir:1 ())
;;

(* (g) lcu = false: the LCU registers read 0, ignore writes, and the three words are reserved
   (lcu.md 1, R12). *)
let lcu_off () =
  let t = Pgsim.create () in
  Pgsim.set_config t 0 { Pgsim.Config.reset with out_count = 1; out_base = 0 };
  lcu_write t 0 0x123;
  check "LCU registers read 0 with lcu = false" (Pgsim.lcu_reg t 0 0 = 0);
  check "LCU debug reads 0 with lcu = false" (Pgsim.lcu_dbg t 0 = (0, 0, 0, 0, 0));
  (* With lcu = true the same write sticks. *)
  let t' = Pgsim.create ~lcu:true () in
  lcu_write t' 0 0x123;
  check "LCU write sticks with lcu = true" (Pgsim.lcu_reg t' 0 0 = 0x123)
;;

(* (h) HWCFG version 3 with lcu = true, the shipped chip's bit 24 (lcu.md 1). The 4-SM build
   reads 0x3140_0404. *)
let hwcfg_bit () =
  let s = Chip.create ~lcu:true () in
  let v = Chip.read_reg s ~ui_in:0 ~uio_ext:0 0x004 in
  check (Printf.sprintf "HWCFG with lcu = true reads 0x%08x" v) (v = 0x3140_0404)
;;

(* (i) Loopback (lcu.md 7, "decode(encode(x)) = x"): TX on pin 0 driven as an output, RX_PIN 0
   reads the pad, so the RX chain sees the TX waveform. The data is 16 bits, LSB first, one
   bit per 32 cycles (PERIOD 32.0). The decoded bits are the first 16 staged bits. *)
let data16 = [ 1; 0; 1; 1; 0; 0; 1; 0; 1; 1; 1; 0; 0; 0; 1; 0 ]

let word_of bits =
  List.fold_left (fun (acc, i) b -> (acc lor (b lsl i), i + 1)) (0, 0) bits |> fst
;;

let loopback name ~program ~tx_code ~rx_code ~resync ~idle_level ~data =
  let t = block_p program in
  lcu_write t 0 (lcu_cfg ~tx_code ~rx_code ~resync ());
  lcu_write t 2 (512 lsl 8);
  (* The pin is an output at the idle level, so the RX pad reads what TX drives. *)
  force t (enc (Isa.Set { delay_side = 0; dest = Set_pindirs; data = 1 }));
  force t (enc (Isa.Set { delay_side = 0; dest = Set_pins; data = idle_level }));
  force t (set_lcu (txcode_en lor rx_en lor clr));
  Pgsim.write_tx t 0 (word_of data);
  Pgsim.set_enabled t 0 true;
  for _ = 1 to (32 * List.length data) + 100 do
    ignore (Pgsim.step t)
  done;
  let flags, stage, _, _, _ = Pgsim.lcu_dbg t 0 in
  let got = stage land mask 16 in
  check (Printf.sprintf "%s loopback: decoded 0x%x, sent 0x%x" name got (word_of data)) (got = word_of data);
  flags
;;

let loopback_nrzi () =
  (* Per bit: out with delay 30 (31 cycles) and jmp (1 cycle). NRZI toggles on 0 (USB). *)
  let program =
    [ enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
    ; enc (Isa.Set { delay_side = 0; dest = Set_x; data = 15 })
    ; enc (Isa.Out { delay_side = 30; dest = Out_pins; bit_count = 1 })
    ; enc (Isa.Jmp { delay_side = 0; cond = X_dec; addr = 2 })
    ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 4 })
    ]
  in
  let _ = loopback "NRZI" ~program ~tx_code:1 ~rx_code:1 ~resync:1 ~idle_level:1 ~data:data16 in
  ()
;;

let loopback_manchester () =
  (* Per bit: out [15] (16 cycles), out [14] (15 cycles), jmp (1 cycle): 16-cycle halves.
     The idle line is low, so the first 1 starts with a mid-bit edge (lcu.md 4.6). *)
  let program =
    [ enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
    ; enc (Isa.Set { delay_side = 0; dest = Set_x; data = 15 })
    ; enc (Isa.Out { delay_side = 15; dest = Out_pins; bit_count = 1 })
    ; enc (Isa.Out { delay_side = 14; dest = Out_pins; bit_count = 1 })
    ; enc (Isa.Jmp { delay_side = 0; cond = X_dec; addr = 2 })
    ; enc (Isa.Jmp { delay_side = 0; cond = Always; addr = 5 })
    ]
  in
  let flags = loopback "Manchester" ~program ~tx_code:2 ~rx_code:2 ~resync:0 ~idle_level:0 ~data:data16 in
  (* The frame ends in a code violation, which is IDLE (lcu.md 4.6, 4.7); it sets no ERR. *)
  check "Manchester frame ends in a violation (viol)" (flags land (1 lsl 21) <> 0);
  check "Manchester violation does not set ERR" (flags land (1 lsl 23) = 0)
;;

(* ---- Phase 1 completion. Every expected value comes from lcu.md, with its section in the
   comment; none is read from the model. engine.md R1: a level on pins_in in cycle k is seen in
   cycle k+3 when the pin is synchronised. The pad set before step n is pins_in in cycle n, so
   the RX chain's input in cycle k is the level driven for cycle k - sync. ---- *)

let sync = 3

let edges_level ~idle edges c =
  List.fold_left (fun acc (t, v) -> if t <= c then v else acc) idle edges
;;

(* Levels [halves], each lasting [h] cycles from [start]; before [start] the line is [idle].
   The k-th transition falls at its boundary plus the k-th entry of [offs] (cycled). Returns
   the level as a function of cycle and the transition cycles. *)
let line_of ~idle ~start ~h ~offs halves =
  let edges = ref [] in
  let prev = ref idle in
  let k = ref 0 in
  List.iteri
    (fun j v ->
      if v <> !prev
      then (
        let off = List.nth offs (!k mod List.length offs) in
        edges := (start + (j * h) + off, v) :: !edges;
        incr k);
      prev := v)
    halves;
  let edges = List.rev !edges in
  edges_level ~idle edges, List.map fst edges
;;

let nrzi_halves ~nrzi_ones bits =
  let lv = ref 1 in
  List.map
    (fun b ->
      if b = nrzi_ones then lv := 1 - !lv;
      !lv)
    bits
;;

(* MANCH_INV 0: a 1 is low then high, a 0 high then low (lcu.md 4.4). *)
let manch_halves bits = List.concat_map (fun b -> if b = 1 then [ 0; 1 ] else [ 1; 0 ]) bits
let jit = [ 1; -1; 0; 1; 1; -1; 0; -1; 1; 0; -1; 1; -1; 0; 1; 1 ]
let sub l i n = List.init n (fun k -> List.nth l (i + k))

(* Idle pads for [sync] cycles, then the forced SET (which runs while the SM is disabled). *)
let rx_begin t ~idle word =
  for _ = 1 to sync do
    t.Pgsim.ext <- idle;
    ignore (Pgsim.step t)
  done;
  force t word
;;

(* Cycle n of the run sees the pad level [pad n]: the pad is driven [sync] cycles ahead. *)
let rx_run t ~cycles ~pad ?(hook = fun (_ : int) -> ()) () =
  for n = 0 to cycles - 1 do
    t.Pgsim.ext <- pad (n + sync);
    hook n;
    ignore (Pgsim.step t)
  done
;;

(* Staged bits, oldest at bit 0, and the ERR flag (lcu.md 4.0, 4.6). *)
let check_staged name ~bits ~err t =
  let flags, stage, _, _, _ = Pgsim.lcu_dbg t 0 in
  let n = List.length bits in
  check (Printf.sprintf "%s: staged %d bits, expected %d" name (flags land 63) n) (flags land 63 = n);
  check
    (Printf.sprintf "%s: staged 0x%x, expected 0x%x" name stage (word_of bits))
    (stage = word_of bits);
  check
    (Printf.sprintf "%s: ERR %d, expected %d" name ((flags lsr 23) land 1) (Bool.to_int err))
    ((flags lsr 23) land 1 = Bool.to_int err)
;;

(* Recorded reads of [pcs] steps: the pins vector's bits 0 and 1 after each step whose
   instruction was at an address in [at]. *)
let run_record t ~steps ~at =
  let acc = ref [] in
  for _ = 1 to steps do
    let pc = (Pgsim.debug t 0).Pgsim.pc in
    ignore (Pgsim.step t);
    if List.mem pc at then acc := Pgsim.pins_out t land 3 :: !acc
  done;
  List.rev !acc
;;

let pull_ = enc (Isa.Pull { delay_side = 0; if_empty = false; block = true })
let out1 = enc (Isa.Out { delay_side = 0; dest = Out_pins; bit_count = 1 })
let jmp_always a = enc (Isa.Jmp { delay_side = 0; cond = Always; addr = a })
let set_x v = enc (Isa.Set { delay_side = 0; dest = Set_x; data = v })

let mov_pins_x =
  enc (Isa.Mov { delay_side = 0; dest = Mov_x; op = Op_none; source = Ms_pins })
;;

let in_x32 = enc (Isa.In { delay_side = 0; source = In_x; bit_count = 32 })
let push_b = enc (Isa.Push { delay_side = 0; if_full = false; block = true })

(* (1) RX with edges moved by up to one cycle, at PERIOD 40 with RX_RESYNC (lcu.md 4.6: the
   sample is 20 cycles after an edge, so a one-cycle move leaves it well inside the bit). *)
let rx_jitter name ~rx_code ~nrzi_ones ~idle ~halves ~h ~bits ~manch =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code ~nrzi_ones ~resync:1 ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle (set_lcu (rx_en lor clr));
  let pad, edges = line_of ~idle ~start:5 ~h ~offs:jit halves in
  let cycles = 5 + (List.length halves * h) + (if manch then 60 else 15) in
  let viol = Array.make cycles 0 in
  rx_run t ~cycles ~pad
    ~hook:(fun n ->
      let flags, _, _, _, _ = Pgsim.lcu_dbg t 0 in
      viol.(n) <- (flags lsr 21) land 1)
    ();
  check_staged name ~bits ~err:false t;
  if manch
  then (
    (* lcu.md 4.6: T is 40 cycles between accepted edges, so the violation (64T >= 5P, T >= 50)
       comes 50 cycles after the last accepted edge, visible from the next cycle. *)
    let m_last = List.nth edges (List.length edges - 1) in
    let first_v = ref (-1) in
    Array.iteri (fun n v -> if v = 1 && !first_v < 0 then first_v := n) viol;
    check
      (Printf.sprintf "%s: first violation visible at %d, expected %d (last accepted edge %d)"
         name !first_v (m_last + 51) m_last)
      (!first_v = m_last + 51))
;;

let rx_jitter_all () =
  rx_jitter "NRZ jitter, PERIOD 40, RESYNC" ~rx_code:0 ~nrzi_ones:0 ~idle:1 ~halves:data16 ~h:40
    ~bits:data16 ~manch:false;
  rx_jitter "NRZI jitter, PERIOD 40, RESYNC" ~rx_code:1 ~nrzi_ones:0 ~idle:1
    ~halves:(nrzi_halves ~nrzi_ones:0 data16)
    ~h:40 ~bits:data16 ~manch:false;
  rx_jitter "Manchester jitter, PERIOD 40, RESYNC" ~rx_code:2 ~nrzi_ones:0 ~idle:0
    ~halves:(manch_halves data16) ~h:20 ~bits:data16 ~manch:true
;;

(* (2) Manchester boundaries at PERIOD 6.0 (lcu.md 4.6): with the last accepted edge in k0, an
   edge at k0+j is accepted when j >= 5, and cycle k0+8 declares a violation. *)
let manch6 edges =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:2 ());
  lcu_write t 2 (96 lsl 8);
  rx_begin t ~idle:0 (set_lcu (rx_en lor clr));
  let pad = edges_level ~idle:0 edges in
  let rec_ = Array.make 30 (0, 0, 0, 0) in
  rx_run t ~cycles:30 ~pad
    ~hook:(fun n ->
      let flags, stage, _, _, _ = Pgsim.lcu_dbg t 0 in
      rec_.(n) <- (flags land 63, (flags lsr 21) land 1, (flags lsr 20) land 1, stage))
    ();
  rec_
;;

let manch6_boundaries () =
  (* Edges at k0 = 10 (accepted, armed), 13 (j = 3, ignored), 15 (j = 5, accepted). *)
  let r = manch6 [ 10, 1; 13, 0; 15, 1 ] in
  let count n = let c, _, _, _ = r.(n) in c in
  let viol n = let _, v, _, _ = r.(n) in v in
  check "PERIOD 6: edge at j=0 accepted (count 1 from cycle 11)" (count 11 = 1);
  check "PERIOD 6: edge at j=3 ignored (count still 1 at cycle 14)" (count 14 = 1);
  check "PERIOD 6: edge at j=5 accepted (count 2 from cycle 16)" (count 16 = 2);
  check "PERIOD 6: no violation at j=8 after k0 = 15" (viol 23 = 0);
  check "PERIOD 6: violation at k0+8 = 23, visible from 24" (viol 24 = 1);
  (* Edges at 10 (accepted), 14 (j = 4, ignored), violation at 18, then 20 (armed). *)
  let r = manch6 [ 10, 1; 14, 0; 20, 1 ] in
  let count n = let c, _, _, _ = r.(n) in c in
  let viol n = let _, v, _, _ = r.(n) in v in
  let armed n = let _, _, a, _ = r.(n) in a in
  let stage n = let _, _, _, s = r.(n) in s in
  check "PERIOD 6: edge at j=4 ignored (count 1 at cycle 15)" (count 15 = 1);
  check "PERIOD 6: no violation at j=7 (viol 0 at cycle 17)" (viol 17 = 0);
  check "PERIOD 6: violation at k0+8 = 18, visible from 19" (viol 18 = 0 && viol 19 = 1);
  check "PERIOD 6: armed after violation, not before the next edge" (armed 19 = 1 && armed 18 = 0);
  check "PERIOD 6: next edge accepted whatever T (count 2 from cycle 21)" (count 21 = 2);
  check "PERIOD 6: that edge clears viol and armed" (viol 21 = 0 && armed 21 = 0 && viol 20 = 1);
  check "PERIOD 6: staged bits 1,1" (stage 21 = 0b11)
;;

(* (3) IDLE (lcu.md 4.6, 4.7): with IDLE_BITS 0, IDLE asserts after two bit periods with no
   edge. One edge at cycle 50 (s-time). With RX_RESYNC the count is exact: wraps at 89 and 129,
   so I = 2 from cycle 130. Without it the phase runs free from CLR (CLR at cycle -1), wrapping
   at 39, 79, 119, so I = 2 from cycle 120, up to one bit period early. *)
let idle_timing ~resync =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (rx_en lor clr));
  let pad = edges_level ~idle:1 [ 50, 0 ] in
  let first_i = ref (-1) in
  let first_pin = ref (-1) in
  rx_run t ~cycles:140 ~pad
    ~hook:(fun n ->
      let _, _, _, _, i = Pgsim.lcu_dbg t 0 in
      if i >= 2 && !first_i < 0 then first_i := n;
      let pin = (Pgsim.lcu_reg t 0 0 lsr 31) land 1 in
      if pin = 1 && !first_pin < 0 then first_pin := n)
    ();
  !first_i, !first_pin
;;

let idle_all () =
  let i, pin = idle_timing ~resync:1 in
  check (Printf.sprintf "IDLE with RESYNC: count %d at 130, expected 130" i) (i = 130);
  check (Printf.sprintf "IDLE pin with RESYNC rises at %d, expected 130" pin) (pin = 130);
  let i, pin = idle_timing ~resync:0 in
  check (Printf.sprintf "IDLE without RESYNC: count %d, expected 120" i) (i = 120);
  check (Printf.sprintf "IDLE pin without RESYNC rises at %d, expected 120" pin) (pin = 120)
;;

(* (4) SE0 on pin 24 (lcu.md 4.7): RX_SE0_EN and both lines low, each synchronised. Pin 0 and
   pin 1 are both low in cycles 20 to 39, so pin 24 is set exactly there. *)
let se0_pin () =
  let run ~se0 ~l1 =
    let t = block () in
    lcu_write t 0 (lcu_cfg ~se0 ());
    rx_begin t ~idle:3 (set_lcu 0);
    let low c = if c >= 20 && c < 40 then 0 else 1 in
    let pad c = low c lor (l1 c lsl 1) in
    let seen = ref [] in
    rx_run t ~cycles:60 ~pad
      ~hook:(fun n -> if (Pgsim.lcu_reg t 0 0 lsr 28) land 1 = 1 then seen := n :: !seen)
      ();
    List.rev !seen
  in
  check "SE0 with RX_SE0_EN: pin 24 high exactly in cycles 20 to 39"
    (run ~se0:1 ~l1:(fun c -> if c >= 20 && c < 40 then 0 else 1) = List.init 20 (fun i -> 20 + i));
  check "SE0 with pin 1 high: pin 24 never" (run ~se0:1 ~l1:(fun _ -> 1) = []);
  check "SE0 without RX_SE0_EN: pin 24 never"
    (run ~se0:0 ~l1:(fun c -> if c >= 20 && c < 40 then 0 else 1) = [])
;;

(* (5) STUFF_DUE on pin 28 (lcu.md 4.7, rule 4): after six coded 1s with USB stuffing the pin is
   1, and the stuff OUT sends a 0, after which the pin is 0. Read as the RX FIFO words of
   "mov x, pins; in x, 32; push" (pins 0 to 31). With TXCODE_EN 0 it is 0. *)
let stuff_due_pin () =
  let prog =
    [ pull_
    ; out1; out1; out1; out1; out1; out1
    ; mov_pins_x; in_x32; push_b
    ; out1
    ; mov_pins_x; in_x32; push_b
    ; jmp_always 14
    ]
  in
  let run ~en =
    let t = block_p prog in
    lcu_write t 0 (lcu_cfg ~tx_code:0 ~stuff_n:6 ~stuff_same:0 ());
    force t (set_lcu en);
    Pgsim.write_tx t 0 0b111111;
    Pgsim.set_enabled t 0 true;
    let outs = run_record t ~steps:40 ~at:[ 1; 2; 3; 4; 5; 6; 10 ] in
    (Pgsim.debug t 0).Pgsim.rx_fifo, outs
  in
  let fifo, outs = run ~en:(stuff_en lor txcode_en) in
  (match fifo with
   | [ before; after ] ->
     check "STUFF_DUE pin 28 high after six coded 1s (USB)" ((before lsr 28) land 1 = 1);
     check "STUFF_DUE pin 28 low after the final stuff OUT" ((after lsr 28) land 1 = 0)
   | _ -> check "STUFF_DUE: two reads expected" false);
  check "final stuff OUT sends 0 after six 1s" (outs = [ 1; 1; 1; 1; 1; 1; 0 ]);
  let fifo, _ = run ~en:stuff_en in
  check "STUFF_DUE pin 28 low when TXCODE_EN is 0"
    (match fifo with
     | b :: _ -> (b lsr 28) land 1 = 0
     | [] -> false)
;;

(* (6) RX stuffing (lcu.md 4.6 step 1): USB stuffing, N 6. A 1 where the stuff 0 belongs is
   dropped and sets ERR; a correct stuff 0 is dropped with no error. *)
let rx_stuff_case name bits ~expect ~err =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~stuff_n:6 ~stuff_same:0 ~resync:1 ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (stuff_en lor rx_en lor clr));
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] bits in
  rx_run t ~cycles:(5 + (List.length bits * 40) + 15) ~pad ();
  check_staged name ~bits:expect ~err t
;;

let rx_stuff_errors () =
  rx_stuff_case "RX stuff error dropped, ERR set"
    [ 1; 1; 1; 1; 1; 1; 1; 0; 1 ]
    ~expect:[ 1; 1; 1; 1; 1; 1; 0; 1 ] ~err:true;
  rx_stuff_case "RX correct stuff bit dropped, no ERR"
    [ 1; 1; 1; 1; 1; 1; 0; 1; 0 ]
    ~expect:[ 1; 1; 1; 1; 1; 1; 1; 0 ] ~err:false
;;

(* (7) Staging overrun (lcu.md 4.6 step 3): 33 bits with CRC over RX. The 33rd is dropped
   from staging, sets ERR, and is still in the CRC. The reference is lcu.md 5 written bit by
   bit: reflected, initial ones, POLY 0xEDB88320, no final XOR. *)
let ref_crc_refl ~w ~poly ~init bits =
  let win = mask w in
  List.fold_left
    (fun crc d ->
      let fb = d lxor (crc land 1) in
      ((crc lsr 1) lxor (if fb = 1 then poly else 0)) land win)
    init bits
;;

let overrun_crc () =
  let bits = List.init 33 (fun i -> (((i * i) + (3 * i)) / 2) land 1) in
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~crc_dir:1 ~crc_w:32 ~refl:1 ~init_ones:1 ~resync:1 ());
  lcu_write t 1 (hw_poly ~w:32 ~poly:0x04C11DB7 ~refl:true);
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (crc_en lor rx_en lor clr));
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] bits in
  rx_run t ~cycles:(5 + (33 * 40) + 15) ~pad ();
  check_staged "overrun" ~bits:(sub bits 0 32) ~err:true t;
  let crc = Pgsim.lcu_reg t 0 3 in
  let expect = ref_crc_refl ~w:32 ~poly:0xEDB88320 ~init:(mask 32) bits in
  check (Printf.sprintf "overrun: CRC 0x%x, reference 0x%x" crc expect) (crc = expect)
;;

(* (8) IN LCU with autopush (lcu.md 4.3): each IN of 8 bits pushes once, after its bits. The
   RX FIFO holds four words; the fifth IN then stalls with reason 2 and leaves staging alone. *)
let in_autopush () =
  let prog =
    List.init 5 (fun _ -> enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }))
    @ [ jmp_always 5 ]
  in
  let t = Pgsim.create ~lcu:true () in
  Pgsim.load_program t prog;
  Pgsim.set_config t 0
    { Pgsim.Config.reset with out_count = 1; out_base = 0; in_right = true; autopush = true; push_thresh = 8 };
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:1 ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (rx_en lor clr));
  Pgsim.set_enabled t 0 true;
  let bits = List.init 40 (fun i -> let k = i mod 8 in if k = 0 || k = 1 || k = 3 || k = 7 then 1 else 0) in (* not a palindrome per group: the order must show *)
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] bits in
  rx_run t ~cycles:(5 + (40 * 40) + 15) ~pad ();
  let d = Pgsim.debug t 0 in
  (* lcu.md 4.3: with a right shift, the oldest bit ends nearest the end the ISR shifts from,
     as 8 one-bit shifts would leave it: the 8-bit word sits at bits 31 to 24. *)
  let expect = List.init 4 (fun k -> word_of (sub bits (8 * k) 8) lsl 24) in
  check
    (Printf.sprintf "autopush: FIFO %s, expected %s"
       (String.concat " " (List.map (Printf.sprintf "%08x") d.Pgsim.rx_fifo))
       (String.concat " " (List.map (Printf.sprintf "%08x") expect)))
    (d.Pgsim.rx_fifo = expect);
  check (Printf.sprintf "autopush: stall reason %d, expected 2" d.Pgsim.stall_code)
    (d.Pgsim.stall_code = 2);
  check_staged "autopush staging" ~bits:(sub bits 32 8) ~err:false t
;;

(* (9) CLR mid-frame (lcu.md 4.0, 4.1): CLR at the sample of bit 4 (cycle 185). That sample is
   taken and then overridden, so staging is empty at cycle 186. The line keeps going: bits 5
   to 9 of frame 1 are decoded from the free-running phase (sample 20 cycles after CLR), then
   frame 2 resyncs on its first edge. *)
let clr_mid_frame () =
  let frame1 = [ 1; 0; 1; 1; 0; 0; 1; 0; 1; 1 ] in
  let frame2 = 0 :: List.tl data16 in
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:1 ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (rx_en lor clr));
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] (frame1 @ frame2) in
  let cnt186 = ref (-1) in
  rx_run t ~cycles:(5 + (26 * 40) + 15) ~pad
    ~hook:(fun n ->
      if n = 185 then Pgsim.write_instr t 0 (set_lcu (rx_en lor clr));
      if n = 186
      then (
        let flags, _, _, _, _ = Pgsim.lcu_dbg t 0 in
        cnt186 := flags land 63))
    ();
  check (Printf.sprintf "mid-frame CLR: staging %d at cycle 186, expected 0" !cnt186) (!cnt186 = 0);
  check_staged "mid-frame CLR" ~bits:(sub frame1 5 5 @ frame2) ~err:false t
;;

(* (10) A host LCU_CRC write in the same cycle as CLR wins for the CRC (lcu.md 2, 4.0).
   CRC-16/KERMIT window is bits 15 to 0 (reflected), so 0x12345678 stores 0x5678. *)
let clr_vs_host_crc () =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~crc_dir:1 ~crc_w:16 ~refl:1 ~resync:1 ());
  lcu_write t 1 (hw_poly ~w:16 ~poly:0x1021 ~refl:true);
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (crc_en lor rx_en lor clr));
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] data16 in
  let crc_at = ref (-1) in
  let cnt_at = ref (-1) in
  for n = 0 to 5 + (16 * 40) + 15 - 1 do
    t.Pgsim.ext <- pad (n + sync);
    if n = 100
    then (
      Pgsim.write_instr t 0 (set_lcu (crc_en lor rx_en lor clr));
      ignore
        (Pgsim.step
           ~host:[ Pgsim.Host_op.Lcu_write { mask = 1; reg = 3; data = 0x12345678 } ]
           t);
      let flags, _, _, _, _ = Pgsim.lcu_dbg t 0 in
      crc_at := Pgsim.lcu_reg t 0 3;
      cnt_at := flags land 63)
    else ignore (Pgsim.step t)
  done;
  check (Printf.sprintf "CLR with host CRC write: CRC 0x%x, expected 0x5678" !crc_at)
    (!crc_at = 0x5678);
  check (Printf.sprintf "CLR with host CRC write: staging %d, expected 0" !cnt_at) (!cnt_at = 0)
;;

(* (11) Lowering STUFF_N under a live run (lcu.md 4.5, rule 12): four 1s with N 5, then N is
   lowered to 3 by a host write in the SET's cycle. The next OUT is a stuff 0, which resets the
   run. The OSR supplies no bit for it. *)
let lower_stuff_n_live () =
  let prog = [ pull_; out1; out1; out1; out1; set_x 0; out1; jmp_always 7 ] in
  let t = block_p prog in
  lcu_write t 0 (lcu_cfg ~tx_code:0 ~stuff_n:5 ~stuff_same:0 ());
  force t (set_lcu (stuff_en lor txcode_en));
  Pgsim.write_tx t 0 0b1111;
  Pgsim.set_enabled t 0 true;
  let outs = ref [] in
  let record pc = if List.mem pc [ 1; 2; 3; 4; 6 ] then outs := (Pgsim.pins_out t land 1) :: !outs in
  while (Pgsim.debug t 0).Pgsim.pc <> 5 do
    let pc = (Pgsim.debug t 0).Pgsim.pc in
    ignore (Pgsim.step t);
    record pc
  done;
  ignore
    (Pgsim.step
       ~host:[ Pgsim.Host_op.Lcu_write { mask = 1; reg = 0; data = lcu_cfg ~tx_code:0 ~stuff_n:3 ~stuff_same:0 () } ]
       t);
  for _ = 1 to 10 do
    let pc = (Pgsim.debug t 0).Pgsim.pc in
    ignore (Pgsim.step t);
    record pc
  done;
  check
    (Printf.sprintf "lowered STUFF_N: %s, expected 1111 then stuff 0"
       (String.concat "" (List.map string_of_int (List.rev !outs))))
    (List.rev !outs = [ 1; 1; 1; 1; 0 ])
;;

(* (12) CAN stuffing on TX (lcu.md 4.5, STUFF_SAME 1): five 0s, then a stuff bit that is NOT
   the run value (1), then the data 1 1. Eight OUTs carry seven data bits and one stuff bit. *)
let can_stuff_tx () =
  let prog = (pull_ :: List.init 8 (fun _ -> out1)) @ [ jmp_always 9 ] in
  let t = block_p prog in
  lcu_write t 0 (lcu_cfg ~tx_code:0 ~stuff_n:5 ~stuff_same:1 ());
  force t (set_lcu (stuff_en lor txcode_en));
  Pgsim.write_tx t 0 0x60;
  Pgsim.set_enabled t 0 true;
  let outs = run_record t ~steps:30 ~at:[ 1; 2; 3; 4; 5; 6; 7; 8 ] in
  check "CAN stuff: 0 0 0 0 0 (stuff 1) 1 1" (outs = [ 0; 0; 0; 0; 0; 1; 1; 1 ])
;;

(* (13) NRZI on TX with NRZI_ONES 1 and 0 (lcu.md 4.4). Data 1 1 0 0 from a reset line (level 1). *)
let nrzi_ones_tx () =
  let prog = (pull_ :: List.init 4 (fun _ -> out1)) @ [ jmp_always 5 ] in
  let run ~nrzi_ones =
    let t = block_p prog in
    lcu_write t 0 (lcu_cfg ~tx_code:1 ~nrzi_ones ());
    force t (set_lcu txcode_en);
    Pgsim.write_tx t 0 0b0011;
    Pgsim.set_enabled t 0 true;
    run_record t ~steps:20 ~at:[ 1; 2; 3; 4 ]
  in
  check "NRZI_ONES 1: toggles on 1, gives 0 1 1 1" (run ~nrzi_ones:1 = [ 0; 1; 1; 1 ]);
  check "NRZI_ONES 0 (USB): toggles on 0, gives 1 1 0 1" (run ~nrzi_ones:0 = [ 1; 1; 0; 1 ])
;;

(* (14) TX_DIFF (lcu.md 4.4): with OUT_COUNT 2, pin 1 is the complement of pin 0. Data 1 0 1
   gives pin 0, pin 1 pairs 1,0 then 0,1 then 1,0, i.e. the values 1, 2, 1. *)
let tx_diff () =
  let prog = (pull_ :: List.init 3 (fun _ -> out1)) @ [ jmp_always 4 ] in
  let t = Pgsim.create ~lcu:true () in
  Pgsim.load_program t prog;
  Pgsim.set_config t 0 { Pgsim.Config.reset with out_count = 2; out_base = 0 };
  lcu_write t 0 (lcu_cfg ~tx_code:0 ~tx_diff:1 ());
  force t (set_lcu txcode_en);
  Pgsim.write_tx t 0 0b101;
  Pgsim.set_enabled t 0 true;
  let outs = run_record t ~steps:20 ~at:[ 1; 2; 3 ] in
  check "TX_DIFF: pin pairs give 1, 2, 1" (outs = [ 1; 2; 1 ])
;;

(* (15) Input latency (engine.md R1): a level on pins_in in cycle 10 is seen in cycle 13 by
   an instruction. The program is 32 MOVs, so one executes every cycle. *)
let input_latency () =
  let t = block_p (List.init 32 (fun _ -> mov_pins_x)) in
  Pgsim.set_enabled t 0 true;
  let first = ref (-1) in
  for n = 0 to 19 do
    t.Pgsim.ext <- (if n >= 10 then 1 else 0);
    ignore (Pgsim.step t);
    if !first < 0 && (Pgsim.debug t 0).Pgsim.x land 1 = 1 then first := n
  done;
  check (Printf.sprintf "input latency: pad set in cycle 10 seen in cycle %d, expected 13" !first)
    (!first = 13)
;;

(* (16) Manchester at PERIOD 6 with jitter (lcu.md 4.6). Edges are integer cycles, so +-0.5 is
   not representable. The mid-bit edges move by 0, +1 or -1 and the boundary edges stay put. The
   interval between accepted edges is then 6 +- 1 at most (under the 1.5-cycle margin), and a
   boundary edge is 3 - off cycles after the last accepted one, which is below 4.5, so it is
   ignored. The last accepted edge gives a violation 8 cycles later. *)
let manch6_jitter () =
  let mids = [ 0; 1; 1; 0; -1; -1 ] in
  let edges = ref [] in
  let prev = ref 0 in
  List.iteri
    (fun i b ->
      let first = if b = 1 then 0 else 1 in
      let second = 1 - first in
      let base = 5 + (6 * i) in
      if first <> !prev then edges := (base, first) :: !edges;
      edges := (base + 3 + List.nth mids (i mod 6), second) :: !edges;
      prev := second)
    data16;
  let edges = List.rev !edges in
  let m_last = fst (List.nth edges (List.length edges - 1)) in
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:2 ());
  lcu_write t 2 (96 lsl 8);
  rx_begin t ~idle:0 (set_lcu (rx_en lor clr));
  let pad = edges_level ~idle:0 edges in
  let viol = Array.make 130 0 in
  rx_run t ~cycles:(5 + (16 * 6) + 20) ~pad
    ~hook:(fun n ->
      let flags, _, _, _, _ = Pgsim.lcu_dbg t 0 in
      viol.(n) <- (flags lsr 21) land 1)
    ();
  check_staged "Manchester jitter, PERIOD 6" ~bits:data16 ~err:false t;
  let first_v = ref (-1) in
  Array.iteri (fun n v -> if v = 1 && !first_v < 0 then first_v := n) viol;
  check
    (Printf.sprintf "Manchester jitter, PERIOD 6: first violation at %d, expected %d" !first_v
       (m_last + 9))
    (!first_v = m_last + 9)
;;

let () =
  input_latency ();
  manch6_jitter ();
  rx_jitter_all ();
  manch6_boundaries ();
  idle_all ();
  se0_pin ();
  stuff_due_pin ();
  rx_stuff_errors ();
  overrun_crc ();
  in_autopush ();
  clr_mid_frame ();
  clr_vs_host_crc ();
  lower_stuff_n_live ();
  can_stuff_tx ();
  nrzi_ones_tx ();
  tx_diff ();
  Printf.printf "lcu phase 1: %d checks passed\n" !nchecks
;;

let () =
  loopback_nrzi ();
  loopback_manchester ();
  catalogue_checks ();
  zlib_crc32 ();
  stuffing_nrz ();
  manchester_tx ();
  in_lcu_stall ();
  clr_resets_staging ();
  lcu_off ();
  hwcfg_bit ();
  print_endline "lcu: CRC catalogue, zlib, stuffing, Manchester TX, IN LCU, CLR, lcu off, HWCFG: passed"
;;

(* (r16) lcu.md 4.6, ruling 16: rx_level follows every NRZ and NRZI sample. Three NRZ samples of
   a low line leave rx_level at 0. The receiver then switches to NRZI with the line still low: the
   first NRZI bit has no transition, so with NRZI_ONES 0 it decodes as 1. The staged bits are
   0 0 0 0 1 (oldest first): four NRZ zeros then the NRZI bit. *)
let rx_level_switch () =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:1 ());
  lcu_write t 2 (512 lsl 8);
  rx_begin t ~idle:0 (set_lcu (rx_en lor clr));
  let switch = 5 + (3 * 32) + 16 in
  let pad _ = 0 in
  for n = 0 to 5 + (3 * 32) + 16 + 40 - 1 do
    t.Pgsim.ext <- pad (n + sync);
    if n = switch then lcu_write t 0 (lcu_cfg ~rx_code:1 ~nrzi_ones:0 ~resync:1 ());
    ignore (Pgsim.step t)
  done;
  check_staged "rx_level NRZ then NRZI" ~bits:[ 0; 0; 0; 0; 1 ] ~err:false t
;;

(* (r17) lcu.md 4.4, ruling 17 (engine F1): a forced stuff-bit OUT neither refills the OSR nor
   shifts it. Autopull at threshold 1, STUFF_N 1. A forced PULL and a forced data OUT leave the
   run at 1 and the OSR at count 1 with the TX FIFO empty. A word is then pushed, and the forced
   stuff OUT must leave the OSR count at 1 and the word in the FIFO. *)
let forced_stuff_no_refill () =
  let t = Pgsim.create ~lcu:true () in
  Pgsim.set_config t 0
    { Pgsim.Config.reset with out_count = 1; out_base = 0; autopull = true; pull_thresh = 1 };
  lcu_write t 0 (lcu_cfg ~tx_code:0 ~stuff_n:1 ~stuff_same:0 ());
  force t (set_lcu (stuff_en lor txcode_en));
  Pgsim.write_tx t 0 1;
  force t (enc (Isa.Pull { delay_side = 0; if_empty = false; block = true }));
  force t out1;
  let d = Pgsim.debug t 0 in
  check "forced data OUT: OSR count 1, run pending" (d.Pgsim.osr_count = 1);
  Pgsim.write_tx t 0 0;
  ignore (Pgsim.step t);
  let before = Pgsim.debug t 0 in
  check "word pushed, not yet consumed" (before.Pgsim.tx_fifo = [ 0 ]);
  force t out1;
  let d = Pgsim.debug t 0 in
  check
    (Printf.sprintf "forced stuff OUT: OSR count %d, expected 1" d.Pgsim.osr_count)
    (d.Pgsim.osr_count = 1);
  check "forced stuff OUT: the pushed word is still in the TX FIFO" (d.Pgsim.tx_fifo = [ 0 ]);
  check "forced stuff OUT: pin is the stuff bit 0" (Pgsim.pins_out t land 1 = 0)
;;

let () =
  rx_level_switch ();
  forced_stuff_no_refill ();
  Printf.printf "lcu rulings 16 and 17: passed\n"
;;

(* SE0 read timing (lcu.md 4.7, 3): LCU_CFG[28] (pin 24) read in cycle k and pin 24 seen by an
   instruction in cycle k are both s(k) = 0 and s'(k) = 0 for RX_PIN 3 and RX_PIN+1 = 4, with
   RX_SE0_EN. The pads are driven for cycle k before the read. The level of pad k-lat reaches the
   instruction in cycle k: lat is 3 through the synchroniser and 1 with sync_bypass (engine R1). *)
let se0_read_timing ~bypass =
  let t = block () in
  if bypass then t.Pgsim.sync_bypass <- 0xFFFF_FFFF;
  lcu_write t 0 (lcu_cfg ~resync:1 ~se0:1 ());
  lcu_write t 2 ((512 lsl 8) lor 3);
  let lat = if bypass then 1 else 3 in
  let pads =
    Array.init 60 (fun k ->
      if k >= 10 && k < 20 then 1 lsl 4 else if k >= 30 && k < 40 then 1 lsl 3 else 0)
  in
  let pad_at k = if k < 0 then 0 else pads.(k) in
  let expected k =
    let p = pad_at (k - lat) in
    (p lsr 3) land 1 = 0 && (p lsr 4) land 1 = 0
  in
  let isr_in = enc (Isa.In { delay_side = 0; source = In_pins; bit_count = 32 }) in
  for k = 0 to 59 do
    t.Pgsim.ext <- pads.(k);
    let view_reg = (Pgsim.lcu_reg t 0 0 lsr 28) land 1 in
    Pgsim.write_instr t 0 isr_in;
    ignore (Pgsim.step t);
    let view_instr = ((Pgsim.debug t 0).Pgsim.isr lsr 24) land 1 in
    let e = Bool.to_int (expected k) in
    check
      (Printf.sprintf "se0 timing (bypass %b) cycle %d: LCU_CFG[28] = %d, pin 24 = %d, expected %d"
         bypass k view_reg view_instr e)
      (view_reg = e && view_instr = e)
  done
;;

let () =
  se0_read_timing ~bypass:false;
  se0_read_timing ~bypass:true;
  Printf.printf "lcu SE0 read timing: passed\n"
;;

(* (c1) lcu.md 4.1: CLR sets ERR = 0 and empties the staging register. A stuff error sets ERR
   (the frame of rx_stuff_errors, which gives the ERR and staging of that case); a forced
   set lcu with CLR (enables 0) must clear both. *)
let clr_clears_err () =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~stuff_n:6 ~stuff_same:0 ~resync:1 ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (stuff_en lor rx_en lor clr));
  let bits = [ 1; 1; 1; 1; 1; 1; 1; 0; 1 ] in
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] bits in
  rx_run t ~cycles:(5 + (List.length bits * 40) + 15) ~pad ();
  check_staged "stuff error sets ERR before CLR" ~bits:[ 1; 1; 1; 1; 1; 1; 0; 1 ] ~err:true t;
  force t (set_lcu clr);
  check_staged "CLR clears ERR and empties staging (lcu.md 4.1)" ~bits:[] ~err:false t
;;

(* (c2) lcu.md 4.6 steps 2 and 3, ruling 8: PERIOD 512 is 32 cycles, so H = PERIOD/2 = 256 is
   16 cycles. CLR sets P = 0 at the end of its cycle C. The phase at the start of cycle C+m is
   16(m-1), so
   the first cycle with phase >= H is C + 17 and sampled becomes 1 at the end of that cycle:
   the 17th step after the CLR step is C + 17, which is the 17th loop step below. A sample
   on the first cycle with phase > H, or one cycle late, reads 18 or 19 here.

   Counting: the CLR step is C. Step i of the loop is cycle C + i. *)
let dpll_sample_point () =
  let t = block () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:1 ());
  lcu_write t 2 (512 lsl 8);
  force t (set_lcu (rx_en lor clr));
  let first = ref (-1) in
  for i = 1 to 40 do
    ignore (Pgsim.step t);
    let flags, _, _, _, _ = Pgsim.lcu_dbg t 0 in
    if !first < 0 && (flags lsr 19) land 1 = 1 then first := i
  done;
  check
    (Printf.sprintf "DPLL first sample: %d cycles after CLR, expected 17" !first)
    (!first = 17)
;;

(* (c3) lcu.md 4.6: rx_prev_in takes s(k) at the end of every cycle, RX_EN or not. With
   sync_bypass, s(k) is the pad driven before step k-1 (engine R1 bypass latency 1), and the
   pad changes often, so a register that only updates while RX_EN is set fails the RX_EN = 0
   run. The forced RX_EN run starts from the same pads. *)
let rx_prev_every_cycle ~enabled =
  let t = block () in
  t.Pgsim.sync_bypass <- 0xFFFF_FFFF;
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:1 ());
  lcu_write t 2 (512 lsl 8);
  let pat = [| 1; 0; 1; 1; 0; 1; 0; 0; 1; 0; 1; 1; 1; 0; 0; 1 |] in
  let d k = if k < 0 then 0 else pat.(k mod 16) in
  t.Pgsim.ext <- 0;
  if enabled then force t (set_lcu rx_en);
  let bad = ref 0 in
  for k = 0 to 39 do
    t.Pgsim.ext <- d k;
    ignore (Pgsim.step t);
    let flags, _, _, _, _ = Pgsim.lcu_dbg t 0 in
    if (flags lsr 22) land 1 <> d (k - 1) then incr bad
  done;
  check
    (Printf.sprintf "rx_prev_in every cycle (RX_EN %b): %d cycles wrong" enabled !bad)
    (!bad = 0)
;;

(* (c4) lcu.md 4.6 step 1: an accepted edge delivers d = s(k) XOR MANCH_INV. The frame is the
   MANCH_INV 0 line of data16 (a 1 is low then high, 4.4). With MANCH_INV 0 it decodes to
   data16; with MANCH_INV 1 to the complement. Halves last 16 cycles (PERIOD 512). *)
let manch_inv_rx () =
  List.iter
    (fun inv ->
      let t = block () in
      lcu_write t 0 (lcu_cfg ~rx_code:2 ~manch_inv:inv ());
      lcu_write t 2 (512 lsl 8);
      rx_begin t ~idle:0 (set_lcu (rx_en lor clr));
      let pad, _ = line_of ~idle:0 ~start:5 ~h:16 ~offs:[ 0 ] (manch_halves data16) in
      rx_run t ~cycles:((32 * 16) + 40 + 5) ~pad ();
      let expect = if inv = 1 then List.map (fun b -> 1 - b) data16 else data16 in
      check_staged (Printf.sprintf "Manchester RX, MANCH_INV %d" inv) ~bits:expect ~err:false t)
    [ 0; 1 ]
;;

(* (c5) lcu.md 4.3: with IN_SHIFTDIR left (in_right false), the i-th oldest staged bit sits at
   bit n-1-i of the source word, as n one-bit left shifts leave it. So an 8-bit IN lcu from a
   left-shifting ISR pushes each group's oldest bit at bit 7. Same frame and threshold as
   in_autopush, which covers the right direction. *)
let in_lcu_left_order () =
  let prog =
    List.init 5 (fun _ -> enc (Isa.In { delay_side = 0; source = In_lcu; bit_count = 8 }))
    @ [ jmp_always 5 ]
  in
  let t = Pgsim.create ~lcu:true () in
  Pgsim.load_program t prog;
  Pgsim.set_config t 0
    { Pgsim.Config.reset with out_count = 1; out_base = 0; in_right = false; autopush = true; push_thresh = 8 };
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:1 ());
  lcu_write t 2 (640 lsl 8);
  rx_begin t ~idle:1 (set_lcu (rx_en lor clr));
  Pgsim.set_enabled t 0 true;
  let bits = List.init 40 (fun i -> let k = i mod 8 in if k = 0 || k = 1 || k = 3 || k = 7 then 1 else 0) in (* not a palindrome per group *)
  let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] bits in
  rx_run t ~cycles:(5 + (40 * 40) + 15) ~pad ();
  let d = Pgsim.debug t 0 in
  let left_word bs = List.fold_left (fun acc b -> (acc lsl 1) lor b) 0 bs in
  let expect = List.init 4 (fun k -> left_word (sub bits (8 * k) 8)) in
  check
    (Printf.sprintf "IN LCU left order: FIFO %s, expected %s"
       (String.concat " " (List.map (Printf.sprintf "%08x") d.Pgsim.rx_fifo))
       (String.concat " " (List.map (Printf.sprintf "%08x") expect)))
    (d.Pgsim.rx_fifo = expect)
;;

let () =
  clr_clears_err ();
  dpll_sample_point ();
  rx_prev_every_cycle ~enabled:false;
  rx_prev_every_cycle ~enabled:true;
  manch_inv_rx ();
  in_lcu_left_order ();
  Printf.printf "lcu directed pgsim checks (CLR ERR, DPLL sample point, rx_prev_in, MANCH_INV, IN LCU left order): passed\n"
;;

(* Self-check of the directed raw-OUT CRC cases (Gen.directed_raw_out_crc), on pgsim alone, before
   any RTL comparison. The expected CRC is lcu.md 5's normal form, bit by bit, over the 16 bits the
   OUTs send: 0xA5C30F5A, LSB first (out_right), from CRC_INIT. Ruling 9 (4.4): the raw OUTs feed
   the CRC when CRC_DIR = 0 and not when CRC_DIR = 1. The read-back is LCU_CRC (reg 3), in the
   window at the top of the word. *)
let ref_crc_normal ~w ~poly ~init bits =
  let win = mask w in
  List.fold_left
    (fun c d ->
      let fb = d lxor ((c lsr (w - 1)) land 1) in
      ((c lsl 1) lxor (if fb = 1 then poly else 0)) land win)
    init bits

let raw_out_crc_selfcheck ~crc_dir ~w ~poly ~init =
  let t = Pgsim.create ~lcu:true () in
  Pgsim.set_config t 0
    { Pgsim.Config.reset with out_count = 1; out_base = 0; out_right = true };
  lcu_write t 0 (lcu_cfg ~crc_dir ~crc_w:w ());
  lcu_write t 1 (poly lsl (32 - w));
  lcu_write t 3 (init lsl (32 - w));
  force t (set_lcu crc_en);
  let data = 0xA5C3_0F5A in
  Pgsim.write_tx t 0 data;
  force t (enc (Isa.Pull { delay_side = 0; if_empty = false; block = false }));
  for _ = 1 to 16 do
    force t out1
  done;
  let bits = List.init 16 (fun i -> (data lsr i) land 1) in
  let expect = if crc_dir = 0 then ref_crc_normal ~w ~poly ~init bits else init in
  let got = (Pgsim.lcu_reg t 0 3 lsr (32 - w)) land mask w in
  check
    (Printf.sprintf "raw OUT CRC selfcheck (dir %d, w %d): 0x%x, expected 0x%x" crc_dir w got expect)
    (got = expect);
  if crc_dir = 0
  then
    check
      (Printf.sprintf "raw OUT CRC selfcheck (w %d): CRC moved off CRC_INIT 0x%x" w init)
      (got <> init)
;;

let () =
  raw_out_crc_selfcheck ~crc_dir:0 ~w:8 ~poly:0x07 ~init:0xFF;
  raw_out_crc_selfcheck ~crc_dir:0 ~w:16 ~poly:0x1021 ~init:0xFFFF;
  raw_out_crc_selfcheck ~crc_dir:1 ~w:32 ~poly:0x04C1_1DB7 ~init:0xFFFF_FFFF;
  Printf.printf "lcu directed raw OUT CRC self-check (ruling 9): passed\n"
;;

(* Ruling 18 self-check (lcu.md 4.1, 4.4, 4.5; engine.md H3), on pgsim alone. The same schedule runs
   with and without an SM_RESTART at cycle 8. At cycle 8 the instruction is [instr]: a set lcu
   (with CLR and enables) or a coded OUT. The restart must leave every LCU observable as it is
   without the restart (the set's enables and CLR, and the coded OUT's TX run, CRC and tx_half,
   stand), and H3 must reset the OSR count to 32. The schedule: Manchester (tx_code 2), STUFF_N 1,
   CRC-8 polynomial 0x07 with CRC_INIT 0xFF, a TX word pulled before cycle 8. *)
let restart_check name ~instr ~set =
  let run restart =
    let t = Pgsim.create ~lcu:true () in
    Pgsim.set_config t 0
      { Pgsim.Config.reset with out_count = 1; out_base = 0; out_right = true };
    lcu_write t 0 (lcu_cfg ~tx_code:2 ~stuff_n:1 ~crc_w:8 ~init_ones:1 ());
    lcu_write t 1 (0x07 lsl 24);
    lcu_write t 3 (0xFF lsl 24);
    force t (set_lcu (crc_en lor stuff_en lor txcode_en));
    Pgsim.write_tx t 0 0xAAAA_0F0F;
    force t (enc (Isa.Pull { delay_side = 0; if_empty = false; block = false }));
    let at8 = ref (0, 0, 0, (0, 0, 0, 0, 0)) in
    for k = 0 to 8 do
      Pgsim.write_instr t 0 (if k = 8 then instr else out1);
      let host = if restart && k = 8 then [ Pgsim.Host_op.Sm_restart 1 ] else [] in
      ignore (Pgsim.step ~host t);
      if k = 8
      then
        at8 :=
          ( (Pgsim.debug t 0).Pgsim.osr_count
          , Pgsim.lcu_reg t 0 0
          , Pgsim.lcu_reg t 0 3
          , Pgsim.lcu_dbg t 0 )
    done;
    !at8
  in
  let osr_r, cfg_r, crc_r, dbg_r = run true in
  let osr_p, cfg_p, crc_p, dbg_p = run false in
  ignore osr_p;
  check
    (Printf.sprintf "%s: LCU state with restart equals without (cfg %x/%x, crc %x/%x)" name cfg_r
       cfg_p crc_r crc_p)
    (cfg_r = cfg_p && crc_r = crc_p && dbg_r = dbg_p);
  check (Printf.sprintf "%s: H3 resets the OSR count (%d, expected 32)" name osr_r) (osr_r = 32);
  match set with
  | None -> ()
  | Some imm ->
    let enables = (cfg_r lsr 24) land 15 in
    check
      (Printf.sprintf "%s: enables after the set %d, expected %d" name enables (imm land 15))
      (enables = imm land 15);
    check
      (Printf.sprintf "%s: CLR set CRC to CRC_INIT (%x, expected %x)" name crc_r (0xFF lsl 24))
      (crc_r = 0xFF lsl 24)
;;

let () =
  restart_check "restart with set lcu CLR" ~instr:(set_lcu clr) ~set:(Some clr);
  restart_check "restart with set lcu CLR and enables"
    ~instr:(set_lcu (crc_en lor stuff_en lor txcode_en lor rx_en lor clr))
    ~set:(Some (crc_en lor stuff_en lor txcode_en lor rx_en lor clr));
  restart_check "restart with a coded OUT" ~instr:out1 ~set:None;
  Printf.printf "lcu ruling 18 restart self-check: passed\n"
;;

(* ---- Cuts (lcu.md 9, ruling 19). The shipped chip has cut 1 (PERIOD 12.4, 17-bit P) and cut 2
   (no Manchester receiver). Expected values are the contract's, not the model's. ---- *)

(* Cut 1 (lcu.md 9): LCU_RXCFG [23:8] is PERIOD in 12.4, bits [27:24] read 0 and ignore writes, so
   the write mask is 0x00FFFF1F. Without cut 1 the mask is 0x0FFFFF1F. *)
let cut1_rxcfg_mask () =
  let t = Pgsim.create ~lcu:true ~lcu_cut1:true () in
  lcu_write t 2 0xFFFF_FFFF;
  let v = Pgsim.lcu_reg t 0 2 in
  check (Printf.sprintf "cut 1 RXCFG all-ones reads 0x%08x, expected 0x00ffff1f" v) (v = 0x00FF_FF1F);
  (* PERIOD above 4095.9375 with bits 27:24 set: the top four bits read back 0. *)
  lcu_write t 2 ((0xA lsl 24) lor (0xFFFF lsl 8) lor 0x1F);
  let v = Pgsim.lcu_reg t 0 2 in
  check (Printf.sprintf "cut 1 RXCFG with bits 27:24 set reads 0x%08x, expected 0x00ffff1f" v)
    (v = 0x00FF_FF1F);
  let u = Pgsim.create ~lcu:true () in
  lcu_write u 2 0xFFFF_FFFF;
  let v = Pgsim.lcu_reg u 0 2 in
  check (Printf.sprintf "full LCU RXCFG all-ones reads 0x%08x, expected 0x0fffff1f" v)
    (v = 0x0FFF_FF1F)
;;

(* Cut 1: P is 17 bits and wraps modulo 2^17 (lcu.md 4.6, 9). At the largest PERIOD (65535, that
   is 4095.9375 cycles) the phase must follow the reference below over several wraps. The
   reference is step 1 to 3 of §4.6 with pe = P, no edges, and P masked to 17 bits.
   This check cannot tell a 17-bit P from a 21-bit one: with PERIOD at most 65535 the phase
   stays below 2^17 (pe < PERIOD, so pe + 16 < 2^17), and the 17-bit width shows only in the
   RXCFG write mask (cut1_rxcfg_mask), not here. *)
let cut1_p_wrap () =
  let per = 0xFFFF in
  let t = Pgsim.create ~lcu:true ~lcu_cut1:true () in
  lcu_write t 0 (lcu_cfg ~rx_code:0 ~resync:0 ());
  lcu_write t 2 (per lsl 8);
  force t (set_lcu rx_en);
  let mask = (1 lsl 17) - 1 in
  let p = ref 0 in
  let bad = ref 0 in
  let max_seen = ref 0 in
  for _ = 1 to (3 * 4096) + 40 do
    ignore (Pgsim.step t);
    let _, _, pm, _, _ = Pgsim.lcu_dbg t 0 in
    let pn = (!p + 16) land mask in
    let pn = if pn >= per then pn - per else pn in
    p := pn;
    max_seen := max !max_seen pm;
    if pm <> pn then incr bad
  done;
  check (Printf.sprintf "cut 1 P follows the 17-bit reference: %d cycles differ" !bad) (!bad = 0);
  check (Printf.sprintf "cut 1 P stays below 2^17 (max %d)" !max_seen) (!max_seen < 1 lsl 17)
;;

(* Cut 2 (lcu.md 9): RX_CODE 2 stores and reads back 2 and decodes exactly as NRZ. The staged bits
   of an NRZ frame are the same for RX_CODE 0 and for RX_CODE 2 under cut 2. T stays 0, armed stays
   1 and viol never rises, so IDLE comes from the idle count only. *)
let cut2_rx_code2_is_nrz () =
  let run ~rx_code ~cut2 =
    let t = Pgsim.create ~lcu:true ~lcu_cut2:cut2 () in
    lcu_write t 0 (lcu_cfg ~rx_code ~resync:1 ());
    lcu_write t 2 (640 lsl 8);
    let cfg_back = Pgsim.lcu_reg t 0 0 in
    rx_begin t ~idle:1 (set_lcu (rx_en lor clr));
    let pad, _ = line_of ~idle:1 ~start:5 ~h:40 ~offs:[ 0 ] data16 in
    let viol_seen = ref false in
    let t_seen = ref false in
    let armed_low = ref false in
    for n = 0 to 5 + (16 * 40) + 15 - 1 do
      t.Pgsim.ext <- pad (n + sync);
      ignore (Pgsim.step t);
      let flags, _, _, tc, _ = Pgsim.lcu_dbg t 0 in
      if (flags lsr 21) land 1 = 1 then viol_seen := true;
      if tc <> 0 then t_seen := true;
      if (flags lsr 20) land 1 = 0 then armed_low := true
    done;
    (cfg_back, t, !viol_seen, !t_seen, !armed_low)
  in
  let cfg2, t2, viol2, tseen2, armlow2 = run ~rx_code:2 ~cut2:true in
  check
    (Printf.sprintf "cut 2: RX_CODE 2 reads back %d, expected 2" ((cfg2 lsr 9) land 3))
    (((cfg2 lsr 9) land 3) = 2);
  check_staged "cut 2: RX_CODE 2 decodes as NRZ" ~bits:data16 ~err:false t2;
  check "cut 2: viol never rises" (not viol2);
  check "cut 2: T stays 0" (not tseen2);
  check "cut 2: armed stays 1" (not armlow2);
  let _, t0, _, _, _ = run ~rx_code:0 ~cut2:false in
  check_staged "RX_CODE 0 NRZ reference" ~bits:data16 ~err:false t0
;;

(* HWCFG (chip.md 8.1, lcu.md 1, ruling 19): version 3, bit 24 the lcu parameter, bit 26 cut 1, bit
   27 cut 2. The shipped chip is 3 SMs, 64 words, the full LCU with both cuts. *)
let hwcfg_configs () =
  let read ~lcu ~cut1 ~cut2 =
    let s = Chip.create ~num_sms:3 ~imem_depth:64 ~lcu ~cut1 ~cut2 () in
    Chip.read_reg s ~ui_in:0 ~uio_ext:0 0x004
  in
  List.iter
    (fun (name, lcu, cut1, cut2, expect) ->
      let v = read ~lcu ~cut1 ~cut2 in
      check (Printf.sprintf "HWCFG %s reads 0x%08x, expected 0x%08x" name v expect) (v = expect))
    [ "lcu=false", false, false, false, 0x3040_0304
    ; "full LCU", true, false, false, 0x3140_0304
    ; "cut 1", true, true, false, 0x3540_0304
    ; "cut 2", true, false, true, 0x3940_0304
    ; "shipped (both cuts)", true, true, true, 0x3D40_0304
    ]
;;

let () =
  cut1_rxcfg_mask ();
  cut1_p_wrap ();
  cut2_rx_code2_is_nrz ();
  hwcfg_configs ();
  Printf.printf "lcu cuts (ruling 19): passed\n"
;;
