# usb_dev: a USB 1.1 low-speed device (vendor class, EP0 only)

A host enumerates it in simulation: SETUP, OUT and IN on endpoint 0, address assignment, standard
requests, a STALL for anything else. Host stack: `sw/host/usbdev.py`. Tests: `sw/host/test/test_usbdev.py`
against `sw/host/test/usb_host_model.py` (an independent host written from USB 2.0 chapters 7 to 9;
it shares no code with the stack). All code here is AI-written; the host model is the independent check.

Descriptors use VID 0x1209, PID 0x0001, the pid.codes test pair: TEST ONLY, not a product ID.
bmAttributes is 0x80 (bus powered, no remote wakeup).

## Cuts (bottom-up, with the reason)

1. EP1 and the HID keyboard ("polyglot" typing) are CUT. The device is vendor class (bDeviceClass 0,
   interface class 0xFF, no endpoints besides EP0). Reason: no scheme fits. Page 0 (token matcher)
   and page 1 (transmitter) are both exactly 32 words, and the token compare uses the whole
   persistent Y of SM0 for the endpoint-0 field; a second endpoint needs a second 16-bit field plus
   an endpoint dispatch that fits neither the words nor the registers (X, Y, OSR, ISR are all in use
   per SM). The HID requests (SET_IDLE, SET_PROTOCOL, SET_REPORT with its LED byte) are still
   accepted on EP0, but there is no interrupt endpoint.
2. CRC5 is checked, by exact match: SM0 compares the received ADDR+ENDP+CRC5 field (16 bits) with a
   precomputed one. A token with a bad CRC5 is ignored (no reply).
3. The PID check bits (the complement nibble) are not verified. Documented deviation.
4. SOF and PING are ignored (they never match).
5. The received payload length is not reported; the firmware infers it from the CRC (`parse_rx_words`).

## Architecture

Three SMs, 60 MHz, LCU on all three. Page 0 is full (32 of 32); page 1 has 30 of 32 words.

| SM | role | page | program | clkdiv | words |
|----|------|------|---------|--------|-------|
| 0 | token matcher | 0 | usb_rx | 1 | 32 |
| 1 | data receiver | 0 | usb_rx (same program) | 1 | 32 (shared) |
| 2 | transmitter and ACK watcher | 1 | usb_tx | 5 | 30 |

Same program on SM0 and SM1: only the host-loaded constants and the pin config differ.

### SM0 (token role, usb_rx)
Y = (ADDR | ENDP0 << 7 | CRC5 << 11) << 16, the expected field for our address and endpoint 0
(host-loaded through the TXF with a forced `pull` and `mov y, osr`). JMP_PIN = pin 13, always 0.
It decodes the sync and PID, drops anything that is not a token, compares the 16-bit field with Y.
- OUT or SETUP matched: `set pins, 1` raises ARMED (pin 8, uo_out[0]).
- IN matched: waits for the end of packet, then `irq nowait 2`.
- Mismatch: after SE0, `set pins, 0` clears ARMED.

### SM1 (data role, usb_rx)
Y = 0xB001, the CRC16 residue in LCU hardware form. JMP_PIN = pin 8 (ARMED), SET_BASE 9 (the TAG
pin). At the sync and PID it takes the data path when ARMED is set. It turns on CRC, reads bytes
(`in lcu, 8`, autopush at 32 bits) and compares the CRC register with Y after each byte. On a good
residue it pushes the partial word, sets TAG=1 (pin 9) and, after SE0, raises IRQ 2. For a bad CRC
the loop ends when SM0's ignore path clears ARMED at the data packet's SE0: no IRQ, no reply. Junk
words may be left in the RX FIFO and are skipped by the firmware parser.

### SM2 (transmitter, usb_tx)
Config: IN_BASE 4 (D+ is `pin 0` for its waits and `mov osr, pins`), OUT_BASE 4 (TX_DIFF drives D-),
SET_BASE 4 count 2, JMP_PIN 9 (TAG), STATUS_N 4, OUT shift right, autopull 32 (switched on after the
constants are loaded: a forced `pull` does not load while autopull is on). Y = ACK word (0xD280), ISR =
NAK word (0x5A80). At `wait 1 irq 2 [31]` it waits the reply delay, then:
- TAG set (the packet just received was good SETUP or OUT data): drop ONE staged word (`pull noblock`;
  the staged packet belongs to the previous transfer, USB 2.0 8.5.3), then send ACK (Y). One is all
  that goes: under autopull a PULL is a no-op while the OSR is full (docs/engine.md R4), so a loop of
  pulls drops one word, not four. Dropping one word is enough, because a packet is sent only when
  the level is 4 (`mov x, status`): after the drop the level is 3 or less and an IN gets a NAK. The
  words that remain are flushed by the firmware before every `stage`. (A full drain with a
  word-neutral program was not found: `out null, 32` loops stall on an empty FIFO.)
- else if the TX FIFO holds 4 words (`mov x, status` gives 0): pull the header (OUT executions - 1)
  and send that many bits from the staged body, whatever the packet is (DATA or STALL).
- else: raise irq 4 (a NAK was sent) and send NAK (ISR).
Then EOP: SE0 for 16 ticks (two bit times), J for 8 ticks (one bit time, 7.1.13.2), release the
lines, and watch the host's answer:
- `wait 1 pin 0 [5]`: the next host packet starts (D+ K);
- about 16.9 bit times (677 cycles) later `mov osr, pins; out x, 2` samples D+ and D-. A host ACK (16 bits) is in
  the middle of its EOP SE0 then, so both lines are low: raise irq 3 (the host ACKed). Any other
  packet is still running (a token or data packet is at least 32 bits long): no flag.
The watcher runs after every reply, handshakes too; only a real host ACK sets irq 3. The PID is not
checked: any 16 or 17-bit host packet that ends in SE0 at that point counts as an ACK (a runt, or a
NAK or STALL from the host, which a host never sends to a device).

Sample point and tolerance. Measured with the host model by stretching one ACK (sweep of the SE0
start and a 100 or 400 cycle SE0): the sample is 677 to 678 cycles after the first K of the host
packet (the first K seen at the pad). The SE0 window shared by every allowed host runs from 649.8
cycles (SE0 starts at bit 16 of a host that is 1.5 percent slow, 7.1.11) to 705.6 cycles (the end of
a 75-cycle SE0 that starts at bit 16 of a host that is 1.5 percent fast, 7.1.13.2). The margins are
27.7 cycles early and 28.1 late, balanced. A chip clock that is wrong by 4 percent would use one of
them up (the sample point scales with the chip clock, 677 cycles). The earlier build sampled at about 688, with 17
cycles of margin on the late side. `test_ack_detected_over_host_rate_and_se0_length` runs the
corners (rate -1.5, 0, +1.5 percent; SE0 75, 80, 90 cycles).

TAG is cleared by SM1's ignore path at the end of the next non-matching packet.

### Flags and IRQs
- IRQ 2 = "reply now" (raised by SM0 for IN, by SM1 for good data).
- IRQ 3 = the host ACKed the packet SM2 sent last (RW1C, read by the firmware).
- IRQ 4 = SM2 sent a NAK.
- Pin 8 = ARMED, pin 9 = TAG. Pin 13 is a constant 0 used as SM0's JMP_PIN.

### Lost packets (USB 2.0 8.5.3, 8.6.4)
A DATA packet stays "in flight" in the firmware until irq 3 says the host ACKed it. Only then does the
firmware advance the toggle and the data (SET_ADDRESS is a special case, below). If the host did not get the packet it sends the same IN again. The device cannot
answer that IN in time (the firmware is slower than the reply window), so it NAKs, which is legal
(irq 4). The firmware sees "packet sent, no ACK, NAK sent after it" and stages the same packet again
with the same toggle; the next IN gets it. To avoid acting on an old NAK, the firmware forgets the
NAK flag when it first sees the packet taken from the FIFO. If only the host's ACK was lost, the
device sends the same packet again; the host takes it as a duplicate (same toggle), ACKs it and
drops it. A STALL is not ACKed by the host: it is staged again after each NAK until the next SETUP.
Cost: after a lost packet the host sees one NAK before the packet comes again.

The start of an OUT status stage (a good zero-length DATA packet after the data of a control read)
ends the in-flight packet: USB 2.0 8.5.3.3 says the device treats the start of the status stage as
proof that the host received the last data, so no resend follows a lost last ACK.

### SET_ADDRESS and a lost ACK of its status stage
USB 2.0 9.2.6.3: "the Status stage successfully completes when the device sends the zero-length
Status packet or when the device sees the ACK"; the device then has a 2 ms recovery interval to
answer at the new address. Waiting only for the ACK (the previous build) leaves the device at address
0 when the host's ACK is lost, while the host moves on: enumeration fails until a port reset. Applying
the address when the ZLP is sent breaks the other case: a lost ZLP makes the host repeat the IN to
address 0, which the device would no longer answer. The firmware does both:
- on irq 3 (the ACK): apply the address at once;
- on irq 4 (the host repeated the IN, so the ZLP was lost): stage the ZLP again, as for any packet;
- with neither for 1.0 ms after the firmware saw the ZLP leave the FIFO (`ADDR_APPLY_US`, simulated
  chip time in the tests, the MCU microsecond tick on a board): apply the address anyway.
The trade-off: a host that is slow to repeat a lost-ZLP IN (it may wait up to its own timeout, about
17 to 18 bit times, and retry for a while) gets a device at the new address after 1 ms, which would
leave that repeat unanswered. The host repeats within microseconds in practice, long before 1 ms,
and the firmware has to poll at better than 1 ms for the margin inside the 2 ms interval. The 1.0 ms
counts from the first poll that saw the packet leave, which is later than the packet itself.

### Stale staged packet
A staged IN packet is stale once SM2 ACKs a SETUP or OUT data packet. SM2 drops one staged word
when it sends that ACK, so the level is below 4 and an IN that arrives before the firmware has run
gets a NAK, not the old packet (`test_ack_drops_staged_word_level_below_four` checks the level
after the ACK for 4, 3, 2, 1 and 0 staged words). The firmware must not stage the answer of that SETUP before SM2 has sent the ACK
(about 120 cycles after the end of the data packet); it learns of the SETUP from the RX FIFO, which
a real firmware reads at least a few thousand cycles later.

## FIFO formats

- SM1 RX FIFO: sync byte 0x80 in byte 0, PID in byte 1, payload bytes, then CRC16 low and high,
  packed little-endian, 4 bytes per word; the last (partial) word is pushed on success. The host
  parser tries each payload length 0 to 8 and accepts the one whose CRC16 matches.
- SM2 TX FIFO (staged packet): exactly 4 words. Word 0 = number of coded OUT executions - 1
  (stuff bits counted). Words 1 to 3 = the 12 body bytes: sync 0x80, PID, payload, CRC16 low, high,
  zero padded. The firmware flushes the FIFO (FJOIN toggle) before staging. A short packet leaves
  unused words in the FIFO after it is sent; the level then is below 4, so the device NAKs until the
  firmware stages again. STALL is staged as a handshake (sync and PID, padded).
- SM2 constants: Y = ACK sync/PID, ISR = NAK sync/PID, 16 bits each, 0x80 | PID << 8.
- SM0 constant: Y = field << 16.

## Timing

Response bound, USB 2.0 7.1.18.1 (TRSPIPD1): from the SE0 to J transition that ends the host EOP,
the response's J to K start is within 2 to 6.5 bit times, 80 to 260 cycles at 60 MHz and 1.5 Mbit/s.
(7.1.19.1: the host's own timeout is more than 16 and fewer than 18 bit times.) Measured by the host
model's per-cycle sampling: 116 to 119 cycles (ACK, DATA and STALL) and about 136 to 139 (NAK; the NAK path is the only one that raises an IRQ first). The
ACK path drops one word first. `test_response_time_all_replies` asserts the window on every reply. The delay is
`wait 1 irq 2 [31]` (32 ticks of 5 cycles) plus the path to the first K.

## Pins

- D+ uio[4] (pin 4), D- uio[5] (pin 5): driven by SM2 with TX_DIFF; read by SM0/SM1 on pin 4.
- Pin 8 (uo_out[0]) ARMED, pin 9 (uo_out[1]) TAG: free program outputs, read back through the input
  synchroniser; they are set at least 3 cycles before the IRQ that wakes the reader.
- Pin 13 (uo_out[5]): constant 0.
- Virtual pin 24 (SE0) used by waits.

## Bus reset

The chip cannot see a bus reset (SE0 for at least 10 ms, 7.1.7.5). The firmware polls PAD_IN
(`poll_bus`): two SE0 reads in a row followed by J complete a reset: address back to 0, state cleared,
TX FIFO flushed. The tests SHORTEN the reset to a few hundred bit times in simulation.

## IMEM

| page | words | contents |
|------|-------|----------|
| 0 | 32 of 32 | usb_rx (SM0 and SM1) |
| 1 | 30 of 32 | usb_tx (SM2) |

Instruction cost: the data path compares the CRC every 8 bits (320 cycles) in a few instructions, so
the loop has plenty of slack; reply start 117 to 160 cycles after the host's SE0 to J.

## Limits (documented, not fixed)

- No EP1, no keyboard (cut 1).
- A SETUP or OUT token whose data packet never comes leaves ARMED set. The next token is then read as
  data (junk words go to the RX FIFO) and that retry gets no reply; the data packet's SE0 clears
  ARMED, so the second retry works (`test_setup_token_without_data_then_retry`). SM1 also stops if its
  RX FIFO is full, so the firmware has to drain it (it does at every `service`). Not fixable in page 0
  (full).
- A valid 8-byte SETUP packet whose last two bytes happen to equal the CRC16 of its first six (for
  example wLength 0xE439 for some other fields) leaves the CRC residue at the good value after byte
  8 (6 data bytes and two that look like their CRC16); SM1 stops there and ACKs a 6-byte packet, and the firmware finds no valid 8-byte SETUP, so the
  transfer hangs until the host times out. About 1 in 65,536 for data-dependent packets.
- No payload length from the chip; a bad packet may leave junk in the RX FIFO.
- The firmware timing window of "Stale staged packet" above.
- SOF and PING are ignored; PID check bits are not verified.
- Runts and a SETUP token with no data cost one IN: the device stays armed or its RX FIFO holds junk
  until the next packet, and the first retry after it can go unanswered (see above).

## RX words across firmware passes

SM1 pushes a word every 4 bytes while a packet is still on the wire, so one packet's words can be
split over two `service()` passes (found on the RTL: a SETUP arrived as 2 words in one pass and 2 in
the next, and was lost). `read_packets` keeps the words between passes:
- It reads SM1's PC before popping. While SM1 is inside a packet (PC not at the program start) the
  words are only collected, for as many passes as it takes, until the packet ends or `RX_AGE_US`
  (2 ms) goes by with no new word. Then SM1 is stuck (a full RX FIFO, a token read as data): what is
  complete is parsed and the rest is dropped.
- When SM1 is idle every packet that exists has been pushed. An incomplete tail is kept if words
  arrived in this pass (SM1 may have started a packet after the PC read) and dropped if the FIFO
  was empty: a complete packet would have been pushed by now.
- A bus reset clears the buffer.
- `split_rx_words` tries every start first, so every complete packet is found, junk before it or not.
  Only the span after the last complete packet is a carry candidate: a word that looks like a packet
  start (its second byte is a DATA PID) with fewer than 4 words after it and no match yet. A span that
  contains a complete packet is never carried.
- It tries the longest payload first. A synthetic stream whose payload starts 00 00 would otherwise
  be read as a zero-length packet (real SM1 output cannot produce that stream, see the next limit).
Tests: `test_split_rx_words_*`, `test_junk_then_good_packet_in_every_pass_plan` (every way to cut
junk plus a good packet into passes), `test_setup_split_across_passes` (1, 2, 3 words a pass),
`test_out_data_split_across_passes`, `test_zero_length_packet_split_across_passes`,
`test_carried_tail_survives_many_passes_while_sm1_is_busy`,
`test_idle_sm1_drained_fifo_drops_incomplete_tail`, `test_idle_sm1_keeps_tail_when_words_arrive_in_the_pass`,
`test_busy_sm1_stuck_releases_after_age_limit`, `test_junk_then_set_report_out_still_sets_leds`,
`test_bus_reset_drops_carried_words`.

## Hardware limit: a payload that begins 00 00

SM1 compares the CRC16 register with the residue after every byte. The CRC16 of empty data is 0x0000,
so a data packet whose payload begins 00 00 reaches the good residue after those two bytes: SM1 stops,
pushes 2 words that look exactly like a zero-length packet, and the device ACKs it. Payloads [0]*8,
[0,0] and [0,0,0,0] each do this (captured from real SM1 streams). It is the same mechanism as the
0xE439 case above, much more likely (about 1 in 65,536 for random data, but certain for these
payloads). Which requests can hit it:
- OUT data stages: none of the supported ones (SET_REPORT carries 1 byte).
- SETUP data: none. A SETUP packet starts bmRequestType, bRequest. bmRequestType 0x00 is a standard
  host-to-device request, and bRequest 0 is GET_STATUS, which is always device-to-host, with
  bmRequestType 10000000B, 10000001B or 10000010B (USB 2.0 9.4, Table 9-3 and Table 9-4). Class and
  vendor requests have bmRequestType bits 6:5 not 00, so their first byte is not 0x00.
The firmware reads the 2-word packet as a zero-length OUT status stage.

## Reply delay margin

The reply starts 116 to 139 cycles after the host EOP, with 80 to 260 allowed. A plant that delays
the reply by 110 cycles still passes: the ACK then starts at about 230 cycles, which is legal (under
6.5 bit times). The tests do not claim to catch a delay that stays inside the window.
