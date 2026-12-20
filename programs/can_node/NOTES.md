# can_node: a CAN 2.0A bus node (Tier 2)

A node for a classical CAN bus: base frame format, 11-bit identifiers, data and remote frames,
DLC 0 to 8, at 500 kbit/s or 125 kbit/s from the 60 MHz clock. It is programs and host code only:
no chip change. It uses three state machines and 64 of the 64 IMEM words (no word is spare). The host side is
`sw/host/can.py`. The tests are `sw/host/test/test_can_node.py`, with an independent second node in
`sw/host/test/can_model.py`.

Specification: Bosch, CAN Specification 2.0 (September 1991), part A. Sections used: 2 (arbitration),
3.1.1 (data frame; the identifier's 7 most significant bits must not all be recessive, so 0x7F0 to
0x7FF are forbidden and `can.py` rejects them), 3.1.2 (remote frame), 3.1.5 (interframe spacing:
intermission of 3 bits), 4 (message validation), 5 (coding, bit stuffing), 6.1 (error detection),
6.2 (error signalling), 7 (fault confinement), 8 (bit timing requirements) and 9 (oscillator
tolerance). Section numbers are as the independent checker gave them; I have not re-checked them
against the document. The bus-integration rule (11 recessive bits) is from ISO 11898-1 and its
clause numbers are unverified. The tests check the behaviour against my reading of the spec
(`can_model.py`).

It is AI-written code. Its checks are independent of the code under test: can_model.py is a second
node written from the spec, with its own CRC, stuffing and arbitration. It shares no code with
can.py, with `lcu_can_tx`/`lcu_can_rx` or with the cocotb lane's node.

## Files

| File | Where | Words |
| --- | --- | --- |
| `can_tx.pio` | SM0, page 0, origin 0 | 26 |
| `can_ack.pio` | SM2, page 0, origin 26 | 6 |
| `can_rx.pio` | SM1, page 1, origin 0 | 32 |

Total 64 words of 64 (page 0: 32 of 32, page 1: 32 of 32). `lcu_can_tx` and `lcu_can_rx` are
unchanged and still pass their own tests; this node does not use them.

## Pins

| Signal | Pin | Pad | Notes |
| --- | --- | --- | --- |
| TX (`out`, `mov pins`) | 11 | uo_out[3] | As block 5. SM0 and SM2 drive it. |
| RX (`wait gpio`, LCU `rx_pin`, SM0's `jmp pin`) | 20 | ui_in[4] | As block 5. SM0's JMP_PIN is this pin, the bus. |
| TXING | 9 | uo_out[1] | Internal flag: SM0 sets it while it is sending, SM1 reads it with JMP_PIN. It is a pad: do not connect anything to it, or read it as a "transmitting" LED. |
| ERR, IDLE (read only) | 26, 27 | virtual LCU pins | SM1 reads them: `in pins` from IN_BASE 26 and `wait 1 gpio 27`. |

There is no adjacent TX and RX pair on the chip (pin 15 is MISO), so I kept the block 5 pins. SM0
reads its own TX level back with `in pins, 1` from IN_BASE 11 (the output pins 8 to 15 read back what
they drive), and reads the bus with `jmp pin`, JMP_PIN 20. `sw/host/can.py` sets SM0 up this way
(`in_base=PIN_TX`, `jmp_pin=PIN_RX`). With the two swapped, arbitration still resolves, because the
compare is symmetric, but the idle check before SOF reads pin 11 instead of the bus, and the
"sent dominant, read recessive" bit-error branch becomes the arbitration branch.

### Before the program starts: pin 11 is dominant (the board hazard)

Pin 11 (uo_out[3]) is always driven. From reset it is 0, which a CAN transceiver's TXD reads as
dominant, until SM0's first `mov pins, ~null` (about 1 microsecond after SM0 is enabled). So a
transceiver on pin 11 holds the bus dominant from power-up until the host has loaded and enabled
this node, and indefinitely if the host never does. A real bus would see a node that is stuck
dominant: all other nodes stop, no frame can be sent. Rule for the board: keep the transceiver in
standby (its STB or S pin) until `CanNode.start()` returns and pin 11 reads recessive, or put an
inverting stage on TXD. PAD_INV cannot help: it is 0 at reset, so it is applied only after the host
has written it.

## Design

### What each SM does

- **SM1 (can_rx) is the bus monitor.** It sees every frame, other nodes' and our own. It integrates
  onto the bus (the LCU's IDLE flag after 12 quiet bit times), then loops: wait for SOF, unstuff and
  CRC the frame with the LCU, hand the destuffed bits to the host, and for a frame whose CRC is good
  and that is not our own, ask SM2 for an ACK.
- **SM0 (can_tx) is the transmitter.** It waits for a frame from the host (IRQ 4) and for the bus
  to be idle (IRQ 6, from SM1), waits out the intermission, then sends the frame bit by bit, reading
  the bus back at every bit.
- **SM2 (can_ack) is the ACK driver.** On IRQ 5 it pulls pin 11 dominant for exactly one bit in the
  ACK slot.

### Internal signals

| Signal | From | To | Meaning |
| --- | --- | --- | --- |
| IRQ 4 (go) | host, `REG_IRQ_FORCE` | SM0 | the TX FIFO holds a frame |
| IRQ 5 (ack) | SM1 | SM2 | the frame's CRC checked and it is not ours: acknowledge it |
| IRQ 6 (token) | SM1 | SM0 | the bus is idle (after integration, and after each good frame at EOF bit 7). SM1 clears it at the next SOF. |
| pin 9 (TXING) | SM0 | SM1 (JMP_PIN) | SM0 is sending: no ACK from us for this frame |

### Transmit, bit by bit (can_tx)

The host (can.py) does the work that is slow on the chip: it computes the CRC-15, and the number of
slots the frame occupies after stuffing. The chip sends the unstuffed bits; the LCU (TX stuffing,
`stuff_n=5 stuff_same=1`) inserts stuff bits. A bit slot is 120 ticks (`[31]` delays and loop counts
in the program are in ticks). Per slot:

1. tick 0: `out pins, 1` sends the next bit (or a stuff bit, when the LCU has one due: a coded OUT
   then does not shift the OSR).
2. tick 90 (75 percent of the bit): `in pins, 1` reads back what SM0 is sending (pin 11, IN_BASE 11)
   into the ISR and then Y, and `jmp pin` reads the bus (JMP_PIN 20). The two are compared.
3. If they differ, SM0 releases the bus (`mov pins, ~null`), reports and stops. Otherwise the next
   slot.

A mismatch ends the frame for the transmitter, whatever the field: arbitration is resolved by the
same comparison. The host decides what a mismatch is (`CanNode._report`):

- sent recessive, read dominant, in slots 1 to the end of RTR (stuff bits included), SOF excluded:
  **arbitration lost** (spec: section 2 arbitration). The node released the bus at that slot, so it drove
  nothing dominant afterwards. It keeps receiving: SM1 saw the whole frame and delivers it (the
  winner's frame), and acknowledges it if its CRC is good.
  A dominant bit seen on a recessive stuff bit inside the arbitration field is also LOST (the
  literal reading of 6.1: the bit-error exception covers the stuffed arbitration field). Contenders
  share the prefix and so the stuff bits, so it can come only from a disturbance.
- any other mismatch (including sent dominant read recessive anywhere, and any mismatch after the
  RTR bit): **bit error** (spec: Error detection, Bit error). Not an error in the ACK slot: SM0
  does not compare the tail.

The report word is the number of slots still to send (0xFFFFFFFF if the frame went out whole);
SM0 pushes it to its RX FIFO.

**Start rule.** A node starts a frame only when the bus is idle: 3.1.5 allows a SOF after the
intermission, that is 10 recessive bits after the ACK delimiter (EOF 7 and intermission 3), and
ISO 11898-1 adds the 11-bit bus integration after reset or an error. SM1 raises the token (IRQ 6)
at the sample of EOF bit 7. SM0 consumes it, then runs a 30 pass wait of 14 ticks (420 ticks: the
rest of EOF 7 and the 3 intermission bits), and sends the SOF at the end. **On every pass the wait
reads the bus (JMP_PIN is pin 20, the bus) and a dominant level cancels the start:** SM0 goes back
to waiting for a token (the frame stays in the OSR and the FIFO), and SM1 receives the frame that
started. So the bus has been recessive through the whole wait up to the SOF, whether the host's go
came before EOF 7 or long after the last frame (the token stays set until the next SOF, so a late
go still waits the 420 ticks). Measured (`test_frame_spacing_is_eof_plus_intermission`): the SOF is 10.13 bit times after the end of the ACK delimiter, 16 cycles later than the nominal 10, from the token latency and the wait loop. A start by another node up to about 19 ticks (0.16 bit) at 500 kbit/s, about 16 ticks at
125 kbit/s, before the SOF is not seen (one 14 tick pass plus the input synchroniser, as the checker
measured): the two SOFs are that far apart at most, and the compare can then fall up to about 91
percent into the model's bit, still inside it, and arbitration
goes on as for a same-edge start (the compare at 75 percent). To have JMP_PIN on the bus, SM0
reads its TX level back with `in pins, 1` (IN_BASE 11) and the bus with `jmp pin`: the compare in
the bit loop is the same code with the roles swapped. The wait costs the 2 words that were free on
page 0: the program is now 26 words and the ACK program starts at word 26.

**Two nodes starting together.** Both see the same SOF edge; the model in the test starts at the
chip's SOF (`start="sof"`). The bits are compared in lockstep; the loser (recessive against dominant)
releases the bus. In the tests the loser's frame then goes out after the winner's.

### ACK

SM0 does not drive or check the ACK slot. It sends the CRC delimiter (the last frame bit it sends)
and returns to the idle state; the recessive ACK slot is then simply not driven. SM1 reads the
tail (CRC delimiter, ACK slot, ACK delimiter, EOF 1 to 7) and the host checks the ACK slot in the
own-frame stream: dominant is acknowledged, recessive is an **ACK error**
(`SendResult.ACK_ERROR`). A frame of our own that the host expected whole but whose bits (SOF to
CRC delimiter) differ from what was sent is a bit error.

A receiver's ACK: after the CRC delimiter SM1 checks TXING. If TXING is 0 (not our frame) and the
CRC is good, SM1 raises IRQ 5. SM2 waits about 60 ticks, then drives pin 11 dominant for 120
ticks (exactly one bit, centred in the ACK slot's start), then releases. The test
`test_ack_slot_is_exactly_one_bit` measures the dominant pulse: it starts within 12 cycles of the
slot's start and lasts 120 +/- 6 cycles. A frame with a bad CRC, a stuff error or a form error in
the CRC delimiter is not acknowledged (spec: the ACK is sent only for a frame that was received
correctly).

### Receive (can_rx)

After integration SM1 waits for pin 20 to go low (SOF) and then runs the LCU in RX mode with
unstuffing and the CRC: `in lcu, 24` takes SOF, the identifier, RTR, IDE, r0, DLC and 5 more bits
(the first data bits; 24 is the first group the loop can take), then the byte loop reads the data
and the 15 CRC bits. With RX_RESYNC every edge restarts the LCU's phase, so it resynchronises on
every edge (see Timing). `mov x, crc` reads the CRC residue (0 for a good frame). The tail is read
with unstuffing and the CRC off, because a stuff bit after the CRC is dropped silently by the LCU
and the delimiter and EOF ones would then give a stuff error.

A remote frame (RTR=1) has no data bytes whatever its DLC; SM1 reads 0 data bytes then.

### FIFO formats

**TX FIFO (SM0).** The words are the frame as a bit stream, LSB first from bit 0 of word 0: 8 bits
of (slots - 1), where slots is the length of the stuffed frame from SOF to the end of the CRC
delimiter, then the unstuffed frame bits: SOF (0), identifier (11, MSB first), RTR, IDE (0), r0 (0),
DLC (4), data (8 per byte, MSB first), the CRC (15), the CRC delimiter (1). That is 8 + 35 + 8n
bits: at most 4 words (n = 8: 107 bits). The host loads the words, then forces IRQ 4 with
`REG_IRQ_FORCE`. `CanNode.send` flushes the TX FIFO first (after a mismatch the unused words are
still in it).

**SM0 RX FIFO (report).** One word per frame: slots left, or 0xFFFFFFFF.

**SM1 RX FIFO (joined, 8 words).** One stream per frame, own frames included:

- the destuffed bits from SOF to the end of the CRC (Bf = 19 + 8n + 15 bits, n = DLC, or 0 for a
  remote frame), packed MSB first, 32 per word; the last word is partial, right-aligned
  (`Bf mod 32` bits, or none if Bf is a multiple of 32: then an empty word follows, so the word
  count is the same formula);
- one status word. Bit 0 is ERR, the LCU's error flag (pin 26), which a stuff error sets. For a
  frame whose CRC residue is 0, bits 10:1 hold the 10 tail bits (CRC delimiter, ACK slot, ACK
  delimiter, EOF 1 to 7). For a frame whose CRC residue is not 0, the word is ERR alone: bits 10:1
  are 0, so a bad CRC with no stuff error gives a status word of 0. The host finds the CRC error
  from its own CRC-15 check over the delivered bits (`can.py` sets `ST_CRC`).

The word count is `Bf // 32 + 2` and the first word tells Bf (bits 31:13 hold the header), so the
host can find the end of each stream. A frame is 3 to 5 words (DLC 0: 3; DLC 8: 5; DLC 15 would be 6). Bad frames are
cut where the error was found: SM1 then goes back to integration (12 quiet bit times), so a frame
that follows a bad one within 12 bits is not seen.

`can.py` decodes the stream into a `Frame` (`ident`, `rtr`, `dlc`, `data`, `status`, `ack_seen`,
`bits`) and the status flags: `ST_CRC`, `ST_STUFF`, `ST_FORM` (CRC delimiter, ACK delimiter or EOF
1 to 6 dominant), `ST_EXT`, `ST_DLC`, `ST_OVERRUN`.

## Timing

Every program timing is in ticks, 120 to a bit. At 500 kbit/s the SM clock divider is 1; at
125 kbit/s it is 4 and the LCU PERIOD is 4 x 1920 = 7680 (raw; 12.4 bits limit: 4095.9 cycles, so
7680/16 = 480 cycles per bit fits). The programs are the same at both rates.

- **Sample point.** The LCU receiver samples at 50 percent of the bit (PERIOD/2 after the last
  edge): the LCU has no other point. The transmitter compares at 75 percent (tick 90), which gives
  the bus loop (the transceiver, the pad, the 2-flop input synchroniser) 90 cycles at 500 kbit/s. The
  spec recommends a programmable point, typically 75 to 87.5 percent; 50 percent is allowed by the
  spec's bit timing (the sample point is between PHASE_SEG1 and PHASE_SEG2) but leaves less margin
  to a late edge on a long bus. Not programmable.
- **Hard synchronisation** on SOF: the LCU's phase restarts on the first falling edge.
- **Resynchronisation.** With RX_RESYNC the phase restarts on every edge (recessive to dominant and
  dominant to recessive). That is a resync with an unlimited SJW, not the spec's SJW of 1 to 4 time
  quanta. Spec nodes would limit it and move the sample point by at most SJW; this node follows any
  edge, so it is more tolerant to a slow or fast transmitter, and less to a noise edge in the middle
  of a bit (which a spec node would correct by at most SJW, and this one follows). The transmit side
  does not resync: it counts exact bit slots from its own SM clock.
- **Oscillator tolerance (spec section 9: 1.58 percent needed).** Receive: because the LCU restarts
  its phase on every edge, the error that builds up is the drift over the longest edge-free run,
  6 bit times at most (five equal bits and a stuff bit), against the 50 percent sample margin: about
  +/- 8 percent in theory (half a bit over 6). Measured: my sweep (8 data bytes with long runs, from
  `can_model.py` with its bit time scaled, steps of 2 to 3 percent) received correctly from a node
  7 percent fast to 10 percent slow. The independent checker measured 9 percent fast to 10 percent
  slow, which I take as the better figure. Acknowledgement is stricter: the checker found the model
  accepting the chip's ACK only up to 3 percent slow at an 87.5 percent sample point and 5 percent at
  75 percent, because the chip's ACK pulse is placed from its own sample of the CRC delimiter (60
  ticks later, 120 long). A transmitting node whose clock is slow by more than that sees an ACK error
  from a conforming chip. Transmit: the bit slots are exact counts of the chip's clock, so the error
  is the chip's oscillator. The model node is limited too (SJW of 10 percent of a bit): at 3 percent
  it loses a chip frame of eight zero bytes; that is the model, not the chip. The sim has no jitter.
- **Bus loop delay.** The chip's own loop (pad to the synchroniser to `in pins`) is 3 to 4 cycles,
  small against the 90 of the 75 percent point. `test_compare_point_is_75_percent` delays the model's
  view and its drive by 30 and 36 cycles each way: the loss is still found at tick 90 and a compare at
  tick 64 would miss it.
- **Bus length (an estimate, from the checker's measurements and the stated assumptions).** The
  receive side binds, not the compare. The chip receives and ACKs the winner after a same-edge
  loss only while 2d < 0.5 bit, d being the one-way delay: up to d = 28 to 29 cycles (480 ns) at
  500 kbit/s (it fails at 32), and up to d = 114 to 115 cycles (1.9 us) at 125 kbit/s (fails at
  134). The cause is the 50 percent sample with resync on every edge: a contender's bits arrive
  2d late and shorten the recessive bits the LCU sees until a bit is gone before its sample. With a
  250 ns transceiver loop and 5 ns/m this is about 45 m at 500 kbit/s and about 330 m at 125 kbit/s.
  The compare at tick 90 is good to about 44 cycles each way (about 60 m at 500 kbit/s): it is not
  the binding limit (`test_compare_point_is_75_percent`, d = 30, 36, 44, pins the true loss at slot
  12, where a compare near tick 64 gives a false loss at slot 3).

## Limits (what this node does not do)

- **No error flag.** The node does not send error frames (6 dominant bits) or overload frames.
  On a real bus this means: after a corrupted frame the other nodes' error flags are on the bus and
  this node only detects them as a stuff error (SM1 reports it and re-integrates after 12 quiet
  bits); a receive error here is not announced to the transmitter. When this node is the
  transmitter and loses a bit it releases the bus (its dominant bits are gone for the rest) and does
  not send an error flag, so the other nodes would see the frame cut short and flag it themselves.
  Also this node's error counters (TEC, REC) are not kept in the chip; `can.py` may count what it
  sees, but it does not go error passive or bus off. A node that never signals errors is not a
  conforming CAN node: it is an arbitrating, acknowledging node for a bench bus.
- **No retransmission by itself.** After a lost arbitration or an error the host sends the frame
  again (it sees the result).
- **Extended frames (IDE = 1) are not supported:** the frame is misparsed (the header is 19 bits),
  it ends with a bad CRC, it is not acknowledged and SM1 re-integrates (`ST_EXT` is set in the
  status of the stream). A node on a bus that carries extended frames would hold them in the
  errored state.
- **DLC 9 to 15.** Part A forbids these values (the data length code is 0 to 8). The builder
  rejects them for sending. As a receiver, SM1 reads DLC data bytes (up to 15) and does not clamp to
  8, so a frame with such a DLC is read at the wrong length, ends in a bad CRC, gets no ACK, and
  `can.py` sets `ST_DLC` on it.
- **Join-as-transmitter on a SOF in the third intermission bit** (spec: Interframe space, a
  dominant bit there is a SOF) is not done: SM0 starts at the end of that bit. A node that starts
  there on the same edge still arbitrates (tested).
- **Not compared in the tail:** SM0 does not read the bus in the ACK slot, ACK delimiter or EOF. The
  host judges the ACK slot from the own-frame stream.
- **Overrun:** if the host does not drain SM1's FIFO (8 words), SM1 stalls and frames are lost.
  `ST_OVERRUN` (from FDEBUG RXSTALL) lands on the first frame of the batch the host polls next, not
  at the gap where frames were lost. The frames lost while the FIFO was full are not delivered, and
  their senders see an ACK error for them.
- **One frame in flight** for the transmit side. SM0's TX FIFO is 4 words (8 joined is not used,
  since the RX FIFO is SM0's report path).
- **Pin 11 hazard** (above). `CanNode.stop()` disables the SMs and then forces `mov pins, ~null`
  on SM0, so that a stop during an ACK pulse does not leave pin 11 dominant. Calling `active(0)` on
  the SMs alone does.

## Host-link latency budget

Words are 32 bits. Bit time: 2 us at 500 kbit/s, 8 us at 125 kbit/s.

**To send.** The host writes at most 4 TX words and forces IRQ 4, any time while SM0 is waiting
at `wait 1 irq 4` (after the last frame's report and a flush). The chip starts the frame when the bus is
idle. No deadline applies once the frame has started: the whole frame is in the FIFO. The host
needs to flush and write 2 to 4 words (about 20 us of SPI at 15 MHz for 4 words plus the command
bytes: an estimate, not measured on a board).

**To read the result.** SM0's report is one word at the end of the frame (about 130 slots
at most: 260 us at 500 kbit/s, 1.04 ms at 125 kbit/s). It stays in the FIFO until read. The own
frame's stream arrives at EOF 7 too. The host must read both before the next `send`, since `send`
flushes the TX FIFO and the report is looked up at the same time as the stream.

**To receive.** One frame produces 3 to 6 words, the last at about EOF 7. The 8-word FIFO holds
at least one whole maximum frame. If frames come back to back, the host must have taken the words
of the frame before the next frame's words fill the FIFO: for DLC 0 frames (3 words each, about 60
47 bits apart: 44 bits and the 3 bit intermission, 94 us at 500 kbit/s, 376 us at 125 kbit/s) the
host must drain at least once every 2 frames (188 us at 500 kbit/s, 752 us at 125 kbit/s): the
8-word FIFO is full in the third frame. When it is, SM1 stalls (FDEBUG RXSTALL, bit 1) and
frames are lost; `can.py` reads and clears the bit and sets `ST_OVERRUN`. For longer frames it has longer. In SPI terms the cost is a
status read plus up to 6 word reads per frame: well within budget at both rates on a 15 MHz link, if
the RP2350 polls at least every frame time. Words stay valid until read, so a late read costs only
overrun risk, never corruption.

**ACK.** The node's ACK needs no host action: SM1 and SM2 do it. The time from the CRC delimiter
sample to the dominant ACK is about 60 ticks, which no host step touches.

**Deadlines in one line.** Per frame, the host must (1) not call `send` while the previous result is
unread, (2) drain SM1's FIFO within about 2 minimum frames (188 us at 500 kbit/s, 752 us at 125 kbit/s)
under a continuous burst, otherwise within the idle time to the next frame.

## Verified (sim) and not verified

Tested in pgsim against `can_model.py` (a wired AND bus, loop 2 cycles): both rates; the chip
transmitting 6 frame shapes (DLC 0 to 8, remote frame), decoded and ACKed by the model, with the TX
waveform bit-for-bit equal to the model's reference stuffed frame and every edge within 3 cycles of
the bit grid; the chip receiving and acknowledging the same shapes with the ACK pulse exactly one
bit; arbitration won and lost against a same-SOF start with the loser's frame sent afterwards;
no ACK of a bad-CRC frame, ACK error, stuff error, form error at the CRC delimiter, bit error
injected into a data bit; back-to-back frames both ways; models with a clock 4 percent fast or slow.
Not verified: real transceivers and bus length; the oscillator tolerance beyond the sim;
timing on silicon; and the behaviour against a conforming third-party node.
