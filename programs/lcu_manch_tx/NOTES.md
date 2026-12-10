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
| Preamble | 7 × 0x55 | no | host pushes raw bits |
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

TX FIFO (pushed by the host, in order):

1. Header: `[15:0]` = number of raw bits − 1 (the preamble and SFD: 64 bits, so 63);
   `[31:16]` = number of CRC-covered bits − 1 (the length byte plus payload: `8 × (1 + L) − 1`).
2. The 8 raw bytes (preamble and SFD), one per word, byte in `[7:0]`.
3. The length byte L, one word, `[7:0]`.
4. The L payload bytes, one word each, byte in `[7:0]`.

The FCS is added by the program; the host does not push it.

RX FIFO (read by the host, in order):

1. One word per payload byte, the byte in `[31:24]`, with bits in the right order (`in lcu, 8`
   with IN right: the byte arrives LSB first and is placed in `[31:24]`).
2. One status word: `1` = CRC-32 good, `0` = CRC bad. The status is always the last word of a
   frame.

The RX is primed with the residue as its first TX word, which is part of the RX SM's setup
(`host.py` does this). The host must not push other words to the RX SM's TX FIFO.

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

- Payload length: 1 to 255 bytes (the length byte is 8 bits). Tested: 1, 4, 7, 16 and 33 bytes.
  Lengths above 33 are not tested; the host script accepts up to 255.
- Preamble and SFD: sent as 8 raw bytes; the RX finds the frame by the preamble and SFD and
  does not search for a frame end. The end is the length byte (the RX counts L bytes).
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
  `pgsim chip-serve --lcu --loop`. **Open:** the chip-level frame is marked strict xfail: the RX
  payload is off by one bit in some bytes, while the pgsim loopback of the same program passes.
  Not yet isolated.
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
