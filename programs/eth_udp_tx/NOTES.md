# eth_udp_tx: 10BASE-T transmitter for UDP over IPv4 broadcast (own program, block 6)

One SM transmits Ethernet II frames at 10 Mbit/s on a differential pair, with the Manchester
encoding, the CRC-32 and the differential output from the LCU, and idles with normal link pulses.
The host builds the frame (`sw/host/ethernet.py`) and streams it through the TX FIFO. Contract:
[docs/lcu.md](../../docs/lcu.md) (the Manchester transmitter, DIFF, CRC-32) and
[docs/protocols.md](../../docs/protocols.md) §3 (the protocol entry).

## Files

- `eth_udp_tx.pio`: the program. `eth_udp_tx.json`: the pgasm output (checked by `dune test`).
- `eth_udp_tx.trace`: the TD+/TD- wire of one 69-byte frame, cycle by cycle, from pgsim. Made by
  `sw/pgsim/test/eth_tx_wire.exe` and diffed by `dune test`.
- `sw/host/ethernet.py`: frame builder, checksums, TX words, LCU_CRC preset, send functions.
- `sw/host/test/test_eth_tx.py`: the frame and wire tests. `sw/host/test/eth_wire.py`: the decoder.

## Algorithm

Wire (one 100 ns bit cell, 6 cycles at 60 MHz, 3 cycles per half):

- Manchester per IEEE 802.3, the LCU's MANCH_INV 0 convention: a 1 is low then high at mid-cell,
  a 0 is high then low. Bits go out LSB first in each byte. Pin 7 is the complement of pin 6
  (TX_DIFF), so the pair is always differential while a frame is sent.
- Stream: 7 bytes 0x55, the SFD 0xD5, then the frame from the destination MAC to the end of the
  payload, with the minimum padding to 60 bytes. The program appends the FCS: the complement of the
  CRC-32 (zlib's `crc32` of the frame, sent LSB first).
- Idle (TP_IDL): both pair halves low (`set pins`, which bypasses the LCU). A normal link pulse is
  TD+ high and TD- low for 6 cycles (100 ns), once every countdown of about 16.9 ms.
- Between frames: TP_IDL for 583 cycles (9.72 µs), then the next look at the FIFO.

CRC. The CRC runs over the whole stream, preamble and SFD included. The host presets `LCU_CRC`
before each frame to the value that makes the CRC equal its initial value after the 64 preamble
bits (`ethernet.PREAMBLE_CRC_PRESET`, 0x26b6a4c8 for this preamble). Then the preamble and SFD have
no effect on the CRC, which is the same as CRC_EN off for them, and no `set lcu` is needed in the
middle of the frame. A `set lcu` there would cost a cycle and stretch one half-bit by 16.7 ns.
The preset must be written before each frame, because the FCS bits go through the CRC too.

Program flow: `look` pulls a header (`pull noblock`, and the FIFO's "empty" is X = all ones). If there
is one, the frame goes out: one bit loop over the stream (all bits but the last), the last bit as
straight-line code, `mov osr, ~crc`, and the FCS loop, then TP_IDL and the 9.6 µs gap, then `look`
again. With no frame, `idle` sends a link pulse and counts about 16.9 ms, in three nested loops
(X, Y and ISR), then looks again. A frame queued during a countdown starts within one countdown, so
the latency is up to about 16.9 ms.

Bit timing: each bit is `out pins,1 [2]` (first half, peeks the OSR), `out pins,1` (second half,
consumes and feeds the CRC) and `jmp y-- … [1]` (2 cycles). The jump's delay is what makes the
slot 6 cycles. The last stream bit and the FCS start are straight-line code, so no half-bit is
stretched at a boundary (an earlier version with a jump there lost the FCS, which the tests caught).

## FIFO format

The TX FIFO takes one header word, then the stream packed 4 bytes per word, first byte in [7:0]:

1. Header: the stream bits minus 2, as one 32-bit word (`len(stream) * 8 - 2`). The program's
   last stream bit is straight-line code, so the loop runs for all but the last bit.
2. The stream words: the 8 preamble and SFD bytes (`0x55555555`, `0xD5555555`, …), then the frame
   bytes. A partial last word is zero-padded and its unused bits are never sent.

The FCS is not pushed. The program adds it. The host writes LCU_CRC before the header.

RX FIFO: unused. The program reads nothing back.

## Pins

| Signal | Program pin | Pad | Use |
| --- | --- | --- | --- |
| TD+ | 6 | `uio[6]` | OUT_BASE; `set pins` for TP_IDL and link pulses |
| TD- | 7 | `uio[7]` | OUT_BASE + 1 with TX_DIFF (the complement of TD+); `set pins` for link pulses |

Pins 6 and 7 are free in the protocols.md table, and they are not the USB pair (`uio[4]`, `uio[5]`).
Pins 6 and 7 need an external transformer and resistor network (Pico-10BASE-T style, DESIGN §14).
The SM config: OUT_BASE 6, OUT_COUNT 1, TX_DIFF 1, SET_BASE 6, SET_COUNT 2, autopull at 32 bits,
clkdiv 1.0, `set pindirs, 3` at start.

## IMEM use

32 instructions (one page). The second page of the 64-word IMEM is free.

## Host-link rate needed, and measured

The wire takes 192 cycles (3.2 µs) per 32-bit word. The link must deliver each word in less time
than that, on average over a frame, and the FIFO must never run dry. A frame of N stream bytes
needs N/4 words after the header.

Measured with the library on `pgsim chip-serve --lcu` (SCK at 15 MHz = `sck_half` 2, and at 10 MHz
= `sck_half` 3, cs setup and gap 4), TX FIFO joined to 8 words or not, feeding one frame. The
criterion is TXSTALL (an underrun sets it, and it stays set). The sizes are the stream bytes
without FCS:

| Feed | SCK | FIFO | 60 B | 128 B | 256 B | 512 B | 1514 B |
| --- | --- | --- | --- | --- | --- | --- | --- |
| one word per put (`send`) | 15 MHz | 8 | underrun | underrun | underrun | underrun | underrun |
| bursts (`burst_send`) | 15 MHz | 4 | underrun | underrun | underrun | underrun | underrun |
| bursts (`burst_send`) | 15 MHz | 8 | pass | pass | pass | pass | pass |
| bursts (`burst_send`) | 10 MHz | 8 | underrun | underrun | underrun | underrun | underrun |

The 15 MHz joined-FIFO burst case passes with the feed-to-wire time ratio at 1.02 for 1514 bytes,
so the margin is about 2%. The link needs SCK of 15 MHz, the maximum the 60 MHz chip accepts
(DESIGN §6), with the TX FIFO joined and bursts of at least 4 words. At 10 MHz it cannot sustain
10 Mbit/s for any frame size: each top-up is two link transactions (the level read and the burst
write), and at 10 MHz their cost is more than the 192 cycles per word the wire takes.

So at 10 Mbit/s the host can stream every frame size from 60 to 1514 bytes, but only over a 15 MHz
link with the 8-word FIFO joined. Single-word puts never keep up, at any SCK. The 15 MHz numbers
are from the model's link timing, not from a board.

## Limits

- Transmit only. The 10BASE-T receiver is not here (DESIGN §14, Tier 2).
- Frames: 60 to 1514 bytes without FCS (the 1518-byte frame with FCS). Longer frames are not sent.
- Idle frames are queued and started within one countdown (up to about 16.9 ms).
- The link pulse interval is 16.9 ms, and it is 16 ms ± 8 ms as clause 14 asks. The first pulse
  after a frame comes 9.7 µs after the frame, because the program goes straight to idle.
- The IFG is 583 cycles, 9.72 µs, not 9.6 µs: the 7 extra cycles are the look between frames. That
  is longer than the minimum, which is allowed.
- No collision handling and no carrier sense: a single transmitter.
- The TD pair output is a digital pair. The analogue front end (the transformer, the resistors and
  the 2.5 V swing) is the board's job, and is not checked here.
- The TP_IDL is differential zero (both pins low), and link pulses are TD+ high for 100 ns with TD-
  low. Both are as the program drives them; clause 14 text is not in this repo (see below).

## Standards (802.3 clause 14, and clause 4)

The program uses these values. The clause text itself is not in this repository, so the subclause
numbers and the exact polarity wording are from memory, and must be checked against the standard
before the board demo:

- Manchester polarity: the LCU's MANCH_INV 0 (IEEE 802.3), a 1 is low then high (clause 14, data
  encoding; the LCU contract, docs/lcu.md §10.1, says so).
- Bit time 100 ns (10 Mbit/s).
- Normal link pulse: 100 ns wide, every 16 ms ± 8 ms (clause 14, link integrity test).
- Interframe gap: 96 bit times, 9.6 µs (clause 4).
- Minimum frame: 64 bytes including the FCS, so 60 bytes plus the FCS (clause 3).

## Tests

- `dune test`: the pgasm JSON matches `eth_udp_tx.json`; the wire trace of one frame matches
  `eth_udp_tx.trace`.
- `sw/host/test/test_eth_tx.py`: the frame builder (checksum vectors, padding, layout, TX words,
  the LCU_CRC preset), and on the wire (pgsim, decoded by `eth_wire.py`): the minimum and maximum
  frames, back-to-back frames with the gap, TP_IDL and the link pulse width and interval, the
  Manchester cell grid and the differential pair. Also the host-link results above.
