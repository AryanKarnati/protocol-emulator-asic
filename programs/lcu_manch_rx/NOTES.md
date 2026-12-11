# lcu_manch_rx: the LCU Manchester receiver (full LCU only)

This program uses the LCU's Manchester receiver (RX_CODE 2: `lcu_manch_rx.pio`, `.lcu` with
`rx=manchester`). It is a full-LCU program.

It does NOT run on the shipped chip. The shipped chip ships with cut 2 (docs/lcu.md section 9,
ruling 19): there is no Manchester receiver in the LCU, and HWCFG bit 27 reads 1. On that chip the
host refuses this program's LCU configuration (`chip.lcu_write_regs` raises a ChipError before it
writes anything). For the shipped chip the receiver is `programs/manchester_pico_rx`: the
pico-examples program, unmodified, with the framing on the host.

The program's PERIOD is 60 cycles per bit (960 in 16.4), which fits the 12.4 field of the cut
(2.0 to 4095.9375 cycles), so the cut-1 PERIOD limit does not affect it. Its TX partner is
`programs/lcu_manch_tx`.

Limits, the frame format and the start order are in `programs/lcu_manch_tx/NOTES.md`; that file
describes the pair. The receiver's own tests are the pair's chip-level and pgsim tests on the full
LCU (the chip the simulator models until the cut options land).
