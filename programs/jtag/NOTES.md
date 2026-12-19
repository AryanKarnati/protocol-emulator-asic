# jtag: IEEE 1149.1 TAP controller, host side (own program)

Own program, not from pico-examples. One state machine (SM0), 8 of 32 words, page 0. The program
generates TCK, drives TMS and TDI, and samples TDO. The host (`host.py`) walks the TAP state machine
with TMS sequences: TAP reset, shift IR, shift DR and read IDCODE. The program does not know the TAP
states; it only clocks what the host sends.

## Standard

IEEE Std 1149.1 (JTAG). TMS and TDI are sampled on the rising TCK edge; TDO changes on the falling
edge; the shift registers are LSB first. Test-Logic-Reset is five TMS=1 clocks from any state. IDCODE
is the default data register after reset. Capture-IR loads `01` into the two LSBs of the IR. The clause
numbers are not given here: the standard text was not available to this lane, so these points are from
memory and must be checked against 1149.1 before a write-up cites them.

## Files

- `jtag.pio`: the source. `jtag.pioasm.json` is the official pioasm 2.3.1 output; `jtag.json` is
  pgasm's. The two are identical.
- `jtag.config.json`: the register values for pgsim (below). `jtag.trace`: pgsim output for a
  six-clock TMS sequence, with the directions set by `--init-instr e087`.
- `host.py`: MicroPython host on `sw/host/polyglot.py`. TAP reset, shift IR, shift DR, read IDCODE,
  and a general clock sequence split into transfers of up to 32 clocks.
- `dune`: pgasm, pioasm and trace checks.
- Tests: `sw/host/test/test_prog_jtag.py` with the TAP model in `sw/host/test/tap_model.py` (written
  from the state table of 1149.1, not from the program). The chip is stepped one cycle at a time.

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| TCK | 1 | `uio[1]` | side-set base 1, count 1 (value only, not pindirs). Output. |
| TMS | 2 | `uio[2]` | OUT base 2, count 2 (bit 0) |
| TDI | 3 | `uio[3]` | OUT base 2, count 2 (bit 1) |
| TDO | 16 | `ui_in[0]` | IN base 16, count 1. Input. |

The host sets the directions of pins 1 to 3 at init (`set_pindirs_with_mask(0b1110, 0b1110)`, which
is `set pindirs, 7` with SET base 1 and count 3). These are push-pull outputs; pin 16 stays an input.

Collisions (from the pinctrl fields of each program's config, and the NOTES of the programs without one):

- pins 1, 2: `i2c` (side-set on pins 1 and 2, set and out on pin 0);
- pins 2, 3, 4: `i2c_target` (set and out on pin 2, side-set on pins 3 and 4);
- pin 16: `spi` (MISO, IN base 16), `logic_analyser` (pins 16 to 19), `spi_target` (ui_in 16 to 18).

No collision with `owire` (pin 0), `dmx512` (8, 9), `swd` (4, 5) or `ps2` (6, 7) at the pin level.

## Register configuration (`jtag.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00020000` | 2.0 by default: TCK = 60 MHz / (4 x 2) = 7.5 MHz. Any clkdiv >= 2 |
| PINCTRL | `0x2C280422` | SIDESET count 1 base 1; SET count 3 base 1; OUT count 2 base 2; IN base 16 |
| SHIFTCTRL | `0x000C0000` | OUT right, IN right (the TDO bits end at the top of the ISR), thresholds 32, no autopush or autopull |
| EXECCTRL | `0x00007000` | wrap 0 to 7 |

## Algorithm

One TCK clock is 4 ticks (one tick is clkdiv cycles): low for 2 ticks, high for 2 ticks.

| Step | Ticks | Program |
| --- | --- | --- |
| header | 1 | `pull block`, `out x, 32` (X = clocks - 1; OSR count = 32) |
| clear | 1 | `mov isr, null` |
| clock (per clock) | 4 | `pull ifempty` (low; a new word every 16 clocks), `out pins, 2` (TMS, TDI; low), `in pins, 1` (TCK rises; TDO sampled), `jmp x--` (high) |
| end | 1 | `push block` (TCK falls; the TDO word goes to RX) |

A transfer is 1 header word and one 32-bit word per 16 clocks: up to 32 clocks in 3 TX words. TDO bit
k of the transfer is at `RX >> (32 - n + k)`.

The TAP sees TMS and TDI on each rising edge, so TMS and TDI change during the low phase. The setup
is one tick (1 / (60 MHz / clkdiv)): 33 ns at clkdiv 2. The hold is two ticks (the high phase).

## Host protocol

- `tap_reset()`: `[1,1,1,1,1,0]` on TMS (Test-Logic-Reset, then Run-Test/Idle).
- `shift_ir(value, n)`: TMS `1,1,0,0`, then n data clocks (TMS 1 on the last), then `1,0`. Returns the n
  captured bits.
- `shift_dr(value, n)`: TMS `1,0,0`, then n data clocks, then `1,0`.
- `read_idcode()`: `tap_reset()` then `shift_dr(0, 32)`.
- `clocks(tms, tdi)`: any sequence, split into transfers of up to 32 clocks.
- The host disables the SM while it pushes a transfer and enables it after, so the TAP sees no
  clock between words.

## TCK rates

TCK = 60 MHz / (4 x clkdiv): 7.5 MHz at clkdiv 2, 1.25 MHz at clkdiv 12, 250 kHz at clkdiv 60, down
to 60 MHz / (4 x 65535) for the slowest. clkdiv 1 is not supported: at 15 MHz the half period is two
cycles, which is too short for the synchronised TDO (the sample sees the pin from three cycles back,
chip.md 6.1 and pgsim item 1, so TDO must change at least three cycles before the rising edge).

## Timing (checked)

From the closed loop with the TAP model (`test_prog_jtag.py`):

- TCK period is 4 x clkdiv cycles: 8 at clkdiv 2, 48 at clkdiv 12 (every rising edge checked);
- IDCODE is read back exactly (clkdiv 2 and 12);
- BYPASS: TDO is TDI delayed by one clock, with a 0 first (8 bits, and 40 bits across a transfer boundary);
- the TAP state is Run-Test/Idle after each sequence, and the IR is IDCODE after reset.

## Limits

- 32 clocks per transfer. A longer shift is split by the host; the TAP state is continuous across the split.
- The TDO sample is at the rising edge, with the synchronisers on. A TAP that changes TDO later than
  half a period after the falling edge would be sampled wrong (the chip gives no margin at high rates).
- No pull-ups: TDO and the TAP's outputs are push-pull on the board, so the TAP must drive TDO.
- No boundary-scan instructions beyond what the host sends. The host does not check IR length; it
  shifts the length the caller gives.

## Sources (checked this round)

- Wikipedia "JTAG": Capture-IR loads a fixed value into the IR shift register; the article does not give the `01`
  pattern or a clause number. The `01` in the two LSBs of Capture-IR is from memory (IEEE Std 1149.1). The tests
  check it against the program's own TAP model, which is circular: treat it as unverified until a copy of 1149.1
  is read.
