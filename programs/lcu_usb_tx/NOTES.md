# lcu_usb_tx and lcu_usb_rx: USB low-speed DATA packets (own programs)

A transmitter and a receiver pair on the LCU for USB low-speed signalling: 1.5 Mbit/s at a 60 MHz
clock (40 cycles per bit), NRZI, bit stuffing after six 1s, CRC-16/USB, and an end-of-packet with
SE0 for two bit times. The TX sends a DATA packet (sync, PID, payload, CRC-16, EOP). The RX reads
a packet of a count the host gives it, checks the CRC against the residue, and reports the
end-of-packet pins. Contract: [docs/protocols.md](../../docs/protocols.md) §3 and §4, and lcu.md.

## Files

- `lcu_usb_tx.pio`, `lcu_usb_rx.pio`: the programs, written for this project.
- `lcu_usb_tx.json`, `lcu_usb_rx.json`: the pgasm output (checked by `dune test`).
- `lcu_usb_tx.config.json`, `lcu_usb_rx.config.json`: the register values for pgsim.
- `lcu_usb_tx.trace`: the bus (D+ and D-) transitions of a one-byte DATA0 packet, and the RX words
  (checked by `dune test` in `sw/pgsim/test`).
- `host.py` (TX), `programs/lcu_usb_rx/host.py` (RX): MicroPython host scripts on
  `sw/host/polyglot.py`. `frame_words()`, `count_word()` and `parse_packet()` are the FIFO formats
  below. `sw/host/test/test_lcu_host_programs.py` runs both scripts on `pgsim chip-serve --lcu`.
- No `.pioasm.json`: pioasm 2.3.1 cannot assemble the LCU encodings (see lcu_manch_tx/NOTES.md).

## Pins

| Signal | Pin | Pad | Use |
| --- | --- | --- | --- |
| D+ | 4 | `uio[4]` | TX `OUT` base (TX_DIFF writes D- with NOT D+); RX_PIN for the RX; `wait 1 pin 4` |
| D- | 5 | `uio[5]` | TX_DIFF partner: the TX writes it; the RX reads it as the SE0 partner (RX_PIN + 1) |
| SE0 | 24 | virtual | the RX's end-of-packet: `wait 1 pin 24` (LCU SE0, RX_SE0_EN) |
| STUFF_DUE | 28 | virtual | the TX's `jmp pin` for the stuff bit before the EOP and within the payload |

Why these pads: D+ and D- are a pair on uio[4] and uio[5], which the protocols.md table does not
use (used pins are 0–3, 8–10, 12, 13, 16–19 for the other programs). Both are outputs of the
TX and inputs of the RX on the same pads, with PINDIRS switching the direction. The chip-serve
test drives uio pins through the external pad vector (`ext` on uio).

Clock: 60 MHz, clkdiv 1.0, one bit = 40 cycles (1.5 Mbit/s). The RX PERIOD is 640 (40.0 cycles,
16.4 fixed point), with `rx_resync=1`.

## Algorithm

Packet on the wire: sync `KJKJKJKK` (the byte 0x80, LSB first), the PID, the payload bytes, the
CRC-16 (low byte first, complemented), then the EOP: SE0 for two bit times, then J. Each bit is
one symbol of 40 cycles. The data bits from the sync through the CRC are coded by the LCU:

- NRZI (`nrzi_ones=0`): a 0 toggles the line, a 1 keeps it. The line level is D+ (K = 1, J = 0).
- Bit stuffing (`stuff_n=6`, `stuff_same=0`): after six 1s a 0 is inserted. A stuff bit is due at
  the end of a packet too, and the TX sends it before the EOP (`jmp pin` on STUFF_DUE, pin 28).
- CRC-16/USB (`crc_poly` 0x8005 in pgasm's normal notation, which is 0xA001 reflected; init
  ones; no final XOR in hardware). The TX enables the CRC for the payload and sends `~crc`, the
  complemented register, which is the final XOR. The check value of "123456789" is 0xB4C8.
- The RX runs the CRC over the payload and the two CRC bytes. A good packet leaves the register at
  the residue 0xB001.

Bus. After each EOP the TX drives J for one bit (40 cycles), then releases D+ and D- (`set pindirs,
0`): the pull-up on D- holds the bus at J, as USB 2.0 7.1.7 needs for a low-speed device. The TX
then waits at its header `pull` with the bus released. The header's first bit is a coded 0 after
CLR, which takes the line to J, and the sync starts from J (the TX drives the lines again from
`set pindirs, 3`). The loopback and the chip-serve `--loop` model the pull-up: an undriven D+ reads
0 and an undriven D- reads 1. Without it a released bus would read as SE0. The tests check that
after the EOP the TX's uio_oe[5:4] is 00 and that the bus the RX sees is J.

Start latency (measured): the first K comes 45 cycles after the TX is enabled with the header in
the FIFO (the loopback trace, sync bit 0 at cycle 45). A header that arrives later gives its first K
about 45 cycles after the put. So a packet starts about 1 bit time after its header is in the FIFO,
and the bus is released for as long as the host takes to send the next packet's header.

Packet types (the program's budget is 31 of 32 instructions, so the set below is the whole list):
- DATA0 and DATA1 with 1 to 8 payload bytes: supported, and tested at chip level.
- Zero-length DATA (the control status stage): NOT supported. The host refuses n = 0. The program
  would mishandle it two ways: header 0 (one payload bit counted) sends one stray payload bit, and
  the header the encoding gives for 0 bytes (8 * 0 - 1 = -2) loads x = 2^31 - 1, so the loop never
  finishes. The program has one free instruction (31 of 32); the zero case needs a second one for
  the payload-loop skip.
- Handshakes (ACK, NAK, STALL: PID only, no CRC): NOT supported, for the same budget reason.
- Tokens (CRC-5): not supported (one CRC configuration per pair).
- The host refuses every other header, so the program never hangs on a header the host can send.
 The RX CLRs only after `wait 1 pin 4` (the first K),
because the DPLL samples the idle line between a CLR and the first K and would shift the stream
by one bit. The first sync bit is then decoded as 1, which is discarded with the sync byte.

## FIFO word formats

Bytes are packed 4 to a 32-bit word, the first byte in `[7:0]`, and the TX and RX use autopull and
autopush at 32 bits. A low-speed packet has at most 8 payload bytes, so the whole TX packet is 4
words (the header and 3 words of bytes) and fits the 4-deep FIFO. The host preloads it before the
TX starts (`send_packet`), so the TX never waits for the host during the packet.

TX FIFO (pushed by the host, in order):

1. Header: `[31:1]` = payload bits − 1 (that is 8 × payload bytes − 1), bit 0 = 0 (the idle bit).
   It is pulled with `pull block`, and it also says how many bits the packed words carry, so a
   partial last word needs no other count.
2. The packed bytes: the sync 0x80, the PID (DATA0 = 0xC3, DATA1 = 0x4B), then the payload. The
   bytes follow in that order, 4 per word, so the first word is `0x80 | PID << 8 | b0 << 16 | b1 << 24`
   for a one-byte-or-more payload. The CRC is added by the program, not pushed.

RX FIFO. The count word, pushed by the host before the packet, is the payload bytes + 2 (the CRC
bytes). Then the RX pushes, in order:

1. The packed bytes of the PID, the payload and the 2 CRC bytes: each word is 4 bytes from the
   autopush (first byte in `[7:0]`).
2. One flush word with the k = (payload + 3) mod 4 partial bytes at the top: they sit at bits
   `[31:32-8k]`, the first byte lowest, because the ISR shifts right. When k is 0 this word is
   stale, and the host skips it.
3. The CRC register, one word; the low 16 bits are the residue (0xB001 for a good packet).
4. The end-of-packet pins, one word: bit 24 = SE0 (set at the end of packet), bit 26 = ERR.

So an n-byte payload gives `(n + 3) // 4 + 3` RX words (`rx_word_count`), and the RX FIFO holds 4,
so the host must pop while the packet is received for the longer packets (the 8-byte packet has 5
words).

The host (`parse_packet`) unpacks the bytes, derives `crc_ok` from the CRC register word and
`se0`/`err` from the EOP word. It does not get a single CRC-ok word from the program: the register
word is the check, as the residue is a host constant.

Throughput: the host needs one register access (about 1200 cycles) per word. A TX word is 32 bits
(1280 cycles at 1.5 Mbit/s), so a host that refills one word per access keeps up, but only by a
small margin, and the packet never needs a refill in practice (4 words). The RX pops one word per
access, which is 1280 cycles of data, so the host reads about a quarter as often as with bytes.

## Limits

- DATA packets (PID DATA0 and DATA1) only, with 1 to 8 payload bytes (the low-speed limit, so the
  packet fits the 4-deep FIFO and is preloaded; the pgsim loopback runs longer payloads, streaming
  the words, for the 16-byte checks). A token packet is not supported: CRC-5 needs its own CRC configuration (poly 0x05, width 5), and the pair has one CRC.
- The sync and the PID are not stuffed by the program: the TX's sync and PID loop has no stuff
  check, which is correct for DATA0 and DATA1 (their longest 1-run with the sync's last 1 is 3).
  `check_pid()` in the host rejects a PID with a run of six 1s with the sync.
- The RX reads exactly the count the host gives. It does not find the packet length from the
  wire, so the host must know the length. (An EOP-driven end cannot be read in time: the SE0
  decode, and the bit after it, reach the DPLL before the program can react to SE0 while it waits
  on a byte.)
- The RX CRC word is read before the EOP. The bit sampled after the last data bit (PERIOD/2 into
  the SE0) is still decoded into the CRC and the staging, so the program reads the CRC first.
- The RX waits for the first K (`wait 1 pin 4`) before its CLR. A packet with no sync stalls the RX
  at that wait.
- One packet per count: the RX does a `pull block` for the count before each packet.

## Behaviour outside the limits

- A count that is too large or too small: the RX reads that many bytes, so the EOP word and the
  CRC word come from the wrong place. The host's `parse_packet` then fails on the CRC.
- A corrupted symbol (checked: one payload symbol inverted on the RX side): the CRC register is not
  the residue. ERR is not guaranteed for a single NRZI error.
- A stuffing error on the RX sets ERR (sticky until CLR). The TX never produces one.

## Timing

- The TX's `set lcu` for the CRC (after the sync and PID) and the `mov osr, ~crc` add 1 to 2 cycles
  at each boundary, once per packet. Those symbols are 42 cycles long. The RX resyncs on each
  edge (`rx_resync`), so this does not accumulate.
- The EOP is SE0 for 80 cycles (2 bit times), then J driven for 40 cycles (1 bit time; USB 2.0
  7.1.13.2), then the release (`set pindirs, 0`). The wire check measures the SE0 (start within
  [end-10, end+15], length 70 to 90) and requires uio_oe = 11 through the SE0 and the J bit, and
  uio_oe = 00 a few cycles after it. No preamble: the packet's start is set by the header (see Bus).
- The host's PID check: the PID is a byte 0 to 255, and its high nibble must be the complement of
  its low nibble (`check_pid` refuses others).
- Host order: the RX is armed first (`start`, then `expect`), then the packet is preloaded, then the
  TX starts. The RX waits for the first K, which the released bus does not give early.
- The config's execctrl wrap field must match the assembled program (wrap 30 for the TX, 18 for the
  RX): the OCaml harness loads the config's execctrl, not the JSON's wrap.

## Tests

- `dune test` in `programs/lcu_usb_tx` and `programs/lcu_usb_rx`: pgasm JSON matches the committed
  JSON.
- `sw/pgsim/test/test_lcu_programs.ml`: the loopback of TX and RX on the bus. For each of six
  payloads (one byte, a run of 1s for stuffing, sixteen bytes, and four random ones): the bus
  symbols equal the expected NRZI and stuffed symbols, then SE0; the PID, the payload, the CRC
  register (the residue) and the EOP word (SE0 set, ERR clear) come back. The reference CRC is a
  bit-serial CRC-16/USB, independent of the LCU. One corrupted payload symbol gives a CRC register
  that is not the residue. The trace (`lcu_usb_tx.trace`) is one packet.
- `sw/host/test/test_lcu_host_programs.py`: one packet through each host script on
  `pgsim chip-serve --lcu --loop` (the pads loop back inside the chip), and the pure FIFO helpers.
  The chip-level packets (a5 5a, and ff ff 7f for stuffing) pass; the xfail is gone. The
  pure tests cover `parse_packet` for every length 0 to 8 with known bytes, and the RX PERIOD
  (640 at 60 MHz).

## lcu.md points that made these programs awkward

- `crc_poly` is in the normal notation (0x8005 for CRC-16/USB), and pgasm reflects it. The lcu.md
  table gives the hardware form (0xA001). pgasm also takes that form as `crc_poly_hw`, so the table
  value can be copied directly (the programs use `crc_poly`). Copying it into `crc_poly` gives the
  wrong CRC; the check value 0xB4C8 is what catches that.
- CLR leaves the NRZI level at K and the DPLL free-running. A receiver that CLRs on idle gets
  idle samples and an extra bit. lcu.md §4.1 says "CLR within the first half of the first bit" for
  a start edge, which is correct only if the CLR is after the start edge, not before the idle.
- The EOP cannot be detected by polling SE0 with `jmp pin` in a byte loop. A stalled `in lcu` does
  not see SE0 until the stall ends, and the DPLL's bit after SE0 is already in the CRC by then, so
  the program reads the CRC at the byte boundary and waits on the pin with `wait 1 pin 24`.
- The sync and the PID need no stuffing for DATA0 and DATA1, which saved the instruction count the
  TX needed (the program's limit is 32 words).
- pgasm warns about IDLE when `idle_bits=0` for a run of 7 bit times with stuffing. The RX does not
  use IDLE, so `idle_bits=3` clears the warning without changing behaviour.
