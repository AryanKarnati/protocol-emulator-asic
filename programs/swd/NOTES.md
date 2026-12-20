# swd: ARM Serial Wire Debug host, bit engine and host protocol (own program)

Own program, not from pico-examples. One state machine (SM0), 20 of 32 words, page 0. The program
clocks SWCLK and moves SWDIO bits for each phase. The host (`host.py`) builds the protocol: line
reset, JTAG-to-SWD switch, request packets, ACK, turnarounds and data with parity.

## Standard

ARM Debug Interface Architecture Specification ADIv5 (ARM IHI 0031), section 5 (SWD). The clause
numbers and the exact packet values here are from memory: the spec could not be fetched by this lane,
so check them against IHI 0031 before a write-up cites them. The values used:

- line reset: at least 50 SWDIO high, then idle low;
- JTAG-to-SWD switch: 16-bit sequence 0xE79E, LSB first;
- request: 8 bits, LSB first: start 1, APnDP, RnW, A[2:3], parity (even over the four bits between start and parity), stop 0, park 1. DPIDR read is 0xA5; CTRL/STAT write is 0xA9;
- ACK (3 bits, LSB first): OK 0b001, WAIT 0b010, FAULT 0b100;
- data: 32 bits LSB first, then an even parity bit;
- turnaround: one clock with the bus released, between the host and target driving.

## Files

- `swd.pio`: the source. `swd.pioasm.json` is the official pioasm 2.3.1 output; `swd.json` is pgasm's
  and equals it.
- `swd.config.json`: register values for pgsim (below). `swd.trace`: pgsim output (120 cycles, two TX
  words, SWDIO driven low; pins are set with `--init-instr e083`).
- `host.py`: MicroPython host on `sw/host/polyglot.py`: `line_reset`, `jtag_to_swd`, `read`, `write`,
  `read_dpidr`, `request_byte`, `data_parity`, `ParityError`.
- `dune`: pgasm, pioasm and trace checks.
- Tests: `sw/host/test/test_prog_swd.py` with the target model in `sw/host/test/swd_target.py`
  (written from ADIv5 section 5, not from the program). The chip is stepped one cycle at a time.

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| SWCLK | 4 | `uio[4]` | side-set base 4, count 1 (value only). Output. |
| SWDIO | 5 | `uio[5]` | OUT base 5 count 1, IN base 5; direction from SET base 4 count 2 |

The SET group covers pins 4 and 5: `set pindirs, 3` drives SWCLK and SWDIO; `set pindirs, 1` releases SWDIO
(the turnaround) and keeps SWCLK driven.

Collisions (from the pinctrl fields and the NOTES of each program; the programs without a config are
listed from their NOTES):

- pin 4: `i2c_target` (side-set 3 and 4), `lcu_usb_tx` (SET base 4 count 2, pins 4 and 5), `usb_dev` (uio[4:5]),
  `eth_udp_tx` (uio[4:7]);
- pin 5: `lcu_usb_tx`, `usb_dev`, `eth_udp_tx`.

No collision with `jtag` (1 to 3, 16), `owire` (0), `dmx512` (8, 9) or `ps2` (6, 7) at the pin level, but
`eth_udp_tx` uses pins 6 and 7 too, so it cannot run with `ps2`.

## Register configuration (`swd.config.json`)

| Register | Value | Fields |
| --- | --- | --- |
| CLKDIV | `0x00020000` | 2.0 by default: SWCLK = 60 MHz / (4 x 2) = 7.5 MHz, the maximum for a target at 60 MHz (the host's SWCLK must not exceed the target's rate) |
| PINCTRL | `0x28129085` | SIDESET count 1 base 4; SET count 2 base 4; OUT count 1 base 5; IN base 5 (checked field by field) |
| SHIFTCTRL | `0x000C0000` | OUT right, IN right, thresholds 32, no autopush or autopull |
| EXECCTRL | `0x00013000` | wrap 0 to 19 |

## Algorithm

Each SWCLK period is 4 ticks (one tick is clkdiv cycles): low for 2 ticks, high for 2 ticks.

- Header word: bits 4:0 = count - 1, bit 5 = 1 for a host-driven (write) phase, 0 for a target-driven
  (read) phase. A phase is one header and, for a write, one data word (LSB first).
- Write phase: `set pindirs, 3` (drive), then per bit `out pins, 1` with SWCLK low, then two ticks high.
  The target samples on the rising edge.
- Read phase: `set pindirs, 1` (release), then per bit SWCLK low (1 tick), `in pins, 1` on the rising edge
  (the target changes SWDIO after the falling edge), one tick high. The first bit ends at RX bit 0 after
  the host shifts right by 32 - count.
- Turnaround: always a 1-bit read phase (SWDIO released, the RX word discarded). A target holds its last bit (ACK[2],
  or the read parity) until the rising edge of the turnaround clock, so the host must not drive during that clock
  (checker finding S1: the old host drove a 0 in the low half of it, about 4 cycles of contention whenever the held
  bit was 1). The host drives only in the next phase, 9 ticks or more (18 cycles, 300 ns at clkdiv 2) after that rising
  edge. CMSIS-DAP SW_DP.c does the same: clock the turnaround with SWDIO an input, then enable the output.

## Host protocol

- `line_reset()`: 56 host bits of 1 (32 + 24), then 2 zeros; the target treats 50 ones as a reset.
- `jtag_to_swd()`: 16 host bits, 0xE79E LSB first.
- `read(apndp, addr)`: request, turnaround (read 1), ACK (read 3), if OK: data (read 32) and parity (read 1),
  then a released turnaround clock. Non-OK ACK: no data phase; the host turns the bus back. A parity mismatch
  raises `ParityError`.
- `write(apndp, addr, value)`: request, turnaround, ACK, released turnaround clock. Only after an OK ACK: data
  (write 32), parity (write 1). After WAIT or FAULT the host stops after its turnaround: no data phase
  (CMSIS-DAP SW_DP.c clocks the dummy data phase only when its `data_phase` setting is on, and that setting is
  what ORUNDETECT selects in ADIv5; see Sources).
- `read_dpidr()`: line reset, switch, line reset, then DPIDR read.
- The host disables the SM while it pushes each phase, then enables it, so the target sees no clock
  between words.

## Timing (checked)

From the closed loop with the target model (`test_prog_swd.py`):

- DPIDR read and write-then-read-back (CTRL/STAT) return exact values;
- SWCLK in-phase period is 4 x clkdiv cycles (8 at clkdiv 2, 48 at clkdiv 12; the shortest period is the
  in-phase one, and at least 80% of the periods are in-phase; gaps between phases are longer);
- WAIT and FAULT ACKs are returned; no data phase for WAIT (one released turnaround clock); a FAULT write
  is not stored;
- a wrong data parity from the target raises `ParityError`;
- the target model holds ACK[2] or the read parity until the turnaround clock's rising edge, and in no cycle do the host
  and the target both drive SWDIO (`test_host_and_target_never_drive_swdio_together`, clkdiv 2 and 3, with OK, WAIT and
  FAULT reads and writes and a parity-1 read); the same check on the old host (a driven turnaround clock) sees
  contention, so the check has teeth (`test_turnaround_check_has_teeth_old_host_collides`);
- request bytes match the examples above (0xA5 for DPIDR read, 0xA9 for CTRL/STAT write).

## Limits

- SWCLK 7.5 MHz at clkdiv 2 (the fastest the program runs; clkdiv 1 is not supported: the input
  synchroniser needs more than one tick of half period).
- 32-bit data and one parity bit; no SWD line-reset error recovery beyond the protocol's own reset.
- No retry on WAIT: the host reports the ACK, and the caller retries.
- Only the non-OK write case without ORUNDETECT is implemented: the host never clocks a data phase after WAIT
  or FAULT. The ORUNDETECT-set case (a data phase after WAIT or FAULT, for the sticky-overrun detection) is not
  implemented. Whether a data phase follows a WAIT or FAULT is from CMSIS-DAP SW_DP.c, not from IHI 0031, which
  was not reached.
- The 80% in-phase rule in the period test is a loose check: the gaps are the host's phase margin, not a
  program property.

## Sources (checked this round)

- ARM IHI 0031 (support.arm.com) gives only its title to the fetch tools: no packet values were read.
- RP2040 datasheet (section 2.3.4, Debug): describes the SWD bus and SW-DP (multidrop, TARGETSEL, Rescue DP) but
  not the line reset, the switch value, the request byte or the ACK encodings.
- So the values in this file are from memory and are NOT verified: the 56-cycle line reset (50 or more is the
  requirement as remembered), the switch 0xE79E, the request bytes 0xA5 (DPIDR read) and 0xA9 (CTRL/STAT write),
  the ACK encodings 001 OK / 010 WAIT / 100 FAULT. The write data phase after WAIT or FAULT is covered in the last
  bullet below (no data phase, from CMSIS-DAP SW_DP.c). Check each against IHI 0031 before a write-up.

- Non-OK write (round 3): CMSIS-DAP `SW_DP.c` (ARM-software/CMSIS_5, `CMSIS/DAP/Firmware/Source/SW_DP.c`, read
  this round) clocks the 33-bit dummy data phase after a WAIT or FAULT only when `DAP_Data.swd_conf.data_phase` is
  set; the file does not mention ORUNDETECT, so the link between that setting and the ADIv5 ORUNDETECT bit is from
  memory. The host here follows the clear case.
