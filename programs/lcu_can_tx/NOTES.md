# lcu_can_tx and lcu_can_rx: CAN 2.0A data frames

The CAN pair: `lcu_can_tx` (SM 0) sends one standard data frame and `lcu_can_rx` (SM 1, in
`lcu_can_rx/`, documented here) receives it. The programs run at 500 kbit/s, NRZ, at 60 MHz: one
bit is 120 cycles, and PERIOD is 16 × 60 M / 500 k = 1920 (16.4).

## Pins

| Signal | Pin | Pad | Notes |
| --- | --- | --- | --- |
| TX (`out`, `set`) | 11 | uo_out[3] | Also the Manchester TX pad. The two pairs are separate demos, so they share it. |
| RX (`wait`, LCU `rx_pin`) | 20 | ui_in[4] | Also the Manchester RX pad. |

Pin 11 is free of HOST_IRQ (pin 14 is HOST_IRQ with HOSTIRQ_EN, so it is not used here). The
loopback in the tests is pin 11 to pin 20, as in the Manchester pair. The line is recessive (1)
when idle, and the TX holds it recessive between frames.

## Algorithm

CAN 2.0A, standard identifier, data frame:

- SOF (0), the 11-bit identifier, RTR, IDE, r0 (all 0), the 4-bit DLC, the data bytes (MSB
  first), then the 15-bit CRC-15/CAN (poly 0x4599, init 0, no reflection, no XOR, MSB first).
- Bit stuffing after five equal bits, from SOF through the CRC. A stuff bit is the opposite bit,
  and it counts as the first bit of the next run (`stuff_same=1`, STUFF_N 5).
- After the CRC: the CRC delimiter, the ACK slot (sent recessive; no receiver here), the ACK
  delimiter and seven EOF bits. Ten recessive bits, not stuffed.

The TX (`lcu_can_tx.pio`, 27 instructions) sends the header-counted bits, then the CRC from the
LCU register, then the ten tail bits. The tail uses `set pins`, not `out`, so no stuff bit is
inserted into it (only a coded OUT can insert one, and only a coded OUT updates the CRC). The
RX (`lcu_can_rx.pio`, 16 instructions) waits for the SOF edge, starts the DPLL there (CLR), reads
the frame bits, and captures the CRC register and the pins right after the last CRC bit, then
stops (`set lcu, 0`), so the tail is never sampled.

## FIFO formats

TX (`CanTx` in `host.py`, SM 0, autopull, pull threshold 32):

- Header word: the number of bits from SOF to the last data bit, minus 1: 19 + 8n − 1. The
  program counts the bits with x.
- Then the bits, 32 to a word, LSB first (the first bit is bit 0 of the first word).
- Never a filler: 19 + 8n is odd, so the last word is never full and autopull never needs a word
  that is not there. (A frame of a count that is a multiple of 32 would need one.)

RX (`CanRx` in `lcu_can_rx/host.py`, SM 1, autopush, threshold 32):

- Header word: the count the program reads, 19 + 8n + 15 (the bits from SOF through the CRC).
- Then `floor(N / 32)` full words (bit i of the word is stream bit 32j + i), then one partial
  word holding the last N mod 32 bits right-aligned (stream bit j of the partial is at bit
  j of `word >> (32 − k)`), then the CRC register (0 for a good frame), then the pins (bit 26 is
  ERR, bit 27 is IDLE).
- `parse_frame` in the host returns (identifier, data, crc_ok, err). A frame of n = 8 bytes is
  98 bits: three full words, the partial, the CRC word and the pins word.

## Timing

- A data bit is 120 cycles: the `jmp pin` (23 delay), `out` (31), `mov` (31), `jmp x--` (31).
  A stuff bit in the same loop is also 120 cycles.
- The first CRC bit is 4 cycles longer (124). The phase change needs `mov osr, ::crc`, `set x,
  14` and two jumps, and nothing in the loop can absorb them. This is the one timing deviation
  in the TX; the loopback trace shows it (the transition at 3394 after 3270). Its effect is 3% of
  one bit, which a receiver that resynchronises on the edges tolerates.
- The tail bits are 120 cycles each, and the delimiter follows the last CRC bit (or the stuff bit
  after it) with no stretch.

## Limits

- 0 to 8 data bytes; identifier 11 bits. Extended frames (IDE 1) are not supported.
- Only data frames. The ACK slot is sent recessive and not checked; no CRC or form errors are
  reported beyond the LCU's ERR (stuffing error or staging overflow).
- The RX reads the N bits of the header count. It does not read the tail, so it does not see a
  form error in the delimiters or the EOF.
- The RX pushes up to six words for n = 8. The FIFO is four deep, so for a frame of more than four
  words the host must pop during the frame (the idle hook). The stall happens only after the last
  bit, when the RX has stopped, so for n ≤ 8 no pop is needed during the frame.
- Bit timing in the RX: the DPLL resynchronises on every edge (`rx_resync=1`), and the receiver
  samples the CRC and pins right after the last CRC bit. If the host let the RX stall while bits
  are still arriving, staged bits would overflow and set ERR (see the chip-level note below).

## Tests

- `sw/pgsim/test/test_lcu_programs.ml`: the loopback of the pair for five frames: identifier
  0x123 with one byte, identifier 0 with no data, 0x7FF with eight bytes (stuffing), 0x555 with
  two bytes, and 0x2AB with three bytes. Each checks the TX wire against an independent
  bit-serial CRC-15 and stuffing reference (the wire sampled at the middle of each nominal bit),
  and the RX words against the frame bits, the CRC residue (0) and ERR (0). 25 of the 99
  checks in that test are CAN.
- `--trace can`: the pin 11 transitions of the one-byte frame, committed as `lcu_can_tx.trace`
  and diffed by dune.
- `sw/host/test/test_lcu_host_programs.py`: the host classes through `pgsim chip-serve --lcu
  --loop`, and the pure FIFO helpers.
- pgasm assembles both programs to the committed JSON (dune diff).

## lcu.md points that made this awkward

- **No zero-cost phase change.** The CRC (and the tail) need a different source (the CRC register,
  the constant 1s) from the same loop. Each change costs instructions outside the bit slot, so the
  first CRC bit is 4 cycles longer (above). A `wait`-based or loop-counter-based split would cost
  the same.
- **STUFF_DUE and the stuff path.** `jmp pin` tests STUFF_DUE only when the bit is about to be sent,
  so a stuff bit is an extra 120-cycle slot that must have the same timing as a data bit. The
  stuff path needs its own `out` (it does not shift the OSR), and it jumps back into the loop, so
  it is a separate 3-instruction block.
- **`mov osr, ::crc` is the CRC MSB first.** The register is left-aligned for a non-reflected CRC,
  so `::crc` (reversed) makes LSB-first OUT send the CRC MSB first. This is not stated in lcu.md §3
  with the non-reflected case.
- **The CRC must be read before the next bit is sampled.** The RX reads the CRC and the pins
  straight after the last data bit, not after the FIFO push. A push that waits for the host
  delays the read past the CRC delimiter, which then goes into the CRC and sets ERR from the tail
  1s. Found on the chip-level host run.
- **Staging overflow sets ERR, silently.** A host that does not pop for more than 32 bits loses
  bits and sets ERR. The pgsim harness pops every cycle, so only the chip-level run showed it.
- **Autopush and the partial word.** With autopush at 32 the last word is partial and the host
  must know N mod 32 to find its bits. The partial word keeps the old word's bits below the new
  ones, so only the top k bits are the partial's.
- **`set pins` is not a coded OUT.** Recessive tail bits sent with `set pins` do not touch the
  stuffing run or the CRC, which avoids an extra `set lcu` in the post-CRC path (that cost broke
  the timing of the delimiter).
- **Entry point.** The SM starts at address 0, not at `start:` (the `.wrap_target`), so the
  helper blocks that the program jumps to must come after `.wrap`. Putting them before the wrap
  target started the SM in the stuff path (no bits sent) until this was fixed.
