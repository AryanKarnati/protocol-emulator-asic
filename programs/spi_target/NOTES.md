# spi_target: SPI mode 0 target (own program)

Contract: [docs/protocols.md](../../docs/protocols.md) §3 (`spi_target`) and §4 (host script).
Own program: not from pico-examples. One PIO program, `spi_target.pio`, one state machine
(SM0). CS_N is polled by JMP PIN, so the program uses no second SM.

## Source and files

- `spi_target.pio`: written for this project. Assembles with `pioasm -o json` (official 2.3.1,
  `spi_target.pioasm.json`) and with `pgasm` (`spi_target.json`); the two are identical.
- `spi_target.config.json`: the register values for pgsim (below).
- `spi_target.trace`: pgsim output for the stimulus below (760 cycles).
- `host.py`: MicroPython host script on `sw/host/polyglot.py`. `python3 host.py --pgsim PATH`
  runs a self-test on the whole-chip model (`pgsim chip-serve`) with a bit-banged controller.

## Pins

| Signal | Chip pin | Pad | Use in the program |
| --- | --- | --- | --- |
| SCK | 16 | `ui_in[0]` | `wait 1 gpio 16`, `wait 0 gpio 16` (absolute) |
| MOSI | 17 | `ui_in[1]` | IN base 17, `in pins, 1` |
| CS_N | 18 | `ui_in[2]` | JMP PIN 18, `jmp pin` (low = selected) |
| MISO | 10 | `uo_out[2]` | OUT base 10, count 1; SET base 10, count 1 (for `set pindirs`) |

MISO is an output (not open-drain). The host sets its direction once (`set pindirs, 1`, which
the host script does with forced instruction `e081`). No pad override is needed.

## Register configuration (`spi_target.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00010000` | 1.0. One PIO tick per sysclk cycle |
| PINCTRL | `0x0418814A` | SET count 1 base 10; OUT count 1 base 10; IN base 17 |
| SHIFTCTRL | `0x10800000` | PULL_THRESH 8, PUSH_THRESH 8, OUT and IN shift left (MSB first), no autopush or autopull, FIFO not joined |
| EXECCTRL | `0x1200F000` | JMP_PIN 18, WRAP 15 to 0 (the program's own wrap). STATUS not used |
| INPUT_SYNC_BYPASS | 0 | Synchronisers on (the default). Input latency is 3 cycles |

FIFO depth is 4 in each direction.

## Algorithm (SM0, 16 instructions, words 0 to 15)

```
sync:    mov isr, null        ; empty RX shift register (drops a partial byte)
         mov x, !null         ; X = 0xFFFFFFFF, the filler
         pull noblock         ; OSR = TX word, or X when TX is empty
         mov x, ::osr         ; X = OSR bit-reversed: bit 0 = MSB of the byte to send
idle:    jmp pin idle         ; loop while CS_N is high (1-tick loop)
         mov pins, x          ; CS_N low: MISO = MSB, already settled before the first rise
         mov x, !null         ; X back to the filler
         out null, 1          ; consume the MSB (it is already on MISO)
bit:     wait 1 gpio 16       ; SCK rising edge
         jmp pin sync         ; CS_N high: frame ended, or the byte was partial
         in pins, 1           ; MOSI into ISR
         push iffull noblock  ; eighth bit: the byte goes to RX (dropped with RXSTALL if full)
         wait 0 gpio 16       ; SCK falling edge
         out pins, 1          ; next MISO bit
         pull ifempty noblock ; after the eighth bit: next TX word, or X (filler)
         jmp bit
```

The `idle` loop is one instruction, so CS_N is seen within 3 cycles of its fall. The `mov pins`
then drives the MSB 5 cycles after CS_N falls, before the earliest first rise (6 cycles after
CS_N falls at 5 MHz). MISO is written by `mov pins` in `idle` and by `out pins` at each falling
edge; nothing else writes it.

### Why two different waits

- Falling edge: `wait 0 gpio 16` is blocking, but that is the fast path. The wait sees the
  falling edge at once, so MISO changes 5 cycles after the falling edge.
- Rising edge: `wait 1 gpio 16`, then `jmp pin sync` checks CS_N at once. A rising edge with CS_N
  high goes to `sync`. The SM never samples MOSI in that case.

## Timing (divider 1, synchronisers on, 60 MHz clock)

Let the SCK rising edge be at cycle r and the falling edge at cycle f = r + 6 (5 MHz, 50%).

- The rising edge is seen at r + 3 (`wait 1` completes). `jmp pin` at r + 4. `in` at r + 5, so
  MOSI is read at r + 5. MOSI changes only at falling edges, so the value read is the one set at
  the previous falling edge (stable from f - 6 + 3 to f + 3).
- `push iffull` at r + 6. `wait 0` at r + 7 and passes at f + 3 = r + 9, the cycle the falling edge
  is seen.
- `out pins` at r + 10. MISO changes at the pad at r + 11, one cycle before the next rising edge
  at r + 12.
- `pull ifempty` at r + 11, then `jmp bit`. The next `wait 1` enters at r + 13, before the next
  high phase begins at r + 15. It is level-based, so it passes at the rising edge.

**Rates: 1 MHz and 5 MHz. Limit: SCK up to 5 MHz at 60 MHz (period 12 cycles, 50% duty), with the
input synchronisers on.** The 1 MHz case uses the same code with a longer period; the stimulus in
this file runs at 5 MHz only. At 6 MHz (period 10) the MISO
change lands on the rising edge itself (checked with pgsim at 6 MHz: the change for bit 1 is at
cycle 115, the rising edge is at cycle 115). The rate is set by the input synchronisers. With
`INPUT_SYNC_BYPASS` set on pins 16 and 18 the input latency is 1, and the same arithmetic gives
about 7.5 MHz. That is not simulated here.

Minimum SCK: none. Slow clocks just take longer; the program has no timeouts.

## FIFO formats

- **TX word** (`put` on TX): the byte in bits 31:24, bits 23:0 ignored. `byte << 24`.
- **RX word** (`get` on RX): the byte in bits 7:0. Bits 31:8 are zero. One word per byte, pushed
  after the eighth bit.
- **Filler**: `0xFF` is sent for a byte when the TX FIFO is empty at the point the byte is
  loaded (below).
- **RX overflow**: if RX is full when a byte completes, the byte is dropped and RXSTALL is set.
  The transfer continues. TX is not affected.

## TX loading: one byte ahead (prefetch)

Each byte is loaded from the TX FIFO at the previous byte boundary, or at enable or abort, and a
word pushed after that is sent from the next byte. Concretely, the loads are:

- at `sync` (reset or enable, and after a CS_N rise that is seen during a byte): the first byte
  of the next frame.
- at each byte boundary inside a frame, after the MISO bit 7 of the byte before has been put out.

So a word pushed after the last byte boundary of a frame is not sent in the next frame's first
byte. It is sent from the next frame's second byte, or from the first byte after a partial-byte
abort. The cocotb tests push TX before the frame. To send a word in the next frame, push it before
the last byte of the current frame, or send one dummy byte first.

Why: MISO must be valid one half-period after CS_N falls, and the program must not pop the FIFO
in that window. A MISO change at CS_N fall, before the first rising edge, is allowed.

## Frame rules and what happens outside them

- **CS_N gating.** A rising SCK edge with CS_N high goes to `sync`. MOSI is read only after the
  CS_N check on the same rise. SCK edges while CS_N is high are not sampled. A partial byte is
  dropped (the ISR is cleared) and its TX bits are dropped, so the TX word is reloaded.
- **Partial byte, CS_N rising between SCK edges (SCK low).** The target is blocked in
  `wait 1 gpio 16` and sees no edge. The next frame's first rising edge (CS_N low) is taken as the
  next bit of the old byte, so the stream is shifted by the number of bits left in the old byte.
  The shift does not clear at a byte boundary: the bit counters run on across frames. It persists
  until the SM is resynchronised, or until a rising SCK edge is seen with CS_N high (which goes to
  `sync`). Checked in pgsim (`spi_partial.py` stimulus: 3 bits in frame A, a 16-bit frame B from
  cycle 200). Without recovery, frame B ends with ISR `011` (3 bits, the low bits of `c3`) and RX
  words `eb` and `58` (hand-derived from the bits; the CLI does not print RX): both bytes are
  shifted by 3 bits. Partial bytes are not supported; a frame must end after a falling SCK edge
  that completes a byte.
- **Host recovery.** The host executes `jmp` to `sync` (word 0, `0x0000`) on the SM with
  `sm.exec`, while CS_N is high. `sync` then sits in `idle` until CS_N falls, so the host has no
  timing window. Checked in pgsim (forced `0000` at cycle 160, CS_N high): ISR `0/0` at the end of
  frame B, RX count 2, aligned. Forcing it at cycle 200 (CS_N low, before the first rising edge)
  also realigns; the window there is only 6 cycles, so it is not the recommended method. The
  forced jump also loads the first TX byte (`pull noblock`), so a word for the next frame must be
  in TX before the host forces `sync`.
- **Frame ends at a byte boundary.** The program is blocked at `wait 1` with SCK low. The next
  frame's first rising edge is bit 0 of a byte, so framing is correct. MISO shows the prefetched
  byte (see TX loading).
- **SCK high when CS_N rises.** The program blocks at `wait 0` until SCK falls. CS_N is then
  checked at the next rising edge. Controllers hold SCK low when CS_N is high (SPI mode 0 idle
  level), so this does not arise in practice.
- **MISO when CS_N is high.** MISO holds the last value driven. It is not tristated, and the
  host must not rely on it.
- **Start-up.** Start with CS_N high. If CS_N is low at enable, the program treats the current
  SCK state as the first bit.

## Stimulus (the test)

pgsim, 760 cycles, `--config spi_target.config.json`, `--init-instr e081` (set pindirs 1 for MISO),
`--tx 0xa5000000 --tx 0x3c000000` (TX words before cycle 0), `--at 540:tx:0:0x7e000000` (one more
TX word during frame 3). Pads: 83 `--pins` changes, listed in `dune`. Four frames, CS_N low at
each start, SCK rising at 6 + 12k cycles after CS_N falls (5 MHz):

| Frame | CS_N low to high | Controller MOSI | Target MISO (expected) | Note |
| --- | --- | --- | --- | --- |
| 1 | 100 to 300 | `5a c3` (16 bits) | `a5 3c` | TX words from before cycle 0. `3c` is loaded at the boundary after `a5` |
| 2 | 400 to 500 | `81` | `ff` | Released at the boundary. `ff` loaded after frame 1 (TX empty) |
| 3 | 520 to 560 | 3 bits (`111` of `e0`) | not checked | Partial byte. CS_N high at 560, one SCK rise at 574 with CS_N high: abort, `7e` loaded at 577 |
| 4 | 620 to 720 | `6b` | `7e` | Loaded at the abort in frame 3 |

Expected RX words: `5a`, `c3`, `81`, `6b` (four words; the partial byte of frame 3 is dropped).

## Hand check

From `spi_target.trace` (pad word bits 16, 17, 18, 10):

- Frame 1 starts with CS_N low at 100. The program sees it at 103, drives MISO=1 (the MSB of
  `a5`) at 105, and the first rising edge is at 106. So MISO is valid one cycle before the rise.
- Rising edges at 106 + 12k, falling at 112 + 12k. MISO changes at 117 (fall 112 + 5), 117 is
  before the rise at 118. Bit pattern `1010 0101 0011 1100`, which is `a5 3c` (matches the table).
- Frame 4 falls at 716 (CS_N seen high at 720). MISO for its bit 7 changes at 709, before the
  rise at 710.
- The RX count is 2 after frame 1, 3 after frame 2, and 4 after frame 4 (`rx=4` at cycle 759).
  The partial byte of frame 3 adds nothing. At cycle 192 the ISR holds `2d/7`, which is `0x5a` with seven bits shifted in.
  At cycle 198 the byte is in RX (`rx=1`, ISR empty).

`host.py` self-test: passes (4 frames, the same bytes as above, on the whole-chip model through
`pgsim chip-serve`, with `ext` and `pads`).

## Host script

`host.py`: `SpiTarget(chip)` loads the program, configures SM0 (`init` with in/out/set base,
JMP pin 18, left shifts, thresholds 8), and sets MISO as an output. `send(bytes)` pushes TX words
(`byte << 24`), `received()` pops RX words (`& 0xFF`), `start()` and `stop()`.
Push TX before `start()`, or see the TX loading note above.

Run the self-test: `cd programs/spi_target && PYTHONPATH=sw/host python3 host.py --pgsim PATH`
(`PATH` is `_build/default/sw/pgsim/cli/pgsim_cli.exe`).
