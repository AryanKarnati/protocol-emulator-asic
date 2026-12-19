(* The LCU profile of the chip (Chip_gen.generate ~lcu_profile:true) and its coverage gate.

   The gate replays a case through the chip model (the reference), with the probes of the case:
   a host read of an LCU register is checked against the model at the cycle its frame starts
   (Chip.read_reg). The counters are per SM and sum over the cases of a run:
   - tx_pin_changes: changes of uo_out[sm], the coded line of SM sm (pin 8 + sm);
   - stuff_sent: stuff bits sent (Pgsim per-SM counter), the Manchester stuff bit counted once;
   - rx_bits: bits decoded into the staging register (Pgsim per-SM counters, all RX codes);
   - crc_reads, crc_nonzero: probes of LCU_CRC, and those whose value is not the init value;
   - cfg_reads, cfg_ok: probes of LCU_RXCFG and LCU_POLY after a write, and those that read back
     the written value (RXCFG with the cut-1 mask);
   - err_rise: ERR (lcu flags bit 23) rising, from the model's per-cycle flags;
   - idle_rise, se0_rise: Pgsim per-SM counters (IDLE and SE0 rises, each counted once). *)

module Gen = Chip_gen

let names =
  [| "tx_pin_changes"; "stuff_sent"; "rx_bits"; "crc_reads"; "crc_nonzero"; "cfg_reads"; "cfg_ok"
   ; "err_rise"; "idle_rise"; "se0_rise" |]

(* The gate is a minimum-traffic check, not a per-source sensitivity check: it guarantees each SM
   gets at least the floor of each counter. The floors are about half the minimum measured over
   seed offsets 0, 1000, 2000 and 3000. err_rise and rx_bits have several sources (forced runs,
   unforced random frames, stuffing segments), so no single source is isolated. The directed
   windows are a backstop: the floors hold if the random distribution changes.

   Sensitivity plants (PROFILE_SEED_OFFSET=0, each built and then reverted, results informative):
   - plant A, error forcing off (rx_window run forcing off, 12 err windows removed): err_rise
     unchanged, still green. Forced runs are not the only source of err_rise.
   - plant B, all rx_window calls disabled: gate red only on idle_rise sm0 (63 < 84, full) and sm0
     (65 < 84, shipped). rx_bits unchanged.
   - global plant, every LCU_CFG write suppressed (LCUs stay at reset config): red on stuff_sent
     sm0 31 < 56 (full), err_rise sm0 7 < 8 (full), stuff_sent sm0 31 < 56 and sm2 28 < 56
     (shipped), idle_rise sm1 67 < 84 and sm2 46 < 84 (shipped). tx_pin_changes, rx_bits,
     crc_nonzero, cfg_ok stay above floor (margin 1.75x to 3x), so the gate detects the loss of
     the LCU config on some floors, not all. *)

(* Floors of the gate, per SM and per case: about half the lowest SM's per-case average over the
   12-case run (scratchpad/model-a/profile_run11.log, both configs), rounded down and never 0. A run
   of n cases must reach n times each floor, per SM and per config. *)
let floors_per_case =
  (* Raised to about half the minimum count measured over seed offsets 0, 1000, 2000 and 3000
     (4 cases per config, both configs): tx_pin_changes min 202 (floor 25 per case, 100 in all),
     stuff_sent min 118 (14), rx_bits min 24332 (3000), crc_nonzero min 18 (2), err_rise min 21 (2),
     idle_rise min 172 (21). se0_rise stays at run level 1 (see test_chip_lcu.ml), cfg_ok stays at 1
     (its minimum is 5 on 4 cases: half of it is 2, below the 1 per case unit). *)
  [ "tx_pin_changes", 25; "stuff_sent", 14; "rx_bits", 3000; "crc_nonzero", 2; "err_rise", 2
  ; "idle_rise", 21; "se0_rise", 1; "cfg_ok", 1 ]
;;

let index n =
  let r = ref (-1) in
  Array.iteri (fun i m -> if m = n then r := i) names;
  !r
;;

(* counts.(k).(sm) for name k and SM sm. *)
type counts = int array array

let zero () : counts = Array.make_matrix (Array.length names) 4 0

let pgsim_index n =
  let r = ref (-1) in
  Array.iteri (fun i m -> if m = n then r := i) Pgsim.cov_names;
  !r
;;

let add (acc : counts) k sm = acc.(k).(sm) <- acc.(k).(sm) + 1

(* Replay one profile case on the model, adding its counts to [acc]. *)
let replay ~num_sms ~cut (acc : counts) (c : Chip_case.t) (probes : Gen.probe list) =
  let module P = Pgsim in
  let module C = Chip in
  Array.iter (fun row -> Array.fill row 0 (Array.length row) 0) P.cov_sm;
  Array.fill P.cov 0 (Array.length P.cov) 0;
  let m = C.create ~num_sms ~imem_depth:c.imem_depth ~lcu:true ~cut1:cut ~cut2:cut () in
  let at = Hashtbl.create 64 in
  List.iter (fun (p : Gen.probe) -> Hashtbl.add at p.Gen.at p) probes;
  let prev_uo = ref (-1) in
  let prev_err = Array.make 4 0 in
  Array.iteri
    (fun k (y : Chip_case.cyc) ->
      List.iter
        (fun (p : Gen.probe) ->
          match p.Gen.kind with
          | Gen.Crc_read { addr; init } ->
            let v = C.read_reg m ~ui_in:y.ui ~uio_ext:y.uio addr in
            add acc (index "crc_reads") p.Gen.sm;
            if v <> init then add acc (index "crc_nonzero") p.Gen.sm
          | Gen.Cfg_read { addr; expect } ->
            let v = C.read_reg m ~ui_in:y.ui ~uio_ext:y.uio addr in
            add acc (index "cfg_reads") p.Gen.sm;
            if v = expect then add acc (index "cfg_ok") p.Gen.sm)
        (Hashtbl.find_all at k |> List.rev);
      let o = C.step m ~ui_in:y.ui ~uio_ext:y.uio in
      let uo = o.C.uo_out in
      if !prev_uo >= 0
      then
        for sm = 0 to num_sms - 1 do
          if (uo lxor !prev_uo) land (1 lsl sm) <> 0 then add acc (index "tx_pin_changes") sm
        done;
      prev_uo := uo;
      for sm = 0 to num_sms - 1 do
        let flags, _, _, _, _ = P.lcu_dbg (C.pio m) sm in
        let err = (flags lsr 23) land 1 in
        if err = 1 && prev_err.(sm) = 0 then add acc (index "err_rise") sm;
        prev_err.(sm) <- err
      done)
    c.cycles;
  if Sys.getenv_opt "PROFILE_DEBUG" <> None
  then (
    let y = c.cycles.(Array.length c.cycles - 1) in
    let rd a = C.read_reg m ~ui_in:y.ui ~uio_ext:y.uio a in
    for sm = 0 to num_sms - 1 do
      let b = 0x200 + (0x40 * sm) in
      Printf.eprintf "dbg sm%d cfg=%08x rxcfg=%08x poly=%08x crc=%08x\n%!" sm (rd (b + 0x1C))
        (rd (b + 0x24)) (rd (b + 0x20)) (rd (b + 0x28))
    done;
    Printf.eprintf "dbg ctrl=%08x\n%!" (rd 0x000));
  for sm = 0 to num_sms - 1 do
    let cov k = P.cov_sm.(sm).(pgsim_index k) in
    acc.(index "stuff_sent").(sm) <- acc.(index "stuff_sent").(sm) + cov "stuff_sent";
    List.iter
      (fun n ->
        acc.(index "rx_bits").(sm) <- acc.(index "rx_bits").(sm) + cov n)
      [ "rx_bits_code0"; "rx_bits_code1"; "rx_bits_code2"; "rx_bits_code3" ];
    acc.(index "idle_rise").(sm) <- acc.(index "idle_rise").(sm) + cov "idle_rise";
    acc.(index "se0_rise").(sm) <- acc.(index "se0_rise").(sm) + cov "se0_rise"
  done
;;

(* One profile case: the case, its probes, and the replayed counts. *)
let case ~num_sms ~cut ~seed : Chip_case.t * Gen.probe list =
  (* 12,000 cycles of traffic: at 4,000 the rx_bits and err_rise floors missed on SM 2 for
     some seeds (chip_profile floors are per case, not per seed). *)
  Gen.generate_full ~target:12000 ~lcu:true ~lcu_profile:true ~cut ~imem_depth:64 ~seed ~num_sms ()
;;

(* A printable table of the counts. *)
let report (acc : counts) ~num_sms =
  let b = Buffer.create 256 in
  Buffer.add_string b (Printf.sprintf "%-16s" "count");
  for sm = 0 to num_sms - 1 do
    Buffer.add_string b (Printf.sprintf " %8s" (Printf.sprintf "sm%d" sm))
  done;
  Buffer.add_char b '\n';
  Array.iteri
    (fun k n ->
      Buffer.add_string b (Printf.sprintf "%-16s" n);
      for sm = 0 to num_sms - 1 do
        Buffer.add_string b (Printf.sprintf " %8d" acc.(k).(sm))
      done;
      Buffer.add_char b '\n')
    names;
  Buffer.contents b
;;
