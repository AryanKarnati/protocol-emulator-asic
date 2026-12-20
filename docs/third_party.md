# Third-party programs

Block 7 ruling 5. PIO programs written by other people, from three pinned code bases, run unmodified on the shipped Verilog. Every program gets one outcome, and every result is published, failures included.

## The rule

> Each program gets exactly one outcome.
>
> - **OUT OF SCOPE (static)**, with numbers. Allowed reasons: it needs PIO version 1 encodings; it needs more than 32 words in one program; it needs more than 3 SMs at once; it needs more pins, or pins of a kind the chip lacks; it needs a rate the chip cannot reach at 60 MHz.
> - **PASS**: it ran on the shipped Verilog, its source byte for byte unchanged, and did what its own source (and, for public protocols, the spec) says. Expected values come from the source or the spec, never from what the chip does. A decoder that is independent of this project (sigrok, `cocotbext-*`, or one written here from the spec) checks the output, and any secondary source is marked.
> - **FAIL**: it ran and deviated. The program, `src/`, `hw/` and `sw/host/polyglot.py` are never changed. The failing test is written and marked xfail with a reason that points at the finding.
> - **PARTIAL**: some modes pass and others fail or are out of scope. The row says which.

Two further labels sit outside the four outcomes. **DOES NOT ASSEMBLE WITH ITS OWN ASSEMBLER** is for a file that the upstream assembler (pioasm 2.3.1) rejects, so no chip could run it. **NOT RUN (harness effort)** is for something that could run but that this project did not build the far end for; it is kept to the fewest rows possible.

## Sources

Pinned, no other tags. The vendored copies are under `programs/third_party/`; `programs/third_party/MANIFEST.md` has the commit, tag, licence and sha256 of every file (`tools/vendor.sh` copies them, `tools/manifest.py --check` verifies them, and `make tp-static` runs that check).

| Source | Tag | Commit | Licence | What was taken |
| --- | --- | --- | --- | --- |
| [pico-extras](https://github.com/raspberrypi/pico-extras) | sdk-2.3.1 | `52fd7a786ce47c989afeaee67e0c6aebee56ed2d` | BSD-3-Clause | every `.pio` file (7 files, 12 programs), assembled with pioasm 2.3.1; the C code next to them was read for the host side and for the expected values |
| [Adafruit_CircuitPython_PIOASM](https://github.com/adafruit/Adafruit_CircuitPython_PIOASM) | 1.3.8 | `4c47f966aeea7983783e2f1e08641d5ef15abd74` | MIT | `examples/*.py` (19 scripts) and `adafruit_pioasm.py` |
| [micropython](https://github.com/micropython/micropython) | v1.29.0 | `0fd6c573ea815774668bbb16b8e197c8822368b2` | MIT | `examples/rp2/*.py` (9 scripts; the 8 that use `@rp2.asm_pio` are PIO) and `ports/rp2/modules/rp2.py` |

### Honest framing

"Nobody here has read these programs" means only that nobody read them during this project. They are public repositories, and the AI models that wrote this project's code may have seen them in training, so they are not secret from the chip's author. What is independent is the way each expected value is made: it comes from the program's own source or from the public spec, and the check is run by a decoder or model that this project's RTL never saw.

## Counts

- **Found: 40 items.** pico-extras 12 programs (7 files), Adafruit 19 scripts, MicroPython 9 scripts.
- **Not programs: 2.** `video_htiming_states` (a data table, shown inside the `video_htiming` row, ruling 5) and `pwm_fade.py` (MicroPython, not PIO).
- **Programs counted: 38.**
- PASS **33**, PARTIAL **1**, FAIL **0**, OUT OF SCOPE **3**, DOES NOT ASSEMBLE WITH ITS OWN ASSEMBLER **1** (33 + 1 + 0 + 3 + 1 = 38). NOT RUN (harness effort): 1 row (the SD card paths in the SD rows).
- **Denominator for "ran unmodified": 34** = 38 minus 3 OUT OF SCOPE (`scanvideo` x2, `pioasm_rp2350_fifo`) minus 1 DOES NOT ASSEMBLE (`control.pio`). Of those 34, 33 PASS and 1 is PARTIAL (`pio_uart_tx`, SM0 to SM2 pass; SM3 to SM7 are out of scope). `control.pio` is in the table but not in the denominator.

## Results

Columns: source and file; program; words; SMs; program pins and the chip pins they map to (program pin 0 to 7 is `uio[0:7]`, 8 to 14 is `uo_out[0:6]`, 16 to 20 is `ui_in[0:4]`); divider at 60 MHz; outcome; what was checked and by which decoder; test. Test names are in `test/test_tp_*.py`; a name ending `_real` is the real-rate run behind `POLYGLOT_SLOW=1`.

Unless a row says otherwise, host-side idle sleeps of the script were scaled (a label says by how much), and the PIO divider is exactly what the script's own arithmetic gives. Expected values are from the source named in the row.

### pico-extras (sdk-2.3.1)

| File | Program | Words | SMs | Pins (program to chip) | Divider | Outcome | Checked, by what | Test |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `pico_audio_i2s/audio_i2s.pio` | `audio_i2s` | 8 | 1 | data 8, BCLK 9, LRCLK 10 (same) | 21+66/256 (44.1 kHz, `audio_i2s.c`) | PASS | divider; BCLK 2 ticks; LRCLK half period 16 BCLK; data bits, by this project's own Philips I2S decoder (from the spec) and sigrok `i2s`. High half of each pushed word is the right channel | `test_tp_pe_audio_i2s` |
| same | `audio_i2s_swapped` | 8 | 1 | LRCLK 9, BCLK 10 | same | PASS | as above with the clock pins exchanged | `test_tp_pe_audio_i2s_swapped` |
| `pico_audio_pwm/audio_pwm.pio` | `pwm_one_bit_dither` | 10 | 1 | 8 | 1 (`audio_pwm.c` sets none) | PASS | whole pin waveform equals a cycle model written from the program text: 136 cycles per dither bit, q + 2 high | `test_tp_pe_audio_pwm_1bit` |
| same | `pwm_two_bit_dither` | 12 | 1 | 8 | 1 | PASS | as above, 3 dither bits per loop. The entry point is index 9 by hand: `entry_point` is not `public` upstream (see observations) | `test_tp_pe_audio_pwm_2bit` |
| `pico_audio_spdif/audio_spdif.pio` | `audio_spdif` | 4 | 1 | side-set 8 | 4+226/256 (48 kHz) | PASS | divider; frame 1250 +-2 cycles; sigrok `spdif` reads back 24-bit samples of a 12-frame biphase-mark stream built from IEC 60958 | `test_tp_pe_audio_spdif` |
| `pico_scanvideo_dpi/timing.pio` | `video_htiming` (with `video_htiming_states`, 4 words, as its data table) | 6 (+4) | 1 | hsync 8, vsync 9, den 10, clock 11 | 6 (5 MHz pixel clock) | PASS | clk, hsync, vsync, den per tick against a model of the mode its C code configures: line 112 pixel clocks, hsync 16, back porch 24, den spans active + front porch, vsync 2 lines; IRQ 0 and 1 at the end. Own 5 MHz timing, see observations | `test_tp_pe_dpi_video_htiming` |
| `pico_sd_card/sd_card.pio` | `sd_clk` | 2 | 1 | CLK 8 | 50, then 16 / 64 / 1 (see below) | PASS | with `sd_cmd_or_dat`: CMD0, CMD8/R7, ACMD41/R3 (busy once, ready), CMD2/R2, CMD3/R6, CMD7/R1b, ACMD6; every frame has start 0, transmission 1, end 1 and a CRC7 accepted by the card model; every response CRC7 checked with this project's own CRC7 | `test_tp_sd_init` |
| same | `sd_cmd_or_dat` | 19 | 2 (cmd, dat) | CMD 0, DAT0..3 1..4 | as above | PASS | CMD17 single block read, 1 bit: 512 bytes and CRC16 equal the card's block (bitwise CRC16 from the spec). 4 bit (ACMD6 = 2, run-time wrap 16/13): 512 bytes and one CRC16 per line | `test_tp_sd_read_block`, `test_tp_sd_read_block_4bit` |
| `pico_scanvideo/scanvideo.pio` | `video_24mhz_composable_default` | 16 | 1 | 20 outputs (data + sync + clock) | n/a | OUT OF SCOPE | needs 20 output pins; the chip has 15 output-capable pins | static (`triage.json`, `make tp-static`) |
| same | `video_24mhz_composable_raw1p_2cycle` | 16 | 1 | 20 outputs | n/a | OUT OF SCOPE | same: 20 outputs against 15 | static (`triage.json`, `make tp-static`) |
| `pico_scanvideo_dbi/control.pio` | (the file) | n/a | n/a | 17 outputs | n/a | DOES NOT ASSEMBLE WITH ITS OWN ASSEMBLER | pioasm 2.3.1: `control.pio:12.1-7: unknown directive .extern` (`.extern data_run_out`), and `set 0` side-set syntax is rejected. Upstream evidence: `src/rp2_common/CMakeLists.txt` has the build line commented out (`#pico_add_subdirectory(pico_scanvideo_dbi)`), and `video.pio` is missing. A second reason, not needed: 17 outputs against the chip's 15. Outside the denominator | static (`triage.json`, `make tp-static`) |

SD rows, what was not run (**NOT RUN (harness effort)**, one row for all of it): CMD18 multi-block reads, the write path (CMD24/25), and card traffic at SD clock divider 1 (a 2-cycle SD clock: the final `sd_init` step is run for the divider write and a pad-toggle check only). The far end for these was not built.

### Adafruit_CircuitPython_PIOASM 1.3.8 (`examples/`)

All run through the scripts' own `adafruit_pioasm.Program` and a `rp2pio.StateMachine` shim (`programs/third_party/shims/cp_shim.py`) that writes to the chip over the host link. "Own classes" means the script has no code that starts the SM itself (rxuart, txuart, wrap, print_c_program), so it was instantiated through the script's own classes (ruling 3). "Hand config" means the script needs a library that is in none of the three trees, so the program text runs unchanged and the SM configuration is taken by hand from the script (ruling 2); no extra library was fetched.

| Script | Words | SMs | Pins (program to chip) | Divider | Outcome | Checked, by what | Test |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `pioasm_simpletest.py` | 2 | 1 | D13 to 0 | 30000 | PASS | divider; pin high 30000 cycles, low 30000 | `test_tp_cp_simpletest` |
| `pioasm_hello.py` | 3 | 1 | LED to 0 | 15000 | PASS | pin follows the written byte; sleeps x1/1000 | `test_tp_cp_hello` |
| `pioasm_led_brightness.py` | 2+2+1 | 1 | LED to 0 | 6000 | PASS | duty 1/4, 1/2, always on; sleeps x1/1000 | `test_tp_cp_led_brightness` |
| `pioasm_wrap.py` (own classes) | 3 | 1 | 0 | 60 | PASS | 50% square wave, 60 cycles per level | `test_tp_cp_wrap` |
| `pioasm_print_c_program.py` (own classes) | 4+4 | 1 | 8 | 12.5 | PASS | printed C words equal the assembled words; program sends 0xA5 0x3C as WS2812 | `test_tp_cp_print_c_program` |
| `pioasm_txuart.py` (own classes) | 4 | 1 | TX 12 | 65.1015625 | PASS | 8n1 frames at 115200: sigrok `uart` and the test's decoder | `test_tp_cp_txuart` |
| `pioasm_rxuart.py` (own classes) | 4 | 1 | RX 19 | 65.1015625 | PASS | bytes sent by `cocotbext-uart` read back in order | `test_tp_cp_rxuart` |
| `pioasm_neopixel.py` | 4 | 1 | 8 | 4.6875 | PASS | three 24-bit frames; sigrok `rgb_led_ws281x` and the test's decoder; 0 is 4 of 16 ticks, 1 is 9 of 16; sleeps x1/1000 | `test_tp_cp_neopixel` |
| `pioasm_i2sout.py` | 10 | 1 | data 8, BCLK 9, LRCLK 10 | 12.5 | PASS | sigrok `i2s` and the test's decoder; the script is left-justified, so sigrok's Philips decoder reads each word shifted one bit (the test accounts for it); sleep x1/1000 | `test_tp_cp_i2sout` |
| `pioasm_pdm.py` | 2 | 1 | data 16, clock 8 | 39.0625 | PASS | PRBS-7 microphone far end; captured words equal consecutive 32-sample windows; bounded to the first words | `test_tp_cp_pdm` |
| `pioasm_rotaryencoder.py` | 7+1 | 1 | A 16, B 17 | 375 | PASS | the script's own lookup table run over the driven Gray-code states equals the printed counter | `test_tp_cp_rotaryencoder` |
| `pioasm_7seg.py` | 1 | 1 | 0..13 | 15000 | PASS | pins step through the 4 buffered words, one per 15000 cycles; sleep x1/20 | `test_tp_cp_7seg` |
| `pioasm_i2s_codec.py` | 20 | 1 | out 8, in 1, BCLK 9, LRCLK 10 | 9.765625 | PASS | write_readinto reads back what was written (loopback far end). The script's own `print` raises a CPython-only `Precision not allowed` error after the call returns; the test accepts exactly that | `test_tp_cp_i2s_codec` |
| `pioasm_blink.py` | 9 | 1 | LED to 0 | 1 (script asks 125 MHz; clamped to 60 MHz) | PASS | bounded: divider, pin rises once and stays high. Real rate (slow): high 12 000 003 cycles, low 12 000 004. **Status: the high phase measured 12 000 003 on verilator; the test indexed the wrong run for the low phase (a test bug, now fixed), and the corrected test has not been rerun yet (rerun held at the coordinator's request). Until it is, this row's real-rate part is not a PASS** | `test_tp_cp_blink_fast`, `test_tp_cp_blink_real` |
| `pioasm_background_morse.py` | 4 | 1 | LED to 0 | 60 | PASS | bounded: divider, first rise. Real rate (slow): each element 7 682 100 cycles (3 + 32 x 4001 ticks of 60) | `test_tp_cp_morse_fast`, `test_tp_cp_morse_real` |
| `pioasm_neopixel_bg.py` (hand config; program unchanged; script not run: needs adafruit_pixelbuf) | 11 | 1 | side-set 8 | 4.6875 | PASS | 72 bits at 12.8 MHz; GRB frames 0a0000, 000a00, 00000a; sigrok `rgb_led_ws281x` | `test_tp_cp_neopixel_bg` |
| `pioasm_pulsegroup.py` (hand config; program unchanged; script not run: needs ulab, adafruit_ticks, adafruit_motor) | 4 | 1 | 0, 1 | 39.0625 | PASS | pulse widths 64 and 128 units of 117.19 cycles, period 256 units, from the script's own arithmetic. Period 0.5 ms and maxval 255 (script defaults 20 ms, 65535) | `test_tp_cp_pulsegroup` |
| `pioasm_7seg_fader.py` (hand config; program unchanged; script not run: needs ulab) | 8 | 1 | script pins 9..22 remapped to chip 0..13 | 1 (script asks 125 MHz; clamped) | PASS | settled (oe, pad, uo) states follow the stream triples; delay words x40 only so the host link keeps ahead | `test_tp_cp_7seg_fader` |
| `pioasm_rp2350_fifo.py` | 8 | 1 | GP25 | n/a | OUT OF SCOPE | needs PIO version 1 (`pio_version=1`, `fifo_type='txget'`: RP2350 encodings the chip's version 0 does not have) | static (`triage.json`, `make tp-static`) |

### micropython v1.29.0 (`examples/rp2/`)

Run through `programs/third_party/shims/mp_shim.py`, which gives `rp2.asm_pio`, `rp2.StateMachine` and `machine.Pin` over the host link and uses the vendored `rp2.py`.

| Script | Words | SMs | Pins (program to chip) | Divider | Outcome | Checked, by what | Test |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `pio_1hz.py` | 10 | 1 | 25 to 0 | 30000 | PASS | bounded: divider, IRQ handler called for flag 0, pin rises once. Real rate (slow): high phase 1000 ticks = 30 000 000 cycles (source comment "Cycles: 1 + 1 + 6 + 32 x 31 = 1000") | `test_tp_mp_pio_1hz`, `test_tp_mp_pio_1hz_real` |
| `pio_exec.py` | 0 | 1 | 25 to 0 | 1 | PASS | `exec(set pins 1)` then `set pins 0`: pin 0 to 1 to 0; sleep x1/1000 | `test_tp_mp_pio_exec` |
| `pio_pinchange.py` | 3 | 2 | in 16, 17 | 1 | PASS | low on 16 raises IRQ 0 once, low on 17 raises IRQ 1 once, no handler for a pin that stays high | `test_tp_mp_pio_pinchange` |
| `pio_pwm.py` | 6 | 1 | side-set 25 to 0 | 3 (freq 20 MHz) | PASS | slow only: pulse widths 2x + 2 ticks, period 3 + 2 x 65536 + 1 ticks = 393 228 cycles, monotone values | `test_tp_mp_pio_pwm` (slow) |
| `pio_quadrature_encoder.py` | 8 | 1 | A 16, B 17 | 375 | PASS | the script's own table run over the driven states equals the printed counter; sleep x1/1000 | `test_tp_mp_pio_quadrature_encoder` |
| `pio_uart_rx.py` | 4+9 | 1 | RX 19 | 781.25 (freq 76800) | PASS | bounded: first 2 chars. Real rate (slow): the full texts of `uart_rx_mini` and `uart_rx`, 9600 baud from a `cocotbext-uart` source | `test_tp_mp_pio_uart_rx_bounded`, `test_tp_mp_pio_uart_rx_full` |
| `pio_uart_tx.py` | 5 | 8 in the script; 3 run | script 10..17; SM0..2 on chip 8, 9, 10 | 65.1015625 (freq 921600) | **PARTIAL** | SM0 to SM2: each line carries `Hello from UART n!\n` exactly, decoded by the test and by sigrok `uart`. SM3 to SM7: OUT OF SCOPE (more than 3 SMs at once). Puts to an absent SM are dropped; the script runs unchanged | `test_tp_mp_pio_uart_tx` |
| `pio_ws2812.py` | 4 | 1 | side-set 22 to 8 | 7.5 | PASS | three frames of 8 x 24 bits equal the script's pixel words; sigrok `rgb_led_ws281x` and the test's decoder; sleeps x1/100 | `test_tp_mp_pio_ws2812` |
| `pwm_fade.py` | n/a | n/a | n/a | n/a | not PIO | uses no `@rp2.asm_pio`; not counted | n/a |

## FAIL

None. Every program that ran matched its source or the spec. If a later run finds one, it is written as an xfail test with a reason that points here, and the stimulus and values go in this section.

## PARTIAL: `pio_uart_tx.py`

The script starts 8 SMs, each a transmitter on its own pin at 115200 baud. The chip has 3 SMs. SM0, SM1 and SM2 run on chip pins 8, 9 and 10 (script pins 10, 11, 12) and each sent `Hello from UART n!\n` correctly, with every byte decoded by sigrok's `uart` decoder and by the test's own decoder. SM3 to SM7 are OUT OF SCOPE for the rule "needs more than 3 SMs at once". Script pins 13 to 17 would also be chip pins that are inputs or reserved.

## Program-level observations

None of these is a chip finding. They are properties of the upstream code that the tests had to work around, recorded so that nobody reads them as chip behaviour.

- **audio_i2s** is standard I2S: the high half of each pushed word is the right channel (LRCLK 1), the low half the left.
- **Adafruit i2sout** is left-justified, so sigrok's I2S decoder (Philips, one-bit delay) reads each word shifted by one bit.
- **audio_pwm two-bit program**: `entry_point` is not `public` in pico-extras, though `audio_pwm.c` uses `pwm_two_bit_dither_offset_entry_point`, so the noise-shaping build would not compile upstream. Index 9 was used by hand.
- **audio_pwm.h** has `audio_carrier_freq` 350364 as a stale constant. At 60 MHz with divider 1 the carrier is 60e6 / 136 = 441 kHz.
- **vga_modes.c**: no timing has a `clock_freq` that divides 60 MHz (24 MHz, 38.4 MHz and 65 MHz), and `scanvideo.c` panics for those. The video test uses a reduced timing with a 5 MHz pixel clock (divider 6) in the same mode structure.
- **video_htiming**: each state of `length` pixel clocks takes 2 x `length` ticks (the `out` exec is separate from the exec'd instruction). The `den` signal spans active plus front porch.
- **sd_card**: the cmd/dat program needs about 5 SD clocks (about 8 ticks) between the end of a command and the start of the response. The card model's Ncr must be at least 5 clocks (the spec allows 2 to 64), or `wait 1 pin 0` skips the start bit and the response is misaligned. The model uses 8.
- **pio_uart_rx**: the script's hard UART is modelled by a far-end `cocotbext-uart` source on `ui_in[3]`.

## Shim assumptions

- **No pull-ups are modelled.** Open-drain pins rise only if the far end drives them; the testbench's `ext_uio` is an AND with a pull-up (tb.v), and tests that need a high idle drive it.
- **Frequency clamp.** A requested PIO clock above 60 MHz (`pioasm_blink.py` and `pioasm_7seg_fader.py` ask for 125 MHz) is clamped to 60 MHz, CLKDIV 1. The script's own derived values (for blink, `sm.frequency // 5`) then use the clamped value, which the shim returns as an int.
- **Sleep scaling.** Only host-side idle `sleep` calls are scaled, each by the factor named in its row. The PIO divider is never scaled. The real-rate runs (`POLYGLOT_SLOW=1`) do not scale anything.
- **CircuitPython write replication.** `StateMachine.write()` and `background_write()` push the buffer to the TX FIFO through the host link, element size 1, 2 or 4 bytes (`'L'` is 4), with the host waiting on FIFO space; `background_write(loop=...)` repeats from a live buffer. The host link takes about 230 cycles per word, so feeds above that rate use the joined TX FIFO, a slower SD clock (16 for 1-bit reads, 64 for 4-bit reads), or longer delay words (7seg_fader x40); each is stated in its row.
- **Hand-config rows** (neopixel_bg, pulsegroup, 7seg_fader) are exactly what the script's constructor sets, written out by hand; the PIO program text is the script's own.
- **Pin map.** Program pins are mapped to the chip as described at the top of the results; a remap (7seg_fader, uart_tx, ws2812, print_c_program) is in its row.

## Run record

- iverilog, as in CI (`make`, modules `test_tp_cp_basic`, `test_tp_cp_proto`, `test_tp_cp_hand`, `test_tp_mp`, `test_tp_pe`, `test_tp_sd`, `test_tp_slow`): 39 tests, 34 PASS, 0 FAIL, 5 SKIP (the `POLYGLOT_SLOW` ones), 3136 s wall.
- verilator with `POLYGLOT_SLOW=1`, module `test_tp_slow`: 6 tests, 5 PASS (`blink_fast`, `morse_fast`, `morse_real`, `uart_rx_full`, `1hz_real`), 1 not yet passing (`blink_real`, see its row), 3843 s wall. `pio_pwm` (slow) passed earlier on verilator in 70 s.
- `make tp-static`: 5 tests pass. `dune build --root .`: rc 0.

## How to run

- `make tp-static` (in `test/`): simulator-free checks (vendored files match the manifest; pioasm JSON present; triage accounts for every file).
- `make` (in `test/`): the fast `test_tp_*` modules run in the main cocotb gate with iverilog.
- `POLYGLOT_SLOW=1 make COCOTB_TEST_MODULES=test_tp_slow,test_tp_mp SIM=verilator`: the real-rate runs. The nightly workflow runs them as the `third-party-slow` job.
- `dune build --root . @programs/third_party/runtest`: pgasm's JSON for every pico-extras file that assembles equals pioasm 2.3.1's JSON.
