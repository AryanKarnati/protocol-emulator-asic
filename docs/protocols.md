# Block 4 contract: Tier 0 protocols, debug and wire reductions

This contract fixes what block 4 builds (PLAN block 4, Dec 10–16). Every Tier 0 protocol runs as a PIO program on the chip and is checked against code that nobody on this project wrote. It plays the role for block 4 that [chip.md](chip.md) played for block 3.

| Lane | Builds |
| --- | --- |
| RTL | HALT and STEP, `PAD_INV`, `HWCFG` version 2 (§2.1 to §2.3). Wire reductions toward a 64-word IMEM (§2.4). Fixes from the other lanes. |
| Model & tests | The same chip changes in `pgsim` and the lockstep. The cocotb protocol tests and sigrok decodes (§5). |
| ISA & tools | The protocol programs, their expected traces and host scripts (§3). The host library additions (§4). |
| Flow & proofs | Proofs and the gate-level subset in CI, the first mutation run, and the formal runner fixes (§6). |

## 1. Sources, in order

1. This document; [engine.md](engine.md) §10 for HALT and STEP; [chip.md](chip.md) §8.1 and §9.2 for `DBG_CTRL`, `PAD_INV` and `HWCFG`.
2. The pico-examples sources at tag `sdk-2.3.1` (`~/.cache/polyglot/pico-examples`), including each program's C init and helper code. "What the host does" for a pico-examples program means what that C code does.
3. The protocol standards: NXP UM10204 for I2C, the WS2812B datasheet's timing table, the usual 8n1 UART framing, and SPI modes 0 to 3 as defined by CPOL and CPHA.
4. The RP2040 datasheet (`~/.cache/polyglot/rp2040.txt`): §3 for PIO, §2.19 `GPIOx_CTRL` for what OUTOVER and OEOVER = INVERT mean.

If two sources disagree, or a source is silent, stop that part and report it. Do not guess.

## 2. Chip changes

### 2.1 HALT and STEP

`DBG_CTRL` (chip.md §8.1): [3:0] HALT is a level, [7:4] STEP is a write-1 pulse. The engine rule is engine.md §10, R16. In short, while HALT is set an SM's ticks come only from STEP writes, one tick per STEP. Forced instructions still run.

### 2.2 `PAD_INV`

`PAD_INV` at 0x03C (chip.md §8.1, §9.2) inverts the output level of program pins 0 to 14 at their pads, and the output enable of `uio[7:0]`. It is the subset of RP2040 `GPIOx_CTRL` OUTOVER and OEOVER that pico-examples programs use:

- `spi.pio` gets CPOL = 1 from `gpio_set_outover(pin_sck, GPIO_OVERRIDE_INVERT)`;
- `i2c.pio` needs `gpio_set_oeover(pin, GPIO_OVERRIDE_INVERT)` on SDA and SCL ("The OE outputs should be inverted in the system IO controls!").

Without `PAD_INV` neither program runs unmodified, and running third-party programs unmodified is the chip's main claim (DESIGN §3, §20). The orchestrator's ruling is in [ai-usage.md](ai-usage.md), block 4 rulings.

### 2.3 `HWCFG` version 2

`HWCFG[31:28]` = 2. For the shipped chip `HWCFG` = `0x20400304`. The host library accepts version 2 and uses `DBG_CTRL` and `PAD_INV` only when the version is at least 2.

### 2.4 Wire reductions (RTL lane, second worker)

The 3-SM chip with a 64-word IMEM did not route: Metal3, the only horizontal layer, was at 92% with a global-route overflow of 15,898; the 3-SM, 32-word chip, shipped until the owner's 64-word ruling, was at 70% (DESIGN §15). USB LS needs the 64 words. This work restructures the RTL to use fewer long wires.

**Rules:**

- **No behaviour change.** No port, register, reset value or cycle timing changes. Every `chip` output and `dbg_*` port is identical in every cycle. Both lockstep harnesses must pass unchanged at 3 SMs with 32 words, 3 with 64 and 4 with 64.
- **One idea per commit**, each with yosys numbers (`flow/estimate.sh`: cell area, flops, the longest path), so each can be measured on its own. The orchestrator measures routing through CI: fail-fast global routing of the 3-SM, 64-word top at 50% density, as in block 3.
- **Goal:** the 3-SM, 64-word top routes with no global-route overflow, and then hardens with the block 3 timing configuration.

**Candidates, in this order:**

1. **A per-SM register read multiplexer.** Today every readable per-SM register (`CLKDIV`, `EXECCTRL`, `SHIFTCTRL`, `ADDR`, `INSTR`, `PINCTRL`, `EXT`, `DBG_X`, `DBG_Y`, `DBG_ISR`, `DBG_OSR`, `DBG_CNT`) is a 32-bit input to one central read multiplexer: about 12 × 32 wires from each SM. Select each SM's word next to that SM from the address bits [5:2], so only one 32-bit word per SM reaches the central multiplexer.
2. **Shared shifting logic inside each SM.** One instruction is never both an `OUT` and a `SET`, and never both an `IN` and an `OUT`. So one pin rotator can serve `OUT`, `SET` and `MOV` pin writes (side-set still needs its own), and one shifter can serve the ISR and the OSR.
3. **Your own findings,** from synthesis numbers. Report them before building anything large. A latch-based IMEM changes timing behaviour, so it needs a contract change first: report, do not build.

## 3. Protocol programs (ISA & tools lane)

Each program has a directory in `programs/` with the block 2 layout (`programs/README.md`): `<name>.pio`, `<name>.pioasm.json`, `<name>.json`, `<name>.config.json`, `<name>.trace`, `NOTES.md` and `dune`. Block 4 adds a MicroPython host script, `host.py`, for each (§4).

Programs from pico-examples are copied **unmodified**, with their licence headers. The configuration and the host script do what the program's C init and helpers do, on this chip's pins. Programs written for this project (marked "own") are documented in `NOTES.md`: the algorithm, the FIFO word formats, the limits, and what happens outside them. A program's FIFO word format is part of its interface: the host script and the cocotb tests take it from `NOTES.md`.

| Program | Source | Pins: program pin (pad) | Clock divider at 60 MHz | Rates to test |
| --- | --- | --- | --- | --- |
| `uart_tx` | pico-examples `uart_tx.pio` (in `programs/` already) | TX 12 (`uo_out[4]`) | 60 MHz / (8 × baud): 65 + 26/256 at 115,200; 7 + 128/256 at 1,000,000 | 115,200 and 1,000,000 baud |
| `uart_rx` | pico-examples `uart_rx.pio`, program `uart_rx` (framing errors raise `irq 4 rel`) | RX 19 (`ui_in[3]`) | as `uart_tx` | as `uart_tx` |
| `spi` | pico-examples `spi.pio`, programs `spi_cpha0` and `spi_cpha1`; CPOL = 1 through `PAD_INV` | SCK 8 (`uo_out[0]`), MOSI 9 (`uo_out[1]`), MISO 16 (`ui_in[0]`) | 60 MHz / (4 × f_SCK): 15 at 1 MHz, 3 at 5 MHz | modes 0 to 3, 8-bit frames, at 1 and 5 MHz |
| `spi_target` | own | SCK 16 (`ui_in[0]`), MOSI 17 (`ui_in[1]`), CS_N 18 (`ui_in[2]`), MISO 10 (`uo_out[2]`) | 1 | mode 0, 8-bit frames, SCK at 1 and 5 MHz |
| `i2c` | pico-examples `i2c.pio`, program `i2c`; the `set_scl_sda` program is an instruction table the host sends through the FIFO, not loaded into IMEM | SDA 0 (`uio[0]`), SCL 1 (`uio[1]`) | 60 MHz / (32 × f_SCL): 18 + 192/256 at 100 kHz, 4 + 176/256 at 400 kHz | 100 and 400 kHz |
| `i2c_target` | own | SDA 2 (`uio[2]`), SCL 3 (`uio[3]`) | the program's choice | 100 and 400 kHz |
| `ws2812` | pico-examples `ws2812.pio` (in `programs/` already) | DATA 13 (`uo_out[5]`) | 60 MHz / (800 kHz × 10) = 7 + 128/256 | 800 kHz, 24-bit GRB |
| `logic_analyser` | after pico-examples `logic_analyser.c`, which builds the one-instruction program `in pins, n` at run time and arms with a forced `wait gpio` | capture 16 to 19 (`ui_in[3:0]`), trigger 16 | 1 and 4 | 4 pins |

Some pico-examples init code uses RP2040 features this chip does not have. Do the closest thing and write it in `NOTES.md`:

- **8- and 16-bit FIFO accesses.** The RP2040 bus replicates narrow writes across the word and reads narrow lanes. The host link moves 32-bit words, so the host script justifies the data itself (for example a byte at [31:24] for a left-shifting autopull of 8).
- **Pull-ups** (`gpio_pull_up`). The chip has none. The board or the testbench provides them.
- **DMA.** The host script reads and writes the FIFOs directly.

**`spi_target` (own).** A mode 0 SPI target: CPOL 0 and CPHA 0, MSB first, 8-bit frames, full duplex.

- While CS_N is high it ignores SCK and MOSI.
- Each received byte goes to the RX FIFO. Each byte sent comes from the TX FIFO.
- If the TX FIFO is empty when a byte starts, it sends a fixed filler byte (documented). It never loses a received byte because of that.
- Each byte is loaded from the TX FIFO at the previous byte boundary (or at enable, or after an abort), because MISO must hold the first bit before the first SCK edge. A word pushed after that boundary is sent from the next byte, so the host pushes a frame's first byte before the frame. (Ruling, 2026-12-08.)
- If the RX FIFO is full, the byte is dropped and RXSTALL is set (engine.md R7).
- MISO holds the first bit before the first rising edge of SCK after CS_N falls, given at least one SCK half-period from CS_N low to that edge. It changes only after falling edges.
- Frames in the tests are whole bytes. Document what a partial byte does.
- The input synchronisers stay on. Give the highest SCK rate the program supports at clock divider 1.

**`i2c_target` (own).** An I2C target with a 7-bit address that the host sets at start-up. It runs on one or two SMs and fits the 32-word IMEM.

- It detects START, repeated START and STOP. Repeated START and STOP need only be detected where UM10204 lets a conforming controller send them: during the first SCL-high after a byte's ACK/NACK clock. A START or STOP inside a byte is a bus error; document what the program does then (not tested). (Ruling, 2026-12-08.)
- It ACKs its own address and ignores every other address (no ACK, no SDA activity) until the next START or STOP.
- **Writes.** It ACKs every data byte and puts it in the RX FIFO, with enough marking for the host to find transfer boundaries.
- **Reads.** It sends bytes from the TX FIFO. It holds SCL low, which stretches the clock, while the TX FIFO is empty, and continues when the host pushes a byte. The controller's NACK ends the read.
- It handles write, then repeated START, then read: the register-read pattern.
- Open-drain uses PINDIRS, `PAD_OD` or `PAD_INV`, whichever the program needs. Document which.
- It may stretch SCL to wait for the host, for example to let the host decide ACK or NACK for the address. Document the host's latency budget.

**Expected traces.** Each program has a `pgsim` trace for a short fixed stimulus, as in block 2. The trace is a regression record, not the correctness check: correctness comes from §5.

## 4. Host library and host scripts (ISA & tools lane)

- `sw/host/polyglot.py` gains:
  - `halt(sm)`, `resume(sm)` and `step(sm, ticks=1)`;
  - a `step_instruction(sm)` that steps ticks until the instruction completes, using `ADDR` and `DBG_CNT`;
  - `set_pad_inv(out_mask, oe_mask)`;
  - acceptance of `HWCFG` version 2, with version 1 still accepted but without `DBG_CTRL` or `PAD_INV`.
- `programs/<name>/host.py` loads the program, configures the SM and pins as the C init does, and offers the C helper functions (for example `putc` and `getc`, or `i2c_write_blocking` and `i2c_read_blocking` from `pio_i2c.c`). It runs on MicroPython with `polyglot.py`. It is tested on a PC against the whole-chip model (`pgsim chip-serve`) through the existing test setup.

## 5. Protocol tests (Model & tests lane)

cocotb tests drive the generated Verilog through the block 3 harness. Programs are loaded and configured over the host link by `cocotbext-spi`'s `SpiMaster`. At the far end of each protocol is a model that nobody on this project wrote:

| Program | Far end | Pass when |
| --- | --- | --- |
| `uart_tx` | `cocotbext-uart` `UartSink` | the received bytes equal the bytes pushed, at both rates |
| `uart_rx` | `cocotbext-uart` `UartSource` | the bytes read from the RX FIFO equal the bytes sent; a bad stop bit raises the program's IRQ flag and no byte is pushed |
| `spi` | an SPI target from `cocotbext-spi` (its target base class if needed) | in all four modes and at both rates, the target receives the bytes pushed, and the bytes read back are the ones the target sent |
| `spi_target` | a second `cocotbext-spi` `SpiMaster` on the protocol pins | full-duplex bytes in both directions at both rates; the filler byte when TX is empty |
| `i2c` | `cocotbext-i2c` `I2cMemory` | a write and then a read back of the same bytes at both rates, using the `pio_i2c.c` sequences |
| `i2c_target` | `cocotbext-i2c` `I2cMaster`, with the two fixes below | writes reach the RX FIFO; reads return the TX bytes, with SCL stretched while TX is empty; another address gets no ACK; write, repeated START, read works |
| `ws2812` | sigrok's `rgb_led_ws281x` decoder, and a decoder written from the WS2812B datasheet timing table | colours match; every high and low time is within the datasheet tolerance |
| `logic_analyser` | the testbench drives a known pattern after the trigger | the captured words equal the pattern |

**`I2cMaster` fixes for `i2c_target` (ruling, 2026-12-08).** cocotbext-i2c 0.1.2's `I2cMaster.recv_bit` reads SDA before it raises SCL, so it samples a target's ACK while SCL is still low, and clock stretching cannot delay that sample. UM10204 §3.1.3 says data is valid while SCL is high, and §3.1.9 says a controller waits while a target stretches SCL. A conforming controller therefore samples after SCL is high. Its bit timing (half bit, then `_bit_t` with SCL high, then half bit) also makes the real SCL period twice the nominal one.

The `i2c_target` tests use a subclass in `test/` that (1) samples SDA after SCL is seen high, and (2) sets its bit time so SCL really runs at 100 and 400 kHz. The subclass is written from UM10204, and the deviation from upstream is stated in its docstring. `i2c` (the chip as controller) still uses the upstream `I2cMemory`.

Also:

- **Directed chip tests** of HALT, STEP and `PAD_INV`, with expected values from chip.md and engine.md §10.
- **sigrok-cli decodes.** The UART, SPI and I2C tests write a VCD, and sigrok-cli's `uart`, `spi` and `i2c` decoders must decode the same bytes. This is a second decoder no AI wrote. CI installs sigrok-cli with apt. Locally, use an AppImage, extracted if FUSE is missing.
- **Open-drain lines** in the testbench are a wired AND of every driver with a pull-up.
- **A gate-level subset.** Mark one short test per protocol family (UART, SPI controller mode 0, I2C controller write, WS2812) for the gate-level run. The marked set must finish in a few minutes with `GATES=yes`.
- **Firewall.** Expected values come from the far-end models, the protocol standards and the contracts. They never come from `pgsim`, the RTL or the traces. The programs, their `NOTES.md` and the host scripts are what is under test, so you may read them.

The block 3 lockstep work (Model & tests, first worker):

- add HALT, STEP and `PAD_INV` to `pgsim` and the chip model (`HWCFG` version 2);
- generate HALT and STEP writes and `PAD_INV` settings in both lockstep generators;
- add a 3-SM, 64-word configuration to the chip lockstep, which is the check for §2.4;
- fix the block 3 finding that the generator rarely reads a non-empty RX FIFO.

## 6. Flow & proofs

1. **Proofs in CI.** The FIFO, clock-divider and host-link proofs run in the `formal` workflow on every push. Report which properties each runs and how long.
2. **Gate-level subset in CI.** The `gl_test` job runs the §5 subset on the hardened netlist.
3. **First mutation run.** Run mcy on `gen_verilog chip` with 3 SMs and 32 words. Use two test benches: the cocotb suite, and the Verilator lockstep (`hw/test`). Record the kill rate for each and overall, and list the survivors by location and kind. The orchestrator decides which survivors need tests.
4. **Formal runner fixes** (block 3 follow-up):
   - the preflight checks that each mutant changes the net it is meant to change;
   - a kill by a slice proof names the assertion that failed.

## 7. Firewalls

- **RTL workers** never read `sw/pgsim/`, `hw/test/` or `test/`.
- **Model & tests, lockstep worker:** never reads `hw/*.ml`. It may read `hw/*.mli` and run the generated Verilog.
- **Model & tests, protocol tests worker:** never reads `hw/*.ml`, `src/polyglot.v` or `sw/pgsim/`.
- **ISA & tools workers** may use `pgsim` and `pgasm`. They never read `hw/*.ml` or `test/`.
- **Checkers** stay on the same side as the work they check.

Failures go to the owning lane as a test name, a stimulus and the values seen, never as code from the other side.

## 8. Exit checks (Tier 0 complete, Dec 16)

1. Every program in §3 passes its §5 test at the listed rates on RTL in CI. The gate-level subset passes in CI.
2. sigrok-cli decodes the UART, SPI and I2C VCDs to the same bytes.
3. Every program: pgasm output equals pioasm output, the `pgsim` trace is committed, and `host.py` passes on a PC.
4. HALT, STEP and `PAD_INV`: both lockstep harnesses pass with the generators exercising them, with 0 mismatches, and the cocotb directed tests pass.
5. The FIFO, clock-divider and host-link proofs and the gate-level subset are green in CI.
6. The first mutation kill rate and the survivor list are in [ai-usage.md](ai-usage.md).
7. Wire reductions: the lockstep passes, and the 3-SM, 64-word routing result is in DESIGN §15, whether or not 64 words fit.

## 9. Block 6: 10BASE-T UDP transmitter (ISA & tools lane)

| Program | Source | Pins: program pin (pad) | Clock divider at 60 MHz | Rate | Instructions |
| --- | --- | --- | --- | --- | --- |
| `eth_udp_tx` | own | TD+ 6 (`uio[6]`), TD- 7 (`uio[7]`, TX_DIFF) | 1 (6 cycles per bit) | 10 Mbit/s Manchester, NLP, end pulse (300 ns, secondary sources) | 32 (one page) |

- Frame: Ethernet II, IPv4 and UDP to the broadcast MAC and 255.255.255.255, built and streamed by
  `sw/host/ethernet.py`. The program sends the preamble, SFD and FCS (CRC-32, zlib-compatible).
- Host protocol: each frame waits for the previous frame's done IRQ (flag 0), presets LCU_CRC, then
  streams. The next frame is not started until the program has polled the TX FIFO (about 0.56 ms),
  so frames are not back to back on the wire; the 10 Mbit/s line is not sustained across frames.
- Host link within a frame: 15 MHz SCK, TX FIFO joined to 8 words, burst top-ups; `cs_gap` up to 18
  cycles passes at 1514 bytes. 10 MHz does not sustain. Measured in
  [programs/eth_udp_tx/NOTES.md](../programs/eth_udp_tx/NOTES.md).
- Host latency margin: with the default `burst_send` (depth 8, top-up at 4 free words) on the
  15 MHz link, at least 3 words stay in the TX FIFO, about 576 cycles (9.6 us) of line time. So a
  host has about 9.6 us between a level read and its burst. `send()` (one word per transaction)
  and `burst_send(min_room=6)` run the FIFO dry. All three results are identical on the RTL
  (cocotb, exact-timing link at cs_setup 3) and on `pgsim chip-serve`, transaction by transaction
  (`test/test_eth_diff.py`).
- Tests: `sw/host/test/test_eth_tx.py` (frame builder, host handshake, and wire) and `sw/pgsim/test`
  (`eth_tx_wire`, the committed trace in `programs/eth_udp_tx/eth_udp_tx.trace`).
- Contract notes: the CRC preset (`LCU_CRC` written before each frame) keeps the preamble out of the
  CRC without a `set lcu` mid-frame. This is a host rule, and [NOTES.md](../programs/eth_udp_tx/NOTES.md) gives the value.
- Unverified: the IEEE 802.3 clause numbers and the 300 ns end pulse are from memory and secondary
  sources; see NOTES.md, "Standards".

## 10. USB low-speed device (block 6)

`programs/usb_dev` (usb_rx on SM0 and SM1, page 0, 32 of 32; usb_tx on SM2, page 1, 30 of 32) and `sw/host/usbdev.py`: a
vendor-class, EP0-only USB 1.1 low-speed device. Details, cuts and the FIFO formats are in
`programs/usb_dev/NOTES.md`. EP1 and the keyboard are cut (no scheme fits); PID check bits are not
verified. Pins: D+ 4, D- 5, ARMED 8, TAG 9, constant 0 on 13. IRQ 2 = reply now, IRQ 3 = the host
ACKed our DATA, IRQ 4 = a NAK was sent. The firmware re-stages a DATA packet that the host did not ACK
(same toggle), applies SET_ADDRESS only after its status stage is ACKed, and SM2 drops one staged word when
it ACKs a SETUP or OUT (the level is then below 4: NAK). SET_ADDRESS is applied on the ACK of its status stage, or 1 ms after the ZLP left (9.2.6.3). Replies start 116 to 139 cycles after the host EOP (bound 80 to 260, USB 2.0
7.1.18.1). Documented limits: a SETUP token without data swallows the next retry; a SETUP whose last
two bytes equal the CRC16 of the first six hangs. A data packet whose payload begins 00 00 is cut after two bytes by SM1 and looks like a zero-length packet (same mechanism as the 0xE439 case, no supported request hits it: USB 2.0 Table 9-3 and 9-4). The firmware carries RX words across passes (PC check, 2 ms age limit). Tests: `sw/host/test/test_usbdev.py`.

## 11. Block 7: own protocol programs 1 to 5 (ISA & tools lane)

Five programs the chip was not designed around, written from the specs (not from pico-examples). Each is in `programs/<name>/` with `NOTES.md` (algorithm, spec sections, pins, IMEM, clock divider, rates and limits), a `dune` check (pgasm = pioasm JSON, pgsim trace) and a MicroPython `host.py`. Tests are in `sw/host/test/`, against an independent model of the other side of each protocol, written from the spec, not from the program. The chip is stepped one cycle at a time, except where noted in "Hidden time" below.

| Program | Spec (source used) | Pins: program pin (pad) | Clock at 60 MHz | Words (of 32) | Host tests |
| --- | --- | --- | --- | --- | --- |
| `owire` | 1-Wire, AN126 standard speed (not reached this round; see Sources) | DQ 0 (`uio[0]`) | clkdiv 60: 1 us tick; read sample 13 us after the fall | 32 | 8 |
| `dmx512` | ANSI E1.11 transmitter, 250 kbit/s, 8N2 (Wikipedia DMX512 timing table; ESTA PDF returned 403) | DI 8 (`uo_out[0]`), DE 9 (`uo_out[1]`) | clkdiv 15: 4 MHz tick, 16 ticks per 4 us bit | 22 | 18 |
| `jtag` | IEEE 1149.1 TAP controller, host side (Wikipedia JTAG article for the state behaviour) | TCK 1 (`uio[1]`), TMS 2 (`uio[2]`), TDI 3 (`uio[3]`), TDO 16 (`ui_in[0]`) | 60 MHz / (6 x clkdiv); default clkdiv 2 is 5 MHz; TDO margin 5 x clkdiv - 4 cycles (100 ns at clkdiv 2); clkdiv 1 unsupported | 9 | 9 |
| `swd` | ARM SWD, ADIv5 (IHI 0031 not reachable; RP2040 datasheet section 2.3.4 checked, no packet values; values from memory) | SWCLK 4 (`uio[4]`), SWDIO 5 (`uio[5]`) | 60 MHz / (4 x clkdiv); clkdiv 2 is 7.5 MHz | 20 | 8 |
| `ps2` | IBM PS/2 device link layer (Adam Chapweske, "The PS/2 Mouse/Keyboard Protocol", read this round) | CLK 6 (`uio[6]`), DATA 7 (`uio[7]`) | clkdiv 300 (5 us tick); 35 us phases, 70 us period, 14.3 kHz | 25 | 24 |

Totals: host tests `test_prog_owire.py` 8, `test_prog_dmx512.py` 18, `test_prog_jtag.py` 9, `test_prog_swd.py` 11, `test_prog_ps2.py` 24. Models: `owire_model.py`, `tap_model.py`, `swd_target.py`, `ps2_host_model.py`.

**DMX512 transmitter limits (fixed this round).** A transmitter sends BREAK of at least 92 us and a mark after break (MAB) of at least 12 us; a receiver must accept 88 us and 8 us (Wikipedia DMX512, Timing table). The program now sends BREAK 96.5 us and MAB 12.5 us (50 ticks; the start bit is 15 ticks and the two stop bits 33 ticks together, slot pitch 44.0 us). The tests check these values exactly. The ESTA PDF (tsp.esta.org) returned HTTP 403 to automated fetch, so the clause number is not cited.

**PS/2 device (redesigned after the independent check).** The program is the link layer and the host is the keyboard. The host pushes ready-made 11-bit frames (start, 8 data bits, odd parity, stop, as pindirs); the program clocks them out with DATA changing 15 us after CLK rises (20 us before it falls), CLK 35 us high and 35 us low (14.3 kHz), and CLK high for at least 55 us before a frame (Chapweske: 5 us minimum, 5 to 25 us, 30 to 50 us, 50 us). It checks CLK once per bit; if the PC holds it low (inhibit) the frame is aborted at any bit and sent again, whole, after the release. If DATA is also held low (request to send), the 10 bits of the command (data, parity, stop) are clocked in and pushed raw, the 11th clock is the ACK (DATA low while CLK is high), and the aborted frame follows. The host checks the parity and answers (0xFA, 0xFE on a bad parity, 0xFA then 0xAA to 0xFF, and the rest of Chapweske's command set in `host.py`). 25 words in one page (the first draft was 42; the earlier answer-everything version was 32).

**DMX512 break to break.** E1.11 needs at least 1204 us from break to break (secondary sources: OpenLighting wiki, Microchip DMX app note); short packets back to back were about 350 us. The program now holds DI high 1282.75 us after the last slot (22 words), so any packet is at least 1.39 ms break to break; a full universe refreshes at 41.7 packets per second. Tests cover 1, 3, 4, 23, 24 and 512 channels.

**Other fixes in this round (independent check findings).** `swd`: the turnaround after the target is a released clock, because a target holds its last bit to the clock's rising edge; the target model does the same and the test asserts that host and target never drive SWDIO together (S1). `jtag`: the `in` now follows the rising edge, so TDO is sampled at the edge: TCK is 60 MHz / (6 x clkdiv), the margin is 5 x clkdiv - 4 cycles (100 ns at the default clkdiv 2, 65 ns over the worst real TAP), and the TAP model has a clock-to-out parameter (S2). `owire`: read sample 13 us after the falling edge; the slave model releases 30 us after the fall and sigrok's `onewire_link` prints no warnings. `dmx512`: the back-to-back tests for slot counts mod 4 were checked against the old `pull ifempty` placement (stop bit 1): two of them (4 and 512 slots, both multiples of 4) fail on it and pass on the fix.

**Pin collisions.** The five programs do not collide with each other. Against earlier programs (from the pinctrl fields of their configs, and from the NOTES of those without one):

- `owire` pin 0 is `i2c`'s set and out pin.
- `jtag` pins 1 and 2 are `i2c` side-set pins; pins 2, 3 and 4 are `i2c_target`'s set, out and side-set pins. TDO pin 16 is `spi`'s MISO, `logic_analyser`'s capture pin 16 and `spi_target`'s `ui_in[0]`.
- `swd` pins 4 and 5: `i2c_target` (pin 4), `lcu_usb_tx` (SET 4 count 2), `usb_dev` (`uio[4:5]`), `eth_udp_tx` (`uio[4:7]`).
- `ps2` pins 6 and 7: `eth_udp_tx` (`uio[6:7]`).
- `dmx512` pins 8 and 9: `spi` SCK and MOSI, and `usb_dev`'s `uo_out[0:1]`.

**Which can run together.** All ten pairs of the five programs are pin-disjoint. Page fit limits the rest (each program fits one 32-word page; two share a page only if the word sums are at most 32). `owire` (32) takes a page alone, and `ps2` (25) as well: with `jtag` it is 34 words, with any other program more. `dmx512` (22) and `jtag` (9) share a page (31); `jtag` and `swd` (20) share a page (29); `dmx512` with `swd` (38) does not. Any two of the five run together on the two pages. Triples: `dmx512` + `jtag` + `swd` (pages 31 + 20), `owire` + `jtag` + `dmx512` (32 + 31), `owire` + `jtag` + `swd` (32 + 29). `ps2` with others: `ps2` alone on a page, plus one page with at most 32 words: `ps2` + `dmx512` + `jtag` (25 + 31) and `ps2` + `swd` + `jtag` (25 + 29). The three SMs bound the set at three.

**Hidden time (what the tests can and cannot see).** Each host FIFO or register frame advances the chip by 344 cycles, which the bus model does not observe (measured with `chip.cycle()` in this round: the same 344 cycles for `active(0)`, `put` and `active(1)`). What this does to the tests:

- `jtag`: the enable frame is clean. A six-clock transfer shows all 12 TCK edges to the stepper after `active(1)` (measured). The TAP tests step every cycle from the enable on.
- `ps2`: the earlier version lost the first falling edge inside the enable frame (observed). The tests step every cycle from `init` and make no host call in the middle of a timed transmission; a host call (a push or a read) costs 344 cycles between frames, when the bus is idle.
- `swd`: the SM is disabled while the host pushes, as for `jtag`; the enable frame is the same pattern (not separately measured).
- `owire`: no per-cycle stepper is used for the host calls in this lane: a register access costs 344 cycles inside the transport, which no stepper can split; the tests lane runs a real-time cocotb slave against the chip netlist, which covers that case. The host pushes while the SM may be mid-slot, so a put can hide up to 344 cycles (5.7 us) of a slot start from the slave model. The slave-model tests passed, and the timing tests read the pgsim VCD for the whole run (not the model), so they are unaffected. This was not measured for the owire slot start; treat it as open.
- `dmx512`: the decoder reads the pgsim VCD with the FIFO words scheduled by `--at` (absolute cycles). No bus model, so no hidden time.

**Sources and what is still from memory.**

- 1-Wire (`owire`): the AN126 timing values (reset 480 us, presence sample, write and read slot lengths) come from memory. The Analog Devices copy did not answer during this round. Not verified.
- DMX512: verified against the Wikipedia DMX512 timing table (secondary); ESTA E1.11 itself returned 403. Clause numbers not cited.
- JTAG: Wikipedia's JTAG article says Capture-IR loads a fixed value but does not give the `01` pattern or a clause number. The `01` in the two LSBs is from memory; the tests check it against the program's own TAP model, which is circular.
- SWD: the ADIv5 values (line reset of 50 or more cycles, the 16-bit switch 0xE79E, request bytes 0xA5 and 0xA9, ACK 001/010/100, and the data phase after WAIT or FAULT) are from memory. IHI 0031 is not reachable through the fetch tools here (the page gives only the title). The RP2040 datasheet (pip-assets PDF) describes the SW-DP in general terms and gives none of these values. Not verified.
- PS/2: every rule (frame, timings, inhibit, request to send, ACK, command set) is from Adam Chapweske's pages (burtonsys.com mirror). The IBM Technical Reference was not reached.

**Chip limits hit.** `ps2` uses side-set for CLK as pindirs. The side-set polarity is inverted from intuition: `side 1` drives the pin, and with open drain a driven pin reads low. Side-set on `pindirs` works through the host library: `program_from_pgasm_json` reads `sideset.pindirs` and `sm.init` sets EXECCTRL bit 29. An earlier note in this lane said the opposite; that was wrong. The `ps2` tests drive CLK through `pindirs` with `sm.init` and the program JSON alone (7 pass), which is the repro. `jtag` at clkdiv 1 is too fast for the three-cycle input synchroniser; `swd` likewise. `owire` uses all 32 words of its page. `ps2` uses 25 words; no chip limit was hit.

## 12. CAN 2.0A bus node (Tier 2)

`programs/can_node` (can_tx on SM0 and can_ack on SM2, page 0, 26 + 6 of 32 words; can_rx on SM1,
page 1, 32 of 32; 64 of 64 words in all) and `sw/host/can.py`: a classical CAN node, base frames,
11-bit identifiers, DLC 0 to 8, at 500 kbit/s and 125 kbit/s (the same programs; SM clkdiv 1 or 4,
LCU PERIOD 1920 x div). Programs and host code only, no chip change. Details, FIFO formats and
the limits are in `programs/can_node/NOTES.md`.

- **Arbitration.** SM0 sends the frame bit by bit (the LCU stuffs) and reads the bus at 75 percent
  of each bit. A sent-recessive, read-dominant bit in the arbitration field is a lost arbitration:
  the node releases the bus and SM1 receives the winner's frame; any other mismatch is a bit error.
  A frame starts only on an idle bus: 11 recessive bits after the CRC delimiter's ACK slot, i.e.
  ACK delimiter, EOF and the 3-bit intermission (Interframe space; ISO 11898-1 bus integration). SM0 reads the bus on every pass of its 420 tick wait and cancels the start on a dominant level: it never drives a blind SOF.
- **ACK.** SM1 raises IRQ 5 for a good frame that is not ours (TXING, pin 9, is low); SM2 drives
  pin 11 dominant for exactly one bit in the ACK slot. For our own frame the host reads the ACK slot
  in the own-frame stream: recessive is an ACK error.
- **Pins.** TX 11 (uo_out[3]), RX 20 (ui_in[4]), TXING 9. IRQ 4 = go (host, `REG_IRQ_FORCE`),
  IRQ 5 = acknowledge, IRQ 6 = bus idle. Pin 11 is dominant from reset until SM0 starts (board
  hazard, see NOTES).
- **No error flags, no extended frames, no error counters going passive or bus off.** Receive errors
  (stuff, CRC, form) are detected and reported to the host, and the frame is not acknowledged.
- **Timing.** The receiver samples at 50 percent and resynchronises on every edge (unlimited SJW);
  the transmitter compares at 75 percent. Instruction count: 26 + 6 + 32.
- **Tests.** `sw/host/test/test_can_node.py` against `can_model.py`, an independent second node on a
  wired-AND bus (own CRC, stuffing, arbitration, ACK).
