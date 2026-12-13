# usb_dev: a USB 1.1 low-speed device (vendor class, EP0 only)

A host enumerates it in simulation: SETUP, OUT and IN on endpoint 0, address assignment, standard
requests, a STALL for anything else. Host stack: `sw/host/usbdev.py`. Tests: `sw/host/test/test_usbdev.py`
against `sw/host/test/usb_host_model.py` (an independent host written from USB 2.0 chapters 7 to 9;
it shares no code with the stack). All code here is AI-written; the host model is the independent check.

Descriptors use VID 0x1209, PID 0x0001, the pid.codes test pair: TEST ONLY, not a product ID.

## Cuts (bottom-up, with the reason)

1. EP1 and the HID keyboard ("polyglot" typing) are CUT. The device is vendor class (bDeviceClass 0,
   interface class 0xFF, no endpoints besides EP0). Reason: both pages are full. The token matcher
   (SM0/SM1, 32 words) already holds the page; the token compare uses the whole persistent Y of SM0
   for the endpoint-0 field, and a second endpoint needs a second 16-bit field plus an endpoint
   dispatch that does not fit the 32 words of page 0 nor the registers (X, Y, OSR, ISR are all in
   use per SM). The descriptors say so. The HID requests (SET_IDLE, SET_PROTOCOL, SET_REPORT with its
   LED byte) are still accepted on EP0, so a host-side class driver can be tried, but there is no
   interrupt endpoint.
2. CRC5 is checked, by exact match: SM0 compares the received ADDR+ENDP+CRC5 field (16 bits) with a
   precomputed one. No cut, but a token with a bad CRC5 is simply ignored (no reply), as the spec
   requires.
3. The PID check bits (the complement nibble) are not verified. A token or data PID whose check
   nibble is wrong but whose low two bits look right is accepted. Documented deviation.
4. SOF and PING are ignored (they carry other PID low bits and never match). Lost host ACK after
   a DATA reply is not detected: the staged packet is not retransmitted, and the firmware advances.
5. The received payload length is not reported; the firmware infers it from the word count and
   the CRC (`parse_rx_words`).

## Architecture

Three SMs, 60 MHz, LCU on all three. Two 32-word pages.

| SM | role | page | program | clkdiv | words |
|----|------|------|---------|--------|-------|
| 0 | token matcher | 0 | usb_rx | 1 | 32 |
| 1 | data receiver | 0 | usb_rx (same program) | 1 | 32 (shared) |
| 2 | transmitter | 1 | usb_tx | 5 | 23 |

Page 1 has 9 words spare. Same program on SM0 and SM1: only the host-loaded constants and the pin
config differ.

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
Config: OUT_BASE 4 (TX_DIFF drives D-), SET_BASE 4 count 2, JMP_PIN 9 (TAG), STATUS_N 4, OUT shift
right, autopull 32. Y = {NAK16 high, ACK16 low}. At `wait 1 irq 2` it waits a fixed delay, then:
- TAG set: send ACK (Y low half, 16 bits).
- else if the TX FIFO holds 4 words (`mov x, status` gives 0): pull the header (OUT executions - 1),
  send that many bits (stuff bits included) from the staged body, whatever the packet is.
- else: send NAK.
Then EOP: SE0 for 16 ticks (two bit times), J for 8 ticks, wrap and release. TAG is cleared by SM1's
ignore path at the end of the next non-matching packet.

### Flags and IRQs
IRQ 2 = "reply now" (raised by SM0 for IN, by SM1 for good data). Pin 8 = ARMED, pin 9 = TAG.
Pin 13 is a constant 0 used as SM0's JMP_PIN.

## FIFO formats

- SM1 RX FIFO: sync byte 0x80 in byte 0, PID in byte 1, payload bytes, then CRC16 low and high,
  packed little-endian, 4 bytes per word; the last (partial) word is pushed on success. The host
  parser tries each payload length 0 to 8 and accepts the one whose CRC16 matches.
- SM2 TX FIFO (staged packet): exactly 4 words. Word 0 = number of coded OUT executions - 1
  (stuff bits counted). Words 1 to 3 = the 12 body bytes: sync 0x80, PID, payload, CRC16 low, high,
  zero padded. The firmware flushes the FIFO (FJOIN toggle) before staging, so a stale partial
  packet cannot be sent. If fewer than 4 words are staged the device NAKs. STALL is staged as a
  handshake (sync and PID, padded).
- SM2 constants: Y = (NAK sync/PID << 16) | ACK sync/PID, where the 16-bit halves are
  0x80 | PID << 8 (ACK 0xD280, NAK 0x5A80).
- SM0 constant: Y = field << 16.

## Timing

Response bound, USB 2.0 7.1.18.1 (TRSPIPD1): from the SE0 to J transition that ends the host EOP,
the response's J to K start is within 2 to 6.5 bit times, 80 to 260 cycles at 60 MHz and 1.5 Mbit/s.
(7.1.19.1: the host's own timeout is more than 16 and fewer than 18 bit times.) Measured by the host
model's per-cycle sampling: 141 to 150 cycles on the enumeration run (test_response_time_all_replies
asserts the window on every reply). The delay comes from the loop in usb_tx (`set x, 8; jmp x--, dl [3]`
at clkdiv 5) and was tuned by measurement.

The firmware (`UsbDevice.service`) has no real time limit for staging except the host's NAK retry:
the device NAKs until a packet is staged.

## Pins

- D+ uio[4] (pin 4), D- uio[5] (pin 5): driven by SM2 with TX_DIFF; read by SM0/SM1 on pin 4.
- Pin 8 (uo_out[0]) ARMED, pin 9 (uo_out[1]) TAG: free program outputs, read back through the input
  synchroniser; they are set at least 3 cycles before the IRQ that wakes the reader.
- Pin 13 (uo_out[5]): constant 0.
- Virtual pins 24 (SE0) used by waits.

## Bus reset

The chip cannot see a bus reset (SE0 for at least 10 ms, 7.1.7.5). The firmware polls PAD_IN
(`poll_bus`): two SE0 reads in a row followed by J complete a reset: address back to 0, state cleared,
TX FIFO flushed. The tests SHORTEN the reset to a few hundred bit times in simulation.

## IMEM

| page | words | contents |
|------|-------|----------|
| 0 | 32 of 32 | usb_rx (SM0 and SM1) |
| 1 | 23 of 32 | usb_tx (SM2) |

Instruction count (cycles) per path, from the programs: token match to ARMED about 60 cycles after
SE0 minus decode; data path 8 cycles per byte compare in the loop (the bit time is 40 cycles, so there
is slack); reply start 141 to 150 cycles after the host's SE0 to J.

## Limits hit

- Both pages full or nearly full: see cut 1.
- No payload length from the chip (cut 5); a bad packet may leave junk in the RX FIFO.
- A lost host ACK is not detected (cut 4).
