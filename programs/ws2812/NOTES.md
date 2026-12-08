# ws2812: WS2812 LED serial output

## Source

- `ws2812.pio`: unmodified copy of `pio/ws2812/ws2812.pio` from raspberrypi/pico-examples, tag
  `sdk-2.3.1` (commit `0d62f75bafc2c8120d3276c3343d1a9195e909e9`, see `sw/pgasm/test/corpus/MANIFEST.md`).
  BSD-3-Clause header kept; licence text in `programs/LICENSE.pico-examples.TXT`. The file has two
  programs. This directory tests `ws2812`, the first one.
- `ws2812.pioasm.json`: official pioasm 2.3.1 output for the whole file (both programs).
- `ws2812.json`: pgasm output for the whole file. Must equal `ws2812.pioasm.json`.
- `host.py`: the host side (block 4), mirrors `ws2812_program_init` and `put_pixel` from
  `pio/ws2812/ws2812.c`. See "Host script" below.

## Pin and rate (protocols.md 3)

DATA is program pin 13 (`uo_out[5]`). The rate is 800 kHz, 24-bit GRB. The divider is
60 MHz / (800 kHz × 10) = 7.5, since the program takes 10 ticks per bit (T1 + T2 + T3 = 3 + 3 + 4).

## Fixed configuration (`ws2812.config.json`)

| Setting | Value | Why |
| --- | --- | --- |
| Clock divider | 7.5 (`clkdiv` 0x00078000) | One bit is 10 ticks of 7.5 cycles = 75 cycles |
| PINCTRL | 0x240035A0 | SIDESET_COUNT 1 (not optional), SET_COUNT 1 and SET_BASE 13 (for `set pindirs`), OUT_COUNT 0 (the program uses `out x`), SIDESET_BASE 13 |
| SHIFTCTRL | 0x70060000 | FJOIN_TX, autopull on, pull threshold 24, OUT shifts left (MSB first). From `sm_config_set_out_shift(&c, false, true, 24)` and the FIFO join |
| EXECCTRL | from the JSON | Wrap and wrap target, SIDE_EN 0 (not optional) |

Stimulus, as passed to `pgsim_cli`:

- `--init-instr e081` (`set pindirs, 1`): pin 13 is an output, as `pio_sm_set_consecutive_pindirs` does.
- `--tx 0xa55a0f00 --tx 0x00008100`: two pixels, each in bits 31:8 (the C `put_pixel` shifts the 24-bit
  GRB value left by 8). Pixel 1 is GRB 0xA55A0F. Pixel 2 is GRB 0x000081.
- `--cycles 4000 --trace`: one line per sysclk cycle, `cycle pad` and a summary.

## What the trace shows

Each bit is 75 cycles. A `1` is high for 6 ticks (45 cycles), and a `0` is high for 3 ticks (22.5, so
22 or 23 cycles). The first bit starts at cycle 45. The trace was decoded with an independent pulse
decoder (not committed): the 48 high pulses read back as

- pixel 1: `1010 0101 0101 1010 0000 1111`, which is 0xA5 0x5A 0x0F (GRB 0xA55A0F);
- pixel 2: `0000 0000 0000 0000 1000 0001`, which is 0x00 0x00 0x81 (GRB 0x000081).

The pixel order and the bit order (MSB first, G then R then B) are as WS2812B requires. The timing is
within the WS2812B datasheet tolerances: a `1` high 45 cycles is 0.75 µs (0.8 µs ± 0.15 µs), and a `0`
high 22.5 cycles is 0.375 µs (0.4 µs ± 0.15 µs). The period is 1.25 µs.

**Changed in this block.** The block 2 trace used pin 0 and the divider 2.0 (20 cycles per bit). The
pin and divider are now the §3 settings, so the trace was regenerated and the block 2 bit table no longer
applies.

**Depends on the model, not only the bit timing.** The first OUT depends on the divider phase and the
autopull. The bit lengths do not.

## Pin configuration difference (SET)

The config's PINCTRL has SET_BASE 13 and SET_COUNT 1, so the trace's `set pindirs, 1` addresses pin 13 alone. `host.py` leaves SET at the default (base 0, count 0), as the C init does: the pin direction is set by `pio_sm_set_consecutive_pindirs`, which the library's `set_pindirs_with_mask` mirrors with a forced SET and a one-pin SET window, restored afterwards. The trace's init instruction stands for that forced SET. The config is not changed to match `host.py`, because that would change what the trace's `set pindirs` does.

## Host script (`host.py`)

- **FIFO word.** A 24-bit pixel in bits 31:8: `pixel_grb << 8`, as `put_pixel` does. `urgb_u32(r, g, b)`
  builds the pixel as in `ws2812.c` (`r << 8 | g << 16 | b`), so the wire order is G, R, B.
- **Pin.** `pio_sm_set_consecutive_pindirs(pin, 1, true)` is the library's `set_pindirs_with_mask`.
  `pio_gpio_init` is a no-op. The data line is push-pull.
- **Divider.** `freq = 800 kHz × 10`, so the SM tick rate is 8 MHz, and the divider is 7.5 at 60 MHz.
- **FIFO join.** TX (8 deep), as the C code sets.
- **Deviations.** As in `uart_tx`: the `sm_config` object is replaced by `init` arguments, and the pin
  setup comes after init (the SM is disabled for both). The RGBW form (`pull_thresh` 32) is available as
  `rgbw=True`. Only the RGB form is tested.

Tests: `sw/host/test/test_prog_ws2812_la.py`. Against `pgsim chip-serve`: two pixels are sent, the pad
is sampled every 4 cycles, and each high pulse is classified (at least 32 cycles is a 1). The bytes must be
`0x34 0x12 0x56` and `0xBC 0x9A 0xDE`, which are the GRB bytes of `urgb_u32(0x12, 0x34, 0x56)` and
`urgb_u32(0x9A, 0xBC, 0xDE)`. A unit test checks the pixel word.

## Regenerate the trace

```
cd programs/ws2812
pgsim --program ws2812.json --name ws2812 --config ws2812.config.json --init-instr e081 \
      --tx 0xa55a0f00 --tx 0x00008100 --cycles 4000 --trace > ws2812.trace
```
(`pgsim` is `_build/default/sw/pgsim/cli/pgsim_cli.exe`.)
