# i2c_target: I2C target, one SM, host-dispatched (own program)

Contract: [docs/protocols.md](../../docs/protocols.md) §3 (`i2c_target`) and §4 (host script), and
the §5 test "write, repeated START, read". Own program: not from pico-examples. One state machine
(SM0), 32 words (the whole IMEM). The host makes every per-byte decision (ACK, next state, the next
byte to send) and sends it back in one word. START and repeated START are announced to the host by
a marker word in RX. There is no address compare in the program.

## Source and files

- `i2c_target.pio`: written for this project. Assembles with `pioasm -o json` (official 2.3.1,
  `i2c_target.pioasm.json`) and with `pgasm` (`i2c_target.json`); the two are identical.
- `i2c_target.config.json`: the register values for pgsim (below).
- `i2c_target.trace`: pgsim output for four bus cases, one pgsim run each, concatenated; each case
  starts with a `# case NAME` line.
- `host.py`: MicroPython host on `sw/host/polyglot.py`. `python3 host.py --pgsim PATH` runs a self-test
  on the whole-chip model (`pgsim chip-serve`) with a bit-banged controller on uio[2:3]. The dispatch
  labels come from the assembled JSON (`publicLabels`) plus the load offset.
- `dune`: pgasm, pioasm and trace checks (`dune build @programs/i2c_target/runtest --root .`).

## Pins

| Signal | Chip pin | Pad | Use in the program |
| --- | --- | --- | --- |
| SDA | 2 | `uio[2]` | IN, OUT and SET base 2. `out pindirs` drives SDA, `in pins` samples it, `wait gpio 2` |
| SCL | 3 | `uio[3]` | Side-set base 3 (pindir only), JMP pin 3, `wait gpio 3` |

Open drain. The pad level is always 0 (`set pins, 0` at init, and nothing writes it again). The pin
direction drives the bus: direction 1 drives low, direction 0 releases. SCL is held low by a side-set
with `SIDE_PINDIR` (`side 1` = stretch). `set pindirs, 0` at init releases both.

## Register configuration (`i2c_target.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00020000` | 2.0. One PIO tick is 2 sysclk cycles (33 ns at 60 MHz). The same divider at 100 and 400 kHz (see Timing) |
| PINCTRL | `0x48110C42` | SIDESET_COUNT 2 (enable bit + 1 pin, opt), SET count 2 base 2, OUT count 1 base 2, IN base 2, SIDESET base 3 |
| SHIFTCTRL | `0x10810000` | PUSH_THRESH 8, PULL_THRESH 8, AUTOPUSH on, AUTOPULL off, IN and OUT shift left (MSB first) |
| EXECCTRL | `0x63004100` | SIDE_EN 1 (opt), SIDE_PINDIR 1, JMP_PIN 3, WRAP_TOP 4, WRAP_BOTTOM 2 (the JSON has the same wrap) |
| entry | 2 | the SM starts at `idle` (word 0 would read x = 0 as a START) |
| INPUT_SYNC_BYPASS | 0 | synchronisers on (3-cycle input latency) |

FIFO depth 4 in each direction (no FJOIN).

## Words and program counter labels

The program loads at offset 0, so the PC values are the word numbers. The dispatch labels that the
host uses are the public ones (`publicLabels` in the JSON).

| PC | Label | Role |
| --- | --- | --- |
| 0 | `edge` | reached when SDA changes while SCL is high (from `poll`). x = SDA after the change: 0 = START or repeated START (to `start`); 1 = STOP (falls through to `txchk`) |
| 1 | `txchk` | after a read byte: x = 0 (controller ACK) sends the next byte. x = 1 (NACK, or STOP from `edge`) falls through to `idle` |
| 2 to 4 | `idle` | wait for SDA to fall while SCL is high (START). Word 4 wraps to 2 when SCL is low (WRAP 4 to 2) |
| 5 | `start` | SCL falls after START. Clear the OSR, push the START marker |
| 5, 6, 7, 8 | | `wait 0 gpio 3`; `mov osr, null`; `mov isr, ~null`; `push block side 1` (marker; stretches SCL low if RX is full) |
| 9 | `byte` | drive bit 7 (during SCL low), wait for SCL high and sample it (the first-bit window) |
| 14 | `poll` | while SCL is high, watch SDA; a change goes to `edge` |
| 19 to 24 | `bit` | `set x, 6`; bits 6 to 0: drive, SCL high, sample (autopush at the eighth bit), SCL low |
| 25 | (ack) | `pull block side 1`: stretch SCL low until the host's word; drive the ACK bit; release SCL; sample the ACK clock |
| 31 | (out pc) | `out pc, 5`: the host's next PC, from the word |

Words 0 to 4 and 5 to 31 are one program: `edge` and `txchk` are only reached by jumps and the
fall-through from `edge`; `idle` is the wrap region.

## Words to the host

- **RX word, marker**: `0xFFFFFFFF`, pushed at every START and repeated START (not at STOP). The next
  RX word is an address byte. A marker needs no TX word.
- **RX word, byte**: the byte in bits 7:0, pushed by autopush at the eighth bit. Bits 31:8 are zero.
  One word per byte the SM completes: a received byte (write), or a loopback of the byte the target
  sent (read; the SM samples its own drive, so the value is the byte sent).
- **TX word** (one per byte RX, pushed by the host): bit 31 = ACK drive (1 drives SDA low = ACK; 0
  releases); bits 30:26 = next PC (5 bits, load offset 0); bits 25:18 = drive bits for the next byte
  (1 = drive low, 0 = release; MSB first); bits 17:0 zero.
- **Host choices** (`host.py`):
  - address matches, write: `word(1, byte)`.
  - address matches, read: `word(1, txchk, ~reg[ptr])`. The target's own ACK drive reads as 0, so
    `txchk` sends the next byte.
  - address does not match: `word(0, idle)` (NACK, the SM goes idle; the rest of the transaction is
    ignored until the next marker).
  - write data byte: `word(1, byte)`.
  - read loopback: `word(0, txchk, ~reg[next])`. The controller ACK or NACK decides whether the
    preloaded byte is sent; a NACK falls through to `idle` at word 1 (no drive-bit clear is needed,
    `start` clears the OSR).

## Algorithm

1. `idle` (2 to 4): wait for SDA to fall while SCL is high; `jmp pin` confirms SCL is high (START).
   From `edge` with x = 0 the SM goes to `start` directly.
2. `start` (5 to 8): wait for SCL to fall, clear the OSR, push the marker (stretch if RX is full).
3. The first-bit window (9 to 18): SCL rises; sample SDA into Y. Poll while SCL is high: any change of
   SDA jumps to `edge` (START or repeated START if SDA fell; STOP if it rose).
4. Bits 6 to 0 (19 to 24): drive (during SCL low), SCL high, sample, SCL low. The ISR autopushes the
   byte at the eighth bit into RX.
5. ACK (25 to 31): `pull block side 1` holds SCL low until the host's word. Bit 31 drives SDA for the
   ACK clock; SCL is released; the ACK clock is sampled; `out pc, 5` jumps to the host's PC.
6. `txchk` (1): x = 0 sends the next byte. x = 1 falls to `idle`.

START and repeated START are announced by the marker, so the host knows the next RX byte is an
address. A STOP is not announced; the next START's marker covers it.

## Timing

- Divider 2 (one PIO tick = 33 ns at 60 MHz). The `poll` loop is 5 ticks (10 sysclk).
- Bus rate is set by the controller's half period in sysclk, not by the divider. The pgsim runs use a
  half period of 75 cycles (400 kHz) and 300 cycles (100 kHz). Both rates use divider 2 (the host's
  `CLKDIV`); the self-test runs both.
- Divider 1 is not used: at divider 1 the release after a late host word (below) is 150 ns, which is
  under the 250 ns Standard-mode tSU;DAT of UM10204 Table 10.
- **Setup after a late host word (by count, not measured).** After the ACK word is pulled, the
  program drives the ACK bit and holds SCL low for `out pindirs, 1 [7]` plus the `wait 1 gpio 3`
  instruction: 9 ticks. At divider 2 that is 300 ns, which meets the 250 ns Standard-mode tSU;DAT at
  100 kHz (and the 100 ns Fast-mode figure at 400 kHz).
- Target SDA drive: `out pindirs` at SCL low, after a `[7]` delay that follows SCL falling (word 24),
  so the target's SDA changes at least 8 ticks after SCL falls (setup and hold for its own bits).
- Stretch: SCL is held low from the eighth bit until the host's word is pulled (`side 1`, effective on
  the first attempt of the stalled `pull`, datasheet side-set rule R11). In the `read_tx_empty` trace
  the host's word is pushed at 1695 and SCL is high again at 1714 (19 cycles after the push, at
  divider 2; 10 at divider 1).
- Marker stretch: `push block` at START stalls with SCL low while RX is full. That is legal (SCL has
  just fallen); the host must drain RX.

### Hold requirement: known deviation from UM10204

The START/STOP detector sees SDA changes while SCL is high, so a controller SDA change that comes
before the SM sees SCL low is taken as a START or STOP. The analysis asks for the controller to hold
SDA for about 8 SM clocks after SCL falls. That is **not** what UM10204 gives: Table 10 allows
tHD;DAT = 0 ns, and its note asks a device to provide about 300 ns of internal hold to bridge SCL's
falling edge. A fully conformant receiver would need a delayed SCL re-check plus an ISR fix-up, about
3 more words. There is no room in the 32-word IMEM, so this is a documented deviation, not a fix.

pgsim measurement at divider 2 (write then STOP; controller hold after SCL falls, in sysclk cycles;
`hold_sweep.py`: run it from the repository root, `python3 programs/i2c_target/hold_sweep.py`; it prints one line per (H, hold) and the table below is its output). Every phase of the poll loop is covered (H mod 10 = 0 to 9):

| hold (cycles) | 400 kHz, H = 70 to 79 | 100 kHz, H = 296 to 305 |
| --- | --- | --- |
| 0 | false START (SM stuck, PC 23) at H = 70, 77, 78, 79 | false START at H = 297, 298, 299, 300 |
| 1, 2, 4, 8 | no failures | no failures |

So the minimum measured hold is 1 clock at both rates. A controller with 0 ns hold (the UM10204 minimum)
can fail at some phases. At divider 1 the earlier sweep also needed 1 clock (hold 0 failed at some
phases). The 8-clock analysis margin is not measured: it assumes the 3-cycle input synchroniser and a
5-tick poll, which is now 10 sysclk at divider 2. `INPUT_SYNC_BYPASS` would change the margin (not tested).

cocotbext-i2c (`~/.local/venvs/cocotb`, `i2c_master.py`): its SDA change comes half a bit period after
SCL falls (`send_bit`, `recv_bit`), so the §5 test's hold is far above the requirement. It supports
clock stretching: after releasing SCL it waits `while not scl.value` (on the bus), and `send_stop`
does the same. cocotbext-i2c 0.1.2's I2cMaster samples before SCL rises; see Latency budget.

### Latency budget (host)

The SM holds SCL low at each byte's ACK (`pull block side 1`) until the host's word arrives. There is no
SM timeout. A UM10204-conforming controller waits through the stretch, so host latency only lengthens
the transfer. Recommended: answer within 1 ms (well under the 25 ms that SMBus-style controllers allow).
pgsim (`read_tx_empty`) keeps SCL low for as long as the push is late.

Two cases break this:

- **(a) A controller that samples before SCL rises.** cocotbext-i2c 0.1.2's I2cMaster does this. It reads
  the target's ACK before the stretch has ended, so a late host word gives it the wrong ACK. The contract
  §5 note covers this case. Do not test a late word against that controller.
- **(b) Pre-pushing ACK words is not supported.** If the host pushes the next ACK word before the
  byte's RX word is drained, RX fills, and the 8th-bit autopush `in` stalls with SCL high. The byte is
  lost and the stream is misaligned. The host pushes each ACK word after it has read that byte's RX word.

## FIFO and RX limits

- RX depth 4. The host drains RX at every step (`service()` pops all words), so markers, addresses and
  data never accumulate.
- A full RX stalls the SM in two places: at the START marker (SCL low; legal), and at an autopush (the
  `in` stalls with SCL high). The second is a real bus hazard if the host does not drain in time. The
  host must keep RX below 4 unread words.
- TX depth 4. The host pushes one word per byte RX; normal use keeps one pending.
- The pgsim trace has no host, so one run holds at most 4 RX words. The write-then-repeated-START-then-
  read case needs 7 (marker, address, pointer, marker, address, two loopbacks). The trace therefore
  covers the repeated START on the bus with an address-only read (4 RX words). The full case is run in
  the host self-test with a drain.

## Limits (documented)

- **Repeated START is visible to the host** through the marker (no longer a limit). A STOP is not
  announced; the next START's marker covers it.
- **START or STOP inside a byte** (not at the first-bit window) is not detected; the bit loop carries on.
  This is a bus error (documented, untested).
- **Hold**: see "Hold requirement" (deviation from UM10204).
- **Pre-pushed ACK words** are not supported (see Latency budget).
- **Read: a controller NACK on the last byte** falls to `idle` at word 1. The byte preloaded for that
  slot is discarded and never sent; the host's pointer stays on it (the next unsent register).
- **Address match** is done by the host. A NACK sends the SM to idle; the rest of that transaction is
  ignored until the next marker.

**What the host sees at a STOP.** No word is sent to the host at STOP. The host sees the end of a
transfer in one of two ways: the SM PC reaches `idle` (word 2), or the next START marker arrives.

## Changes from the sketch

1. **Word count 32.** `mov osr, null` at `start` is kept: a START after an unfinished read byte (a
   read ACK followed by START) would otherwise drive the old byte's bits as the address.
2. **Re-laid top** (the coordinator's proposal): `txchk` moves to word 1 so both fall-throughs reach
   idle; the `jmp idle` and the old `mov osr, null` in the txchk path are removed. Word 31 is
   `out pc, 5`, which always jumps.
3. **Marker**: `mov isr, ~null` and `push block side 1` at `start` (words 7 and 8, in the two freed
   words). Every START and repeated START puts 0xFFFFFFFF in RX ahead of the address byte.
4. **WRAP 4 to 2** (the JSON wrap is the same), so `idle`'s last word wraps. The old whole-program wrap
   is gone; word 31 always jumps.
5. The sketch's txchk check on the address-ACK word works as written: the target's own ACK drive reads 0,
   so `jmp !x txchk` … `jmp !x byte` sends the first read byte.

## Stimulus (the test)

The bus model is an open-drain controller on pins 2 and 3 with the chip's pads as the bus: the external
level for each pin is the controller's level (`--pins C:V`, V = bit 2 SDA, bit 3 SCL, 1 = released), and
the target's drive is in the pad (driven pins show 0). Half period 75 cycles. SDA changes 10 cycles after
SCL falls (the controller's hold, so this is inside the 1-clock limit). Host words are pushed with
`--at C:tx:0:W` at the eighth bit plus 5 cycles, except where a case says otherwise. Each case is a
separate pgsim run (`dune`):

| Case | Bus sequence | Pushed TX words | Result (pgsim) |
| --- | --- | --- | --- |
| `write_stop` | START, `50` W, `12`, `a5`, STOP | `[1][9][0]` after each byte | ACK, ACK, ACK; STOP at 4295; idle (PC 3); RX 4 (marker, 3 bytes) |
| `wrong_addr` | START, `52` (0x29 W), STOP | `[0][2][0]` (NACK, idle) | NACK; STOP at 1595; idle; RX 2 (marker, address) |
| `rstart_addr_only` | START, `50` W (ACK), RSTART, `51` R (ACK), STOP | `[1][9][0]`; `[1][1][0]` | RSTART at 1525; R ACK at 2870; STOP at 3095; idle; RX 4 (marker, address, marker, address) |
| `read_tx_empty` | START, `51` R; the address ACK word pushed 400 cycles late; one read byte NACK; STOP | `[1][1][~3c]` late, `[0][1][0]` | SCL stretched until the push (push + 10); `3c` sent; NACK; STOP at 3280; idle; RX 3 (marker, address, loopback) |

The `rstart_addr_only` address-R ACK word releases the first data bit (drive 0): a bit held low by the
target would stop the controller's STOP from showing on the bus. (A target that starts a read must
release SDA or be clocked; the host should not pre-load a low first bit when the controller stops at
once.)

The full write, repeated START, two-byte read (ACK, then NACK) is the host self-test, with RX drained.

## For the cocotb lane

Reads rely on the open-drain wired-AND. The target drives SDA low with its own pin direction, and the
SM reads the combined bus level back on `uio_in`. So the testbench must feed the target's own SDA drive
back into `uio_in` as part of the wired-AND (the bus level is low when either device drives low).
`txchk` reads the controller's ACK this way: after a read byte, the bus ACK is what `in pins` sees. A
testbench that does not feed the target's drive back takes the wrong branch on every read.

## Host script

`host.py`: `I2cTarget(chip, addr7=0x28)` loads the program, reads the public labels from the JSON,
configures SM0 (`init` with the SDA and SCL bases, JMP pin 3, side-set base 3, thresholds 8, autopush
on), forces `set pins, 0`, `set pindirs, 0`, and `jmp` to `idle`. `service()` answers every RX word.
The register file: the first byte after the address is the pointer; later bytes are stored and the
pointer advances; reads return the registers from the pointer. The pointer persists across transactions.

Self-test: `cd programs/i2c_target && PYTHONPATH=../../sw/host python3 host.py --pgsim
../../_build/default/sw/pgsim/cli/pgsim_cli.exe`. It runs the three transactions (write,
write+repeated START+read, wrong address) at 400 kHz and at 100 kHz, one line per rate.

`host.py` sets `CLKDIV = 2.0` for both rates. The trace stimulus in the dune file uses the 400 kHz
half period (75 cycles).
