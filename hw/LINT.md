# Verilator lint, pio_block (block 3)

Command: `verilator --lint-only -Wall --top-module pio_block pio_block.v`, with the file
from `gen_verilog.exe -- pio_block` (IMEM depth 64). Result: 38 warnings, 0 errors. (Verilator
prints "Exiting due to 38 warning(s)" because `-Wall` warnings are fatal. That line is the
summary, not an error.) Block 2 gave 33 under the same flags. The 5 new warnings are the
block 3 ports, listed below. The depth-32 build (`circuit_with ~imem_depth:32`, not a
`gen_verilog` target) gives 36, with 4 engines: the same list, except that `ext0..3` are
unused in bits [31:8] only (the absent-engine sink keeps the ports alive, see below), and
`imem_addr[5]` is unused in full. Block 1 (`polyglot`) gives 8 under the same flags.

## Unused bits and signals (UNUSEDSIGNAL)

| Warning | Source | Why it is acceptable |
| --- | --- | --- |
| `clkdiv0..3[7:0]` (4 warnings, `pio_block`) | `clkdiv` register bits 7:0 | Reserved in RP2040 PIO CLKDIV (datasheet 3.7, SM0_CLKDIV bits 7:0 "Reserved"). The engine takes INT [31:16] and FRAC [15:8] only. |
| `execctrl0`'s `[31,23:18,6:5]` (`sm`) | EXECCTRL bit 31 (EXEC_STALLED, read-only, ignored by contract), bits 23:18 (OUT_EN_SEL, INLINE_OUT_EN: block 2 ignores them, engine.md section 2), bits 6:5 (reserved, datasheet 3.7) | As listed. The bits are part of the RP2040 layout and are deliberately ignored. |
| `shiftctrl[31:30]`, `[15:0]` (`sm`) | Bits 31:30 are FJOIN_RX and FJOIN_TX, which `fifo_join` uses, not the engine. Bits 15:0 are reserved (datasheet 3.7). | Not used by the engine, by design. |
| `ext0..3[31:1]` (4 warnings, depth 64; `[31:8]` at depth 32) | EXT bits above bit 0 (block 3). Only bit 0 (PAGE) is used at depth 64, and nothing at depth 32. | engine.md section 3: "Other bits are ignored." The ports are kept by the absent-engine sink (`pio_block.ml`), which is ORed into `irq` as a constant 0, so that every port survives in Cyclesim for every `num_sms` and depth. At depth 32 the sink reaches only `irq[7:0]`, so bits [31:8] are unused. |
| `imem_addr[5]` (depth 32 only) | The write address bit that depth 32 ignores (engine.md section 3, 9). | As listed. |
| `fdebug_set[23:20,15:12,7:4]` (`pio_block`) | The reserved FDEBUG bits, which have no SM. `fdebug_set` is ANDed with the defined bits of each engine that exists (`pio_block.ml`). | Not in the FDEBUG layout (engine.md section 3), so a set there is ignored. Recorded as a choice in the block 3 report. |
| `vdd` (3 warnings) | A Hardcaml constant `1'b1` that the Verilog backend emits in each module. Nothing reads it after simplification. | Emitted by the library, not from RTL logic. Removing it would mean changing the Hardcaml backend. |
| `_189` (`fifo_join`, 32-bit zero) | The zero constant that Hardcaml emits next to the last storage word, `word_7`, of the 8-word store in `fifo_join.ml`. Probably the default value of that register bank. It has no reader. | Constant with no logic. The word 7 register itself is used (`word_7_en`, `head` mux). |
| `_1027` (`pio_block`, 16-bit zero) | The zero constant emitted next to `imem_63` (the last IMEM word) in `pio_block.ml`, probably the default value of the IMEM register bank. It has no reader. (Block 2 had the same constant beside `imem_31`, as `_784`.) | As for `_189`. The IMEM words themselves are all read by the fetch mux. |
| `execctrl`, `shiftctrl`, `clkdiv` and `vdd` warnings above | Unchanged. | Unchanged. |

These two constants are traced to the register bank they sit next to in the netlist. The exact Hardcaml call that produced them is not confirmed:
the evidence is their position beside the last register of each bank.

## Non-blocking assignment in combinational logic (COMBDLY, 21 warnings)

Hardcaml's Verilog backend writes multiplexers and selects as `always @(*)` blocks that
use `<=`. Each target is assigned once per block, so the simulation result is the same as
with `=`. The block 1 design has the same pattern. Rewriting it would mean changing the
generator, not the design.

## DECLFILENAME

The file holds the `decode` module first, then the others. Nothing depends on the file
name.

# Verilator lint, chip and hostlink (block 3)

Commands: `verilator --lint-only -Wall --top-module chip chip.v`, with `chip.v` from
`gen_verilog.exe chip` (4 SMs, IMEM 64, debug ports), and the same with `hostlink` from
`gen_verilog.exe hostlink`. Verilator 5.055.

| File | Result |
| --- | --- |
| `chip` | 45 warnings, 0 errors (28 COMBDLY, 1 DECLFILENAME, 16 UNUSEDSIGNAL). |
| `hostlink` | 0 warnings. |

The `chip` warnings are the `pio_block` ones above (COMBDLY, the `vdd` constants, and the
unused EXECCTRL, SHIFTCTRL and EXT bits), so nothing new comes from the link, the register
block or the pins.

The top `polyglot` (`src/polyglot.v`, the committed file at `a642729`) gives 45 warnings: 26
COMBDLY, 1 DECLFILENAME and 18 UNUSEDSIGNAL, re-measured in block 4 with Verilator 5.055 and
the same flags. The block 3 numbers were 46 (28/1/17) and were wrong. The top's unused bits
are Hardcaml constants at the top level. The top adds no logic of its own beyond the reset
synchroniser, and its ports match `src/project.v`.

# Verilator lint, chip and top (block 4)

Commands: `verilator --lint-only -Wall --top-module chip chip.v`, with `chip.v` from
`gen_verilog.exe chip` (4 SMs, IMEM 64, debug ports), and `verilator --lint-only -Wall
--top-module polyglot src/polyglot.v`. Verilator 5.055, the same flags as above.

| File | Result |
| --- | --- |
| `chip` | 45 warnings, 0 errors (28 COMBDLY, 1 DECLFILENAME, 16 UNUSEDSIGNAL). Same counts as block 3. |
| `polyglot` (`src/polyglot.v`) | 45 warnings, 0 errors (26 COMBDLY, 1 DECLFILENAME, 18 UNUSEDSIGNAL). The block 3 gate top, `a642729`, gives the same counts. |

Block 4 adds `halt` and `step` to `pio_block`, the step flop and the tick select in `sm`, and
`PAD_INV` in `regs` and `pins`. None of them leaves a new unused signal in `chip`. The absent
engines' `halt` and `step` bits are sunk into the same zero term as the other absent-engine
inputs (`pio_block.ml`), so they stay in the Cyclesim circuit. The 16 UNUSEDSIGNAL warnings are
the list above, with no new entries.

Area (`flow/estimate.sh`, slow corner, pre-layout, synthesis only), block 3 to block 4:

| Target | Block 3 | Block 4 | Change | Flops |
| --- | --- | --- | --- | --- |
| `pio_block1` | 182546.6 um2 | 182488.5 um2 | -58 um2 | 1743 to 1744 |
| `pio_block` | 491538.3 um2 | 491449.6 um2 | -89 um2 | 3396 to 3400 |
| `tt_top` (3 SMs, 32 words) | 380009.3 um2 | 381664.3 um2 | +1655 um2 (+0.44%) | 2779 to 2808 |
| `chip` (4 SMs, 64 words) | 542680.3 um2 | 544566.8 um2 | +1887 um2 (+0.35%) | 3949 to 3980 |

The flop increases are the new registers: `PAD_INV` (23 bits, since bit 15 is not stored),
`DBG_CTRL` HALT (one per present SM), and one step flop per SM.

# Verilator lint, block 5 (LCU)

Verilator 5.055, `-Wall`, the same flags as above. Counts are the warning totals verilator
prints. "Exiting due to N warning(s)" is the summary line, not an error.

| Target (from gen_verilog) | Total | COMBDLY | DECLFILENAME | UNUSEDSIGNAL |
| --- | --- | --- | --- | --- |
| `chip`, lcu = false | 56 | 32 | 1 | 23 |
| `chip`, `--lcu` | 57 | 34 | 1 | 22 |
| `polyglot` (src/polyglot.v, lcu = false) | 55 | 29 | 1 | 25 |
| `polyglot`, `--lcu top --num-sms 3 --imem-depth 64` | 57 | 31 | 1 | 25 |

Block 4 gave 45 for `polyglot` and 45 for `chip`-class builds with the same flags. The new
warnings are these, and none is a logic fault.

- **Unused LCU write port at lcu = false** (3, one per SM module, `sm`): `lcu_wr`, `lcu_wdata`
  and `lcu_reg`. The SM takes them for `lcu = true`, and with `lcu = false` the module ignores
  them. The ports stay so that one SM module serves both builds. A Verilator
  `lint_off UNUSEDSIGNAL` cannot be placed in the generated file, so this is waived here.
- **Unused `dbg_lcu_*` outputs** (the `_NNN[...]` bit groups in `pio_block` and `chip`): the
  20 debug outputs of engine.md section 3 are not connected by the chip or the top, so their
  bits show as unused. They are zero with `lcu = false`.
- **`wmask` (`lcu` module, `--lcu` only, 1 warning)**: a named wire assigned from `crc_step`
  that no expression reads. The logic uses the nets directly, so there is no effect. Removing
  the `-- "wmask"` name in `lcu.ml` would clear it, and it is left for the review of be48468.
- **`vdd` and `DECLFILENAME`**: unchanged from block 4 (see the sections above).
- **COMBDLY**: the Hardcaml backend's `<=` in `always @(*)` blocks, as above.

The chip's virtual-pin bits 24 to 31 are zero with `lcu = false` (lcu.md section 1), checked by
block5_smoke (test P1).
