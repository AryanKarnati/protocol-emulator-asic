# protocol-emulator-asic

**Polyglot** is an entry for the Jane Street × Tiny Tapeout Protocol Emulator ASIC competition. It puts three protocol engines on IHP 130 nm (8×4 Tiny Tapeout tiles, 60 MHz). The engines' instruction set is binary-compatible with RP2040 PIO. A program assembled by the official `pioasm` runs on the chip unchanged, so the existing PIO program ecosystem works on day one. Protocols nobody planned for are a new PIO program, not a new chip.

![Polyglot top-level block diagram](docs/img/polyglot-top.svg)

## What is on the chip

| | |
| --- | --- |
| Engines | 3 state machines, RP2040 PIO instruction set (all 9 instructions, side-set, delays, autopush/autopull, IRQ, EXEC, forced instructions) |
| Program memory | 64 words, shared, with a 32-word page select per SM (`EXT.PAGE`) |
| FIFOs | 4-word TX and RX per SM, joinable |
| Pins | 8 bidirectional, 7 output-only and 8 input pins (three inputs are shared with the host link). Output inversion on every output-capable pin (`PAD_INV`); direction inversion and open-drain on the bidirectional ones (`PAD_OD`) |
| Host link | SPI-style register interface: program load, configuration, FIFO access, debug readback of PC/X/Y/ISR/OSR |
| Debug | per-SM HALT and single STEP (`DBG_CTRL`) |
| Identity | `HWCFG` = `0x20400304` (version 2, 3 SMs, 64 words, FIFO depth 4) |

Register map and pinout: [docs/chip.md](docs/chip.md). Engine semantics, cycle by cycle: [docs/engine.md](docs/engine.md).

## Protocols

The programs in [programs/](programs/) are mostly upstream `pico-examples` sources, assembled byte-identically to the official `pioasm`. They include:

- UART TX and RX;
- SPI controller (CPHA 0 and 1; CPOL through `PAD_INV`);
- I2C controller;
- WS2812;
- a logic analyser.

There are also two targets written for this chip: an SPI target (CPHA 0 and 1, up to 5 MHz) and an I2C target (100 and 400 kHz, with clock stretching). Each has a host script.

The Line Coding Unit (CRC, bit stuffing, line codes) is the next block, followed by USB low-speed and 10BASE-T programs ([docs/PLAN.md](docs/PLAN.md)).

## How it is verified

Several independent checks, each against a reference that was not derived from the RTL:

- **Instruction set:**
  - The `pgasm` assembler matches `pioasm` on a 36-program corpus and on all 65,536 instruction words.
  - The RTL decoder is checked exhaustively: 65,536 words × 11 side-set configurations.
- **Lockstep against an independent model:**
  - `pgsim` is an OCaml model of the chip, written from the specification by workers who never read the RTL. Constrained-random lockstep compares the RTL cycle by cycle against it.
  - At engine level, 2,000 random cases at 3 and 4 SMs.
  - At chip level:
    - 2,000 random host-driven cases at each of 3/32, 3/64 and 4/64, about 108 million cycles, with 0 mismatches;
    - 500 more at the shipped 3/64 on the final RTL and generator.
    
    Seeded bugs (chip mutants) must be caught by the CI run.
- **Formal:** SymbiYosys proofs of the FIFOs, the clock divider and the host link run on every push ([formal/PROPERTIES.md](formal/PROPERTIES.md)). Formal mutants must be killed.
- **Protocol tests:**
  - 80 cocotb tests drive the real top-level. The far ends are `cocotbext-uart`, `cocotbext-spi` and `cocotbext-i2c` bus models and a WS2812B decoder written from the datasheet.
  - Bit rates and timing are measured on the pins against nominal values.
  - 12 of the tests are also decoded from the pins by `sigrok-cli`.
  - A subset runs at gate level on the hardened netlist.
- **Mutation testing:** an `mcy` run puts 299 one-net bugs into the shipped chip. The benches catch 215 of them (71.9%), or about 75% once mutants that change no output are left out. See [formal/mcy/REPORT.md](formal/mcy/REPORT.md).
- **Silicon reference (pending):** [silicon-ref/](silicon-ref/) captures the same programs on a real RP2350 PIO and compares the pin traces with the model, cycle by cycle. It has not run on a board yet.

Hardening (LibreLane through the Tiny Tapeout action) passes precheck at 46% utilisation. Setup is met at 60 MHz at the typical and fast corners, and hold at all three. The slow corner (1.08 V, 125 °C) reaches about 42 MHz, and closing it is scheduled work ([DESIGN.md](DESIGN.md) §15).

## Built with AI

AI tools wrote all the code, the tests and the documentation, under the direction of the project owner. Claude Haiku workers did the work in parallel lanes. Claude Sonnet checkers reviewed each lane. An orchestrator merged only what passed. Lanes are firewalled: the workers writing the model and the tests never read the RTL, and the RTL workers never read the tests or the model. That keeps the checks independent. Every task, check and finding is logged in [docs/ai-usage.md](docs/ai-usage.md), and commits carry co-author trailers.

## Running it

| What | Command |
| --- | --- |
| Build, unit tests, lockstep | `dune test --root .` (OCaml, Hardcaml) |
| Regenerate the shipped Verilog | `dune exec --root . --display=quiet hw/bin/gen_verilog.exe > src/polyglot.v` |
| cocotb tests on the top-level | `cd test && make -B` (gate level: `make -B GATES=yes`) |
| Formal proofs | `make -C formal prove` |
| Host library tests | `cd sw/host && python3 -m pytest test` |

## Documents

- [COMPETITION.md](COMPETITION.md): rules, deadline and judging.
- [DESIGN.md](DESIGN.md): the architectures considered and the full Polyglot specification.
- [docs/PLAN.md](docs/PLAN.md): the build plan, in eight blocks.
- [docs/third_party.md](docs/third_party.md): PIO programs written by other people (pico-extras, Adafruit CircuitPython PIOASM, MicroPython), run unmodified, with every result.
- [docs/chip.md](docs/chip.md), [docs/engine.md](docs/engine.md), [docs/protocols.md](docs/protocols.md): the contracts the RTL, the model and the tests are written against.
- [sw/host/README.md](sw/host/README.md): the MicroPython host library that drives the chip from the demo board's RP2350.

Status: block 4 of 8 (Tier 0 protocols) is complete. The submission deadline is January 18, 2027.
