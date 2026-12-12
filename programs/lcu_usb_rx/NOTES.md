# lcu_usb_rx: the USB low-speed data packet receiver

The receiver of `lcu_usb_tx` (the algorithm, the FIFO formats and the pins are in
`programs/lcu_usb_tx/NOTES.md`). This file says where a packet's status comes from.

## Where a packet's status comes from

The status of one packet is the end-of-packet word: the last word of its FIFO output, which is
`mov isr, pins` executed after `wait 1 pin 24` (SE0 starts the end of packet). It holds the pins at
that moment:

- bit 24: SE0, the end of packet was seen (the host's `se0` flag);
- bit 26: ERR, the LCU's ERR captured at SE0 (the host's `err` flag).

`host.py` reads the status from that word (`parse_packet` takes `eop >> ERR_BIT`). It does not read
the LCU's live status.

The LCU's live ERR and IDLE in LCU_CFG are NOT the packet's status, and the host must not use them.
After the EOP the RX program stays at its wait for the next packet's count, with the LCU still
enabled (`set lcu, 26` and `set lcu, 11` are not undone). The idle J line that follows the EOP then
decodes as a run of ones (docs/lcu.md ruling 20, on main; it follows from §4.5, §4.6 and ruling 10):

- ERR rises 5.5 bit times after the end of the EOP, for a packet whose last symbol is K. The SE0
  makes one falling edge; then the idle J decodes as ones, and the seventh sample after SE0's start
  is a stuffing error (STUFF_N 6, STUFF_SAME 0). A trailing J gives a longer run, so ERR comes
  earlier for it. The timed test and the contract derivation agree on this.
- IDLE rises later, at the idle-count threshold for the program's IDLE_BITS.

So a read of LCU_CFG after a packet shows ERR set for a good packet, and the per-packet status
must come from the EOP word. ERR stays set until CLR.

## The program

- Count: `pull block` takes the count of bytes after the PID (payload + 2 CRC bytes).
- Sync: `wait 1 pin 4` (the first K), then `set lcu, 26` (CLR, STUFF_EN, RX_EN). The SYNC byte and
  the PID are read with `in lcu, 8`; the sync byte is not pushed.
- Payload and CRC: `set lcu, 11` (CRC_EN). Full words are autopushed (4 bytes each, first byte in
  [7:0]); the partial word is flushed with `push block`.
- End: the CRC register is pushed (0xB001 for a good packet, the low 16 bits), then `wait 1 pin 24`
  and the pins word (the status above).

The program is 19 instructions (wrap 18). Its PERIOD is 40 cycles per bit at 60 MHz, which fits the
12.4 PERIOD field of the shipped chip (lcu.md section 9).

## The host

- `expect(n)` pushes the count. `start()` arms the RX (before the TX sends, see lcu_usb_tx's NOTES).
- `collect(n)` pops the `rx_word_count(n)` words and returns `parse_packet`'s result:
  `(pid, payload, crc_ok, se0, err)`, with `err` from the EOP word's bit 26.
- Every wait is bounded (`pg.wait_for`): a missing packet raises a ChipError after its polls.

## Tests

`sw/host/test/test_lcu_host_programs.py`: the chip-level packet through `collect` (a5 5a, and ff ff 7f
for stuffing); `test_usb_parse_packet_known_bytes_every_length` (n = 0 to 8, known bytes, the CRC
register and the EOP word's SE0 and ERR bits); `test_usb_rx_period_is_640_at_60_mhz`.
