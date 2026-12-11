# manchester_pico_rx: the Manchester receiver for the shipped chip

The shipped chip has no Manchester receiver in its LCU (docs/lcu.md section 9, cut 2; HWCFG bit
27 reads 1). Its receiver is the plain PIO program `manchester_rx` from pico-examples
(`manchester_encoding.pio`, BSD-3-Clause, in `sw/pgasm/test/corpus/pico-examples/`). The program
is not edited. The host (`host.py`) loads the corpus copy (byte-identical with pioasm, as the
corpus test checks against the pioasm hex) and does the framing and the CRC on the host.

There is no program `.pio` here and no LCU config: the receiver does not use the LCU.

## Convention and rate

- Line: 1 is low then high, 0 is high then low (the pico program's convention). This is the same
  as `lcu_manch_tx` with `manch_inv` 0 (its header: IEEE 802.3 polarity), so the TX is not changed.
- Rate: the program takes 12 PIO cycles per bit. The host sets `clkdiv` 5, so a bit is 60 system
  cycles at 60 MHz: 1 Mbit/s, the rate of `lcu_manch_tx`.
- Pin: RX_PIN 20 (ui_in[4]), the loopback of uo_out[3] (the TX pin 11).

## Start (measured)

- The SM enters at offset 3 (`start_of_1`: `wait 1 pin 0`). The pico code says to park the SM in a
  `wait 1` state before enabling. Entry at offset 0 misses the first bit: the SFD came at bit 57
  instead of 56.
- X is set to 1 with a forced `set x, 1` (0xE021) before enabling, as the pico host's init does.
  Without it every 1 decodes as 0.
- Start the RX before the TX: the RX sits at its wait until the line goes high.

## Frame

- The RX pushes a 32-bit word every 32 bits (autopush), first bit in bit 0. So a frame's bit count
  must be a whole number of words, or its last bits are never pushed. The host refuses another
  count. A frame with n payload bytes is `104 + 8 (n + pad)` bits: 8 + pad preamble bytes, the
  length byte, n payload bytes and the 32-bit CRC. `pad_for(n)` gives the extra 0x55 preamble bytes
  that make it whole: `(3 - n) mod 4`. The TX's `frame_words(payload, pad)` adds them.
- The program has no framing and no end detection. The host finds the SFD (0xD5, LSB first) in the
  bit stream. The preamble (alternating bits) never holds that pattern.
- The CRC is CRC-32 (zlib, `binascii.crc32`) over the length byte and the payload, sent LSB first
  per byte, and the host checks it with the stdlib. A corrupted payload bit gives crc_ok False
  (a test).
- After the frame the line is idle and the RX pushes nothing more. The host reads exactly
  `bits / 32` words.

## FIFO and the host

- The RX FIFO holds 4 words (128 bits). A frame of up to 4 words needs no drain.
- A longer frame is drained during the TX top-up: `ManchTx.send_frame(payload, rx_drain=rx.drain,
  pad=pad)`. The test with 7 bytes (5 RX words) passes that way, with no artificial gap.
- Measured limits beyond the test frames are not claimed here (the top-up and drain timing are in
  `programs/lcu_manch_tx/NOTES.md`, Throughput).

## Tests

- `sw/host/test/test_lcu_host_programs.py`: `test_pico_rx_receives_frames_from_lcu_manch_tx` (3
  frames through `lcu_manch_tx` on the chip-serve loopback: 3 bytes, 1 byte with pad 2, and 7
  bytes drained); `test_pico_decode_checks_the_crc_with_zlib` (the decode, a flipped bit, no SFD);
  `test_pico_frame_bits_are_whole_words_with_pad_for`.
- Not yet: a pgsim loopback of this pair. The pgsim harness places programs from their `lcu_*`
  configs, with the entry at 0 and no forced `set x, 1`; a placement path for this program is the
  missing piece.
