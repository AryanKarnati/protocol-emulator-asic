# Third-party programs

Block 7 ruling 5. PIO programs written by other people, from three pinned code bases, run unmodified on the shipped Verilog. Every program gets one outcome, and every result is published, failures included.

## The ruling

Block 7 ruling 5, word for word. It is published in [ai-usage.md](ai-usage.md), block 7 rulings, with this merge:

> 5. **The third-party set is chosen by a fixed rule from code bases this project had never used, and is run unmodified.** Every pico-examples program was already in the assembler's byte-compatibility corpus, so pico-examples is not "unread". The set is every PIO program in three other code bases, at pinned commits:
>    - pico-extras `sdk-2.3.1` (`52fd7a7`), all `.pio` files, assembled with pioasm 2.3.1;
>    - Adafruit_CircuitPython_PIOASM `1.3.8` (`4c47f96`), every example script that defines a program, assembled with its own `adafruit_pioasm`;
>    - MicroPython `v1.29.0` (`0fd6c57`), every `examples/rp2` script with `@rp2.asm_pio`, assembled with that release's `rp2.py`.
>
>    The rule was fixed before anyone read a program. Each program is either run on the shipped Verilog with its source file unchanged, or set aside for a stated static reason: PIO version 1, more than 32 words, more than 3 SMs, too few pins, or a rate the chip cannot reach. Expected values come from the program's own host code and the protocol specs. Every result is published, failures included. No chip change is made for these programs except a bug fix, with a failing test first. "Nobody here has read" means not during this project; the models may have seen these public repositories in training.

## The rule

The operating rule this lane worked to:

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

Two units, because a script can hold several programs. Both are stated, with the same outcome classes.

**By program** (a `.program` in a `.pio` file, an `adafruit_pioasm.Program` or `assemble()` call, an `@rp2.asm_pio` function):

- Found: **44** = pico-extras 12 + Adafruit 23 + MicroPython 9. (The 23 is my count of the programs the 19 scripts build: 16 scripts have one, `led_brightness` 3, `print_c_program` 2, `rotaryencoder` 2. The coordinator's brief said 24; I could not reproduce that.)
- Not run as a program: **1**, `video_htiming_states`, a data table shown inside the `video_htiming` row (ruling 5 of this lane's brief).
- PASS **37**, PARTIAL **2** (`sd_cmd_or_dat`, `uart_tx`), FAIL **0**, OUT OF SCOPE **3** (`video_24mhz_composable_default`, `video_24mhz_composable_raw1p_2cycle`, Adafruit `rp2350_fifo`), DOES NOT ASSEMBLE WITH ITS OWN ASSEMBLER **1** (`control.pio`). 37 + 2 + 0 + 3 + 1 + 1 data table = 44.
- **Denominator for "ran unmodified": 39** = 44 minus the data table (1), minus OUT OF SCOPE (3), minus DOES NOT ASSEMBLE (1). Of the 39, 37 PASS and 2 are PARTIAL. `control.pio` is in the table and not in the denominator.

**By file or script** (the unit of the per-source tables below):

- Found: **35** = pico-extras 7 files + Adafruit 19 scripts + MicroPython 9 scripts. `pwm_fade.py` is not PIO (no `@rp2.asm_pio`), so **34** are counted.
- PASS **29** (pico-extras `audio_i2s`, `audio_pwm`, `audio_spdif`, `timing`; Adafruit 18; MicroPython 7), PARTIAL **2** (`sd_card.pio`, `pio_uart_tx.py`), FAIL **0**, OUT OF SCOPE **2** (`scanvideo.pio`, `pioasm_rp2350_fifo.py`), DOES NOT ASSEMBLE **1** (`control.pio`). 29 + 2 + 0 + 2 + 1 = 34.
- **Denominator for "ran unmodified": 31** = 34 minus 2 OUT OF SCOPE minus 1 DOES NOT ASSEMBLE: 29 PASS and 2 PARTIAL.

The sd_cmd_or_dat PARTIAL is a host-link limit: the command, response and block-read paths pass at the SD clocks the host link can drain (divider 16 for one data line, 64 for four); at the C code's divider 1 the host link cannot empty the 4-deep RX FIFO. NOT RUN (harness effort): one row, in the SD section.

## Results

Columns: source and file; program; words; SMs; program pins and the chip pins they map to (program pin 0 to 7 is `uio[0:7]`, 8 to 14 is `uo_out[0:6]`, 16 to 20 is `ui_in[0:4]`); divider at 60 MHz; outcome; what was checked and by which decoder; test. Test names are in `test/test_tp_*.py`; a name ending `_real` is the real-rate run behind `POLYGLOT_SLOW=1`.

Unless a row says otherwise, host-side idle sleeps of the script were scaled (the row says by how much; rows with no scale label ran unscaled), and the PIO divider is exactly what the script's own arithmetic gives. Expected values are from the source named in the row.

### pico-extras (sdk-2.3.1)

| File | Program | Words | SMs | Pins (program to chip) | Divider | Outcome | Checked, by what | Test |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `pico_audio_i2s/audio_i2s.pio` | `audio_i2s` | 8 | 1 | data 8, BCLK 9, LRCLK 10 (same) | 21+66/256 (44.1 kHz, `audio_i2s.c`) | PASS | divider; BCLK 2 ticks; LRCLK half period 16 BCLK; data bits, by this project's own Philips I2S decoder (from the spec) and sigrok `i2s`. High half of each pushed word is the right channel | `test_tp_pe_audio_i2s` |
| same | `audio_i2s_swapped` | 8 | 1 | LRCLK 9, BCLK 10 | same | PASS | as above with the clock pins exchanged | `test_tp_pe_audio_i2s_swapped` |
| `pico_audio_pwm/audio_pwm.pio` | `pwm_one_bit_dither` | 10 | 1 | 8 | 1 (`audio_pwm.c` sets none) | PASS | whole pin waveform equals a cycle model written from the program text: 136 cycles per dither bit, q + 2 high | `test_tp_pe_audio_pwm_1bit` |
| same | `pwm_two_bit_dither` | 12 | 1 | 8 | 1 | PASS | as above, 3 dither bits per loop. The entry point is index 9 by hand: `entry_point` is not `public` upstream (see observations) | `test_tp_pe_audio_pwm_2bit` |
| `pico_audio_spdif/audio_spdif.pio` | `audio_spdif` | 4 | 1 | side-set 8 | 4+226/256 (48 kHz) | PASS | In the C code's configuration: no TX join (`spdif_program_init` sets none), the host feeding the 4-deep FIFO while the SM runs, as the C code's DMA does (4 words, enable, then each word as soon as the FIFO has room: it kept ahead of the SM, last word (47) written at cycle 23282 against about 23381 by which the SM needs it (it takes word i at about enable + 312.5 x i, enable at 8694): a margin of about 99 cycles, no underrun). Divider; every one of the 24 subframes decoded from the pad by `tp_spdif.py` (own decoder written from IEC 60958: preamble B then M/W, 24-bit audio, V = U = C = 0, even parity, biphase-mark transition at every cell boundary; preamble patterns are SECONDARY: Wikipedia's S/PDIF table and sigrok's decoder source, the layout is primary. Preamble B is SECONDARY, UNVERIFIED against IEC 60958: the stimulus and the decoder take it from the same table, and sigrok cannot serve as a second source for B because it mislearns the pulse widths on a capture that starts at B; M and W are cross-checked by sigrok's annotations); cell-by-cell model; sigrok `spdif` annotations for samples, preambles (M, W alternating), parity bits, channel status (`C: 0`) and subcode. A stimulus builder that swapped X and Y would now fail on the preamble check. Extra run, labelled "config differs from C: TX join" | `test_tp_pe_audio_spdif`, `test_tp_pe_audio_spdif_join` |
| `pico_scanvideo_dpi/timing.pio` | `video_htiming` (with `video_htiming_states`, 4 words, as its data table) | 6 (+4) | 1 | hsync 8, vsync 9, den 10, clock 11 | 6 (5 MHz pixel clock) | PASS | clk, hsync, vsync, den per tick against a model of the mode its C code configures: line 112 pixel clocks, hsync 16, back porch 24, den spans active + front porch, vsync 2 lines; IRQ 0 and 1 at the end. The test turns on `PICO_SCANVIDEO_ENABLE_DEN_PIN` and `PICO_SCANVIDEO_ENABLE_CLOCK_PIN` (both 0 by default in `scanvideo_base.h`) and uses the video-clock-down divider (`scanvideo.c` forces `PICO_SCANVIDEO_ENABLE_VIDEO_CLOCK_DOWN` to 1; the header default is 0). It uses its own 5 MHz mode because no `vga_modes.c` entry divides 60 MHz: the entries' `clock_freq` values are 24 000 000 (most), 25 000 000 (640x480), 38 400 000 and 65 000 000; `scanvideo.c` panics unless the system clock is an integer multiple of 2 x the pixel clock (60 MHz / 48 MHz, / 50 MHz, / 76.8 MHz and / 130 MHz are not) | `test_tp_pe_dpi_video_htiming` |
| `pico_sd_card/sd_card.pio` | `sd_clk` | 2 | 1 | CLK 8 | 50 for init; 1 as in the C code's last step; 16 / 64 for the block reads | PASS | with `sd_cmd_or_dat`: the wire decoded by `tp_sd_check.py` (own CRC7/CRC16 and frame parser, sharing no code with the host port or the card model) and by sigrok `sdcard_sd`: CMD0, CMD8 (R7 echo 0x1AA), CMD55 + ACMD41 (R3, busy once then ready), CMD2 (R2, CID with its CRC7), CMD3 (R6), CMD7 (R1b), CMD55 + ACMD6; every command has start 0, transmission 1, end 1 and a correct CRC7, every response its CRC7 and index. Clock period 100 cycles at divider 50, and the clock pin toggles every cycle at divider 1 | `test_tp_sd_init` |
| same | `sd_cmd_or_dat` | 19 | 2 (cmd, dat) | CMD 0, DAT0..3 1..4 | as above | **PARTIAL** | PASS part: CMD17 single block read, 1 bit at divider 16: 512 bytes, the CRC16 word the PIO shifted in and the CRC16 on the wire (checker's own, bitwise from the spec) all equal the card's; 4 bit (ACMD6 = 2, run-time wrap 16/13) at divider 64: 512 bytes and one CRC16 per line. All commands and responses at divider 1 and divider 2 (the Ncr sweep). NOT PASS: the block read at the C code's divider 1, because the host link cannot drain the RX FIFO (section below). Highest divider-1-compatible part: commands and responses, and the first 4 data words (16 bytes) of a block | `test_tp_sd_read_block`, `test_tp_sd_read_block_4bit`, `test_tp_sd_ncr_sweep`, `test_tp_sd_read_block_div1` |
| `pico_scanvideo/scanvideo.pio` | `video_24mhz_composable_default` | 16 | 1 | 16 colour pins + 2 sync pins by default (`PICO_SCANVIDEO_COLOR_PIN_COUNT` 16, sync pins 2); DEN and CLOCK make 20 | n/a | OUT OF SCOPE | needs 16 colour output pins alone, against the chip's 15 output-capable pins (18 with sync, 20 with DEN and CLOCK) | static (`triage.json`, `make tp-static`) |
| same | `video_24mhz_composable_raw1p_2cycle` | 16 | 1 | same pin set | n/a | OUT OF SCOPE | same: 16 colour pins alone exceed 15 | static (`triage.json`, `make tp-static`) |
| `pico_scanvideo_dbi/control.pio` | (the file) | n/a | n/a | 17 outputs | n/a | DOES NOT ASSEMBLE WITH ITS OWN ASSEMBLER | pioasm 2.3.1: `control.pio:12.1-7: unknown directive .extern` (`.extern data_run_out`), and `set 0` side-set syntax is rejected. Upstream evidence: `src/rp2_common/CMakeLists.txt` has the build line commented out (`#pico_add_subdirectory(pico_scanvideo_dbi)`), and `video.pio` is missing. A second reason, not needed: 17 outputs against the chip's 15. Outside the denominator | static (`triage.json`, `make tp-static`) |

**NOT RUN (harness effort)**, one row for the SD card: CMD18 multi-block reads, the write path (CMD24/25), and card traffic at a divider-1 data read (see below). The far end for these was not built.

#### SD: the block read at the C code's divider 1 (PARTIAL), measured

The C code's last `sd_init` step is `sd_set_clock_divider(1)` (nothing defines `PICO_SD_CARD_EXTRA_CLOCK_DIVIDER`), a 2-cycle SD clock, so one 32-bit data word arrives every 64 cycles on one data line. The C code drains the RX FIFO with DMA. Here each word is a host-link transfer: a FIFO level poll plus a read, 1124 cycles for 4 words at best. `test_tp_sd_read_block_div1` measured, on the same card model, after a normal init:

- CMD17 and its R1 are correct on the wire at divider 1 (the command/response path is fine at divider 1; `test_tp_sd_ncr_sweep` checks it at 50, 2 and 1).
- At the first RX poll after the response, cycle 247600, the DAT SM's RX level is already 4 (full); successive polls at 248724, 249848, ... (every 1124 cycles) each find 4 and take 4. FDEBUG after the read is `0x06000004`: bit 2 is RXSTALL of SM 2 (the DAT SM).
- The first differing byte is byte 20 of 512 (the first 4 words, 16 bytes, were in the FIFO and are intact; the SM stalled on its autopush while the clock went on, so bits were lost), and 489 bytes differ.
- This is the host link's rate, not a program or chip deviation, so it is a PARTIAL for the harness and not a FAIL. The block reads that pass use divider 16 (1 bit) and 64 (4 bit); the thresholds in between were not swept.

The checker's plant p46 (divider 1, "response index mismatch") is the same family as the Ncr sweep below: a card whose start bit comes too early for this program at divider 1.

#### SD: how many clocks after the command end bit the program first looks for the response

By hand, from the program text (`sd_card.pio`) and the documented pin timing (`engine.md` R1, the RP2040 datasheet 3.5.6): the command's last bit is shifted out by `out pins, 1` at tick T. Then `jmp x--` (T+1), `out exec, 16` (T+2), the exec'd `jmp wait_high` (T+3), `set pins` (T+4), `set pindirs` (T+5), `out exec` (T+6), the exec'd `jmp receive_bits` (T+7), `out x` (T+8), `set pindirs 0` (T+9), and `wait 1 pin, 0` first evaluates at tick T+10, which is 5 SD clocks (2 ticks each) after the end bit's `out`. If the response's start bit is already low there, `wait 1 pin` waits for the first 1 in the response and everything after is misaligned. A pin written by an instruction at tick k is on the pad at k+1 and a synchronised input is seen 3 cycles after the pad changes (4 cycles round trip, which is d ticks at divider d). The end bit is sampled by the card at the clock edge at T+1, so a card that starts its response N rising edges after that edge is seen from tick T+1+2N+4/d, and the response is aligned only if that is after T+10: 2N > 9 - 4/d. Expected: N >= 5 for d >= 5, N >= 4 at d = 2, N >= 3 at d = 1. Measured on the chip (`test_tp_sd_ncr_sweep`, response aligned yes/no): d 50: N 4 no, N 5 yes; d 2: N 3 no, N 4 yes; d 1: N 2 no, N 3 yes. All six agree with the hand count. In wire terms (clock index of the response start bit minus that of the command end bit) the minimum is 6 at d >= 5, 5 at d = 2 and 4 at d = 1.

So: **program needs Ncr >= N** with N as above; the RP2040 is expected to behave the same by this count (same program, same documented pin timing); not checked on silicon (Pico 2 silicon-reference item). The SD spec's Ncr range is 2 to 64 clocks (SECONDARY: recalled, the spec text is not in this checkout), so a card at the spec minimum is outside what this program accepts: a limit of the program, not of the chip.

#### SD: start-up glitch seen on the wire

At the first rising SD clock edge the CMD pad is still low (the CMD and CLK SMs start in the same tick and the pad is driven low until the CMD SM's first `set pins`), so a card sees a start bit followed by the 80 idle ones: a 48-bit frame `0 111...1` with a bad CRC. The card model ignores it (a card ignores a command with a bad CRC7), and the wire check allows exactly one such frame in the first two clocks. This is in the C code's own sequence (it enables the three SMs together), not a chip finding.

### Adafruit_CircuitPython_PIOASM 1.3.8 (`examples/`)

All run through the scripts' own `adafruit_pioasm.Program` and a `rp2pio.StateMachine` shim (`programs/third_party/shims/cp_shim.py`) that writes to the chip over the host link. "Own classes" means the script has no code that starts the SM itself (rxuart, txuart, wrap, print_c_program), so it was instantiated through the script's own classes (ruling 3). "Hand config" means the script needs a library that is in none of the three trees, so the program text runs unchanged and the SM configuration is taken by hand from the script (ruling 2); no extra library was fetched.

| Script | Words | SMs | Pins (program to chip) | Divider | Outcome | Checked, by what | Test |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `pioasm_simpletest.py` | 2 | 1 | D13 to 0 | 30000 | PASS | divider; pin high 30000 cycles, low 30000 | `test_tp_cp_simpletest` |
| `pioasm_hello.py` | 3 | 1 | LED to 0 | 15000 | PASS | pin follows the written byte; sleeps x1/1000 | `test_tp_cp_hello` |
| `pioasm_led_brightness.py` | 2+2+1 | 1 | LED to 0 | 6000 | PASS | duty 1/4, 1/2, always on; sleeps x1/1000 | `test_tp_cp_led_brightness` |
| `pioasm_wrap.py` (assembler demo: no host config; divider chosen by the test) | 3 | 1 | 0 | none in the source; the test uses 60 (1 MHz) | PASS | the script is an assembler demo (no StateMachine, no host code). The test runs the assembled words on the chip with `set pindirs` first: 50% square wave, 60 cycles per level, as the program text (`set pins 0`, `set pins 1`, wrap) gives at that divider | `test_tp_cp_wrap` |
| `pioasm_print_c_program.py` (assembler demo: no host config; divider chosen by the test) | 4+4 | 1 | 8 | none in the source; the test uses 12.5 (4.8 MHz) | PASS | the script prints C arrays (no StateMachine, no host code). The printed words equal the assembled words, and the WS2812 program the first one assembles runs and sends 0xA5 0x3C as WS2812 frames at the test's divider | `test_tp_cp_print_c_program` |
| `pioasm_txuart.py` (own classes) | 4 | 1 | TX 12 | 65.1015625 | PASS | 8n1 frames at 115200: sigrok `uart` and the test's decoder | `test_tp_cp_txuart` |
| `pioasm_rxuart.py` (own classes) | 4 | 1 | RX 19 | 65.1015625 | PASS | bytes sent by `cocotbext-uart` read back in order | `test_tp_cp_rxuart` |
| `pioasm_neopixel.py` | 4 | 1 | 8 | 4.6875 | PASS | three 24-bit frames; sigrok `rgb_led_ws281x` and the test's decoder; 0 is 4 of 16 ticks, 1 is 9 of 16; sleeps x1/1000 | `test_tp_cp_neopixel` |
| `pioasm_i2sout.py` | 10 | 1 | data 8, BCLK 9, LRCLK 10 | 12.5 | PASS | sigrok `i2s` and the test's decoder; the script is left-justified, so sigrok's Philips decoder reads each word shifted one bit (the test accounts for it); host sleep (1 s) scaled x1/2000 | `test_tp_cp_i2sout` |
| `pioasm_pdm.py` | 2 | 1 | data 16, clock 8 | 39.0625 | PASS | PRBS-7 microphone far end; captured words equal consecutive 32-sample windows; bounded to the first words; host sleeps scaled x1/1000 | `test_tp_cp_pdm` |
| `pioasm_rotaryencoder.py` | 7+1 | 1 | A 16, B 17 | 375 | PASS | the script's own lookup table run over the driven Gray-code states equals the printed counter | `test_tp_cp_rotaryencoder` |
| `pioasm_7seg.py` | 1 | 1 | 0..13 | 15000 | PASS | pins step through the 4 buffered words, one per 15000 cycles; sleep x1/20 | `test_tp_cp_7seg` |
| `pioasm_i2s_codec.py` | 20 | 1 | out 8, in 1, BCLK 9, LRCLK 10 | 9.765625 | PASS | write_readinto reads back what was written (loopback far end). The script's own `print` raises a CPython-only `Precision not allowed` error after the call returns; the test accepts exactly that | `test_tp_cp_i2s_codec` |
| `pioasm_blink.py` | 9 | 1 | LED to 0 | 1 (script asks 125 MHz; clamped to 60 MHz) | PASS | bounded window: divider 1, the LED rises once and stays high; this fast test checks only that the program runs (a full period is 24 000 007 cycles and cannot be in a bounded window, and the first-edge cycle is not asserted). Real rate (verilator, 1265 s): one full period, rise to rise: high 12 000 003 cycles, low 12 000 004, rise-to-rise 24 000 007, from x = 60 MHz // 5 = 12 000 000 | `test_tp_cp_blink_fast`, `test_tp_cp_blink_real` |
| `pioasm_background_morse.py` | 4 | 1 | LED to 0 | 60 | PASS | bounded window: divider 60, one rise that stays high (the script's host sleeps are skipped: scale 1e9, 1 sleep); this fast test checks only that the program runs, and a full element is 7 682 100 cycles. Real rate: the first two elements (on, off) are 7 682 100 cycles each (3 + 32 x 4001 ticks of 60) and the third element's rise is exactly 2 x 7 682 100 after the first | `test_tp_cp_morse_fast`, `test_tp_cp_morse_real` |
| `pioasm_neopixel_bg.py` (hand config; program unchanged; script not run: needs adafruit_pixelbuf) | 11 | 1 | side-set 8 | 4.6875 | PASS | 72 bits at 12.8 MHz; GRB frames 0a0000, 000a00, 00000a; sigrok `rgb_led_ws281x` | `test_tp_cp_neopixel_bg` |
| `pioasm_pulsegroup.py` (hand config; program unchanged; script not run: needs ulab, adafruit_ticks, adafruit_motor) | 4 | 1 | 0, 1 | 6.1035 (the script's defaults: maxval 65535, period 20 ms, frequency 9 830 400) | PASS | bounded window: divider read back; pin 1 high for 128 units of 18.31 cycles; pin 0's first pulse is 64 units plus up to two host word times (the SM waits for its next word from the host link at the start). Real rate (slow): rise to rise of pin 0 is 1 199 616 cycles (65536 units at the divider 6 + 26/256 that the 8-bit fraction allows; the script's 20 ms is 1 200 000, 0.03% apart), and the widths of the later periods are exactly 64 and 128 units. The values and phases (64/0 and 128/64) are the test's own data, chosen so both pulses fall early in the period | `test_tp_cp_pulsegroup`, `test_tp_cp_pulsegroup_real` |
| `pioasm_7seg_fader.py` (hand config; program unchanged; script not run: needs ulab) | 8 | 1 | script pins 9..22 remapped to chip 0..13 | 1 (script asks 125 MHz; clamped) | PASS | the delay words are exactly what the script builds. The host link (about 230 cycles a word) cannot refill the FIFO at the SM's rate (the SM drains the looped buffer faster than it is written), so the SM stalls on `pull` between states: the check is that the settled (output enable, pad, uo) states follow the stream triples in order, in a 100 000-cycle window; the delay durations are not checked | `test_tp_cp_7seg_fader` |
| `pioasm_rp2350_fifo.py` | 8 | 1 | GP25 | n/a | OUT OF SCOPE | needs PIO version 1 (`pio_version=1`, `fifo_type='txget'`: RP2350 encodings the chip's version 0 does not have) | static (`triage.json`, `make tp-static`) |

### micropython v1.29.0 (`examples/rp2/`)

Run through `programs/third_party/shims/mp_shim.py`, which gives `rp2.asm_pio`, `rp2.StateMachine` and `machine.Pin` over the host link and uses the vendored `rp2.py`.

| Script | Words | SMs | Pins (program to chip) | Divider | Outcome | Checked, by what | Test |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `pio_1hz.py` | 10 | 1 | 25 to 0 | 30000 | PASS | bounded: divider, IRQ handler called for flag 0, pin rises once. Real rate (slow): high phase 1000 ticks = 30 000 000 cycles (source comment "Cycles: 1 + 1 + 6 + 32 x 31 = 1000") | `test_tp_mp_pio_1hz`, `test_tp_mp_pio_1hz_real` |
| `pio_exec.py` | 0 | 1 | 25 to 0 | 1 | PASS | `exec(set pins 1)` then `set pins 0`: pin 0 to 1 to 0; sleep x1/1000 | `test_tp_mp_pio_exec` |
| `pio_pinchange.py` | 3 | 2 | in 16, 17 | 1 | PASS | low on 16 raises IRQ 0 once, low on 17 raises IRQ 1 once, no handler for a pin that stays high | `test_tp_mp_pio_pinchange` |
| `pio_pwm.py` | 6 | 1 | side-set 25 to 0 | 3 (freq 20 MHz) | PASS | slow only (verilator, 70 s): pulse widths 2x + 2 ticks, period 3 + 2 x 65536 + 1 ticks = 393 228 cycles, monotone values; host sleeps x1/1000 | `test_tp_mp_pio_pwm` (slow) |
| `pio_quadrature_encoder.py` | 8 | 1 | A 16, B 17 | 375 | PASS | the script's own table run over the driven states equals the printed counter; sleep x1/1000 | `test_tp_mp_pio_quadrature_encoder` |
| `pio_uart_rx.py` | 4+9 | 1 | RX 19 | 781.25 (freq 76800) | PASS | bounded: first 2 chars. Real rate (slow): the full texts of `uart_rx_mini` and `uart_rx`, 9600 baud from a `cocotbext-uart` source | `test_tp_mp_pio_uart_rx_bounded`, `test_tp_mp_pio_uart_rx_full` |
| `pio_uart_tx.py` | 5 | 8 in the script; 3 run | script 10..17; SM0..2 on chip 8, 9, 10 | 65.1015625 (freq 921600) | **PARTIAL** | SM0 to SM2: each line carries `Hello from UART n!\n` exactly, decoded by the test and by sigrok `uart`. SM3 to SM7: OUT OF SCOPE (more than 3 SMs at once). Puts to an absent SM are dropped; the script runs unchanged | `test_tp_mp_pio_uart_tx` |
| `pio_ws2812.py` | 4 | 1 | side-set 22 to 8 | 7.5 | PASS | three frames of 8 x 24 bits equal the script's pixel words; sigrok `rgb_led_ws281x` and the test's decoder; sleeps x1/100 | `test_tp_mp_pio_ws2812` |
| `pwm_fade.py` | n/a | n/a | n/a | n/a | not PIO | uses no `@rp2.asm_pio`; not counted | n/a |

## FAIL

None. Every program that ran matched its source or the spec. If a later run finds one, it is written as an xfail test with a reason that points here, and the stimulus and values go in this section.

## PARTIAL: `pio_uart_tx.py`

The script starts 8 SMs, each a transmitter on its own pin at 115200 baud. The chip has 3 SMs. SM0, SM1 and SM2 run on chip pins 8, 9 and 10 (script pins 10, 11, 12) and each sent `Hello from UART n!\n` correctly, with every byte decoded by sigrok's `uart` decoder and by the test's own decoder. SM3 to SM7 are OUT OF SCOPE for the rule "needs more than 3 SMs at once". Script pins 13 to 17 would also be chip pins that are inputs or reserved.

## PARTIAL: `sd_cmd_or_dat` (sd_card.pio)

Passes at the SD clocks the host link can drain (divider 16 for the 1-bit block read, 64 for the 4-bit one), and for every command and response at dividers 50, 2 and 1. The block read at the C code's divider 1 is not received: the host link empties the 4-deep RX FIFO once per 1124 cycles for 4 words, the SD data arrives at one word per 64 cycles, and the DAT SM stalls (FDEBUG `0x06000004`, RXSTALL of SM 2). Values and the highest divider-1-compatible part are in the SD section above.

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
- **CircuitPython write replication.** `StateMachine.write()` and `background_write()` push the buffer to the TX FIFO through the host link, element size 1, 2 or 4 bytes (`'L'` is 4), with the host waiting on FIFO space; `background_write(loop=...)` repeats from a live buffer. The host link takes about 230 cycles per word, so feeds above that rate use the joined TX FIFO, a slower SD clock (16 for 1-bit reads, 64 for 4-bit reads); where the host link cannot keep up (7seg_fader, SD at divider 1) the row says so. A looped `background_write` that the SM drains as fast as it is refilled ends only at the run's cycle budget.
- **Hand-config rows** (neopixel_bg, pulsegroup, 7seg_fader) are exactly what the script's constructor sets, written out by hand; the PIO program text is the script's own.
- **Pin map.** Program pins are mapped to the chip as described at the top of the results; a remap (7seg_fader, uart_tx, ws2812, print_c_program) is in its row.

## Run record

iverilog, as in CI (`make`, modules `test_tp_cp_basic`, `test_tp_cp_proto`, `test_tp_cp_hand`, `test_tp_mp`, `test_tp_pe`, `test_tp_sd`, `test_tp_slow`, plus `test_proto_uart` as an existing protocol module): 45 tests, 39 PASS, 0 FAIL, 6 SKIP (the `POLYGLOT_SLOW` ones), 3837 s wall, one simulation under a 700 MB cap. The fast tests of `test_tp_slow` were changed after that run and rerun on iverilog separately (see the commit log).

Verilator, `POLYGLOT_SLOW=1` (real rate), measured wall times:

| Test | Result | Wall |
| --- | --- | --- |
| `test_tp_cp_blink_real` (one full period, rise to rise 24 000 007 cycles) | PASS | 1265 s |
| `test_tp_cp_morse_real` (two elements of 7 682 100 cycles and the third's rise) | PASS | 745 s |
| `test_tp_cp_pulsegroup_real` (three periods, 2.7 M cycles) | PASS | 118 s |
| `test_tp_mp_pio_1hz_real` (30 000 000 cycles high) | PASS | part of a 3843 s module run |
| `test_tp_mp_pio_uart_rx_full` (both programs, full texts) | PASS | part of the same run |
| `test_tp_mp_pio_pwm` | PASS | about 70 s |

Verilator, fast tests: `test_tp_sd` 5 tests PASS in 120 s; `test_tp_cp_hand` 3 PASS; `test_tp_slow` fast tests 2 PASS.

`make tp-static`: 7 tests pass, also from a clean `git archive` of the head with `python3 -B -m unittest test_tp_static`. `dune build --root .` rc 0.

Plants run against these tests: swapping the X and Y preamble patterns in the S/PDIF stimulus builder makes both S/PDIF tests fail (23 of 24 subframes differ in preamble, decoded from the pad by `tp_spdif.py`); the Ncr sweep fails if the expected minima are shifted by one.

## How to run

- `make tp-static` (in `test/`): simulator-free checks (vendored files match the manifest; pioasm JSON present; triage accounts for every file). From a clean `git archive`: `python3 -B -m unittest test_tp_static` in `test/`.
- `make` (in `test/`): the fast `test_tp_*` modules run in the main cocotb gate with iverilog.
- The real-rate runs (the nightly `third-party-slow` job uses exactly this):

  ```
  cd test
  POLYGLOT_SLOW=1 make SIM=verilator EXTRA_ARGS="--timing -Wno-fatal -Wno-lint -Wno-style -Wno-UNOPTFLAT" COCOTB_TEST_MODULES=test_tp_slow,test_tp_mp,test_tp_cp_hand
  ```

  Without `--timing` Verilator stops with `%Error-NEEDTIMINGOPT`.
- `dune build --root . @programs/third_party/runtest`: pgasm's JSON for every pico-extras file that assembles equals pioasm 2.3.1's JSON.
