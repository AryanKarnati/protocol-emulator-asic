# uart_rx: 8n1 UART receive, with framing errors

## Source

- `uart_rx.pio`: unmodified copy of `pio/uart_rx/uart_rx.pio` from raspberrypi/pico-examples, tag
  `sdk-2.3.1` (commit `0d62f75bafc2c8120d3276c3343d1a9195e909e9`, see `sw/pgasm/test/corpus/MANIFEST.md`).
  BSD-3-Clause header kept; licence text in `programs/LICENSE.pico-examples.TXT`. The file has two
  programs: `uart_rx_mini` (no framing checks) and `uart_rx`. This directory tests `uart_rx`, the one
  the C code uses.
- `uart_rx.pioasm.json`: official pioasm 2.3.1 output for the whole file (both programs).
- `uart_rx.json`: pgasm output for the whole file. Must equal `uart_rx.pioasm.json`.
- `host.py`: the host side (block 4), mirrors `uart_rx_program_init` and `uart_rx_program_getc`. See
  "Host script" below.

## Pin and rate (protocols.md 3)

RX is program pin 19 (`ui_in[3]`). The divider is 60 MHz / (8 × baud), as `uart_tx`. The trace uses
1,000,000 baud (7.5 divider, 60 cycles per bit). The host runs 115,200 and 1,000,000.

## Fixed configuration (`uart_rx.config.json`)

| Setting | Value | Why |
| --- | --- | --- |
| Clock divider | 7.5 (`clkdiv` 0x00078000) | 60 cycles per bit at 1 Mbaud |
| PINCTRL | 0x04098260 | SET_COUNT 1 and SET_BASE 19 (for `set pindirs, 0`), IN_BASE 19, no OUT or side-set |
| EXECCTRL | 0x13008000 | JMP_PIN 19 (`jmp pin`), wrap top 8 (the JSON's wrap) |
| SHIFTCTRL | 0x800C0000 | FJOIN_RX (8 deep), IN shifts right, autopush off (the C code's `sm_config_set_in_shift(&c, true, false, 32)`) |

Stimulus, as passed to `pgsim_cli` (the `--pins` list in `dune`):

- `--init-instr e080` (`set pindirs, 0`): pin 19 is an input, as `pio_sm_set_consecutive_pindirs(pin, 1, false)`.
- Pad 19 is held high by the `--pins` levels, as a pull-up would hold it (the chip has no pull-ups).
- Three frames at 60 cycles per bit, with two idle bits before, between and after:
  - `0xA5`, good;
  - `0x3C` with the stop bit low (a framing error: no byte is pushed, IRQ 4 is raised);
  - `0xC3`, good.
- `--cycles 2280 --trace`.

## What the trace shows

The trace records the pads, which here are the stimulus (the program only reads pad 19). The summary
at the end reads `rx=2`: two bytes pushed, the framing error's byte not among them, and the SM waiting
on the line (`stall=wait_pin`) for the next start bit. The bytes themselves are checked on the chip
model by the host test (below), because pgsim's trace has no RX data.

## Pin configuration difference (SET)

The config's PINCTRL has SET_BASE 19 and SET_COUNT 1, so the trace's `set pindirs, 0` at init addresses pin 19 alone. `host.py` leaves SET at the default (base 0, count 0), as the C init does: its only SET use is the pin direction, which `pio_sm_set_consecutive_pindirs` and the library's `set_pindirs_with_mask` set by a forced SET with a one-pin SET window and restore afterwards. The trace's init instruction stands for that forced SET. The config is not changed to match `host.py`, because that would change what the trace's `set pindirs` does.

## Host script (`host.py`)

- **FIFO word.** The RX word is `ISR` with the byte shifted in from the top: the byte is in bits 31:24,
  since the ISR shifts right and autopush is off (the program's `push` pushes the whole 32 bits).
  `uart_rx_program_getc` reads byte lane 3 of the word (`(io_rw_8 *)&pio->rxf[sm] + 3`). The host reads
  the whole word and takes bits 31:24. The low 24 bits are the previous frame's bits and are ignored.
- **Pins.** `pio_sm_set_consecutive_pindirs(pin, 1, false)` is the library's `set_pindirs_with_mask(0,
  1 << pin)`. `pio_gpio_init` is a no-op.
- **Pull-up.** `gpio_pull_up(pin)` has no counterpart on the chip: the board or the testbench holds the
  line high. Not done by the host script (see protocols.md 3).
- **Divider.** `freq = 8 × baud`.
- **FIFO join.** RX (8 deep). The C code's `PIO_FIFO_JOIN_RX`.
- **Framing errors.** `irq 4 rel` on SM 0 raises IRQ flag 4 (REL adds the SM number to the flag index).
  `framing_error()` reads and clears that flag (IRQ is write-1-to-clear). The C code has no counterpart
  (the example does not look at it).
- **Deviations.** As in `uart_tx`: `sm_config` is replaced by `init` arguments, and the pin direction
  comes before `init` in the C code and after it here (the SM is disabled for both).

Tests: `sw/host/test/test_prog_uart.py`. Against `pgsim chip-serve`: at 115,200 and 1,000,000 baud, the
host drives pad 19 bit by bit with `ext` and `run`. Two good bytes (0xA5 and 0xC3) must come back from
`getc`, and the framing error must set and then clear its flag. A separate test checks the byte lane
(bits 31:24).

## Regenerate the trace

```
cd programs/uart_rx
pgsim --program uart_rx.json --name uart_rx --config uart_rx.config.json --init-instr e080 \
      --pins ... --cycles 2280 --trace > uart_rx.trace
```
The `--pins` list is in `dune` (the rule is the source of truth).
