(* The movStatus of a pioasm JSON program reaches the configuration (Pioasm_json.apply_to_config):
   STATUS_SEL and STATUS_N. The program is the shape pioasm writes for `.mov_status txfifo < 1`, the
   form eth_udp_tx uses, and the RX form. Without movStatus the base configuration is kept. *)

let fail fmt = Printf.ksprintf (fun s -> prerr_endline ("FAIL: " ^ s); exit 1) fmt

let program ~mov =
  let mov = match mov with None -> "" | Some m -> Printf.sprintf ",\n  \"movStatus\": %s" m in
  Printf.sprintf
    {|{ "name": "status", "instructions": [ { "hex": "a0c7" } ],
        "wrapTarget": 0, "wrap": 0%s }|}
    mov
;;

let config_of mov =
  let j = Yojson.Safe.from_string (program ~mov) in
  let p = Pioasm_json.parse_program j in
  Pioasm_json.apply_to_config p Pgsim.Config.reset

let () =
  let tx = config_of (Some {|{ "type": "STATUS_TX_LESSTHAN", "n": 1 }|}) in
  if tx.Pgsim.Config.status_rx then fail "TX-less-than set STATUS_SEL to RX";
  if tx.Pgsim.Config.status_n <> 1 then
    fail "TX-less-than: STATUS_N %d, want 1" tx.Pgsim.Config.status_n;
  let rx = config_of (Some {|{ "type": "STATUS_RX_LESSTHAN", "n": 3 }|}) in
  if not rx.Pgsim.Config.status_rx then fail "RX-less-than did not set STATUS_SEL";
  if rx.Pgsim.Config.status_n <> 3 then
    fail "RX-less-than: STATUS_N %d, want 3" rx.Pgsim.Config.status_n;
  let none = config_of None in
  let base = Pgsim.Config.reset in
  if none.Pgsim.Config.status_n <> base.Pgsim.Config.status_n
     || none.Pgsim.Config.status_rx <> base.Pgsim.Config.status_rx
  then fail "no movStatus changed the base status fields";
  (match config_of (Some {|{ "type": "STATUS_SOMETHING", "n": 1 }|}) with
   | _ -> fail "an unknown movStatus type was accepted"
   | exception Failure _ -> ());
  print_endline "pioasm_json movStatus: ok (TX, RX, absent, unknown type rejected)"
;;
