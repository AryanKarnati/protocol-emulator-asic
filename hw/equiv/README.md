# Random differential benches for the wire-reduction commits

Evidence that a restructured module matches the previous commit cycle for cycle, with random
inputs. This is not a formal proof.

- `gen_sm_tb.py NEW.v OUT.v CYCLES SEED`: bench for module `sm`. Every input is random each
  cycle (including halt and step), with reset pulses. Every output is compared every cycle.
- `gen_chip_tb.py NEW.v OUT.v FRAMES SEED`: bench for module `chip`. Random SPI frames drive
  the host link, with addresses biased to the SM window. Every chip output is compared
  every cycle.
- `rename_mods.py IN.v OUT.v _g`: suffixes the module names (not the wires) of the old Verilog,
  so both versions can be compiled together. The gold module is then `sm_g` or `chip_g`.

How to run (iverilog from the OSS CAD Suite):

    python3 hw/equiv/rename_mods.py OLD.v GOLD.v _g
    python3 hw/equiv/gen_sm_tb.py NEW.v tb.v 1000000 1
    iverilog -g2012 -o sim.vvp tb.v GOLD.v NEW.v && vvp -n sim.vvp

OLD.v and NEW.v come from `gen_verilog top --num-sms 3 --imem-depth 64` (or `chip`) on the two
commits. Success prints `mismatches 0`.

Check that the bench can fail: seed a bug in NEW.v (for example swap the two arms of one
mux) and confirm the run reports mismatches. The ISR/OSR shifter commit's seeded bug gave 432
mismatches in 20,000 cycles.
