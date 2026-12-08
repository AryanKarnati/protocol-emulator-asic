# logic_analyser: capture four pins with one `in` instruction

## Source

- `logic_analyser.pio`: **own** program. pico-examples `pio/logic_analyser/logic_analyser.c` builds the
  one-instruction program `in pins, n` at run time (`pio_encode_in(pio_pins, pin_count)`, added with
  `pio_add_program`), so there is no `.pio` upstream. This file is that program written out, with
  n = 4. Its header says where the idea comes from (Copyright (c) 2020 Raspberry Pi (Trading) Ltd.,
  BSD-3-Clause, the upstream C file's licence).
- `logic_analyser.pioasm.json`: official pioasm 2.3.1 output for `logic_analyser.pio`.
- `logic_analyser.json`: pgasm output. Must equal `logic_analyser.pioasm.json`.
- `logic_analyser.config.json`: the fixed configuration of the trace.
- `logic_analyser.trace`: pgsim trace.
- `host.py`: the host side (block 4). Mirrors `logic_analyser_init`, `logic_analyser_arm` and the
  decoding in `print_capture_buf`. See "Host script".

## Pins and rate (protocols.md 3)

Capture pins 16 to 19 (`ui_in[3:0]`), trigger on pin 16. The divider is 1 or 4 (the table's rates). The
trace uses 1. The host test runs at 1.

## Fixed configuration (`logic_analyser.config.json`)

| Setting | Value | Why |
| --- | --- | --- |
| Clock divider | 1 (`clkdiv` 0x00010000) | One sample per tick |
| PINCTRL | 0x00080000 | IN_BASE 16. No OUT or SET use (the program is `in`). The C code's `pio_get_default_sm_config()` leaves the rest 0 |
| SHIFTCTRL | 0x800D0000 | FJOIN_RX (8 deep), IN shifts right, autopush at the default threshold of 32 (`bits_packed_per_word(4)` = 32) |
| EXECCTRL | from the JSON | Wrap to itself: the one instruction |

Stimulus, as passed to `pgsim_cli`:

- `--init-instr 2090`: the forced `wait 1 gpio 16`, which the host arms as `pio_encode_wait_gpio(1, 16)`
  (`logic_analyser_arm`). It is executed before the first sample.
- `--pins` at cycles 100, 110, ..., 250: pads 16 to 19 take the values `(k × 5) & 0xF` at pattern step k,
  with pattern step 0 (all low) at cycle 100. Step 1 (cycle 110) has pin 16 high, which releases the trigger.
- `--cycles 300 --trace`.

## What the trace shows

The forced WAIT holds the SM until pin 16 goes high (cycle 110). Then `in pins, 4` samples every tick.
The summary reads `rx=8` and `stall=rx_full`: eight words (64 samples) fill the joined RX FIFO, and the SM
stops at the next push, so no sample is lost or overwritten. The rest of the samples are the stall.

## Host script (`host.py`)

- **Capture word.** `in pins, 4` with a right shift and autopush at 32 bits. Eight samples per word. Sample
  `s` of pin `p` is bit `4 s + p` of the capture, counted in 32-bit words. `LogicAnalyser.decode` follows the
  C code's `print_capture_buf` indexing (`bit_index = pin + sample * pin_count`, left-justified records).
- **Arm** (`logic_analyser_arm`): `active(0)`, drain the RX FIFO (the C code clears the FIFOs), `restart()`
  (SM_RESTART: the input shift counter returns to 0), a forced `wait` on the trigger (`wait_gpio(level, pin)`
  = `0x2000 | level << 7 | pin`), `active(1)`.
- **DMA.** The C code moves the RX FIFO into the capture buffer with DMA. The host reads the FIFO word
  by word (`capture(n)`), which is slower but loses nothing as long as it keeps up: a full FIFO stalls the SM.
- **Pins.** The pin direction is not set by the C code (inputs by reset), so the host does not set it.
- **Pins per capture.** Only `pin_count` 4 is supported, the program's `in pins, 4`. A different count needs a
  different `.pio` (the C code builds it at run time, which the host does not do).
- **Deviations.** The FIFO clear is a drain (no `pio_sm_clear_fifos` on the chip). `pio_add_program` and the
  program's offset are the chip's `load`. No `pio_remove_program_and_unclaim_sm`.

## Tests

`sw/host/test/test_prog_ws2812_la.py`.

- `decode` against the bit positions of a known word (samples 0 to 7 of the 4 pins).
- `wait_gpio` encodings (`WAIT 1 GPIO 16` = 0x2090, `WAIT 0 GPIO 19` = 0x2013).
- **Against `pgsim chip-serve`**: the pins are driven one pattern step per cycle with `ext`, starting with the
  trigger. The capture is read after the pattern. The first captured sample is the one after the trigger tick,
  so the pattern is found from its second step (or a later one, allowing the input path's latency).

## Regenerate the trace

```
cd programs/logic_analyser
pgsim --program logic_analyser.json --config logic_analyser.config.json --init-instr 2090 \
      --pins 100:0 --pins 110:327680 ... --cycles 300 --trace > logic_analyser.trace
```
The `--pins` list is in `dune`.
