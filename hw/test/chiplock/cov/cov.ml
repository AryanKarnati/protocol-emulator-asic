open Polyglot_chiplock

let tbl : (string, int) Hashtbl.t = Hashtbl.create 100
let hit k = Hashtbl.replace tbl k (1 + try Hashtbl.find tbl k with Not_found -> 0)
let hit_n k n = Hashtbl.replace tbl k (n + try Hashtbl.find tbl k with Not_found -> 0)
(* per-case sets: number of cases in which key occurred *)
let case_tbl : (string, int) Hashtbl.t = Hashtbl.create 100
let seen : (string, unit) Hashtbl.t = Hashtbl.create 100
let chit k = hit k; if not (Hashtbl.mem seen k) then (Hashtbl.add seen k (); Hashtbl.replace case_tbl k (1 + try Hashtbl.find case_tbl k with Not_found -> 0))

let regname a =
  if a >= 0x200 && a < 0x300 then
    let off = (a - 0x200) mod 0x40 in Printf.sprintf "SM.%02x" off
  else if a >= 0x100 && a < 0x200 then (if a < 0x100 + 4*32 then "IMEM.page0range" else "IMEM.page1range")
  else if a >= 0x040 && a < 0x050 then "TXF"
  else if a >= 0x050 && a < 0x060 then "RXF"
  else if a < 0x040 then Printf.sprintf "R%03x" a
  else if a = 0x060 then "DBG_CTRL"
  else if a >= 0x400 && a < 0xC00 then "SRAMwin" else "unmapped"

let progs = lazy (Array.of_list (List.map snd (Polyglot_lockstep.Corpus.cases ~cycles:100 ~dir:"sw/pgasm/test/corpus" ())))
let () =
  let n = int_of_string Sys.argv.(1) and sms = int_of_string Sys.argv.(2) and seed0 = int_of_string Sys.argv.(3) in
  let active_cyc = ref 0 and total_cyc = ref 0 and cases_with_active = ref 0 and enabled_cyc = ref 0 in
  let hist_h = Hashtbl.create 10 and hist_l = Hashtbl.create 10 and hist_gap = Hashtbl.create 10 and hist_setup = Hashtbl.create 10 in
  let hb h k = Hashtbl.replace h k (1 + try Hashtbl.find h k with Not_found -> 0) in
  for i = 0 to n - 1 do
    Hashtbl.reset seen;
    let c = Chip_gen.generate ~programs:(Lazy.force progs) ~seed:(seed0 + i) ~num_sms:sms () in
    let m = Chip.create ~num_sms:sms () in
    let s = Array.make 3 0 and mo = Array.make 3 0 and cs = Array.make 3 1 in
    let in_frame = ref false and nb = ref 0 and r = ref 0 and f = ref 0 and addr = ref 0 in
    let reads_in_frame = ref 0 and rx_states = ref [] and writes_in_frame = ref 0 and txf_writes = ref 0 in
    let pend_read_rx = ref false in
    let ctrl = ref 0 and pinctrl = Array.make 4 0x14000000 and execctrl = Array.make 4 0x1F000 and od = ref 0 and hien = ref 0 in
    let page = Array.make 4 0 in
    let prev_state = Array.make 4 (-1) in
    let case_active = ref 0 in
    (* pin-level phases *)
    let last_sck = ref 0 and run = ref 0 and last_cs = ref 1 and cs_run = ref 0 in
    let sck_high_runs = ref [] in
    let last_cs_fall = ref (-100) and last_cs_rise = ref (-100) in
    let first_rise_after_fall = ref true in
    let prev_ui_mosi = ref 0 in
    Array.iteri (fun k (y : Chip_case.cyc) ->
      incr total_cyc;
      let ui = y.ui in
      let sckp = (ui lsr 5) land 1 and mosip = (ui lsr 6) land 1 and csp = (ui lsr 7) land 1 in
      (* pin-level stats, only from non-reset cycles *)
      if y.rst then begin
        chit "reset.total";
        if !in_frame then chit "reset.midframe";
        if !ctrl <> 0 then chit "reset.enabled";
        Chip.reset m;
        s.(0)<-0;s.(1)<-0;s.(2)<-0; mo.(0)<-0;mo.(1)<-0;mo.(2)<-0; cs.(0)<-1;cs.(1)<-1;cs.(2)<-1;
        in_frame := false; ctrl := 0; od := 0; hien := 0;
        Array.fill pinctrl 0 4 0x14000000; Array.fill execctrl 0 4 0x1F000; Array.fill page 0 4 0;
        pend_read_rx := false; last_sck := 0; run := 0
      end else begin
        if csp = 0 && !last_cs = 1 then (last_cs_fall := k);
        if csp = 1 && !last_cs = 0 then (last_cs_rise := k; if !run > 0 && !last_sck = 1 then chit "pin.cs_rise_while_sck_high");
        if csp = 0 && !last_cs = 1 && !last_sck = 1 then chit "pin.cs_fall_while_sck_high";
        if csp = 1 && sckp = 1 then chit "pin.sck_high_while_cs_high";
        if csp = 1 && sckp <> !last_sck then chit "pin.sck_toggle_while_cs_high";
        if csp = 0 && sckp = 1 && !last_sck = 0 then begin
          (* rise: distance from cs fall *)
          let d = k - !last_cs_fall in
          if !first_rise_after_fall then (hb hist_setup (min d 10); if d < 3 then chit "pin.breach.setup<3";
            if d <= 2 then chit "pin.sck_rise_within2_of_cs_fall");
          first_rise_after_fall := false;
          if mosip <> !prev_ui_mosi then chit "pin.breach.mosi_changes_in_rise_cycle"
        end;
        if csp = 1 && !last_cs = 0 then first_rise_after_fall := true;
        if csp = 0 && !last_cs = 1 then begin
          let g = k - !last_cs_rise in hb hist_gap (min g 10); if g < 2 then chit "pin.breach.cs_gap<2"; if g = 2 then chit "pin.cs_gap=2(min)"
        end;
        (* sck phase lengths while cs low *)
        if sckp <> !last_sck then begin
          if csp = 0 then (if !last_sck = 1 then hb hist_h (min !run 12) else hb hist_l (min !run 12));
          run := 1
        end else incr run;
        last_sck := sckp; prev_ui_mosi := mosip; last_cs := csp;
        (* own decode of events *)
        let sck2 = s.(1) and sck3 = s.(2) and csn2 = cs.(1) and csn3 = cs.(2) and mosi2 = mo.(1) in
        let start = csn2 = 0 && csn3 = 1 and end_ = csn2 = 1 && csn3 = 0 in
        let rise = sck2 = 1 && sck3 = 0 && csn2 = 0 && csn3 = 0 in
        (* weird events *)
        if sck2 = 1 && sck3 = 0 && csn2 = 0 && csn3 = 1 then chit "ev.sck_rise_coincident_START";
        if sck2 = 1 && sck3 = 0 && csn2 = 1 && csn3 = 0 then chit "ev.sck_rise_coincident_END";
        if sck2 = 1 && sck3 = 0 && csn2 = 1 && csn3 = 1 then chit "ev.sck_rise_while_cs_high";
        if sck2 = 1 && sck3 = 0 && csn2 = 0 && csn3 = 0 && not !in_frame then chit "ev.rise_not_in_frame";
        if start && !in_frame then chit "ev.start_in_frame(after reset)";
        if start then (in_frame := true; nb := 0; r := 0; f := 0; addr := 0; reads_in_frame := 0; writes_in_frame := 0; txf_writes := 0; rx_states := []; pend_read_rx := false)
        else if end_ then begin
          if !in_frame then begin
            chit "frame.total";
            let n = !nb in
            if n = 8 then chit "frame.poll_1byte"
            else if n < 8 then chit "frame.cut_in_cmd"
            else if n < 24 then chit "frame.cut_in_addr"
            else if !r = 0 && n >= 24 && (n - 24) mod 32 <> 0 then chit "frame.cut_in_write_word"
            else if !r = 1 && n >= 24 && n < 32 then chit "frame.cut_in_dummy";
            if !r = 1 && !pend_read_rx then (chit "frame.cut_between_RXF_read_and_commit"; if Sys.getenv_opt "DBG" <> None then Printf.printf "cut: case %d cyc %d nbits=%d f=%d addr=%04x\n" i k n !f !addr);
            if !r = 1 && n >= 24 && ((n-31) mod 32 <> 0 && (n-32) mod 32 <> 0) && n > 32 then chit "frame.read_cut_mid_word";
            if !writes_in_frame >= 2 then chit "frame.write_burst>=2";
            if !txf_writes >= 2 then chit "frame.TX_burst>=2";
            if !reads_in_frame >= 2 then chit "frame.read_burst>=2";
            if n > 56 + 31 && !r = 0 && !f=1 then chit "frame.write_F1_multiword";
            if !r = 1 then chit "frame.R=1" else chit "frame.R=0";
            if !f = 1 then chit "frame.F=1" else chit "frame.F=0";
            (match !rx_states with
             | l when List.length l >= 2 ->
               let l = List.rev l in
               if List.exists (fun x -> x) l && List.exists (fun x -> not x) l then chit "rxburst.empty_and_nonempty_in_frame";
               if List.for_all (fun x -> x) l then chit "rxburst.all_empty";
               if List.for_all (fun x -> not x) l then chit "rxburst.all_nonempty"
             | _ -> ())
          end;
          in_frame := false
        end
        else if rise && !in_frame then begin
          let j = !nb in
          incr nb;
          if j = 0 then r := mosi2;
          if j = 1 then f := mosi2;
          if j >= 8 && j < 24 then addr := ((!addr lsl 1) lor mosi2) land 0xFFFF
        end;
        (* model step *)
        let o = Chip.step m ~ui_in:ui ~uio_ext:y.uio in
        let b = o.Chip.bus in
        let obs = Chip.observe m in
        ignore obs;
        if b.Chip.write then begin
          let a = b.Chip.addr in
          let nm = regname a in
          chit (Printf.sprintf "W.F%d.%s" !f nm);
          incr writes_in_frame;
          if a >= 0x40 && a < 0x50 then incr txf_writes;
          if a >= 0x40 && a < 0x50 then begin
            let sm = (a - 0x40)/4 in
            let ds = Chip.pio m in
            let fst = Pgsim.fstat ds in
            if sm < sms && (fst lsr (16+sm)) land 1 = 1 then chit "W.TXF_when_full";
            if sm >= sms then chit "W.TXF_absent_SM"
          end;
          if a = 0x008 then (ctrl := b.Chip.wdata land 0xF; if b.Chip.wdata land 0xF0 <> 0 then chit "ctrl.sm_restart"; if b.Chip.wdata land 0xF00 <> 0 then chit "ctrl.clkdiv_restart");
          if a = 0x020 then (hien := b.Chip.wdata land 0xFFF; chit (if !hien <> 0 then "hostirq_en!=0" else "hostirq_en=0"));
          if a = 0x024 then (od := b.Chip.wdata land 0xFF; chit (if !od <> 0 then "pad_od!=0" else "pad_od=0"));
          if a = 0x028 then (chit (if b.Chip.wdata land 0xFFFFFF <> 0 then "sync_bypass!=0" else "sync_bypass=0"); if b.Chip.wdata lsr 24 <> 0 then chit "sync_bypass.hi_bits_set");
          if a >= 0x200 && a < 0x300 then begin
            let sm = (a - 0x200) / 0x40 and off = (a - 0x200) mod 0x40 in
            if sm < sms then begin
            if off = 0x14 then pinctrl.(sm) <- b.Chip.wdata;
            if off = 0x04 then execctrl.(sm) <- b.Chip.wdata land 0x7FFFFF9F;
            if off = 0x18 then begin
              let p = b.Chip.wdata land 1 in
              chit (Printf.sprintf "EXT.PAGE<=%d" p);
              if p <> page.(sm) then chit "EXT.PAGE.change";
              page.(sm) <- p
            end;
            if off = 0x08 then (let fj = (b.Chip.wdata lsr 30) land 3 in chit (Printf.sprintf "SHIFTCTRL.fjoin=%d" fj));
            if off = 0x10 then chit "SM.INSTR_write" end
            else chit "W.absentSM_block"
          end;
          if a >= 0x100 && a < 0x200 then chit (Printf.sprintf "IMEM.W.%s" (if a < 0x100+4*32 then "k<32" else "k>=32"));
          if b.Chip.wdata land 0xFFFF0000 <> 0 && a >= 0x100 && a < 0x200 then chit "IMEM.W.upper_bits_set";
          if a = 0x010 then chit "FDEBUG.clear";
          if a = 0x018 then chit "IRQ.clear";
          if a = 0x01C then chit "IRQ_FORCE"
        end;
        if b.Chip.read then begin
          let a = b.Chip.addr in
          chit (Printf.sprintf "R.F%d.%s" !f (regname a));
          incr reads_in_frame;
          if a >= 0x050 && a < 0x060 then begin
            let sm = (a - 0x50) / 4 in
            pend_read_rx := true;
            if b.Chip.rdata <> 0 then chit "RXF.read_nonzero_head";
            if sm < sms && (Pgsim.fstat (Chip.pio m) lsr (8+sm)) land 1 = 0 then chit "RXF.read_nonempty_fifo(post-step)";
            if sm < sms then begin
              let ds = Chip.pio m in
              (* state AFTER this step; emptiness at read approximate via rdata and fifo *)
              ignore ds;
              rx_states := (b.Chip.rdata = 0) :: !rx_states
            end
          end else pend_read_rx := false;
          if a = 0x02C then chit "PAD_IN.read";
          if a = 0x10 + 0x200 || (a >= 0x200 && a < 0x300 && (a-0x200) mod 0x40 = 4 && b.Chip.rdata lsr 31 = 1) then chit "EXECCTRL.read_bit31_set"
        end;
        if b.Chip.commit then pend_read_rx := false;
        (* shift sync *)
        cs.(2) <- cs.(1); cs.(1) <- cs.(0); cs.(0) <- csp;
        s.(2) <- s.(1); s.(1) <- s.(0); s.(0) <- sckp;
        mo.(2) <- mo.(1); mo.(1) <- mo.(0); mo.(0) <- mosip;
        (* running programs *)
        let pio = Chip.pio m in
        let act = ref false in
        if !ctrl <> 0 then incr enabled_cyc;
        for sm = 0 to sms - 1 do
          if (!ctrl lsr sm) land 1 = 1 then begin
            let d = Pgsim.debug pio sm in
            let st = d.Pgsim.pc lor (d.Pgsim.x lsl 5) lxor (d.Pgsim.y * 7919) lxor (d.Pgsim.isr * 31) lxor (d.Pgsim.osr*17) in
            if prev_state.(sm) <> st then act := true;
            prev_state.(sm) <- st;
            (* pin reading instrs *)
            let ins = d.Pgsim.instr in
            let po = Pgsim.pins_oe pio and pq = Pgsim.pins_out pio in
            let inb = (pinctrl.(sm) lsr 15) land 31 in
            let jmp_pin = (execctrl.(sm) lsr 24) land 31 in
            let pins_read =
              match ins lsr 13 with
              | 1 when (ins lsr 5) land 3 = 1 -> [ ((ins land 31) + inb) land 31 ]
              | 2 when (ins lsr 5) land 7 = 0 -> let cnt = if ins land 31 = 0 then 32 else ins land 31 in List.init cnt (fun q -> (inb + q) land 31)
              | 5 when ins land 7 = 0 -> List.init 32 (fun q -> (inb + q) land 31)
              | 0 when (ins lsr 5) land 7 = 6 -> [ jmp_pin ]
              | _ -> [] in
            List.iter (fun p ->
              if p < 8 && (po lsr p) land 1 = 1 then chit "pinread.own_driven_pad";
              if p < 8 && (!od lsr p) land 1 = 1 && (pq lsr p) land 1 = 1 && (po lsr p) land 1 = 1 then chit "pinread.released_OD";
              if p = 14 then chit "pinread.pin14";
              if p = 15 then chit "pinread.pin15";
              if p = 14 && !hien <> 0 then chit "pinread.pin14.hostirq_claims";
              if p >= 16 && p < 24 && (po lsr p) land 1 = 1 then chit "pinread.inputonly_dir_set";
              if p >= 16 && p < 24 then chit "pinread.inputonly";
              if p >= 24 then chit "pinread.virtual";
              if p >= 8 && p < 14 then chit "pinread.uo_pins8-13") pins_read
          end else prev_state.(sm) <- -1
        done;
        if !act then (incr active_cyc; incr case_active);
        (* pads *)
        let ob = Chip.observe m in
        ignore ob;
        if !hien <> 0 then (let uo = o.Chip.uo_out in if (uo lsr 6) land 1 = 1 then chit "pad.hostirq_high_cycle" else chit "pad.hostirq_en_low_cycle");
        if !od <> 0 && (o.Chip.uio_oe land !od) <> 0 then chit "pad.od_pin_driving_low";
        if !od <> 0 && (Pgsim.pins_oe pio land (Pgsim.pins_out pio) land !od land 0xFF) <> 0 then chit "pad.od_released_cycle";
        if o.Chip.uio_oe <> 0 then chit "pad.any_uio_oe";
        if (o.Chip.uo_out lsr 7) land 1 = 1 then chit "miso.high_cycle"
      end) c.Chip_case.cycles;
    if !case_active > 100 then incr cases_with_active;
    ignore !last_sck
  done;
  let keys = Hashtbl.fold (fun k _ a -> k :: a) tbl [] |> List.sort compare in
  List.iter (fun k -> Printf.printf "%-48s events=%-8d cases=%d/%d\n" k (Hashtbl.find tbl k) (try Hashtbl.find case_tbl k with Not_found -> 0) n) keys;
  Printf.printf "enabled cycles (CTRL nonzero): %d / %d\n" !enabled_cyc !total_cyc;
  Printf.printf "active cycles (some enabled SM changed state): %d / %d = %.1f%%; cases with >100 active cycles: %d/%d\n" !active_cyc !total_cyc (100. *. float !active_cyc /. float !total_cyc) !cases_with_active n;
  let pr name h = Printf.printf "%s:" name; Hashtbl.fold (fun k v a -> (k,v)::a) h [] |> List.sort compare |> List.iter (fun (k,v) -> Printf.printf " %d:%d" k v); print_newline () in
  pr "sck high phase len" hist_h; pr "sck low phase len" hist_l; pr "cs gap" hist_gap; pr "setup(cs fall->first rise)" hist_setup
