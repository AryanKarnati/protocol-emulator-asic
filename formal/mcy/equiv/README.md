# Equivalence triage of mcy survivors

Checks whether a surviving mutant of the Polyglot chip is sequentially equivalent to the unmutated
chip, using ABC's `dsec` on BLIF netlists. Used by the 3 SMs / 64 words mcy run
(`formal/mcy/REPORT.md`).

Files:

- `blif.sh NETLIST TOP OUT.blif [w]`: Yosys flow to a BLIF (`read_verilog -sv`, `hierarchy`,
  `proc`, `flatten`, `async2sync`, `synth`, `dfflegalize` to plain DFFs, `techmap`, `abc -g AND`).
  The fourth argument `w` puts the top module `chipw` (from `wrapw.v`) over the chip, so only the
  shipped pins are compared.
- `wrapw.v`: the pins-only wrapper (`uio_in`, `rst_n`, `clock`, `ui_in`, `uo_out`, `uio_out`,
  `uio_oe`) around the chip.
- `make_ref.sh REF_NETLIST WORKDIR`: builds the two reference BLIFs (all outputs, and pins only).
- `dsec_one.sh ID MUTANT_NETLIST WORKDIR`: runs `dsec` on the full outputs; if that is not
  EQUIV, runs it on the pins only. Prints `ID FULL=<verdict> PINS=<verdict|skipped>`. Verdicts
  are EQUIV, NOT_EQUIV, TIMEOUT or UNKNOWN. `DSEC_LIMIT` (seconds, default 1500) bounds each run.
- `sample.py SUMMARY N SEED OUT`: stratified random sample of the survivors (by module, at least
  one per module with survivors; fixed seed).
- `run_sample.sh [N] [SEED] [DSEC_LIMIT]`: the whole sample: sample, reference, regenerate each
  mutant netlist from the mcy database (`build/project/mutate_one.sh`), `dsec` four in parallel
  under an overall cap (`CAP`, default 10800 s).

Caveats (read before using a verdict):

1. Asynchronous resets are converted to synchronous (`async2sync`). A difference that only shows
   up under an asynchronous reset edge is not seen.
2. Both designs start from the zero initial state (`dsec` with the flops at 0). `dsec` only
   proves equivalence from that state, and does not prove that differences unreachable from reset
   are absent. A NOT_EQUIV result can be an unreachable state, and an EQUIV is only for
   sequences from the zero state.
3. `dsec` runs on the full outputs first. A pins-only EQUIV is weaker: the mutant is equivalent
   only at the shipped pins, so its debug ports may differ. Those mutants are not counted as
   equivalent in the full sense.
4. TIMEOUT is not a verdict. It is counted with the not-equivalent results in the sample
   estimate, as "not proven equivalent".
5. The 3/32 evidence from the earlier checker (5 proven equivalent ids: 267, 65, 191, 138 full and
   300 pins-only; 62 not proven) is prior evidence about the 3/32 netlist only. The ids in this
   directory's runs are for the 3/64 netlist, and do not carry over.
