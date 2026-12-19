# Final lockstep VCD campaigns (block 6 fix round)

These two campaigns record the shipped-configuration VCD corpus (3 SMs, 64 IMEM words, cuts 1 and
2) from the chip lockstep generator with LCU segments on. Each case is generated, run through the
RTL (cut) and the model, and must pass; a failing case stops the run.

## Code

- Test binary: `hw/test/chiplock/tests/test_chip_lcu.exe`, built at commit `df62e41` (the chip
  generator and the campaign loop are unchanged since `35de245`, which uses `clean_write` for the
  segment writes). The campaign stimulus does not depend on later commits (sweep and coverage
  changes are not used by the campaign loop).
- The binary was copied to a scratchpad before the runs, so later rebuilds do not change it.

## Commands

Build (capped, 1500 MB):

    /home/aryan/protocol-emulator-asic/.claude/orchestrator/capped.sh 1500M \
      /home/aryan/.local/bin/opam exec --switch=polyglot -- dune build --root . -j 4

Campaign A (seed base 30000, cases seeds 30000 to 30299):

    LOCKSTEP_VCD_DIR=<scratch>/vcd_final_a LOCKSTEP_VCD_SHIPPED=1 LOCKSTEP_VCD_CASES=300 \
      LOCKSTEP_VCD_SEED_BASE=30000 \
      capped.sh 1500M <binary>/test_chip_lcu.exe

Campaign B (seed base 31000, cases seeds 31000 to 31299):

    LOCKSTEP_VCD_DIR=<scratch>/vcd_final_b LOCKSTEP_VCD_SHIPPED=1 LOCKSTEP_VCD_CASES=300 \
      LOCKSTEP_VCD_SEED_BASE=31000 \
      capped.sh 1500M <binary>/test_chip_lcu.exe

`<scratch>` is `/tmp/claude-1000/s/923992725553/scratchpad/model-a`, and `<binary>` is that
directory's `bin/` (the frozen copy of the df62e41 binary). Both runs are in the background, one
after the other or at once (each capped at 1500 MB).

The default seed base (30000) is set in `test_chip_lcu.ml`; `LOCKSTEP_VCD_SEED_BASE` overrides it.

## Results

Exit code, wall time, file count and total size of each run:

- Campaign A (seed base 30000): exit 0, 306 files, 648 MB, wall 5707 s.
- Campaign B (seed base 31000): exit 0, 306 files, 652 MB, wall 5735 s.
- Both ran at once, each capped at 1500 MB. The per-case VCD-only mode prints "gate not evaluated".

## Regeneration check

Seeds 30000 and 30001 are regenerated with `LOCKSTEP_VCD_CASES=2 LOCKSTEP_VCD_SEED_BASE=30000` into
a separate directory and compared byte-for-byte with the `vcd_final_a` files of the same case
digest (`cmp`). Result: the regeneration run wrote 8 files (seeds 30000 and 30001, both configs),
all byte-identical to the `vcd_final_a` files (`cmp`).
