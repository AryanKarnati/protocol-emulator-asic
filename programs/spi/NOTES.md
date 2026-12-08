# spi: full-duplex SPI, modes 0 to 3

## Source

- `spi.pio`: unmodified copy of `pio/spi/spi.pio` from raspberrypi/pico-examples, tag `sdk-2.3.1`
  (commit `0d62f75bafc2c8120d3276c3343d1a9195e909e9`, see `sw/pgasm/test/corpus/MANIFEST.md`).
  BSD-3-Clause header kept; licence text in `programs/LICENSE.pico-examples.TXT`. The file has four
  programs: `spi_cpha0` and `spi_cpha1` (the two of protocols.md 3), and `spi_cpha0_cs` and
  `spi_cpha1_cs` (chip-select variants, not used and not tested here).
- `spi.pioasm.json`: official pioasm 2.3.1 output for the whole file.
- `spi.json`: pgasm output for the whole file. Must equal `spi.pioasm.json`.
- `spi_cpha0.config.json`, `spi_cpha1.config.json`: the fixed configuration of each program's trace (two
  files, because the directory has two programs).
- `spi_cpha0.trace`, `spi_cpha1.trace`: pgsim traces.
- `host.py`: the host side (block 4), mirrors `pio_spi_init`, `pio_spi_write8_blocking`,
  `pio_spi_read8_blocking` and `pio_spi_write8_read8_blocking` (pio/spi/pio_spi.c). See "Host script".

## Pins and rate (protocols.md 3)

SCK is program pin 8 (`uo_out[0]`, side-set), MOSI is pin 9 (`uo_out[1]`, OUT), MISO is pin 16
(`ui_in[0]`, IN). The divider is 60 MHz / (4 × f_SCK): 15 at 1 MHz, 3 at 5 MHz. Modes 0 to 3, 8-bit
frames, MSB first.

CPOL = 1 (modes 2 and 3) is the C code's `gpio_set_outover(pin_sck, GPIO_OVERRIDE_INVERT)`. On the chip
that is PAD_INV OUT_INV for pin 8 (protocols.md 2.2, chip.md 9.2), which needs HWCFG version 2. The
pgsim trace has no PAD_INV, so the traces show CPOL 0 for both programs. This is a trace limitation,
not a difference in the program.

## Fixed configuration (`spi_cpha0.config.json`, `spi_cpha1.config.json`; they are the same)

| Setting | Value | Why |
| --- | --- | --- |
| Clock divider | 15 (`clkdiv` 0x000F0000) | 1 MHz: 4 ticks per bit, 60 cycles per bit |
| PINCTRL | 0x28182109 | SIDESET_COUNT 1 at base 8, SET_COUNT 2 at base 8 (SCK and MOSI, for `set pindirs, 3`), OUT_COUNT 1 at base 9, IN_BASE 16 |
| SHIFTCTRL | 0x10830000 | Shifts left, autopush and autopull, push and pull thresholds 8 |
| EXECCTRL | from the JSON | Wrap, and the side-set is not optional |

Stimulus, as passed to `pgsim_cli`:

- `--init-instr e083` (`set pindirs, 3`): SCK and MOSI are outputs, MISO stays an input (its reset direction).
- `--tx 0xa5000000 --tx 0x3c000000`: two bytes, each in bits 31:24 (the left-shifting autopull reads the top byte first).
- `--cycles 1200 --trace`.

## What the trace shows

`spi_cpha0`: SCK rises at 60-cycle intervals, and MOSI is sampled on each leading edge. Decoded with an
independent decoder (not committed): MOSI on the rising edges reads `0xa5` and `0x3c`, MSB first.

`spi_cpha1`: MOSI changes on each leading edge and is sampled on each trailing edge. Decoded the same
way (on the falling edges): `0xa5` and `0x3c`.

Both show 16 SCK periods and a period of 60 cycles. Each trace ends with the SM waiting for the next
byte (`stall=autopull`), as the RX FIFO has two words (`rx=2`) from the MISO line, which the stimulus
keeps low.

**Changed in this block.** The earlier spi trace did not exist: block 4 adds the program.

## Pin configuration difference (SET)

The config's PINCTRL has SET_BASE 8 and SET_COUNT 2, so the trace's `set pindirs, 3` addresses SCK and MOSI. `host.py` leaves SET at the default (base 0, count 0), as the C init does: `pio_sm_set_pins_with_mask` and `pio_sm_set_pindirs_with_mask` set SCK and MOSI by forced SETs, each with a one-pin SET window that the library also uses and then restores. The trace's init instruction stands for those forced SETs. The config is not changed to match `host.py`, because that would change what the trace's `set pindirs` does.

## Host script (`host.py`)

- **FIFO word, TX.** The C code's 8-bit store is replicated into all four byte lanes by the bus. The host
  writes the replication itself: `byte * 0x01010101`. The top byte is the one the left-shifting autopull
  reads first, so this is the same data.
- **FIFO word, RX.** Autopush at 8 bits, shifted left: the byte is in bits 7:0. The C narrow read takes
  byte lane 0. The host reads the word and takes bits 7:0.
- **FIFO depth.** No join, as the C code: 4 entries each way. The helper loops (`pio_spi_write8_blocking`
  and the other two) push whenever the TX FIFO has room and pop whenever RX has a word, as the C loops do.
- **Pins.** `pio_sm_set_pins_with_mask64(0, SCK | MOSI)` and `pio_sm_set_pindirs_with_mask64(SCK | MOSI,
  SCK | MOSI | MISO)` are forced SETs. `pio_gpio_init` is a no-op.
- **CPOL.** `gpio_set_outover(SCK, cpol)`: `chip.gpio_set_outover` (PAD_INV OUT_INV). With CPOL 0 on a
  version 1 chip this is a no-op, because the pad is already NORMAL. CPOL 1 needs version 2.
- **MISO synchroniser.** `pio_set_input_sync_bypass_with_mask64(MISO)`: `chip.input_sync_bypass`.
- **Divider.** `freq = 4 × f_SCK`. The C code passes `clk_sys / (4 × f)` as a float, which the library
  rounds to 1/256 as pico-sdk does.

## Tests

`sw/host/test/test_prog_spi.py`.

- **Against `pgsim chip-serve`, modes 0 and 1, at 1 MHz and 5 MHz.** The test runs a cycle-level SPI target
  (the chip's SCK and MOSI are read every cycle with `run 1` and `pads`, MISO is driven with `ext`). The
  chip must send the bytes pushed, MSB first, and receive the target's bytes. The SCK period is 60 cycles at
  1 MHz and 12 at 5 MHz.
- **Setup.** The pinctrl, shiftctrl and divider the init writes.
- **Modes 2 and 3.** Wait for the Model lane (HWCFG version 2 with PAD_INV in chip-serve). Skipped until then.
- **The C helper loops**, against a FIFO stand-in: the words pushed (replicated bytes), the order of the
  bytes returned, and the read path (zeros out, bytes back), with a 4-deep FIFO.

## Regenerate the traces

```
cd programs/spi
pgsim --program spi.json --name spi_cpha0 --config spi_cpha0.config.json --init-instr e083 \
      --tx 0xa5000000 --tx 0x3c000000 --cycles 1200 --trace > spi_cpha0.trace
```
(`spi_cpha1` the same with `--name spi_cpha1` and its config.)
