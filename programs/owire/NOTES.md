# owire: 1-Wire bus master, standard speed (own program)

Own program, not from pico-examples. One state machine (SM0), 32 of 32 words, page 0. It runs the
1-Wire master slots of Analog Devices / Maxim AN126 (standard speed) on one open-drain pin. The host
(`host.py`) picks the slot by sending its entry address; the program does the timing.

## Files

- `owire.pio`: the source. `owire.pioasm.json` is the official pioasm 2.3.1 output; `owire.json` is
  pgasm's. The two are identical (`dune test` checks it).
- `owire.config.json`: the register values for pgsim (below). `owire.trace`: pgsim output for three
  slots (write 1, write 0, read) with the bus held high.
- `host.py`: MicroPython host on `sw/host/polyglot.py`, and CPython for tests. Reset, presence, bit
  and byte I/O, ROM read with CRC-8 check, skip ROM.
- `dune`: pgasm, pioasm and trace checks.
- The behavioural tests are `sw/host/test/test_prog_owire.py`, with a slave model in
  `sw/host/test/owire_model.py` (written from AN126, not from the program).

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| DQ | 0 | `uio[0]` | SET, OUT and IN base 0 (count 1). Open drain: the pad level is always 0 (`set pins` is never used). `set pindirs, 1` drives the line low, `set pindirs, 0` releases it. |

The pull-up is on the board or the testbench. `uio[0]` is also the I2C SDA pin of `programs/i2c`, so
owire and `i2c` collide.

## Register configuration (`owire.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x003C0000` | 60.0: one PIO tick = 1 us (60 MHz / 60) |
| PINCTRL | `0x04100000` | SET count 1 base 0; OUT count 1 base 0; IN base 0 |
| SHIFTCTRL | `0x00080000` | OUT right, IN left (so a bit read into X lands in ISR bit 0), no autopush or autopull, thresholds 32 |
| EXECCTRL | `0x0001F000` | wrap 31 to 0 (the program does no wrapping; the host sets the entry) |

## Algorithm

The TX word is an entry address in bits [4:0]. `pull block; out pc, 5` jumps to it. Every op ends with
`jmp main`. Each op is timed by its own delay instructions.

| Op (entry) | Waveform (AN126 name, standard speed) | Program |
| --- | --- | --- |
| reset (19) | low 482 us (AN126 H >= 480 us); release; sample DQ at 70 us (I); wait 410 us (J) to a 960 us slot; push 1 if DQ was low | `set pindirs,1`, loop of 15 x 32 us, release, `nop` 70 us, `mov x,!pins`, `in x,1`, `push`, loop of 12 x 32 us + 26 us |
| write 0 (2) | low 60 us (C), release 10 us (D); slot 70 us | `set pindirs,1`, `nop [26]`, `nop [31]`, release `[9]` |
| write 1 (7) | low 6 us (A), release 64 us (B); slot 70 us | `set pindirs,1 [5]`, release `[31]`, `nop [31]` |
| read (11) | low 6 us (A), release, sample at 13 us (E), release until 71 us (F); push the bit | `set pindirs,1 [5]`, release `[2]`, `mov x,pins`, `in x,1`, `push`, `nop [31]`, `nop [22]` |

The op word is pulled at the start of the slot, so each slot starts 2 us after the previous one ends
(`pull`, `out pc`, `jmp main`). The slot-to-slot period is therefore 73 us for a write 1 (70 us
slot plus 3 us dispatch), within AN126's slot limits.

**Reset result.** RX gets one word per reset: bit 0 is 1 when a device pulled DQ low at the sample.
**Read result.** RX gets one word per read: bit 0 is the bit read. Other bits are 0.

## Host protocol

- `reset()`: one TX word (entry 19), wait 1 ms, read RX. Returns True if a device answered.
- `write_bit(b)`: one TX word (entry 7 or 2). No RX.
- `read_bit()`: one TX word (entry 11), wait, read RX.
- `write_byte`, `read_byte`: LSB first, 8 ops.
- `read_rom()`: 0x33, then 8 bytes. The CRC-8 (Dallas, x^8 + x^5 + x^4 + 1, reflected 0x8C) of all 8 bytes must be 0, or the call raises.
- The FIFO is depth 4. A host can queue up to 4 op words, but each read needs its RX word before the
  next read op, or RX backs up (RX depth 4 also).

## Timing (checked)

From pgsim VCD (`pad_oe` and `sm0.x` per cycle, 60 cycles per us), in `test_prog_owire.py`:

- reset low 482 us (asserted 480 to 500 us);
- write 1 low 6 us; write 0 low 60 us; slot starts 70 to 75 us apart;
- read low 6 us, and the sample (first change of `sm0.x`) 13 us after the falling edge (within 0.5 us).

Closed loop, against the slave model (`owire_model.py`):

- presence is seen only if the device's presence window covers the host's sample, and the window
  [62, 74) us after release answers yes, [40, 58) no, and [80, 140) no. So the sample lies between
  60 and 75 us after release (AN126: the master samples 60 to 75 us after release).
  The sample time from the VCD is not used, since `sm0.pc` lags the instruction it shows.
- write slots: the slave reads 0 for the 60 us low and 1 for the 6 us low.
- read ROM: the bytes and CRC-8 of the test ROM match.

## Limits

- Standard speed only (AN126 section on standard speed). No overdrive: the 1 us tick is too coarse.
- Read sample at 13 us after the falling edge (it was 9 us). A DS18B20 holds the line low for a 0 until at least 15 us
  after the fall (data valid 15 us), so 13 us is inside that window and gives a weak pull-up 7 us (not 3) to rise
  after the master's release at 6 us. The input synchroniser adds about 3 cycles (0.05 us) and is not an issue.
- The slave model releases a 0 bit 30 us after the master's falling edge (real slaves: 15 to 60 us) and starts to pull
  at the falling edge, overlapping the master's low, so the bus has no glitch. With the old model (bus held 50 us after the
  release, pulled 0.5 us after it) sigrok's `onewire_link` decoder printed "Time slot not long enough" on every read
  slot; the run of reset, 0x33 and an 8-byte ROM read through `sigrok-cli -P onewire_link:owr=dq,onewire_network` now has
  no warnings and decodes ROM 0xa200000001b81c02 (the same bytes, MSB first).
- No per-cycle stepper is used for the 1-Wire host calls, and none can be: a host register access costs 344 cycles inside
  the transport, which no stepper can split. The tests lane runs a real-time cocotb slave against the chip netlist, which
  covers that case.
- Presence and reads depend on the host link only through the TX FIFO: the program waits for the host.
  A host that is late delays the next slot, and the bus stays released (high) meanwhile, which is
  allowed by AN126 (recovery time), so it is not a timing error.
- Only one device on the bus is assumed for `read_rom`: with more devices the ROM read collides (the
  search algorithm is not implemented).
- The pioasm oracle's `publicLabels` give the entry addresses; `host.py` adds the load offset.

## Standards cited

- Analog Devices / Maxim AN126 (standard-speed master timing, slots A to J). The values above come
  from AN126 as quoted in the 1-Wire literature (tool access to AN126 was unavailable here, so the
  letter values are from memory; check them against the note before relying on them).
- ROM CRC-8: Maxim/Dallas application note 27 (CRC-8 polynomial x^8 + x^5 + x^4 + 1).

## Sources (checked this round)

- Analog Devices AN126 could not be reached (no answer). The Wikipedia "1-Wire" article, which cites the Book of
  iButton Standards, gives reset 480 us minimum, write-0 low 60 us, write-1 low 1 to 15 us, and the master read
  sample within 15 us. The program's 480 us reset, 60 us write-0, 6 us write-1 and 9 us read sample fall inside
  those limits. The AN126 clause numbers and the presence window (60 to 75 us) are still from memory.
