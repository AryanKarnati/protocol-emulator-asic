# ps2: IBM PS/2 keyboard device, bit engine and command ACK (own program)

Own program, not from pico-examples. One state machine (SM0), 32 of 32 words, page 0. The device generates
CLK, receives a host command with its ACK, and answers 0xFA. It needs no host software for this: the host
(the PC) starts a command with a request to send, and the program detects it.

## Standard and sources

- Device side of the PS/2 interface: the device generates CLK at 10 to 16.7 kHz; the frame is 11 bits (start 0,
  8 data bits LSB first, odd parity, stop 1); the device-to-host frame is sampled by the host on CLK falling
  edges, with DATA changing while CLK is high; host-to-device bytes are sampled by the device on CLK rising
  edges; the 12th clock is the device's ACK (DATA low). Source: the public PS/2 interface description (the
  Wikipedia article "PS/2 port", read with WebFetch). The IBM PS/2 Technical Reference clause numbers were not
  reached (no access from this lane); the values here are the public-description values.
- Host inhibit: the host holds CLK low (at least 100 us) to stop a device transmission. Request to send: the
  host holds CLK low, releases it, and holds DATA low. Source: the same public PS/2 description.
- Command responses: 0xFA (ACK) to a command. Source for the command set (0xFA, 0xAA, 0xFE): the public PS/2
  keyboard command description (Wikipedia "PS/2 keyboard"). Not implemented here: see Limits.

## Files

- `ps2.pio`: the source. `ps2.pioasm.json` is the official pioasm 2.3.1 output; `ps2.json` is pgasm's and
  equals it.
- `ps2.config.json`: register values for pgsim (below).
- `host.py`: MicroPython host on `sw/host/polyglot.py`: `Ps2Device`, `command_bits`, `command_byte`, `frame_bits`.
- `dune`: pgasm, pioasm and trace checks.
- Tests: `sw/host/test/test_prog_ps2.py` with the host model in `sw/host/test/ps2_host_model.py` (written from
  the interface, not from the program). The chip is stepped one cycle at a time; the open-drain lines are read
  from `pad_oe` (a set bit drives the line low), and the host model pulls CLK low through `ext`.

## Side-set repro

The host library applies SIDE_PINDIR from the pioasm JSON (`program_from_pgasm_json` reads `sideset.pindirs`;
`sm.init` writes EXECCTRL bit 29). The `test_prog_ps2.py` tests drive CLK through `pindirs` with `sm.init` and the
program JSON alone, and read the device's CLK from `pad_oe`; they pass. An earlier note said `sm.init` did not apply
SIDE_PINDIR: that was wrong.

Polarity: a side-set value is the pindir. `side 1` drives CLK low (open drain), `side 0` releases it high. The
earlier side-set version of this program had the values the other way round, and its tests passed only because they
read the same inverted waveform; this version is checked against the true levels.

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| CLK | 6 | `uio[6]` | side-set 1 base 6, used as pindirs: side 1 drives CLK low, side 0 releases it. JMP pin (`jmp pin`) and WAIT GPIO 6 read it. |
| DATA | 7 | `uio[7]` | SET base 7 count 1 (`set pindirs`: the ACK), OUT base 7 (transmit bits), IN base 7 (receive). |

Collisions (from the NOTES of the other programs, since `eth_udp_tx` has no config here): `eth_udp_tx` uses
`uio[4:7]`, so it cannot run with `ps2`. `usb_dev` uses `uio[4:5]` and `swd` uses pins 4 and 5 (no collision).
`jtag` (1 to 3, 16), `owire` (0) and `dmx512` (8, 9) do not collide.

## Register configuration (`ps2.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00060000` | 6.0: one tick = 6 cycles (10 MHz); a loop pass of 16 ticks is 96 cycles |
| PINCTRL | `0x241398E7` | SIDESET count 1 base 6; SET count 1 base 7; OUT count 1 base 7; IN base 7 |
| SHIFTCTRL | `0x000C0000` | OUT right, IN right, thresholds 32, no autopush or autopull |
| EXECCTRL | `0x2601F000` | SIDE_PINDIR set; JMP pin 6; wrap 0 to 31 |

## Clock and timing

- Half period of the device clock: `set y, 24 [15]` plus 25 passes of `jmp y-- [15]` (16 ticks each) = 416
  ticks = 41.6 us. Period about 83 us, 12.0 kHz (inside 10 to 16.7 kHz).
- Receive: each of the 11 data clocks has a low half (41.6 us), a rising edge where DATA is sampled (`in pins`),
  and a high half (41.6 us).
- ACK: the 12th clock drives DATA low (`set pindirs, 1`) during its low half, then CLK rises and DATA is
  released together (`set pindirs, 0`, side 0).
- Before a frame: CLK high for at least 50 us. The hold loop is 32 passes of 32 ticks = 102 us, and it checks
  `jmp pin` each pass; if CLK goes low during the hold, the device starts the hold again.
- Transmit: `out pindirs, 1` puts the frame bit on DATA while CLK is high; the high half is `set y, 11 [15]`
  (12 passes of 32 ticks, about 40 us), then CLK falls for 41.6 us. The host samples on the falling edge.

## Algorithm

1. Idle: `wait 0 gpio 6` (host pulls CLK low), `wait 1 gpio 6` (host releases CLK), `wait 0 gpio 7` (DATA low:
   the start bit, clocks follow).
2. Receive 11 bits and the ACK (12 clocks). The samples are pushed to the RX FIFO: the first (start) sample is at
   bit 21 of the pushed word, so the host reads `RX >> 21` for the 11 bits.
3. Release DATA and wait for CLK high for 102 us (`resp`). Load the frame 0xFA: `set x, 11; mov osr, x` (the
   word 0x0B: bit i = the pindir of frame bit i, so the 0 bits are driven low).
4. Transmit 11 bits. If `jmp pin` finds CLK low during a high half (host inhibit), the device releases DATA and
   jumps back to `resp`: it waits for CLK high, holds 102 us, and sends the whole frame again.

The inhibit check is made in every high half, including the one before the stop bit, so the device aborts
during any bit (stricter than the requirement, which is before the 11th clock).

## Host protocol

- `command_bits(cycles)`: the device runs for `cycles` cycles (a command, its ACK and the 0xFA answer), then the
  host reads the RX word and returns the 11 sampled bits (start first). The host script has no separate send
  call: the PC is the host and it starts the command.
- Each device call disables nothing: the SM runs from `init` (`active(1)`), and the host reads the FIFO. A
  pgsim or board frame during `sm.active(1)` may advance time before the host starts observing (see
  `docs/protocols.md` section 11).

## Timing (checked)

From the closed loop with the host model (`test_prog_ps2.py`):

- idle: with CLK low for 100 us and DATA high, the device sends no clock;
- request to send: a command (0xED) is sampled bit for bit, the device drives DATA low during the 12th clock,
  then sends 0xFA with the start, parity and stop bits;
- the device clock period is 4992 to 5050 cycles (about 83 us, 12 kHz);
- the device waits at least 50 us of CLK high after the ACK before a frame;
- a host inhibit (CLK low for 100 us) during the answer aborts it, and the whole 0xFA frame is sent again;
- 0xFF is answered with 0xFA only (the 0xAA is not sent; see Limits);
- a bad-parity command is answered with 0xFA only (no 0xFE; see Limits).

## Limits

- Instruction count: 32 of 32 (the page is full). What does not fit: the 0xAA that follows an 0xFF, which needs
  a second frame of constant bits (about 7 more instructions), and the parity check that gives the 0xFE
  "resend" response (a popcount over the 9 bits, several instructions more). Both are dropped; the device
  answers 0xFA to every command.
- The device does not wait for the host's 100 us inhibit before it accepts a request; it starts on any CLK low
  followed by CLK released with DATA low.
- The host can inhibit during the 12th (ACK) clock or the receive, but the program does not abort on it; only
  transmit has the inhibit check.
- The ACK clock's high phase lasts the release-to-frame gap (50 to 100 us), longer than the 41.6 us of the other
  clocks. The 12th clock is therefore wider than the spec's clock; a host that times the ACK clock strictly may
  object.
- The clock is about 83 us per period (12.0 kHz at clkdiv 6); the exact period depends on the hold loop.
