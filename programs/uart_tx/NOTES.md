# uart_tx: 8n1 UART transmit

## Source

- `uart_tx.pio`: unmodified copy of `pio/uart_tx/uart_tx.pio` from raspberrypi/pico-examples,
  tag `sdk-2.3.1` (commit `0d62f75bafc2c8120d3276c3343d1a9195e909e9`, as recorded in
  `sw/pgasm/test/corpus/MANIFEST.md`). BSD-3-Clause header kept; licence text in
  `programs/LICENSE.pico-examples.TXT`.
- `uart_tx.pioasm.json`: official pioasm 2.3.1 output, `pioasm -o json uart_tx.pio uart_tx.pioasm.json`
  (oracle built from pico-sdk tag `2.3.1`).
- `uart_tx.json`: pgasm output, `pgasm uart_tx.pio > uart_tx.json`. Must equal `uart_tx.pioasm.json`.
- `host.py`: the host side (block 4), mirrors `uart_tx_program_init`, `uart_tx_program_putc` and
  `uart_tx_program_puts` from `pio/uart_tx/uart_tx.pio`'s C block. See "Host script" below.

## Pins and divider (protocols.md 3)

TX is program pin 12 (`uo_out[4]`). The divider is 60 MHz / (8 × baud). The trace uses 1,000,000 baud
(7 + 128/256). The host runs 115,200 (65 + 26/256) and 1,000,000 as well.

## Fixed configuration (`uart_tx.config.json`)

| Setting | Value | Why |
| --- | --- | --- |
| Clock divider | 7.5 (`clkdiv` 0x00078000) | 1,000,000 baud: 8 ticks per bit at 7.5 sysclk per tick = 60 cycles per bit |
| PINCTRL | 0x4410318C | SIDESET_COUNT 2 (one pin plus the enable bit), SET_COUNT 1, OUT_COUNT 1, and SIDESET, SET and OUT bases all 12 |
| SHIFTCTRL | reset (0x000C0000) | OUT shifts right, no autopull. The C code also sets FJOIN_TX (8 deep). The trace does not join, which is enough for two bytes. |
| EXECCTRL | from the JSON | Wrap, and SIDE_EN from `optional` |

Stimulus, as passed to `pgsim_cli`:

- `--init-instr e001` (`set pins, 1`): line high before the run, as the C SDK does.
- `--init-instr e081` (`set pindirs, 1`): pin 12 is an output.
- `--tx 0xa5 --tx 0x5a`: two bytes in the TX FIFO before enable.
- `--cycles 1400 --trace`: one line per sysclk cycle, `cycle pad` (pads in hex), and a summary.

## What the trace shows

A frame is 10 bits of 60 cycles, so 600 cycles. The first frame's start bit falls at cycle 68 and the
second at cycle 668. The trace was decoded with an independent 8n1 decoder (not committed; the same
method as `decode_uart` in `sw/host/test/progtest.py`): the data bits, sampled at their centres, read
back as `0xa5` and `0x5a`, LSB first, with the stop bits high.

**Changed in this block.** The previous trace (block 2) used pin 0 and the divider 2.0 with 400
cycles. Pin 12 and the §3 divider are the block 4 settings, so the trace was regenerated deliberately
for them. The block 2 edge table (cycles 18 to 322 at divider 2) no longer applies.

**Depends on the model, not only the frame.** The first PIO tick depends on pgsim's divider phase.
The bit length does not.

## Host script (`host.py`)

- **FIFO word.** The byte is in bits 7:0 of a 32-bit word. OUT shifts right, so the LSB goes out first.
  The C code's `pio_sm_put_blocking(pio, sm, c)` is a 32-bit store of the byte, and the host does the
  same. `putc` masks to the low byte, so an int above 0xFF sends its low byte.
- **Pins.** `pio_sm_set_pins_with_mask64` and `pio_sm_set_pindirs_with_mask64` are the library's
  forced SETs (`set_pins_with_mask`, `set_pindirs_with_mask`), so the line idles high and is an output.
  `pio_gpio_init` is a no-op: the chip's pads are always connected to the PIO.
- **Divider.** `freq = 8 × baud`, which is `clk_sys / (8 × baud)` at the chip's 60 MHz. The library rounds
  to 1/256 as pico-sdk does.
- **FIFO join.** `PIO_FIFO_JOIN_TX` (8 deep), as the C code sets.
- **Deviations.** The C code's `float` divider is replaced by the integer-fraction rounding of the
  library (identical result). There is no `sm_config` object: each setting is an `init` argument.
  The order of `pio_sm_set_pins_with_mask64` relative to `pio_sm_init` is swapped (pins set after
  init). The SM is disabled for both, so the pin levels are the same.

Tests: `sw/host/test/test_prog_uart.py`. Against `pgsim chip-serve` (the whole-chip model), at
115,200 and 1,000,000 baud: the pad waveform is sampled every 4 cycles and decoded, and must give the
bytes pushed. Also: the line idles high after init, and `putc` masks to a byte.

## Regenerate the trace

```
cd programs/uart_tx
pgsim --program uart_tx.json --config uart_tx.config.json --init-instr e001 --init-instr e081 \
      --tx 0xa5 --tx 0x5a --cycles 1400 --trace > uart_tx.trace
```
(`pgsim` is `_build/default/sw/pgsim/cli/pgsim_cli.exe`.)
