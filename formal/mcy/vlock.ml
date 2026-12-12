(* vlock CASE_FILE DUT_COMMAND: replays one chip case (docs/chip.md section 11) on the whole-chip
   model and on a Verilator model of the chip netlist, and compares them cycle by cycle with the
   rules of Chip_lockstep.run. The only difference from the Cyclesim lockstep is the RTL side,
   which is a child process (DUT_COMMAND) speaking this line protocol:

     child -> VDUT                 header:   "PORTS name1 name2 ..."  (every output port)
     parent -> child               "R"          reset (rst_n low, no clock)
     parent -> child               "C ui uio"   one cycle: pins applied, pad rule of chip.md
                                                9.2, outputs settled, then
     child -> parent               "V v1 v2 ..." the outputs in PORTS order, hex, before the edge
     child then clocks the design once.

   Exit 0: every compared port of every cycle agrees. Exit 1: a mismatch (printed with its cycle,
   port, model and RTL values). Exit 2: a bench error (no case, child closed or bad protocol,
   or a port the model compares is missing from the netlist). *)

open Polyglot_chiplock

let die code fmt =
  Printf.ksprintf
    (fun s ->
      prerr_endline s;
      exit code)
    fmt
;;

let () =
  if Array.length Sys.argv <> 3 then die 2 "usage: vlock CASE_FILE DUT_COMMAND";
  let c = Chip_case.normalise (Chip_case.read_file Sys.argv.(1)) in
  let num_sms = c.Chip_case.num_sms and imem_depth = c.Chip_case.imem_depth in
  let dout, din, _derr = Unix.open_process_full Sys.argv.(2) (Unix.environment ()) in
  let send s =
    output_string din s;
    flush din
  in
  let recv () =
    try input_line dout with
    | End_of_file -> die 2 "DUT closed its output"
  in
  let names =
    match String.split_on_char ' ' (recv ()) with
    | "PORTS" :: ns -> Array.of_list (List.filter (fun s -> s <> "") ns)
    | _ -> die 2 "DUT sent no PORTS header"
  in
  let index = Hashtbl.create (Array.length names) in
  Array.iteri (fun i n -> Hashtbl.replace index n i) names;
  let vals = ref [||] in
  let value name =
    match Hashtbl.find_opt index name with
    | None -> die 2 "port %s is not an output of the DUT netlist" name
    | Some i -> !vals.(i)
  in
  let module M = (val Chip_lockstep.chip_model : Chip_lockstep.MODEL) in
  let m = M.create ~num_sms ~imem_depth ~lcu:true ~cut1:true ~cut2:true () in
  (* The DUT starts in reset, as Chip_lockstep's Cyclesim does at creation. *)
  send "R\n";
  if recv () <> "ok" then die 2 "DUT did not acknowledge reset";
  let n = Array.length c.Chip_case.cycles in
  let result = ref None in
  let k = ref 0 in
  while Option.is_none !result && !k < n do
    let y = c.Chip_case.cycles.(!k) in
    if y.Chip_case.rst
    then (
      M.reset m;
      send "R\n";
      if recv () <> "ok" then die 2 "DUT did not acknowledge reset")
    else (
      let mobs = M.observe m in
      send (Printf.sprintf "C %d %d\n" y.Chip_case.ui y.Chip_case.uio);
      let line = recv () in
      (match String.split_on_char ' ' line with
       | "V" :: vs ->
         let arr = Array.of_list (List.filter (fun s -> s <> "") vs) in
         if Array.length arr <> Array.length names
         then die 2 "DUT sent %d values for %d ports" (Array.length arr) (Array.length names);
         vals := Array.map (fun s -> int_of_string ("0x" ^ s)) arr
       | _ -> die 2 "bad DUT reply to a cycle: %s" line);
      let robs = List.map (fun (name, _) -> name, value name) mobs in
      let rbus =
        Chip_lockstep.mask_bus (List.map (fun n -> n, value n) Chip_lockstep.bus_names)
      in
      match List.find_opt (fun (name, v) -> List.assoc name robs <> v) mobs with
      | Some (name, v) ->
        result :=
          Some
            (Chip_lockstep.Fail
               { cycle = !k; port = name; model = v; rtl = List.assoc name robs })
      | None ->
        let out_m = M.step m ~ui_in:y.Chip_case.ui ~uio_ext:y.Chip_case.uio in
        let mbus = M.bus_ports out_m in
        (match List.find_opt (fun (name, v) -> List.assoc name rbus <> v) mbus with
         | Some (name, v) ->
           result :=
             Some
               (Chip_lockstep.Fail
                  { cycle = !k; port = name; model = v; rtl = List.assoc name rbus })
         | None -> ()));
    incr k
  done;
  (* Closing the process ends the child: it sees end of input and exits. *)
  let _status = Unix.close_process_full (dout, din, _derr) in
  match !result with
  | Some (Chip_lockstep.Fail f) ->
    print_endline (Chip_lockstep.describe f);
    exit 1
  | Some (Chip_lockstep.Pass _) -> assert false
  | None ->
    Printf.printf "PASS %d cycles\n" n;
    exit 0
;;
