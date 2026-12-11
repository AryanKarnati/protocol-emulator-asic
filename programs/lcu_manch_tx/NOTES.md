# lcu_manch_tx and lcu_manch_rx: Manchester (IEEE 802.3 polarity) framing with CRC-32 (own programs)

A transmitter and a receiver pair on the LCU, for 1 Mbit/s Manchester at a 60 MHz clock. The TX
sends a frame (preamble, SFD, length, payload, CRC-32 zlib-compatible). The RX finds the frame by
its preamble and SFD, returns the payload bytes, and reports the CRC check. Contract:
[docs/protocols.md](../../docs/protocols.md) §3 and §4, and the LCU contract in lcu.md.

## Files

- `lcu_manch_tx.pio`, `lcu_manch_rx.pio`: the programs, written for this project.
- `lcu_manch_tx.json`, `lcu_manch_rx.json`: the pgasm output (checked by `dune test`).
- `lcu_manch_tx.config.json`, `lcu_manch_rx.config.json`: the register values for pgsim.
- `lcu_manch_tx.trace`: the TX pin transitions of a one-byte frame, and the RX words (checked by
  `dune test` in `sw/pgsim/test`).
- `host.py` (TX), `programs/lcu_manch_rx/host.py` (RX): MicroPython host scripts on
  `sw/host/polyglot.py`. `frame_words()` and `parse_words()` are the FIFO formats below.

No `.pioasm.json` is committed. The official pioasm 2.3.1 does not assemble LCU instructions
(`in lcu`, `set lcu`, `mov ... crc`), so there is no official-assembler output to check against.
The pgasm JSON is the only one, and it is generated from the `.pio`.

## Algorithm

Frame on the wire, in order (LSB first within each byte):

| Part | Bytes | CRC-covered | Notes |
| --- | --- | --- | --- |
| Preamble | 7 × 0xAA | no | host pushes raw bits; 0xAA so the first bit is 0 (pico init) |
| SFD | 0xD5 | no | |
| Length | 1 | yes | payload length L in bytes |
| Payload | L | yes | |
| CRC-32 | 4 | (is the CRC) | CRC-32/ISO-HDLC, the zlib `crc32` of [L] + payload, sent LSB first |

Line code: IEEE 802.3. A bit is two halves of 30 cycles; a 1 is low then high, a 0 is high then
low, so the second half carries the bit. The TX drives `out pins, 1` in each half.

The CRC is computed by the LCU. The TX enables `CRC_EN` for the covered part only and sends the
CRC by `mov osr, ~crc` (the complement, which is how the FCS is defined). The RX runs the CRC
over all covered bits including the received FCS; a good frame leaves the residue
`0xDEBB20E3` (the CRC-32 residue, `CRC_INIT` ones, reflected).

Clock and bit timing: 60 MHz, clkdiv 1.0, one bit = 60 cycles (1 Mbit/s). The RX DPLL uses
`PERIOD` 960 (60.0 cycles, in 16.4 fixed point) with `rx=manchester` and `rx_pin=20`.

## FIFO word formats

Bytes are packed 4 to a 32-bit word, the first byte in `[7:0]`. The TX and RX use the OSR and ISR
at 32 bits (autopull and autopush), so a word is 4 bytes. The TX refills with `pull ifempty` at each
bit, which takes a word only when 32 bits are used, so the bit timing is the same as one byte per
word.

TX FIFO (pushed by the host, in order):

1. Header: `[15:0]` = number of raw bits − 1 (the preamble and SFD: 64 bits, so 63);
   `[31:16]` = number of CRC-covered bits − 1 (the length byte plus payload: `8 × (1 + L) − 1`).
2. The packed bytes: the 8 raw bytes (preamble and SFD: 0xAA × 7, 0xD5), then the length byte L,
   then the L payload bytes, 4 per word, the first in `[7:0]`. The last word is zero-padded.

The FCS is added by the program; the host does not push it.

RX FIFO (read by the host, in order):

1. The L payload bytes, packed 4 per word (the autopush), the first in `[7:0]`. The preamble, the
   length and the CRC bytes are not pushed (the program clears the ISR before reading them).
2. One flush word with the `L mod 4` partial bytes at the top, at bits `[31:32−8k]` (the ISR shifts
   right, so after k bytes the first is at bit 32 − 8k). It is stale when `L mod 4` is 0, and the
   host skips it.
3. The CRC register after the frame, one word. The residue `0xDEBB20E3` is a good frame.

So an L-byte payload gives `L // 4 + 2` RX words (`rx_word_count`). The host compares the register
with the residue (`parse_words` returns `crc_ok`). The RX is not primed with anything: the
residue is a host constant, and the program does not read a word from the TX FIFO.

Throughput and the FIFO: a word is 32 bits, so 1920 cycles of TX time at 60 cycles per bit. The
frame's first 4 words are preloaded before the TX starts (`send_frame`), and the rest are topped up
after the start. Each top-up is a `tx_fifo()` check (one register read, about 1200 cycles through
the chip-serve link) and a `put` (another access). The top-up keeps up with the TX for longer
frames than the tests use: the frame is sent whole when every top-up is within a measured gap.

Measured (scratch script, a delay added before each put, the 24-byte frame of about 9 words): a gap
of up to 1650 cycles between the FIFO check and the put sends a good frame; 1700 and 1800 cycles
fail (the RX read times out, and TXSTALL is not set); 1900 and above set TXSTALL and raise. So a
host that adds more than about 1650 cycles per word beyond the access it already makes will lose
the frame. The TX's own word time is 1920 cycles, so this margin is less than one word time. On the
board a register write is far cheaper than the link, so the margin is larger there (not measured).

The host checks TXSTALL (FDEBUG bit 24 + the SM number) after the top-up. A stall mid-frame sets it
and `send_frame` raises. A failure that does not set TXSTALL is caught by the RX's timeout (see
the Tests section). Both checks are needed. `send_frame` stops the SM, clears TXSTALL, then starts
it: a stalled SM re-sets the flag every cycle, so a clear while it is running does nothing.

RX side (receiver and the host's own drain). The RX FIFO is 4 deep, and the RX autopush stalls when
it is full. A frame of more than 8 payload bytes is more than 4 RX words, so a host that does not pop
the RX during the TX sends must keep frames at 8 payload bytes or fewer (4 RX words), or pop the RX
in each top-up (`send_frame(payload, rx_drain=...)`). Measured with a 24-byte frame (8 RX words):
without a drain the frame arrives at gaps up to 1650 cycles and the RX read times out at 1700;
with a drain (its register reads added to each top-up) the largest passing gap is between 600 and
1000 cycles, and 1700 raises TXSTALL, because the drain's reads add host time. So in this sim the
drain does not extend the gap; it is needed only for frames above 8 payload bytes at the gaps that
the top-up can hold. The 8-byte frame at 1650 cycles passes with no drain (a test).

## The shipped chip's receiver (ruling 19)

The shipped chip has no Manchester receiver in its LCU (cut 2), so `lcu_manch_rx` does not run
there. This transmitter is unchanged on the shipped chip: the TX side (TX_CODE 2) is not cut. Its
frames are received on the shipped chip by the pico-examples `manchester_rx` program, in
`programs/manchester_pico_rx`. The convention matches with no TX change: the pico program reads
1 as low then high and 0 as high then low, which is `manch_inv` 0 here; the RX runs at
clkdiv 5, which is 60 system cycles per bit, the same 1 Mbit/s.

A frame for that receiver must have a whole number of 32-bit words: n + pad = 3 mod 4, where pad is
the number of extra 0xAA preamble bytes before the SFD. `frame_words(payload, pad)` and
`send_frame(payload, rx_drain=..., pad=...)` take it; `manchester_pico_rx/host.py` has `pad_for`.
The TX program does not change for the pad: the header's raw count is the longer preamble.

## Pins

| Signal | Chip pin | Pad | Use |
| --- | --- | --- | --- |
| TX line | 11 | `uo_out[3]` | `out pins, 1` and `set pins`, `pindirs` set to output. Not pin 14: that is HOST_IRQ while HOSTIRQ_EN is set (chip.md 8.3) |
| RX line | 20 | `ui_in[4]` | `RX_PIN` for the DPLL; the TX line (pin 11) is wired to it in the test |

Why these pads: they are free in the protocols.md table (used pins are 0–3, 8–10, 12, 13,
16–19). Pin 11 is the output on `uo_out[3]`, and pin 20 the input on `ui_in[4]`. The chip-serve
external pads can drive `ui_in[4:0]` (pins 16 to 20), so the chip-level test wires pin 11 to pin 20;
the pgsim loopback does the same through the external pad vector. The board wiring is the
user's choice; these are the pins the program and test use.

## Limits

- Payload length: 1 to 255 bytes (the length byte is 8 bits). Tested: 1, 4, 7, 16 and 33 bytes
  in the pgsim loopback (the words are streamed there); the chip-level test sends 4 bytes, which is
  the longest that the host keeps up with through the link (see Throughput above). Lengths above
  33 are not tested; the host script accepts up to 255.
- Preamble and SFD: sent as 8 raw bytes. The RX does not hunt the SFD: it skips exactly 8 bytes
  after its CLR, then reads the length byte and L payload bytes, and does not search for a frame
  end. The program has 6 instructions of room, which is not enough to compare the bytes with 0xD5,
  so the SFD is not hunted. Start order requirement: the host must start the RX before the TX
  starts its preamble, so the RX's 8-byte skip ends on the TX's SFD. A late RX start puts the skip
  out of step, the length is then wrong, and the host's read raises a ChipError after its polls.
  The checker measured a hang with a late start of 200 to 1200 cycles; with the timeout it raises.
- Rate: 1 Mbit/s at 60 MHz only. Other rates need `clock` and `bitrate` in `.lcu` and a
  retest; the RX PERIOD follows the rate.
- Segment transitions: at the boundaries of the raw, covered and CRC parts the TX adds 1 to 2
  cycles once per frame (accepted). The RX sample point (the middle of the second half) is
  within the tolerance of the tested frames.

## Behaviour outside the limits

- Checked: one flipped bit in the first payload byte gives status 0, for every tested length.
- Not tested: flipped bits elsewhere (preamble, SFD, length, CRC), wrong length bytes, lengths
  above 33, and an idle or stuck line. The CRC covers the length byte and payload only, so a
  flipped preamble or SFD bit is not a CRC error; the behaviour there is not claimed.

## Tests

- `dune test` in `programs/lcu_manch_tx` and `programs/lcu_manch_rx`: pgasm JSON matches the
  committed JSON.
- `sw/host/test/test_lcu_host_programs.py`: one frame through the host scripts on
  `pgsim chip-serve --lcu --loop` (not xfail: it passes). A slow top-up (2000 cycles per word)
  raises the TXSTALL error. A read with no frame raises after the poll limit (ChipError). A
  zero-gap run and the 1650-cycle run pass.
- `sw/pgsim/test/test_lcu_programs.ml`: loopback of TX and RX, five payloads (1, 4, 16, 33 and 7
  bytes). Each frame: the TX wire bits equal the frame; the RX words give the payload and
  status 1; with one bit inverted, status 0. CRC-32 expected values are zlib's.
- The trace (`lcu_manch_tx.trace`) is the one-byte frame; it is diffed by `dune test` in
  `sw/pgsim/test`.

## lcu.md points that made these programs awkward

- The status word is pushed after the loop, so it only appears in the FIFO after the last byte
  has been read; a `wrap` value that is one word short silently drops it (found by the test,
  not by the assembler).
- The bit-order rule of `in lcu, n` depends on the IN shift direction: the host must read the
  right bit order for the byte, and the RX sets `in_shiftdir` right for the payload.
- `mov osr, ~crc` is the way to send the complemented FCS; it is easy to miss that the CRC is
  complemented on the wire.
