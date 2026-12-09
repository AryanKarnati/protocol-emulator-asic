# i2c: I2C controller (write and read), with the pio_i2c.c sequences

## Source

- `i2c.pio`: unmodified copy of `pio/i2c/i2c.pio` from raspberrypi/pico-examples, tag `sdk-2.3.1`
  (commit `0d62f75bafc2c8120d3276c3343d1a9195e909e9`, see `sw/pgasm/test/corpus/MANIFEST.md`).
  BSD-3-Clause header kept; licence text in `programs/LICENSE.pico-examples.TXT`. The file has two
  programs: `i2c` (the controller, loaded into IMEM) and `set_scl_sda` (the four-instruction table the host
  sends through the FIFO, never loaded). This directory tests `i2c`.
- `i2c.pioasm.json`: official pioasm 2.3.1 output for the whole file.
- `i2c.json`: pgasm output for the whole file. Must equal `i2c.pioasm.json`.
- `i2c.config.json`: the fixed configuration of the trace.
- `i2c.trace`: pgsim trace (see "What the trace shows": it is a limited record).
- `host.py`: the host side (block 4), mirrors `i2c_program_init` and the functions of `pio_i2c.c`. See
  "Host script".

## Pins and rate (protocols.md 3)

SDA is program pin 0 (`uio[0]`, IN, OUT, SET and JMP pin), SCL is pin 1 (`uio[1]`, side-set, with
pindirs). SCL must be SDA + 1 (the WAIT on pin 1 is relative to IN base 0). The divider is 60 MHz /
(32 × f_SCL): 18 + 192/256 at 100 kHz, 4 + 176/256 at 400 kHz. Both rates are tested.

**Open drain.** `i2c.pio` expects the output enable inverted on SDA and SCL ("The OE outputs should be
inverted in the system IO controls!"). So `i2c_program_init` calls `gpio_set_oeover(pin, INVERT)` for both,
and the chip needs PAD_INV OE_INV bits 0 and 1 (`uio` 0 and 1, protocols.md 2.2). Without it the program
cannot drive the bus: a released line is driven low. The pull-ups are on the board or in the testbench.

## Fixed configuration (`i2c.config.json`)

| Setting | Value | Why |
| --- | --- | --- |
| Clock divider | 18.75 (`clkdiv` 0x0012C000) | 100 kHz. The trace uses 400 kHz (0x0004B000), see below |
| PINCTRL | 0x44100400 | SIDESET_COUNT 2 (optional: one pin plus the enable bit) at base 1, SET_COUNT 1 and OUT_COUNT 1 at base 0 |
| SHIFTCTRL | 0x20830000 | OUT shifts left, autopull at 16. IN shifts left, autopush at 8 (`sm_config_set_out_shift(&c, false, true, 16)` and `sm_config_set_in_shift(&c, false, true, 8)`) |
| EXECCTRL | from the JSON | Side-set pindirs and optional side-set, wrap 12 to 17 |
| Entry | 12 (`"entry"` in pgsim) | `i2c_offset_entry_point` |

The trace uses 400 kHz so the trace is short.

## What the trace shows, and why it is limited

The trace shows the START condition and then a stall. Pad transitions: SDA low at cycle 1 (the
`set pindirs, 1` of the init, which drives SDA low in pgsim), both lines high from cycle 80, SDA falling
while SCL is high at cycle 427 (the START), and SCL falling at cycle 465. After that the program is at
`wait 1 pin 1` (`pc=5`, `stall=wait_pin`) and the trace ends at cycle 600.

- **Why it stalls.** pgsim is the RP2040 pad model. There, a PIO direction of 1 drives the pad low when the
  output level is 0. The i2c program releases a line by setting its direction to 1, which only works with
  the OE inverted (above). pgsim has no PAD_INV, so SCL is held low by the PIO and never goes high, and the
  program waits forever. The trace shows this.
- **What it still shows.** The pads with pull-ups (`--pins 0:3`), the START sequence (escape, then
  the table), and that the TX words are consumed in order up to the stall (`tx=3` left in the FIFO).
  The header and the data never go out in pgsim.
- **Where the real check is.** The bus behaviour is checked on the chip (protocols.md 5, the cocotb tests,
  and `test_prog_i2c.py` once chip-serve has PAD_INV).

This is a finding for the Model lane: pgsim has no PAD_INV, so no i2c trace can show a write through
pgsim. The trace is kept as the record of what pgsim does without it.

## Stimulus, as passed to `pgsim_cli`

- `--init-instr e081` (`set pindirs, 1` for SDA). SCL's direction is not set in the trace: pgsim's SET
  takes one base, and the C code sets both lines with `pio_sm_set_pins_with_mask`. The host script does both.
- `--pins 0:3`: both pads held high (pull-ups).
- The TX words of a write to address 0x44 with one byte 0x5A, as `pio_i2c_write_blocking` pushes them, with
  the FIFO fed at cycles 0, 400 and 3000 (the TX FIFO is 4 deep, not joined):
  - cycle 0: escape 2, `SC1_SD0` (0xFF80), `SC0_SD0` (0xF780), `mov isr, null` (0xA0C3), each replicated;
  - cycle 400: header `(0x44 << 2) | 1` = 0x111, data `(0x5A << 1) | (1 << 9) | 1`, the stop escape, `SC0_SD0`;
  - cycle 3000: `SC1_SD0`, `SC1_SD1`.
- `--cycles 600 --trace`.

## Host script (`host.py`)

- **FIFO word.** Each TX entry is 16 bits, stored by `*(io_rw_16 *)&txf = data`. The bus replicates a
  16-bit store into both halves of the word, so the host writes `(data << 16) | data`. The autopull with
  threshold 16 reads the top half first, so the bits are the same. The header is `(addr << 2) | 1` (write)
  or `| 3` (read): the 8-bit address with R/W in bit 0 of the wire byte, and NAK bit 0 set. A data word
  is `(byte << 1) | (final << 9) | 1`. A read data word is `(0xFF << 1)`, with `final | NAK` on the last.
- **RX.** Autopush at 8 bits, shifted left: the byte is in bits 7:0. `pio_i2c_get` returns the low byte.
- **Escape words.** `2 << 10` (three instructions follow: a START, or a STOP), `4 << 10` (a repeated START,
  four instructions), with the table words `F780`, `F781`, `FF80`, `FF81` and `mov isr, null` (`A0C3`).
  These are the `set_scl_sda` program's encodings, from pioasm.
- **Error and resume.** `pio_i2c_check_error` is the SM's IRQ flag (`irq()`). `pio_i2c_resume_after_error`
  drains the TX FIFO (`out null, 32`, `0x6060`, each: the SM has autopull, so a PULL would be a no-op
  while the OSR is full, as `pio_sm_drain_tx_fifo` handles it), jumps to the entry (`JMP 12`, the wrap bottom), and
  clears the flag. `pio_i2c_wait_idle` clears the TXSTALL flag in FDEBUG and polls it.
- **Autopush.** `pio_i2c_rx_enable` sets or clears AUTOPUSH in place (`set_autopush`), so the FIFO is not
  flushed.
- **Pull-ups.** `gpio_pull_up` has no counterpart: the board or the testbench holds the lines high.
- **Deviations (resume).** After the TX drain, one more `out null, 32` (`0x6060`) runs before the
  `JMP 12`. The drain leaves the last drained word in a full OSR (the autopull refill, engine.md R5),
  and the entry's `out x, 6` would read it as a command. When the OSR is already empty, the OUT stalls
  and the JMP's INSTR write replaces it (engine.md H7). Observed in the absent-NACK test: after the drain
  DBG_CNT = `0x07000008`, OSR count 0 (full), so the extra OUT ran. This is not in the C code.
- **Deviations.** The `sm_config` object is replaced by `init` arguments. The pins are set after `init`
  (the SM is disabled for both). `i2c_bus_scan.c` and the 10-bit addressing are not ported.

## Tests

`sw/host/test/test_prog_i2c.py`.

- **Words and sequences, now**, against a consuming FIFO stand-in: START, STOP and repeated START words;
  the write (header, data with FINAL on the last byte, the stop); the read (header, 0xFF data, FINAL and
  NAK on the last, the address byte dropped); the error path (the flag, the resume's JMP to 12, the second
  stop); the FDEBUG clear before the TXSTALL wait; the RX low byte.
- **Chip-serve, waiting for PAD_INV** (skipped until HWCFG version 2): the init registers (CLKDIV at both
  rates, SHIFTCTRL, EXECCTRL side-set and wrap, PINCTRL); a write to an absent slave, with the lines pulled
  up, returns -1 (the header is not acknowledged); a write with SDA held low (every ACK slot reads low)
  returns 0 and drains the TX FIFO.
- The read-with-a-slave and the clock-stretch cases are the cocotb tests (protocols.md 5). They need a
  slave model that runs cycle by cycle, which chip-serve (frames advance the clock) cannot provide.

## Regenerate the trace

```
cd programs/i2c
pgsim --program i2c.json --name i2c --config i2c.config.json --init-instr e081 --pins 0:3 \
      --tx 0x08000800 --tx 0xFF80FF80 --tx 0xF780F780 --tx 0xA0C3A0C3 \
      --at 400:tx:0:0x01110111 --at 400:tx:0:0x02B502B5 --at 400:tx:0:0x08000800 --at 400:tx:0:0xF780F780 \
      --at 3000:tx:0:0xFF80FF80 --at 3000:tx:0:0xFF81FF81 --cycles 600 --trace > i2c.trace
```
