# eth_udp_tx: 10BASE-T transmitter for UDP over IPv4 broadcast (block 6)

One SM transmits Ethernet II frames at 10 Mbit/s on a differential pair, with the Manchester
encoding, the CRC-32 and the differential output from the LCU. Between frames it sends normal link
pulses and polls the TX FIFO for the next frame. The host builds the frame (`sw/host/ethernet.py`)
and streams it through the TX FIFO. Contract: [docs/lcu.md](../../docs/lcu.md) (Manchester, DIFF,
CRC-32, CLR) and [docs/protocols.md](../../docs/protocols.md) §9.

## Files

- `eth_udp_tx.pio`: the program. `eth_udp_tx.json`: the pgasm output (checked by `dune test`).
- `eth_udp_tx.trace`: the TD+/TD- wire of one 69-byte frame, cycle by cycle, from pgsim. Made by
  `sw/pgsim/test/eth_tx_wire.exe` (fixture `sw/pgsim/test/eth_udp_frames.txt`) and diffed by `dune test`.
- `sw/host/ethernet.py`: frame builder, checksums, TX words, LCU_CRC preset, send functions.
- `sw/host/test/test_eth_tx.py`: the frame, host and wire tests. `sw/host/test/eth_wire.py`: the decoder.

## Instruction count and IMEM

32 instructions, all on page 0 (IMEM words 0 to 31 of the 64). The program is exactly one page: a
PIO jump is 5 bits, so the program cannot span two pages. Layout:

| Address | Code | Role |
| --- | --- | --- |
| 0 to 1 | `set pindirs`, `set lcu` | init; the fall-through from the end of a frame lands here |
| 2 to 14 | link pulse, countdown, poll | idle: NLP every 30 poll blocks; `mov x, status` polls the TX FIFO |
| 15 to 31 | `pull`, header, stream bits, FCS, end pulse, done IRQ, gap | one frame |

## Algorithm

Wire (one 100 ns bit cell, 6 cycles at 60 MHz, 3 per half):

- Manchester per IEEE 802.3, the LCU's MANCH_INV 0 convention: a 1 is low then high at mid-cell,
  a 0 is high then low. Bits go out LSB first in each byte. Pin 7 is the complement of pin 6
  (TX_DIFF), so the pair is differential while a frame is sent.
- Stream: 7 bytes 0x55, the SFD 0xD5, then the frame from the destination MAC to the end of the
  payload, with the minimum padding to 60 bytes. The LCU appends the FCS: `mov osr, ~crc`, then 32
  bits, sent LSB first. The FCS is the complement of the reflected CRC-32 (zlib `crc32`).
- End of packet: after the last FCS cell, TD+ is positive for 18 cycles (300 ns), then TP_IDL (both
  halves low). The 300 ns value is from secondary sources (Pico-10BASE-T style bit-banged
  transmitters, recalled, not fetched in this session); the clause text is not in the repo.
- Done IRQ: `irq set 0` after the pulse, at address 29. The host waits for flag 0 before it writes
  the next frame's preset (see "Host protocol").
- Gap: after the done IRQ, `set y, 16 [31]` (32 cycles) and the loop `jmp y-- gap [31]` (17
  passes of 32 cycles, 544 cycles), then the fall-through through addresses 0 and 1 (`set pindirs`,
  `set lcu`, 2 cycles) into the poll loop. The first link pulse comes 580 cycles (9.7 µs) after
  the end pulse. `set y, 16` is the smallest value that keeps that first NLP at least 576 cycles
  (9.6 µs) after the pulse: `set y, 15` gives 548 cycles.
- Idle: `set pins, 1 [5]` and `set pins, 0` make the NLP (TD+ high, TD- low, 6 cycles, 100 ns).
  Then the countdown: 30 poll blocks, each 33 x 1024 cycles (33,8xx cycles, 0.56 ms). After each
  block the program reads `mov x, status` (TX FIFO empty, from `.mov_status txfifo < 1`). If a
  header is waiting it jumps to the frame. The NLP interval is 1,014,909 cycles (16.9 ms).
- Frame latency: a frame queued during idle starts at the next poll, measured at 33,841 cycles
  (0.56 ms) after the push in the wire harness. The test bound is 36,000.

Bit timing: a bit slot is `out pins,1 [2]` (first half, peeks), `out pins,1` (second half,
consumes and feeds the CRC) and `jmp y-- … [1]` (2 cycles). The last stream bit is straight-line
code so that `mov osr, ~crc` fits in its second half without stretching a cell.

## Host protocol

`send()` and `burst_send()` do, for each frame:

1. If the previous frame of this SM is in flight, wait for IRQ flag 0 (the program's done IRQ).
   Then clear flag 0 (`irq_clear(1)`) whether or not a frame was in flight, so a flag left set
   (REG_IRQ_FORCE, a reload) cannot release a later wait. `sm.init()` clears the in-flight state.
2. Write `LCU_CRC` = `PREAMBLE_CRC_PRESET` (0x26b6a4c8), so that the 64 preamble and SFD bits leave
   the CRC at its initial value. This is the host-side rule that replaces CRC-off for the preamble
   (functionally the same; no `set lcu` in the middle of the frame).
3. Push the header and the stream words (`put` or fixed-address bursts), and return. The last stream
   word and the dummy word always go in together: a burst is never cut between them, and a put
   waits for room for both.

One eth SM per chip. IRQ flag 0 is block-wide (chip.md IRQ register): a second SM using flag 0,
or a second eth driver on the same chip, would share the done flag and the wait. The host driver
assumes it is the only user of flag 0.

So a frame's preset is never written while an earlier frame is still in its CRC. Queuing frame
N+1 early is safe: its words wait in the FIFO, and the send waits for the done IRQ first.

Why the handshake and not a program-side CRC reset: the CRC can be cleared only to all ones or all
zeros (lcu.md, CRC_INIT), so a per-frame preset cannot come from the LCU. A CRC-off preamble with
CRC_EN turned on after the SFD needs a counted boundary inside the frame (a second loop and a
`set lcu` on bit 64, about 7 more instructions). With the polling countdown and the pulse and IRQ,
that design needs about 40 instructions, over the 32-word page. So the host waits for the done IRQ.

## FIFO format

The TX FIFO takes one header word, then the stream packed 4 bytes per word, first byte in [7:0]:

1. Header: the stream bits minus 2. The program's loop runs for all but the last stream bit, and
   the last bit is straight-line code.
2. The stream words: the 8 preamble and SFD bytes (`0x55555555`, `0xD5555555`, …), then the frame
   bytes. A partial last word is zero-padded and its unused bits are never sent.
3. A dummy word (0) when the stream is a whole number of words (stream bits divisible by 32). The
   last stream bit exhausts the OSR, and the autopull that goes with it takes the next FIFO word
   before `mov osr, ~crc` discards it. If the next frame's header were already in the FIFO, that
   word would be the header and the next frame would lose its preamble (the checker's case: two
   60-byte frames queued in one FIFO line). The host never queues the next frame before the done
   IRQ, so at that boundary the FIFO is empty. The pgsim model then decodes aligned frames without
   the dummy too (no stall was seen). The dummy is kept so the boundary autopull always finds a
   word, whatever the RTL does on an empty FIFO. It costs one word per word-aligned frame.

RX FIFO: unused by the program. The host reads flag 0 of the IRQ register, not the RX FIFO.

## Pins

| Signal | Program pin | Pad | Use |
| --- | --- | --- | --- |
| TD+ | 6 | `uio[6]` | OUT_BASE; `set pins` for the end pulse, the NLP and TP_IDL |
| TD- | 7 | `uio[7]` | OUT_BASE + 1 with TX_DIFF (the complement of TD+); `set pins` for NLP and TP_IDL |

Pins 6 and 7 are free in the protocols.md table, and they are not the USB pair (`uio[4]`,
`uio[5]`). They need an external transformer and resistor network (DESIGN §14).

## Host-link rate: what the link must sustain

Within a frame the link must keep the FIFO fed: the wire takes 192 cycles per 32-bit word. Measured
on `pgsim chip-serve --lcu` (TXSTALL = underrun):

| Feed | SCK | FIFO | 60 B | 128 B | 256 B | 512 B | 1514 B |
| --- | --- | --- | --- | --- | --- | --- | --- |
| one word per put (`send`) | 15 MHz | 8 | underrun | underrun | underrun | underrun | underrun |
| bursts (`burst_send`) | 15 MHz | 4 | underrun | underrun | underrun | underrun | underrun |
| bursts (`burst_send`) | 15 MHz | 8 | pass | pass | pass | pass | pass |
| bursts (`burst_send`) | 10 MHz | 8 | underrun | underrun | underrun | underrun | underrun |

Margin at 1514 bytes, 15 MHz, 8-word joined FIFO, bursts: `cs_gap` (chip-select gap) up to 18 cycles
passes and 19 underruns (the test `test_burst_margin_at_1514_bytes_is_cs_gap_18`). The nominal
`cs_gap` is 4.

RTL measurement (from the tests lane, not reproduced in this repo, and not the pgsim model above):
cocotb on src/polyglot.v with cocotbext-spi, the host at SCK clk/4, the TX FIFO joined to 8 words.
A closed-loop feed underran on a 75-byte frame after 3 top-ups, at FIFO levels 4, 2 and 1. That
feed reads FLEVEL, then burst-writes the free room, at least 4 words at a time. The level read and
the burst write together take more link time than the burst's own wire time (192 cycles a word).
An open-loop timed feed worked: count the words the wire has drained since the start (one per 192
cycles, with one word of margin), and write only the words that fit. A 1514-byte frame went out in
102 bursts with no underrun. The pgsim table above passes bursts at 15 MHz, so the two disagree.
The pgsim link model does not reproduce this, and the RTL result is the one to trust for the
host-link claim until the two are reconciled.

`burst_send()` in sw/host/ethernet.py is closed-loop: before each burst it reads `tx_fifo()` (FLEVEL)
and writes the free room. On real hardware that is the slow case above. The read and the write are
separate SPI transactions, and MicroPython adds time on top, so a closed-loop feed at 15 MHz is not
safe for full frames on the measured RTL. The open-loop feed is the candidate fix. It is not
implemented here: the change has to be shown on chip-serve first, and that has not been done.

Between frames the link is not the limit. The program starts the next frame only after the done IRQ
and a poll, so the gap between frames is about 34,400 cycles (0.57 ms) with a host that answers at
once (measured in the wire harness). A 1518-byte frame takes 73,056 cycles (1.22 ms) on the wire.
So with this design a stream of full frames uses about 68% of the 10 Mbit/s line, and small frames
much less. 10 Mbit/s on back-to-back frames would need the preset race removed, which the 32-word
page does not allow (see above).

## Limits

- Transmit only. The 10BASE-T receiver is not here (DESIGN §14, Tier 2).
- Frames: 60 to 1514 bytes without FCS (a 1518-byte frame with FCS). Payload at most 1472 bytes.
- The back-to-back gap of earlier versions (583 cycles, 97.2 bit times, with the host's preset in the
  gap) is gone: the handshake and the poll set the gap now.
- Frames sent back to back are not 9.6 µs apart: the IFG is the done IRQ, the host's answer, and a
  poll (about 0.57 ms with the host answering at once). The IFG is always at least 9.6 µs.
- A frame queued while idle starts at the next poll, up to 0.56 ms later.
- No collision handling, no carrier sense: a single transmitter.
- The analogue front end (transformer, resistors, 2.5 V swing) is the board's job and is not checked
  here.

## Standards (802.3 clause 14, clause 4)

The program and the tests use these values. The clause text is not in this repository, so the
subclause numbers and the exact polarity wording are from memory and must be checked against the
standard before any board demo:

- Manchester polarity: the LCU's MANCH_INV 0 (IEEE 802.3): a 1 is low then high (clause 14, data
  encoding; docs/lcu.md §10.1).
- Bit time 100 ns (10 Mbit/s).
- Normal link pulse: 100 ns wide, every 16 ms ± 8 ms (clause 14, link integrity test).
- Interframe gap: 96 bit times, 9.6 µs (clause 4).
- Minimum frame: 64 bytes including the FCS (clause 3).
- End of packet: TD+ positive for about 250 to 350 ns after the last cell, then TP_IDL. From
  secondary sources (Pico-10BASE-T style transmitters), recalled, not fetched here. Program value 18
  cycles (300 ns).

## Tests

- `dune test`: the pgasm JSON matches `eth_udp_tx.json`; the wire trace of the fixture frame matches
  `eth_udp_tx.trace`.
- `sw/host/test/test_eth_tx.py`: the frame builder (checksum vectors, padding, layout, TX words and
  the autopull dummy, the LCU_CRC preset), the host IRQ handshake (fake chip, `put` and burst), and
  the movStatus fields from the host loader. On the wire (pgsim, decoded by `eth_wire.py`): the
  minimum and maximum frames, frames queued during idle (start within one poll), four frames queued
  together (60, 61, 100, 60 bytes: word-aligned and not), back-to-back gap (≥ 576 and about one
  poll), end pulse and link pulses (width, interval, first NLP at least 9.6 µs after the pulse),
  Manchester cell grid and differential pair, and the link results above.
