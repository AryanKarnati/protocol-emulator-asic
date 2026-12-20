# dmx512: DMX512-A transmitter (own program)

Own program, not from pico-examples. One state machine (SM0), 22 words, page 0. It transmits one
DMX512 packet per host request: BREAK, mark-after-break, then the slots (start code and channels) at
250 kbit/s, 8N2. The host streams the slot bytes through the TX FIFO and sets the refresh period.

## Standards

ANSI E1.11 (DMX512-A) and its transmitter timing:
- data format: 250 kbit/s, 8 data bits, 2 stop bits, start bit 0 (an 11-bit slot, 44 us);
- BREAK: transmitter minimum 92 us; receiver minimum 88 us (the transmitter sends 96.5 us here);
- MAB (mark after break): transmitter minimum 12 us; receiver minimum 8 us (the transmitter sends 12.5 us here);
- sources: ANSI E1.11 timing table as tabulated in the Wikipedia DMX512 article (section Timing); the ESTA
  PDF at tsp.esta.org returned HTTP 403 to automated fetch, so the clause number is not cited;
- start code 0x00, then up to 512 channels (the packet is up to 513 slots);
- refresh: at most 44 packets per second for a full universe.

Clause numbers are not given here: the standard text was not available to this lane, so the figures
above are from memory and must be checked against E1.11 before they are cited in a write-up.

## Files

- `dmx512.pio`: the source, with a prologue (`set pindirs, 3`, `set pins, 3`) that runs once and a
  wrapping packet loop. `dmx512.pioasm.json` is the official pioasm 2.3.1 output; `dmx512.json` is
  pgasm's. The two are identical.
- `dmx512.config.json`: register values for pgsim (below). `dmx512.trace`: pgsim output for a
  two-channel packet (3 slots).
- `host.py`: `packet_words(channels)` builds the TX words (the count word, then four bytes per word);
  `Dmx512.send(channels)` pushes them; `refresh_interval_us()` gives the least refresh period.
- `dune`: pgasm, pioasm and trace checks.
- Tests: `sw/host/test/test_prog_dmx512.py`, which decodes DI and DE from the pgsim VCD with the
  decoder in that file (written from E1.11, not from the program).

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| DI (data to the RS-485 driver) | 8 | `uo_out[0]` | OUT base 8, count 1; SET base 8 (bit 0 of the SET value) |
| DE (driver enable) | 9 | `uo_out[1]` | SET base 8 count 2 (bit 1 of the SET value). High for the whole program. |

The program drives push-pull outputs on pins 8 and 9. The RS-485 transceiver is on the board; its
receive side is not used. Pins 8 and 9 are `uo_out` pins, so they do not collide with the
`owire` pin (0), the JTAG pins (1 to 3, 16), SWD (4, 5) or PS/2 (6, 7).

## Register configuration (`dmx512.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x000F0000` | 15.0: one PIO tick = 250 ns (4 MHz), so one bit is 16 ticks = 4 us |
| PINCTRL | `0x08100108` | SET count 2 base 8; OUT count 1 base 8 |
| SHIFTCTRL | `0x00080000` | OUT right (LSB first), pull threshold 32, no autopull |
| EXECCTRL | `0x00015100` | WRAP_BOTTOM 2 (the packet loop), WRAP_TOP 21 (the last instruction) |

## Algorithm

The program's prologue sets DI and DE as outputs and idles DI high. Then the packet loop:

| Step | Ticks | Program |
| --- | --- | --- |
| count word | 2 | `pull block`, `out x, 32` (X = slots - 1) |
| BREAK | 386 (96.5 us) | `set pins, 2` (DI low), `set y, 11`, loop 12 x 32 ticks |
| MAB | 50 (12.5 us) | `set pins, 3 [31]`, `nop [15]`, `pull block` (the first word), then the slot's `pull ifempty block`; DI falls with the start bit's `set pins, 2` |
| slot | 176 (44 us) | `pull ifempty block`, start: `set pins, 2 [13]`, `set y, 7`; eight bits: `out pins, 1 [14]`, `jmp y--`; stop 1: `set pins, 3 [15]`; stop 2: `set pins, 3 [14]`, `jmp x--` |

Each stop bit is 16 ticks. The `pull ifempty` is at the start of each slot, in the 16 ticks of the start
bit (one tick of pull, 14 of delay, one `set y`), so it stretches no data bit. The OSR holds four slots, so
the program pulls a word before every fifth, ninth, ... slot. It never pulls after the last slot: `jmp x--`
falls through after the count is used up, and the wrap returns to the packet loop, which pulls the next
count word. (The earlier layout pulled in stop bit 1 of every slot: after a packet whose slot count was a
multiple of 4 it read the next packet's count word as data. Fixed; `test_back_to_back_*` in
`test_prog_dmx512.py` covers slot counts mod 4 back to back. Checked against the old placement: with the old program
(`git show 2a1b7b1^:programs/dmx512/dmx512.pio`, assembled into a scratch `dmx512.json`) `test_back_to_back_packets_for_each_slot_count_mod_4[3-4]` and
`test_back_to_back_511_then_512_channels` fail (a packet of 4 or 512 slots reads the next count word as data), and the other
9 tests pass; with the fix all pass.)

**Mark before the next break (break to break).** After the last slot, `set x, 4` and five passes of
`set y, 31` + 32 x `jmp y-- [31]` + `jmp x--` hold DI high for 1 + 5 x 1026 = 5131 ticks (1282.75 us). Break to
break of back-to-back packets is therefore `96.5 + 12.5 + 44 x slots + 1282.75` us: 1435 us for 2 slots, 1.39 ms or
more for any packet, above the E1.11 transmitter minimum of 1204 us (at most 1 s; the mark before a break may be 0 to
under 1 s). Without the pad, `send([a, b, c])` twice was 345 to 367 us break to break. Sources (secondary, ESTA text
unreachable): the OpenLighting wiki DMX timing table and a Microchip PIC DMX application note table. A late host only
lengthens the mark, which is legal. Receivers accept 1196 us.

The MAB is 50 ticks: 48 in the mark instruction and `nop`, plus the `pull block` tick and the slot's `pull ifempty` tick. The break is
386 ticks: the `set pins, 2`, the `set y`, and the 12 passes of 32 ticks.

## Host protocol

- Word 0 is the count (slots - 1). Then the slot bytes, four per word, byte 0 in bits [7:0]. The
  unused bytes of the last word are not sent (the packet ends at the count).
- `send(channels)` takes 1 to 512 channels. Returns the slot count (channels + 1).
- A full universe (512 channels, 513 slots) is 129 data words (128 of four slots, the last with one) plus the count word.
  The packet is 96.5 + 12.5 + 513 x 44 = 22.68 ms. With the program's 1.283 ms mark the refresh is 23.96 ms,
  41.7 packets per second, at or below 44 (`refresh_interval_us`, `break_to_break_us`).
- The host's link rate: a word every 176 us. A word is 56 bits on the link (8 command + 16 address
  + 32 data), so the link needs at least 56 / 176 us = 318 kbit/s of SCK. The documented SCK is up to
  15 MHz (chip.md 6.6), which is 47 times that, so the link is not the limit. The TX FIFO (4 words)
  gives the host about 700 us to refill.
- A host that is late stalls the program at the pull. The stall is in a mark (stop bit), so the
  packet is longer, and DI stays high meanwhile. That is a longer mark between slots, not corrupt data.
  The limit on the mark between slots is in E1.11 and is not checked here.

## Timing (checked)

From the pgsim VCD (`pad`, bits 8 and 9), in `test_prog_dmx512.py`:

- break 96.5 us (asserted 92 to 97 us, the E1.11 transmitter minimum is 92 us);
- MAB 12.5 us (asserted exactly 12.5 us, 750 cycles; the transmitter minimum is 12 us). The checker measured the same;
- slot timing from the VCD, asserted exactly: the start bit is 15 ticks (3.75 us, the slot's `pull ifempty` shares ticks with it), each data bit 16 ticks, the two stop bits together 33 ticks (8.25 us), so the slot pitch is 44.0 us (2640 cycles). A start-code slot of zeros is low for 2145 cycles and the mark before the next start bit is 495 cycles;
- every slot's start bit is 0 and its stop bits are 1, and the eight data bits are LSB first; the
  decoder samples each bit at its centre;
- a 512-channel universe (513 slots) decodes to the exact bytes that were sent (a seeded random
  universe);
- the refresh interval is 23.96 ms for a full universe, at most 44 per second;
- break to break of two back-to-back packets of 1, 3, 4, 23, 24 and 512 channels is at least 1204 us (1.435 to 24 ms)
  and the bytes decode exactly (`test_break_to_break_is_at_least_1204_us_for_back_to_back_packets`). Planted check: with the
  program before this change (no pad) all six cases fail (the 1, 3, 4 and 23 channel cases on the 1204 us minimum itself, the
  24 and 512 channel cases on the expected value), and the other tests pass except `test_back_to_back_packets_..._mod_4[3-4]`, whose
  schedule assumes the pad.

## Limits

- The mark after a packet is fixed at 1282.75 us (the program does not shorten it for long packets). A host that needs a
  shorter break to break is not supported: E1.11 forbids less than 1204 us.

- The BREAK is 96.5 us and the MAB 12.5 us. A break or MAB of more than the minimum is allowed, but no
  maximum is checked here.
- The count word sets the length exactly: no padding, unlike a DMX packet of fixed length.
- DE is high for the whole program. A driver that needs DE low between packets needs another pin
  or a host change (not done).
- A receiver (RDM, DMX-in) is not implemented.
