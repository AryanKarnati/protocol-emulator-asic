# ps2: IBM PS/2 keyboard device, clock and bit engine (own program)

Own program, not from pico-examples. One state machine (SM0), 27 of 32 words, page 0. The device
generates CLK and moves DATA in both directions: it transmits a frame to the host, and it receives a
host command byte and acknowledges it. The host (`host.py`) chooses the direction with a mode word and
supplies the frame or the ACK pattern through the TX FIFO.

## Standard

IBM PS/2 Technical Reference (keyboard and auxiliary device interface), and the PS/2 interface as
documented in the public PS/2 references. The points used: the device generates CLK at 10 to 16.7 kHz;
the device-to-host frame is 11 bits (start 0, 8 data bits LSB first, odd parity, stop 1); the host samples
DATA on CLK falling edges (DATA changes while CLK is high); the device samples host-to-device data on CLK
rising edges; the 12th clock is the device's ACK (DATA pulled low). Interface and frame points were checked
against the public PS/2 interface description (the device side, the frame and the clock rates). The IBM
Technical Reference clause numbers were not available to this lane and are not cited here.

## Files

- `ps2.pio`: the source. `ps2.pioasm.json` is the official pioasm 2.3.1 output; `ps2.json` is pgasm's
  and equals it.
- `ps2.config.json`: register values for pgsim (below). `ps2.trace`: pgsim output for a transmit of the
  frame for 0xFA (mode word 0, frame word 0x0B), 300 cycles.
- `host.py`: MicroPython host on `sw/host/polyglot.py`: `send_byte(b)`, `receive_byte()`, `frame_bits`,
  `frame_word`.
- `dune`: pgasm, pioasm and trace checks.
- Tests: `sw/host/test/test_prog_ps2.py` with the host model in `sw/host/test/ps2_host_model.py` (written
  from the PS/2 interface, not from the program). The chip is stepped one cycle at a time; the open-drain
  lines are read from `pad_oe`.

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| CLK | 6 | `uio[6]` | SET base 6, count 1 (`set pindirs`): 1 = driven low, 0 = released. Open drain. |
| DATA | 7 | `uio[7]` | OUT and IN base 7 (`out pindirs`, `in pins`). Open drain. |

Collisions (from the NOTES of `eth_udp_tx`, which uses uio[4:7]; `usb_dev` uses uio[4:5]):

- pins 6 and 7: `eth_udp_tx` (uio[6:7]) cannot run with `ps2`;
- pins 4 and 5 (`swd`, `usb_dev`, `lcu_usb_tx`, `eth_udp_tx`) and pins 8 and 9 (`spi`, `usb_dev`, `dmx512`)
  are next to the PS/2 pins but do not collide with them.

`jtag` (1 to 3, 16) and `owire` (0) do not collide.

## Register configuration (`ps2.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00030000` | 3.0: one tick = 3 cycles (20 MHz); a half period is 832 ticks = 2496 cycles = 41.6 us |
| PINCTRL | `0x041380C7` | SET count 1 base 6; OUT count 1 base 7; IN base 7; SIDESET count 0 (no side-set) |
| SHIFTCTRL | `0x000C0000` | OUT right, IN right, thresholds 32, no autopush or autopull |
| EXECCTRL | `0x0001A000` | wrap 0 to 26 |

## Clock rate

A half period is `set y, 24 [31]` (32 ticks) plus 25 passes of `jmp y-- [31]` (32 ticks each) = 832 ticks.
At clkdiv 3 that is 41.6 us, so CLK = 1 / (2 x 41.6 us) = 12.0 kHz, inside the 10 to 16.7 kHz range.
The chip measured period is 4992 cycles (83.2 us).

## Algorithm

- Mode word (bit 0): 0 = transmit, 1 = receive.
- Transmit: `set pindirs, 0` (CLK high), `out pindirs, 1` (the frame bit, so DATA changes while CLK is high),
  a half period high, `set pindirs, 1` (CLK low), a half period low; 11 bits.
- Receive: the ACK pattern word supplies, bit i, the DATA pindir for clock i + 1 (bit 11 = 1 drives DATA low
  for the 12th clock). For each of 12 clocks: CLK low, `out pindirs, 1`, half period low; CLK high,
  `in pins, 1` (sample on the rising edge), half period high. The 12 samples are pushed; DATA is released.

## Host protocol

- `send_byte(b)`: mode 0, then the frame word (bit i = 1 for a frame bit 0, since a 0 bit is driven low).
  The host samples DATA on each falling edge (11 clocks).
- `receive_byte()`: mode 1, then the ACK pattern 1 << 11. The result is `RX >> 20` (12 bits: the first sample
  at bit 0). Returns the data byte and whether the start bit, stop bit and odd parity are correct.
- Each call disables the SM while it pushes the two words, then enables it. A call takes 11 or 12 clocks.

## Timing (checked)

From the closed loop (`test_prog_ps2.py`):

- the device's transmit frame decodes exactly (0xFA, with start, parity and stop);
- CLK period 5004 +/- 25 cycles, half periods 2502 +/- 25 cycles (41.6 us);
- DATA changes only while CLK is high (no DATA change during a CLK low phase);
- a host-to-device byte (0xED) is received, the device's ACK is seen on the 12th clock (its rising-edge
  sample reads 0; the 11th reads the host's stop bit 1);
- a bad parity bit is reported by `receive_byte` (ok = False) and the data is still returned.

## Limits

- No inhibit or request-to-send detection: the device does not wait for the host's CLK low (inhibit) or
  DATA low (request-to-send) before it clocks. The host must not send while the device is transmitting.
- No command decode (the 0xFF reset, 0xED LEDs and so on): the device passes the byte to the host.
- The device clock is free running only during a transfer: it does not clock between frames.
- Timing is checked to within 25 cycles (0.5 percent) at clkdiv 3; the 41.6 us half period is the program's
  delay, not a spec-sampled value.
- The first falling edge of a transmit can be missed by the host if it is inside the enabling frame; the
  test model treats a first observation in a low phase as a falling edge.
