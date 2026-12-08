# SRAM macro research: `RM_IHPSG13_1P_512x32`

Research for the block 3 SRAM call (DESIGN §12, PLAN block 3, chip.md §8.4). Section 0 records the hardening trial and the call; sections 1 to 6 are the research that came before it.

## 0. Trial result and call (2026-12-08): dropped

The trial ran on branch `b3-trial-sram` (3 SMs, 32-word IMEM, `sram` = true, the block 3 timing config), through the stock `tt-gds-action@ttihp27a`. Each run stopped at a new step:

| Run | Commit | Stopped at | Cause | Change for the next run |
| --- | --- | --- | --- | --- |
| 1 | 280a302 | `Verilator.Lint` | `MODMISSING`: the `MACROS` entry had no Verilog view, so the linter had no module | `src/sram_bb.v`, a port-only `(* blackbox *)` module, as the macro's `vh` |
| 2 | e51502e | `OpenROAD.CheckMacroInstances` | "No macro instance i_sram found": flattening names it `u_polyglot.i_sram` (the `polyglot` instance in `project.v`) | That name in `MACROS.instances` and `PDN_MACRO_CONNECTIONS` |
| 3 | 329a836 | `OpenROAD.GeneratePDN` | PDN-0008: the default 10 µm `PDN_HORIZONTAL_HALO` overlaps 114 rows; the limit is about 2.08 µm | `PDN_HORIZONTAL_HALO` 2 |
| 4 | 802c1c0 | `OpenROAD.GeneratePDN` | PDN-0232/0233: the macro grid "does not contain any shapes or vias" | none possible in the stock flow (below) |
| 5 | 692b7ac | `OpenROAD.IRDropReport` (step 57) | fit-only run with the macro unpowered: placement, routing, the routing DRC check and post-route STA all ran; IR drop then failed on connectivity | skip the IR-drop report |
| 6 | 1370f5a | none: all 72 flow steps ran, then the job exited 1 | fit-only run; the LVS, PDN and Magic DRC counts below come from the unpowered macro and its abstract | — |

**Why run 4 cannot be fixed in the stock flow.** The tile PDN is one layer of Metal4 stripes (`FP_PDN_MULTILAYER` 0). LibreLane's `pdn_cfg.tcl` defines a macro grid that connects `PDN_VERTICAL_LAYER` to `PDN_HORIZONTAL_LAYER`, and with no horizontal stripes it has nothing to build, so pdngen fails. Without the macro grid, the stdcell stripes still do not reach the macro's Metal4 supply columns: run 5 reported `u_polyglot.i_sram/VDD!` and `VDDARRAY!` unconnected (PSM-0039). The walkthrough project (`kdp1965/ihp-um-janestreet-prism`, read from its `main` branch on 2026-12-07) does three things that the stock action cannot:

- a copy of `pdn_cfg.tcl` without the macro grid (`PDN_CFG`);
- a custom step, `Project.ExtendPowerStripes`, substituted after `OpenROAD.GeneratePDN`, which runs the tile stripes across the macro onto its supply columns (plus four more `Project.*` steps for keep-outs, diodes and macro cells);
- hardening on its own machines with that custom flow, and submitting the GDS through `tt-gds-action/custom_gds`, so CI runs only precheck and GL.

Its real `config.json` also differs from §3's summary: `FP_MACRO_VERTICAL_HALO` 0.48, `RUN_MAGIC_DRC` 0, `ERROR_ON_PDN_VIOLATIONS` 0, `ERROR_ON_ILLEGAL_OVERLAPS` 0 and `RUN_KLAYOUT_DRC` 1 with the CMOS5L deck.

**Fit (run 6: macro placed, supply pins unconnected).** Compared with main at 26fade8, the same 3/32 chip without the macro:

| | Main, no SRAM | With SRAM, unpowered |
| --- | --- | --- |
| Utilisation (cells and macro over the core) | 41.45% | 48.53% |
| Standard-cell area | 500,769 µm² | 506,611 µm² |
| Setup worst slack, typical / fast / slow | +2.05 / +6.96 / −6.70 ns | +2.43 / +7.41 / −6.08 ns |
| Hold worst slack, fast corner | +0.08 ns | −0.14 ns |
| Max slew violations, typical / slow | 0 / 51 | 27 / 127 |
| Max cap violations | 0 | 17 |
| Magic DRC errors | 0 | 115,357 |
| LVS errors | 0 | 4 (the unconnected supply pins) |

The macro fits: utilisation stays under the 55% gate, and routing finishes with no routing DRC errors. Setup moves within the run-to-run spread. It would still need work: a hold violation at the fast corner (hold was report-only in this run), new slew and cap violations, and the Magic DRC count (the walkthrough turns Magic DRC off and relies on KLayout; this run did not run KLayout DRC, and precheck was not reached).

**Call: drop the SRAM** (ruling 8 in `docs/ai-usage.md`). The shipped chip keeps the 4 + 4 register FIFOs. Bringing the macro back needs a custom LibreLane flow with a stripe-extension step, hardened locally and submitted as a custom GDS, and it would compete for the routing that the 64-word IMEM and the LCUs need.
Sources are pinned by commit. The walkthrough details in §3 came through a summarising fetch and
still need checking against the page before any config is used.

## 1. Availability for the CI PDK (answer first)

**Yes, the macro is in the `ihp-sg13cmos5l` PDK tree, not only `ihp-sg13g2`.**

At both IHP-Open-PDK commits in play, `ihp-sg13cmos5l/libs.ref/sg13cmos5l_sram` is a **symlink** to
`../../ihp-sg13g2/libs.ref/sg13g2_sram`, so the CMOS5L PDK gets the same files, with the same blob
hash (`39b7bae9a81ac42304e3dc37b2c77f5d723f325a`):

- `e73adb4045731ddec21634146d536380057f6a26` (the commit pinned in `flow/estimate.sh`). Symlink
  verified via the GitHub contents API.
- `2bbec755dc67ca3db0261c3d6163e15735d66710` (the commit the walkthrough says Tiny Tapeout's precheck
  pins). Symlink verified, and the 512x32 LEF is present.

The DRC deck the walkthrough names is present at e73adb4: `ihp-sg13cmos5l/libs.tech/klayout/tech/drc/ihp-sg13cmos5l.drc`.

**Not verified:** which IHP-Open-PDK commit `tt-gds-action@ttihp27a` with LibreLane `3.1.0.dev4`
actually installs for `ihp-sg13cmos5l`. The action does not pin it in `tt-support-tools`. Both commits
above contain the macro, so the answer holds for either. The cell-level check is the first CI run with
the macro in `MACROS`.

**Shuttle use:** the walkthrough is a Jane Street TT CMOS5L project that uses this macro
(`ihp-um-janestreet-prism`). The DESIGN appendix cites `urish/ttihp-sram-test`, which I did not read.
So a TT IHP shuttle can use it. The first real test is the hardening run.

## 2. Exact module, ports and tie-offs

Source: `ihp-sg13g2/libs.ref/sg13g2_sram/verilog/RM_IHPSG13_1P_512x32_c2_bm_bist.v` at e73adb4.

**The module name is `RM_IHPSG13_1P_512x32_c2_bm_bist`.** DESIGN §12, chip.md §8.4 and the block 3
PLAN text say `RM_IHPSG13_1P_512x32`. That name does not exist in the PDK (no file or module has it).
chip.md §8.4 and DESIGN §12 now use the full name (main 6c4d48b).

```verilog
module RM_IHPSG13_1P_512x32_c2_bm_bist (
    A_CLK, A_MEN, A_WEN, A_REN, A_ADDR[8:0], A_DIN[31:0], A_DLY, A_DOUT[31:0], A_BM[31:0],
    A_BIST_CLK, A_BIST_EN, A_BIST_MEN, A_BIST_WEN, A_BIST_REN, A_BIST_ADDR[8:0],
    A_BIST_DIN[31:0], A_BIST_BM[31:0]);
```

| Port | Dir | Width | Use in block 3 |
| --- | --- | --- | --- |
| `A_CLK` | in | 1 | the `clk` |
| `A_MEN` | in | 1 | macro enable: 1 for a read or write |
| `A_WEN` | in | 1 | write enable (with `A_MEN`) |
| `A_REN` | in | 1 | read enable (with `A_MEN`) |
| `A_ADDR` | in | 9 | word address, `j` of chip.md §8.4 |
| `A_DIN` | in | 32 | write data |
| `A_BM` | in | 32 | **write mask, 1 = write that bit** (core model: `memory <= (mem & ~BM) \| (DIN & BM)`). Tie to all ones for full-word writes. |
| `A_DLY` | in | 1 | **tie to `1'b1`.** The model prints an error and `$stop`s in simulation if it is not 1. |
| `A_DOUT` | out | 32 | read data, registered (1-cycle read latency) |
| `A_BIST_*` | in | | **tie off:** `A_BIST_CLK = 0`, `A_BIST_EN = 0`, `A_BIST_MEN = 0`, `A_BIST_WEN = 0`, `A_BIST_REN = 0`, `A_BIST_ADDR = 9'h0`, `A_BIST_DIN = 32'h0`, `A_BIST_BM = 32'h0` |

BIST enable selects `A_BIST_BM` over `A_BM` inside the core model, so `A_BIST_EN = 0` is what makes
`A_BM` the mask. `A_BM` is not a BIST pin, so it must not be tied off to zero. A zero mask would make
every write a no-op.

## 3. Physical files, config and walkthrough settings

The walkthrough is Ken Pettit's IHP SRAM integration page:
https://kdp1965.github.io/ihp-um-janestreet-prism/ihp_sram_macro.html

**Paths** (relative to `$PDK_ROOT/$PDK/`, pinned at e73adb4):

- LEF: `ihp-sg13g2/libs.ref/sg13g2_sram/lef/RM_IHPSG13_1P_512x32_c2_bm_bist.lef`
  (reached as `libs.ref/sg13cmos5l_sram/lef/...` on CMOS5L). Verified: `SIZE 416.64 BY 191.34`, pins on Metal2 and Metal4.
- GDS: `libs.ref/sg13cmos5l_sram/gds/RM_IHPSG13_1P_512x32_c2_bm_bist.gds` (walkthrough; file existence in the g2 listing at e73adb4 not checked separately).
- Liberty, slow: `libs.ref/sg13cmos5l_sram/lib/RM_IHPSG13_1P_512x32_c2_bm_bist_slow_1p08V_125C.lib`. Verified in the g2 tree at e73adb4.
  Typical: `..._typ_1p20V_25C.lib`. Fast: `..._fast_1p32V_m55C.lib`.
- Verilog model: `ihp-sg13g2/libs.ref/sg13g2_sram/verilog/RM_IHPSG13_1P_512x32_c2_bm_bist.v` (plus `RM_IHPSG13_1P_core_behavioral_bm_bist.v`).
- CDL: `libs.ref/sg13cmos5l_sram/cdl/RM_IHPSG13_1P_512x32_c2_bm_bist.cdl` (walkthrough).

**`config.json`, as the walkthrough gives it (not checked against the page text):**

- `MACROS` entry key `RM_IHPSG13_1P_512x32_c2_bm_bist` with `gds`, `lef`, `spice` (CDL) and the three
  `lib` corner files mapped to `nom_typ_1p20V_25C`, `nom_fast_1p32V_m40C` and `nom_slow_1p08V_125C`.
  The walkthrough's `nom_fast_1p32V_m40C` key points at the `m55C` file, which is a naming mismatch the
  recipe should look at, not copy.
- Placement: `"location": [x, y]` and `"orientation"` fixed. The walkthrough's values
  (`[3.36, 3.78]`, `"FS"`) are for its own floorplan, not for the 8x4 die. The 8x4 die is
  1724.16 × 710.64 µm (DESIGN Appendix A), so the position must be chosen fresh.
- PDN, Metal4 only: `FP_PDN_MULTILAYER: 0`, `FP_PDN_VWIDTH: 2.1`, `FP_PDN_VSPACING: 3.52`,
  `FP_PDN_VPITCH: 44.96`, `FP_PDN_VOFFSET: 6.15`. The current `config.json` has `FP_PDN_VPITCH: 50.0`
  and `FP_PDN_VWIDTH: 2.1`, so the pitch and offset must be changed together with the macro position.
- Routing obstructions on Metal2, Metal3 and Metal4 over the macro box.
- Supply: two `PDN_MACRO_CONNECTIONS` lines per instance, mapping `VDD!` and `VDDARRAY!` to `VPWR`/`VGND`,
  with `VSS!` to `VGND`.
- Halo: `FP_MACRO_HORIZONTAL_HALO: 2` (µm).
- Checks: `RUN_KLAYOUT_DRC: 1` with `pdk_dir::libs.tech/klayout/tech/drc/ihp-sg13cmos5l.drc`. The template
  sets `RUN_KLAYOUT_DRC: 0` and `RUN_KLAYOUT_XOR: 0`, so these change. Magic DRC off and illegal-overlap
  error off (the walkthrough accepts 22 overlaps on VDD columns).

**Unverified:** every walkthrough config value in this section came through a summarising fetch, not the page text, and none was checked against a primary source. The file list, the module name and the liberty corners were checked against the IHP-Open-PDK commits.

**Open items on this section:** the walkthrough says the PDK's SRAM is "as the Tiny Tapeout precheck
expects". I did not confirm that. Its exact `config.json` text needs a direct check before the RTL or
flow lane copies any of it.

## 4. Timing and area

**Access (slow corner, verified from the liberty):** `A_DOUT` `rising_edge` from `A_CLK`:

- cell rise: 6.38 ns at the smallest input slew and load; 6.55 ns at 0.0064 pF load and 0.0288 ns slew;
  up to 6.69 ns at the heaviest index. Fall is 0.05 to 0.1 ns less.
- So the slow-corner access is **about 6.4 ns** at realistic loads. DESIGN §12's "6.45 ns worst-case"
  is a fair figure.
- Typical corner (verified): 3.81 ns rise, 3.75 ns fall. Matches DESIGN's "3.85 ns typical".

**Area (verified from LEF):** `416.64 × 191.34 µm` = 79,720 µm².

| Measure | µm² | Share of the 8x4 die (1,225,257 µm²) |
| --- | --- | --- |
| macro | 79,720 | 6.51% |
| macro with a 2 µm halo each side (420.64 × 195.34) | 82,168 | 6.71% |

The core is the die less the margins, so the share of the core is a little higher than these. The
margins were not computed. DESIGN §15's SRAM budget is "0.10 mm²" including the streamer, so the macro
alone is within it.

Timing budget: 6.4 ns access in a 16.67 ns cycle leaves about 10 ns for the address/mux and the
streamer path. Setup and hold on `A_ADDR`/`A_DIN`/`A_WEN` to `A_CLK` are in the liberty but were not
extracted here.

## 5. Recipe for the RTL lane (block 3 trial only)

The macro is trial only (chip.md §8.4), behind the `sram` parameter, and it is not in the lockstep.

```ocaml
(* In hw/regs.ml or a small hw/sram.ml, only when sram = true. Names are checked: *)
let sram ~clock ~enable ~write ~read ~addr ~wdata ~wmask =
  let outs =
    Hardcaml.Instantiation.create ~instance:"i_sram" ()
    ~name:"RM_IHPSG13_1P_512x32_c2_bm_bist"
    ~inputs:[
      "A_CLK", clock;
      "A_MEN", enable;
      "A_WEN", write;
      "A_REN", read;                  (* write and read must not both be high *)
      "A_ADDR", addr;                 (* 9 bits *)
      "A_DIN", wdata;                 (* 32 bits *)
      "A_BM", wmask;                  (* 32 bits; ones for a full-word write *)
      "A_DLY", vdd;                   (* constant 1 *)
      "A_BIST_CLK", gnd;
      "A_BIST_EN", gnd;
      "A_BIST_MEN", gnd;
      "A_BIST_WEN", gnd;
      "A_BIST_REN", gnd;
      "A_BIST_ADDR", zero 9;
      "A_BIST_DIN", zero 32;
      "A_BIST_BM", zero 32;
    ]
    ~outputs:[ "A_DOUT", 32 ]
  in
  Map.find_exn outs "A_DOUT"
```

- `Instantiation.create` takes `?instance`, `~name`, `~inputs` and `~outputs` (checked against the installed
  `hardcaml/instantiation.mli`). The code above is a sketch: the labelled-argument order, the `A_REN`
  choice and the `Map.find` need the RTL lane to check. The `A_REN` write-or-read choice is the RTL
  lane's to make, but a write and a read must not both be enabled in the same cycle.
- The Hardcaml `Instantiation` output is a plain module instance. For the Verilator/lockstep circuit,
  `sram = false` keeps it out. For `gen_verilog` with `sram = true`, the module has no definition in
  `src/`, so the macro comes from the PDK at hardening.
- The `A_DLY` pin must be `1`. The model `$stop`s otherwise.
- The read address, enable and data timing must follow §8.4: a write in cycle t is seen by reads from
  cycle t + 1, and the read is registered, so `A_DOUT` is valid one edge after the request.

## 6. Trial plan

1. **Baseline first.** Harden the 4-SM top with `sram = false`. Record utilisation, slow-corner setup slack
   at 16.67 ns and the GDS result, with the metrics step. This is the no-SRAM gate.
2. **SRAM trial.** A second branch with `sram = true`, the `MACROS` entry, a fixed placement, the PDN and
   obstruction settings from §3, the `ihp-sg13cmos5l` DRC deck, and `A_DLY` and BIST tied off as in §2.
   Check: the macro is placed inside the die with the halo clear; PDN connects; the KLayout DRC passes;
   precheck passes; gate-level sim with the macro's behavioural model.
3. **Decide.** Pass if the trial's utilisation stays at or below 55%, its slow-corner setup slack at
   16.67 ns is at least 0, and it passes precheck (DESIGN §12: drop it if it does not pass precheck by
   the end of week 3). If it fails, drop it, which is the first step in the PLAN fallback order.
4. **Record** the area, timing and pass/fail for the SRAM call (PLAN block 3, chip.md §13.5).

## Sources

- IHP-Open-PDK at e73adb4045731ddec21634146d536380057f6a26: `ihp-sg13g2/libs.ref/sg13g2_sram/{lef,lib,verilog}/`,
  `ihp-sg13cmos5l/libs.ref/sg13cmos5l_sram` (symlink), `ihp-sg13cmos5l/libs.tech/klayout/tech/drc/ihp-sg13cmos5l.drc`.
- IHP-Open-PDK at 2bbec755dc67ca3db0261c3d6163e15735d66710: `sg13cmos5l_sram` symlink and the 512x32 LEF.
- Walkthrough: https://kdp1965.github.io/ihp-um-janestreet-prism/ihp_sram_macro.html (summarised, not checked line by line).
- Walkthrough project, read directly on 2026-12-07: https://github.com/kdp1965/ihp-um-janestreet-prism (`src/config.json`, `src/pdn_cfg.tcl`, `.github/workflows/gds.yaml`).
- LibreLane 3.1.0.dev4 `librelane/scripts/openroad/common/pdn_cfg.tcl` (the macro grid at its end).
- `~/.cache/polyglot/tt-support-tools/tech.py` (`IHPCmos5lTech`, `tt_corner`), and `.github/workflows/test-harden.yaml`.
- DESIGN.md §12, §13, §15, Appendix A and B; docs/chip.md §8.4, §13.
- Hardcaml `instantiation.mli` from `~/.opam/polyglot`.
