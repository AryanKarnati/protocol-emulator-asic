# ps2: IBM PS/2 keyboard device, link layer (own program)

Own program, not from pico-examples. One state machine (SM0), 25 of 32 words, page 0. The program is the
link layer of a PS/2 device and nothing more: it clocks frames out, aborts and repeats a frame when the PC
inhibits the clock, and clocks a PC command in after a request to send. **The host is the keyboard.** It
pushes ready-made frames and it decides the answers: 0xFA to a command, 0xFE on a bad parity, 0xFA then 0xAA
to 0xFF. (An earlier version answered 0xFA to everything by itself; a real PC sends 0xFF at power-up and
expects 0xFA, then 0xAA, and 0xFE on a parity error.)

## Standard and sources

All rules are from Adam Chapweske, "The PS/2 Mouse/Keyboard Protocol" (mirror: `burtonsys.com/ps2_chapweske.htm`),
read this round. The IBM PS/2 Technical Reference was not available.

- Frame (section "The PS/2 Mouse/Keyboard Protocol"): start bit 0, 8 data bits LSB first, odd parity (the parity bit
  makes the number of ones in the 8 data bits plus parity odd), stop bit 1. Both lines are open collector.
- Device to host (section "Device to Host Communication"): the device generates CLK, 10 to 16.7 kHz. DATA is
  read by the host on the falling edge of CLK. CLK high and CLK low each last 30 to 50 us. DATA changes at least
  5 us after CLK rises and 5 to 25 us before CLK falls. The device may send only when CLK has been high for at
  least 50 us (the bus is idle).
- Inhibit (same section, "Host to device" text): the host holds CLK low for at least 100 us. A device that sees CLK
  low while it transmits stops (before the 11th clock) and, after CLK is released, sends the frame again.
- Host to device (section "Host to Device Communication"): the host holds CLK low for at least 100 us, pulls
  DATA low (request to send) and releases CLK. The device generates the clock; the host changes DATA while CLK is
  low (bit 0 after the first falling edge) and the device reads DATA on the rising edge. After the parity bit the
  host releases DATA (the stop bit); the device pulls DATA low (ACK, while CLK is high) and clocks it with the
  11th clock, then releases DATA and CLK. So a command is 11 clocks: 8 data, parity, stop, ACK.
- Command set (section "Commands"): 0xED set LEDs, 0xF0 scan code set, 0xF3 typematic rate (each takes one
  argument byte; 0xFA is sent after the command and again after the argument), 0xEE echo (reply 0xEE), 0xF2 read
  ID (0xFA, 0xAB, 0x83), 0xFE resend (the last byte again), 0xFF reset (0xFA, then 0xAA when the self test is
  done). A parity error in a command gives 0xFE.

## Files

- `ps2.pio`: the source. `ps2.pioasm.json` is the official pioasm 2.3.1 output; `ps2.json` is pgasm's and equals it.
- `ps2.config.json`: register values for pgsim (below). `ps2.trace`: pgsim output for a queued frame and a request to
  send, with clkdiv 1 so that the trace is short (the instruction sequence does not depend on the divider; the host
  sets clkdiv 300).
- `host.py`: MicroPython host on `sw/host/polyglot.py`: `Ps2Device` (`send`, `poll_command`, `replies_for`, `service`),
  `frame_word`, `frame_bits`, `decode_command`.
- `dune`: pgasm, pioasm and trace checks.
- Tests: `sw/host/test/test_prog_ps2.py` with the PC model in `sw/host/test/ps2_host_model.py`, written from
  Chapweske's text, not from the program. The chip is stepped one cycle at a time; the lines are the wired-AND of
  the device's pad_oe and the model's drive, and every timing is judged on those line levels.

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| CLK | 6 | `uio[6]` | side-set base 6, count 1, as pindirs: `side 1` pulls CLK low, `side 0` releases it. `jmp pin` and `wait gpio 6` read it. |
| DATA | 7 | `uio[7]` | OUT base 7 (`out pindirs, 1`: the frame), SET base 7 (`set pindirs`: release and ACK), IN base 7. |

The pad level is always 0 and the direction does the driving, so the pins are open drain without PAD_OD. The pull-ups
are on the board. Collisions: `eth_udp_tx` uses `uio[4:7]`, so it cannot run with `ps2`; `usb_dev` uses `uio[4:5]`
and `swd` pins 4 and 5 (no collision). `jtag` (1 to 3, 16), `owire` (0) and `dmx512` (8, 9) do not collide.

## Register configuration (`ps2.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x012C0000` shipped (300.0: one tick = 5 us); the trace config uses `0x00010000` | |
| PINCTRL | `0x241398E7` | SIDESET count 1 base 6; SET count 1 base 7; OUT count 1 base 7; IN base 7 |
| SHIFTCTRL | `0x000C0000` | OUT right, IN right, thresholds 32, no autopush or autopull |
| EXECCTRL | `0x2600E600` | SIDE_PINDIR; JMP pin 6; wrap 12 to 14 (the idle loop) |
| entry | 11 (`done`) | clears Y, then the idle loop |

## The host interface

- **TX word** (the host to the program): the 11 frame bits as pindirs: bit i is 1 (pull DATA low) when frame bit i is
  0. Bit 0 is the start bit, so a frame is never 0. The program does no parity work: `host.frame_word(byte)` builds
  the word (start, 8 data bits LSB first, odd parity, stop). The same word is used for the retransmit, so the host
  pushes each byte once.
- **RX word** (the program to the host): the 10 bits clocked in after a request to send, data bit 0 first, in bits
  [31:22]: data 0 to 7, parity, stop. The program checks nothing. `host.decode_command(word)` returns
  `(byte, parity_ok, stop_ok)`.
- `Ps2Device.service()` reads one command and queues the answers from `replies_for`: 0xFE on a bad parity or stop
  bit, 0xFA then 0xAA for 0xFF, 0xEE for 0xEE, 0xFA 0xAB 0x83 for 0xF2, the last byte for 0xFE, 0xFA otherwise
  (and 0xFA for the argument byte of 0xED, 0xF0 and 0xF3). The 0xAA of a real keyboard comes after the self test
  (about 500 ms); a host that wants that delay sleeps before it sends the 0xAA.
- Order: a frame that was aborted by an inhibit is sent again before anything that the host pushes afterwards. A scancode
  already queued when a command arrives is sent after the command (and before the answer that the host queues
  after reading it).

## Algorithm (words 0 to 24)

Registers: Y = the frame being sent (0: none), X = scratch and the bit counter, OSR/ISR as below.

| Words | Label | What |
| --- | --- | --- |
| 12-14 | `gate` (the wrap loop) | `set pindirs, 0` (release DATA and CLK; also after an abort), `wait 1 gpio 6 [10]` (CLK high, then 55 us), `jmp pin g2` (CLK still high: the bus is idle, else start again) |
| 15-17 | `g2` | `mov osr, pins`, `out x, 1` (X = DATA), `jmp x-- have`. DATA high: go to `have` with X = 0. DATA low (request to send): fall into the receiver. |
| 0-3 | `have` | `jmp x!=y txs` (Y is not 0: a frame is pending, send it again), else `pull noblock` (X = 0 if the FIFO is empty), `mov y, osr`, `jmp !y gate` (nothing to send) |
| 4-5 | `txs` | `mov osr, y`, `set x, 10` |
| 6-10 | `b0`, `b4` | per bit: `nop [2]` (CLK high 15 us), `out pindirs, 1 [2]` (DATA changes 15 us after the rise), `jmp pin b4` (CLK still high? else abort: `jmp gate`), `jmp x-- b0 side 1 [6]` (CLK low 35 us) |
| 11 | `done` | `mov y, null`: the frame is complete. This is also the entry point (Y = 0). |
| 18-24 | receiver | `set x, 9`; 10 times: CLK low 35 us (`nop side 1 [6]`), then `in pins, 1 side 0 [5]` at the rising edge, `jmp x--` ; then `set pindirs, 1` (ACK, DATA low while CLK is high), `push block`, `jmp gate side 1 [6]` (the 11th clock, CLK low 35 us, then the gate releases both lines) |

An inhibit is seen once per bit, 30 us after CLK rose (one tick before it would fall): the host's low pulse of 100 us
or more always spans one such check. The frame is aborted at any bit, including the start bit and the stop bit, and
the check for the 11th bit comes before the 11th falling edge, as Chapweske requires. A low pulse that starts in
the last 5 us before a falling edge is seen at the next check, so the host sees at most one extra falling edge from
the device before the abort.

After the inhibit the gate waits for CLK high, holds 55 us, and then looks at DATA: low is a request to send and the
program receives the command; high is idle, and the pending frame (Y) is sent again, or the next frame from the host.
So "inhibit, then request to send" receives the command first and sends the aborted frame after it.

The gate is also the idle loop: with nothing to send it runs once per 14 ticks (70 us), which is the latency from a
host push (or a request to send) to the first clock. Chapweske allows a device 10 ms to react to a request to send.

## Timing (tick = 5 us, clkdiv 300)

| Quantity | Value | Chapweske |
| --- | --- | --- |
| CLK high, CLK low | 7 ticks = 35 us each (the ACK clock's high phase is 45 us) | 30 to 50 us |
| CLK period, frequency | 70 us, 14.3 kHz | 10 to 16.7 kHz |
| DATA change after CLK rises | 15 us | at least 5 us |
| DATA change before CLK falls | 20 us | 5 to 25 us |
| ACK: DATA low before the 11th falling edge | 10 us, CLK high | DATA low while CLK is high |
| CLK high before a frame | at least 55 us after the release (the gate) | at least 50 us |
| Receiver: DATA sampled | at the rising edge (3 cycles earlier through the synchroniser, so at the end of the low phase) | rising edge |

## Tests (`test_prog_ps2.py`, 24 cases, all pass)

All are judged at the true line levels (the wired-AND of device and PC model):

- timing of a frame: CLK high and low 30 to 50 us, 10 to 16.7 kHz, DATA changes only while CLK is high, 5 us or more
  after the rise and 5 to 25 us before the fall; the frame is valid (start, odd parity, stop) for four bytes;
- two frames back to back: 50 us or more of CLK high between them;
- idle, and a host inhibit with nothing queued: no clock;
- a command while idle (0xED, 0xF3, 0xEE, 0xF2, 0xFF): the raw bits arrive, the ACK has DATA low while CLK is high
  and 5 to 25 us before the fall, and the host's answer is on the wire: 0xFA, 0xEE, 0xFA 0xAB 0x83, 0xFA 0xAA;
- a bad parity command gives 0xFE;
- an inhibit after bit 0, 1, 2, 5, 8, 9 and 10 of a scancode: the aborted frame has the right number of clocks, DATA is
  released, no clock while inhibited, then exactly one complete frame equal to the scancode, at least 50 us after the
  release;
- an inhibit followed by a request to send (after bit 3, and after bit 9): the command is received first, then the
  scancode, then the host's 0xFA;
- a scancode queued while the host holds CLK low for a command: the command is received, then the scancode, then the
  answer.

## Instruction count and fit

25 of 32 words (the version that answered every command itself used 32 and lacked 0xAA, 0xFE, the retransmit
order and the 5 us DATA hold; a first draft of this design with the checks written out as separate states reached 42).
It fits one page, so `ps2` needs one SM and one page: with a 25-word page it
shares a page with a program of at most 7 words only (none of the others). See `docs/protocols.md` section 11 for the
pair and triple fits.

## Limits

- One byte of host-to-device command at a time; the RX FIFO holds 4 words, and `push block` waits if the host does
  not read them (the ACK clock is then held with CLK high; the PC sees that as a long clock).
- The program does not time the PC's 100 us inhibit: it reacts to CLK low at any length, once per bit.
- No host-to-device inhibit (the device does not check CLK during the receive; the PC is the clock's other user).
- Mouse (stream mode and the 3-byte reports) is host software: the program only moves frames.
- **Late inhibit (measured by the independent checker).** The device looks at CLK once per bit, 30 us after the rise.
  An inhibit that starts later in a high phase is seen at the next check, so the device keeps the start bit or a low
  data bit on DATA until then. The checker's sweep (100 us inhibits starting 0 to 69 us after the rise) found DATA held
  low during the inhibit for up to 80 us at bit 0, up to 55 us at bit 1, and 0 us at bits 5 to 9; the retransmit was
  correct in every case. That is under the 100 us minimum inhibit, so DATA is released before a host can finish its
  request to send (CLK low at least 100 us, then DATA low). A host that releases CLK in less than 100 us could still see
  DATA low.
- **Inhibit in the last 5 us before the 11th falling edge** (offsets 30 to 35 us after the 10th rise, at bit 10): no
  retransmit. The host's own pull is then the 11th falling edge, so the frame is complete from the host's view and the
  device, which finishes the frame, does not repeat it. Chapweske treats a transfer as finished after the 11th clock.
