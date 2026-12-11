# manchester_pico_rx: the Manchester receiver for the shipped chip

The shipped chip has no Manchester receiver in its LCU (docs/lcu.md section 9, cut 2; HWCFG bit
27 reads 1). Its receiver is the plain PIO program `manchester_rx` from pico-examples
(`manchester_encoding.pio`, BSD-3-Clause, in `sw/pgasm/test/corpus/pico-examples/`). The program
is not edited. The host (`host.py`) loads the corpus copy (byte-identical with pioasm, as the
corpus test checks against the pioasm hex) and does the framing and the CRC on the host.

There is no program `.pio` here and no LCU config: the receiver does not use the LCU.

## Convention and rate

- Line: 1 is low then high, 0 is high then low (the pico program's convention). This is the same
  as `lcu_manch_tx` with `manch_inv` 0 (IEEE 802.3 polarity in its header). The TX is not cut.
- Rate: the program takes 12 PIO cycles per bit. The host sets `clkdiv` 5, so a bit is 60 system
  cycles at 60 MHz: 1 Mbit/s, the rate of `lcu_manch_tx`.
- Pin: RX_PIN 20 (ui_in[4]), the loopback of uo_out[3] (the TX pin 11).

## Start: the pico-examples C init

The host does what the pico-examples C init does (`manchester_encoding.pio.c-sdk.h`,
`manchester_rx_program_init`, lines 107 to 124):

- `pio_sm_init(pio, sm, offset, &c)` (line 116): the SM starts at offset 0 (the RX defines no
  `offset_start` macro, unlike the TX at line 65).
- `pio_sm_exec(... set x, 1)` and `set y, 0` (lines 118 and 119): forced instructions before enable.
- `pio_sm_exec(... pio_encode_wait_pin(1, 0) | pio_encode_delay(2))` (line 123): a forced
  `wait 1 pin 0 [2]`, then `pio_sm_set_enabled`.

Its comment (lines 120 to 122) says why: "Assume line is idle low, and first transmitted bit is 0".
That assumption is why the TX preamble byte is 0xAA and not 0x55: 0xAA sent LSB first has a 0 first.
With 0x55 (first bit 1) the same init loses the first bit: a 128-bit frame pushed 127 bits (measured
in the pgsim loopback). So the first-bit requirement is the pico program's, and the TX's preamble
meets it; it is not a workaround in the host.

## Frame

- The RX pushes a 32-bit word every 32 bits (autopush), first bit in bit 0. So a frame's bit count
  must be a whole number of words, or its last bits are never pushed. The host refuses another
  count. A frame with n payload bytes is `104 + 8 (n + pad)` bits: 8 + pad preamble bytes, the
  length byte, n payload bytes and the 32-bit CRC. `pad_for(n)` gives the extra 0xAA preamble
  bytes that make it whole: `(3 - n) mod 4`. The TX's `frame_words(payload, pad)` adds them.
- The program has no framing and no end detection. The host finds the SFD (0xD5, LSB first) in the
  bit stream, where the bit before it is 1: the 0xAA preamble ends in 1, and the pattern
  1010101 then the SFD's 1 also occurs inside the preamble's alternation, so the bare pattern is
  ambiguous and the 1 before it picks the SFD.
- The CRC is CRC-32 (zlib, `binascii.crc32`) over the length byte and the payload, sent LSB first
  per byte, and the host checks it with the stdlib. A corrupted payload bit gives crc_ok False
  (a test).
- After the frame the line is idle and the RX pushes nothing more. The host reads exactly
  `bits / 32` words.

## FIFO and the host

- The RX FIFO holds 4 words (128 bits). A frame of up to 4 words needs no drain.
- A longer frame is drained during the TX top-up: `ManchTx.send_frame(payload, rx_drain=rx.drain,
  pad=pad)`. The 7-byte test (5 RX words) passes that way at zero artificial gap.
- The pgsim loopback pops the RX every cycle, so it needs no drain (see Tests).
- Measured limits beyond the test frames are not claimed here (the top-up and drain timing are in
  `programs/lcu_manch_tx/NOTES.md`, Throughput).

## Tests

- `sw/pgsim/test/test_lcu_programs.ml`, `pico_tests`: three frames through the pgsim loopback of
  `lcu_manch_tx` to the pico program (3 bytes; 1 byte with pad 2; 7 bytes), with the C init in
  `pico_setup`: the words of the corpus hex, the SM at offset 0, and the forced instructions set
  x, 1 (0xE021), set y, 0 (0xE040), wait 1 pin 0 [2] (0x22A0) before the enable. Each checks the
  word count, the payload and the zlib CRC.
- `sw/host/test/test_lcu_host_programs.py`: `test_pico_rx_receives_frames_from_lcu_manch_tx` (the
  same three frames on `chip-serve --loop`, the shipped chip's default), with the host's drain for
  the 7-byte frame; `test_pico_decode_checks_the_crc_with_zlib` (decode, a flipped bit, no SFD);
  `test_pico_frame_bits_are_whole_words_with_pad_for`.
