open Polyglot_chiplock
let () =
  let n = int_of_string Sys.argv.(1) and sms = int_of_string Sys.argv.(2) and seed0 = int_of_string Sys.argv.(3) in
  let i = ref 0 and res = ref None and cycles = ref 0 in
  while !res = None && !i < n do
    let c = Chip_gen.generate ~seed:(seed0 + !i) ~num_sms:sms () in
    (match Chip_lockstep.run c with
     | Chip_lockstep.Pass { cycles = k } -> cycles := !cycles + k
     | Chip_lockstep.Fail f -> res := Some (!i, f, !cycles + f.Chip_lockstep.cycle));
    incr i
  done;
  match !res with
  | Some (i, f, tot) -> Printf.printf "CAUGHT case %d (after %d total cycles) port %s cycle %d\n" i tot f.Chip_lockstep.port f.Chip_lockstep.cycle
  | None -> Printf.printf "NOT CAUGHT in %d cases (%d cycles) at %d SMs\n" n !cycles sms
