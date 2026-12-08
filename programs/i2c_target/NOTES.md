# i2c_target: I2C target, one SM, host-dispatched (own program)

Contract: [docs/protocols.md](../../docs/protocols.md) §3 (`i2c_target`) and §4 (host script).
Own program: not from pico-examples. One state machine (SM0), 32 words (the whole IMEM).
Every per-byte decision (ACK, next state, the next byte to send) is made by the host and sent back
in one word. There is no address compare in the program.

## Source and files

- `i2c_target.pio`: written for this project. Assembles with `pioasm -o json` (official 2.3.1,
  `i2c_target.pioasm.json`) and with `pgasm` (`i2c_target.json`); the two are identical.
- `i2c_target.config.json`: the register values for pgsim (below).
- `i2c_target.trace`: pgsim output for four bus cases, one pgsim run each, concatenated; each case
  starts with a `# case NAME` line.
- `host.py`: MicroPython host on `sw/host/polyglot.py`. `python3 host.py --pgsim PATH` runs a self-test
  on the whole-chip model (`pgsim chip-serve`) with a bit-banged controller on uio[2:3].
- `dune`: pgasm, pioasm and trace checks (`dune build @programs/i2c_target/runtest --root .`).

## Pins

| Signal | Chip pin | Pad | Use in the program |
| --- | --- | --- | --- |
| SDA | 2 | `uio[2]` | IN, OUT and SET base 2. `out pindirs` drives SDA, `in pins` samples it, `wait gpio 2` |
| SCL | 3 | `uio[3]` | Side-set base 3 (pindir only), JMP PIN 3, `wait gpio 3` |

Open drain. The pad level is always 0 (`set pins, 0` at init, and nothing writes it again). The pin
direction drives the bus: direction 1 drives low, direction 0 releases. SCL is held low by a side-set
with `SIDE_PINDIR` (`side 1` = stretch). `set pindirs, 0` at init releases both.

## Register configuration (`i2c_target.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00010000` | 1.0. One PIO tick per sysclk cycle (60 MHz) |
| PINCTRL | `0x48110C42` | SIDESET_COUNT 2 (enable bit + 1 pin, opt), SET count 2 base 2, OUT count 1 base 2, IN base 2, SIDESET base 3 |
| SHIFTCTRL | `0x10810000` | PUSH_THRESH 8, PULL_THRESH 8, AUTOPUSH on, AUTOPULL off, IN and OUT shift left (MSB first) |
| EXECCTRL | `0x6301F000` | SIDE_EN 1 (opt), SIDE_PINDIR 1, JMP_PIN 3, WRAP 31 to 0 |
| entry | 1 | the SM starts at `idle`, not at word 0 (word 0 would read x = 0 as a START) |
| INPUT_SYNC_BYPASS | 0 | synchronisers on (3-cycle input latency) |

FIFO depth 4 in each direction (no FJOIN).

## Words and program counter labels

The program loads at offset 0, so the PC values are the word numbers.

| PC | Label | Role |
| --- | --- | --- |
| 0 | `edge` | reached when SDA changes while SCL is high, from `poll`; x = SDA after the change (0: START or repeated START, 1: STOP). Also the wrap target |
| 1 to 4 | `idle` | wait for SDA to fall while SCL is high (START). Idle PCs are 0 to 4 |
| 5 | `start` | SCL falls after START; clear the OSR drive bits |
| 7 | `byte` | drive bit 7 (during SCL low), wait for SCL high, sample it; the byte's first-bit window |
| 12 | `poll` | while SCL is high, watch SDA; a change goes to `edge` |
| 18 | `bit` | bits 6 to 0: drive, wait for SCL high, sample, wait for SCL low |
| 23 | (ack) | `pull block side 1`: stretch SCL low until the host's word; drive the ACK bit; release SCL; sample the ACK clock |
| 29 | (out pc) | the host's next PC, from the word |
| 30 | `txchk` | after a read byte: if the controller ACKed (x = 0), send the next byte |
| 31 | (nack) | NACK: discard the drive bits; wrap to `edge` (x = 1, so it falls to `idle`) |

Words 5 and 6 (`wait 0 gpio 3`, `mov osr, null`) are the start path. The `mov osr, null` is an
addition to the sketch (see "Changes from the sketch").

## Host word (TX) and RX format

- **TX word** (one per RX byte, pushed by the host): bit 31 = ACK drive (1 drives SDA low = ACK;
  0 releases); bits 30:26 = next PC (5 bits, load offset 0); bits 25:18 = drive bits for the next
  byte (1 = drive low, 0 = release; MSB first); bits 17:0 ignored (zero).
- **RX word** (`get` on RX): the byte in bits 7:0, pushed by autopush at the eighth bit. Bits 31:8 are
  zero. One word per byte the SM completes: a received byte (write), or a loopback of the byte the
  target sent (read: the SM samples its own drive, so the value is the byte sent).
- **Host choices** (`programs/i2c_target/host.py` uses these):
  - address matches, write: `word(1, byte)` = `1<<31 | 7<<26`
  - address matches, read: `word(1, txchk, ~reg[ptr])`. The target's own ACK drive reads as 0, so
    `txchk` sends the next byte.
  - address does not match: `word(0, idle)` (NACK, the SM goes idle).
  - write data byte: `word(1, byte)`.
  - read: after each loopback byte, `word(0, txchk, ~reg[next])`. The controller ACK or NACK decides
    whether the preloaded byte is sent (see the NACK path, word 31).

## Algorithm

1. `idle` (1 to 4): wait for SDA to fall while SCL is high; `jmp pin` confirms SCL is high (START).
2. `start` (5, 6): wait for SCL to fall, clear the OSR (the first byte has released drive bits).
3. The first-bit window (7 to 16): SCL rises; sample SDA into Y. Poll while SCL is high: any change
   of SDA jumps to `edge`. START or STOP (the edge detects which by x).
4. Bits 6 to 0 (18 to 22): drive (during SCL low), SCL high, sample, SCL low. The ISR autopushes the
   byte at the eighth bit into RX.
5. ACK (23 to 28): `pull block side 1` holds SCL low until the host pushes its word. Bit 31 drives
   SDA for the ACK clock; SCL is released; the ACK clock is sampled; `out pc, 5` jumps to the
   host's PC.
6. `txchk` (30): x = 0 (controller ACK, or the target's own ACK drive) sends the next byte. x = 1
   (NACK) falls to word 31, which discards the drive bits and wraps to `edge` (idle).

The first-bit window of every byte is the byte boundary: a START or STOP between bytes is detected
there (and in `poll` for the whole first bit). The host needs no flags.

## Timing

- Tick: 1 per sysclk. The `poll` loop is 5 ticks (`mov isr,null; in pins,1; mov x,isr; jmp x!=y;
  jmp pin`).
- Target SDA drive: `out pindirs` at SCL low, with `[7]` after SCL falls at word 21, so the
  target's SDA changes at least 8 ticks after SCL falls (setup and hold for its own bits).
- SCL rate: the bit loop takes about 12 ticks per bit, so divider 1 has room at 400 kHz (the pgsim
  runs use a half period of 75 cycles, 400 kHz at 60 MHz). 100 kHz is the same code with a longer
  half period; it is not simulated separately.
- Stretch: SCL is held low from the eighth bit until the host's word is pulled (`side 1`, effective
  on the first attempt, datasheet side-set rule R11). After the push, SCL rises 10 ticks later in the
  pgsim trace (`read_tx_empty`: push at 1695, SCL high at 1705).

### Hold requirement (controller SDA hold after SCL falls)

The START/STOP detector sees SDA changes while SCL is high, so a controller SDA change that comes
before the SM sees SCL low is taken as a START or STOP. The pgsim sweep (controller hold after
SCL falls, SCL half period H from 60 to 78 cycles, the byte-end ACK slot):

| hold (cycles) | result |
| --- | --- |
| 0 | a false START at H = 74 and H = 75 (SM stuck at word 21); no failure at other H in 60 to 78 |
| 1 and 2 | no failures, H from 60 to 78 |
| 3 to 10 | no failures at H = 75 (only this H was run) |

The measured minimum hold is 1 system clock (17 ns at 60 MHz). The coordinator's estimate was about
7 clocks, which is conservative: pgsim does not show a failure at 1 clock. The margin depends on the
3-cycle input synchroniser. With `INPUT_SYNC_BYPASS` set, the margin would be different (not tested).
UM10204 tHD;DAT is 0 ns minimum for the controller, so a controller at the spec minimum can fail the
case with hold 0. The sweep shows it fails only at some SCL phases. Requirement to document: the
controller holds SDA at least 1 clock (about 17 ns) after SCL falls. A margin of about 8 clocks
(3 synchroniser + 5 poll loop, by analysis, not measured) is the safe value to recommend.

cocotbext-i2c (`~/.local/venvs/cocotb`, `i2c_master.py`): its SDA change comes half a bit period
after SCL falls (`send_bit`, `recv_bit`), so its hold is far above the minimum. It does support clock
stretching: after releasing SCL it waits `while not scl.value` (on the bus), and `send_stop` does the
same. The §5 test can use stretch. The package is not installed in this session's Python, so the
behaviour above is from its source only.

### Latency budget (host)

While the SM stretches, the bus waits. The host's budget is the host link's round trip from the RX
word to the TX word (the SM sits at `pull block`, SCL low). The design has no timeout: pgsim
(`read_tx_empty`) holds SCL low for as long as the push is late (400 cycles, then the rise 10 cycles
after the push). Recommend the host answers within 1 ms, well under the 25 ms that SMBus-style
controllers allow. A longer wait only lengthens the transfer.

## FIFO and RX limits

- RX depth 4. A full RX stalls the SM at the autopush (`in` stalls with SCL high: the controller
  sees SCL held high, a stall that holds the bus in a non-clock state). The host must drain RX in
  time: at most 4 unread bytes. In the pgsim runs (no host) this is why the write-then-read case
  is run with a 4-word total (see the trace table).
- TX depth 4. The host pushes one word per RX byte; it never has more than one word pending in
  normal use.

## Limits (documented, not all tested)

- **Repeated START is not visible to the host.** The SM sends no word for START or STOP. A STOP
  returns the SM to idle, which the host sees by reading the PC (0 to 4), so it can end the
  transaction. A repeated START goes to `start` and then to a new address byte, which the host
  cannot tell from a data byte. The pgsim trace shows the repeated START on the bus (case
  `write_rstart_read`); the host self-test has no repeated START. Fix: a marker word (`mov isr, ~null;
  push` in `start`, 2 words). The IMEM is full, so this needs a word freed elsewhere.
- **START or STOP inside a byte** (not at the first-bit window) is not detected; the bit loop carries on.
  This is a bus error (documented, untested).
- **Address match**: done by the host. A NACK sends the SM to idle; the rest of that transaction is
  ignored until the next START or STOP.
- **Read: the controller's NACK on the last byte** falls to word 31, which clears the drive bits
  and wraps to idle. The byte preloaded for that slot is discarded and never sent; the host's
  pointer stays on it (it is the next unsent register).
- **Stale drive bits**: `start` clears the OSR, so a START or repeated START should not send the
  previous byte's drive bits as the address (by the program's design; not separately tested).

## Changes from the sketch

1. **Word count 32, not 31.** The sketch had no OSR clear at `start`. A START after an unfinished
   read byte (a read ACK followed by START or STOP) would drive the old byte's bits as the next
   address. Added `mov osr, null` at word 6 (the start path). Total 32 words (the full IMEM).
2. Nothing else changed in the program. The `wait 1 gpio 3 side 0` at word 25 (release SCL after
   the ACK drive) and the `pull block side 1` at word 23 (stretch) are as sketched. The side-set
   applies on the first attempt of a stalled `pull`, so the stretch takes effect at once (R11).
3. The sketch's "txchk" check on the address-ACK word works as written: the target's own ACK drive
   reads 0, so `jmp !x byte` sends the first read byte. No change.

## Stimulus (the test)

The bus model is an open-drain controller on pins 2 and 3 with the chip's pads as the bus:
the external level for each pin is the controller's level (`--pins C:V`, V = bit 2 SDA, bit 3 SCL,
1 = released), and the target's drive is in the pad (driven pins show 0). Half period 75 cycles,
SDA changes 10 cycles after SCL falls. Host words are pushed with `--at C:tx:0:W` at the eighth bit
plus 5 cycles, except where a case says otherwise. The four cases are run as separate pgsim runs:

| Case | Bus sequence | Pushed words | Result (pgsim) |
| --- | --- | --- | --- |
| `write_stop` | START, `50` W, `12`, `a5`, STOP | `[1][7][0]` after each byte | ACK, ACK, ACK; STOP at 4295; idle (PC 2); RX 3 |
| `wrong_addr` | START, `52` (0x29 W), STOP | `[0][1][0]` (NACK, idle) | NACK; STOP at 1595; idle (PC 2); RX 1 |
| `write_rstart_read` | START, `50` W, repeated START, `51` R, two read bytes (ACK then NACK), STOP | `[1][7][0]`; `[1][30][~3c]`; `[0][30][~f0]`; `[0][30][0]` | write ACK; RSTART at 1525; read `3c` ACK, `f0` NACK; STOP at 5795; idle (PC 2); RX 4 |
| `read_tx_empty` | START, `51` R; the address ACK word is pushed 400 cycles late; one read byte NACK; STOP | `[1][30][~3c]` late, `[0][30][0]` | SCL stretched until the push (push + 10); `3c` sent; NACK; STOP at 3280; idle (PC 2); RX 2 |

The write-then-read case has no register-pointer byte (address-only write), so the RX count is 4
(the limit of the FIFO, no host drain in the pgsim run).

## Host script

`host.py`: `I2cTarget(chip, addr7=0x28)` loads the program, configures SM0 (`init` with the
SDA and SCL bases, JMP pin 3, side-set base 3, thresholds 8, autopush on), forces `set pins, 0`,
`set pindirs, 0`, and `jmp 1`. `service()` answers every RX byte with one TX word and returns the
SM to `addr` mode when the PC is idle. The register file: the first byte after the address is the
pointer, later bytes are stored and the pointer advances; reads return the registers from the
pointer. The pointer persists across transactions.

Self-test: `cd programs/i2c_target && PYTHONPATH=../../sw/host python3 host.py --pgsim
../../_build/default/sw/pgsim/cli/pgsim_cli.exe` prints `i2c_target self-test: 4 transactions OK`:
write (pointer 2, `ab`, `cd`), pointer-only write, read (`ab`, `cd` with ACK then NACK), wrong
address (NACK, no write).
