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

The TX starts from idle J: CLR sets the NRZI level to K, so the first coded bit is a 0 that takes
the line to J. The sync then starts from J. The RX CLRs only after `wait 1 pin 4` (the first K),
because the DPLL samples the idle line between a CLR and the first K and would shift the stream
by one bit. The first sync bit is then decoded as 1, which is discarded with the sync byte.

## FIFO word formats

TX FIFO (pushed by the host, in order):

1. Header: `[31:1]` = payload bits − 1 (that is 8 × payload bytes − 1), bit 0 = 0 (the idle bit).
2. The sync byte 0x80, one word, `[7:0]`.
3. The PID byte, one word, `[7:0]`. DATA0 = 0xC3, DATA1 = 0x4B.
4. The payload bytes, one word each, `[7:0]`.

The CRC is added by the program. The host does not push it.

RX FIFO. The count word, pushed by the host before the packet, is the payload bytes + 2 (the CRC
bytes). Then the RX pushes, in order:

1. The PID, one word, byte in `[31:24]`.
2. The payload bytes and the two CRC bytes, one word each, byte in `[31:24]`.
3. The CRC register, one word; the low 16 bits are the residue (0xB001 for a good packet).
4. The end-of-packet pins, one word: bit 24 = SE0 (set at the end of packet), bit 26 = ERR.

The host (`parse_packet`) derives `crc_ok` from word 3 and `se0`/`err` from word 4. It does not
get a single CRC-ok word from the program: the register word is the check, as the residue is a
host constant.

## Limits

- DATA packets (PID DATA0 and DATA1) only, with 1 to 255 payload bytes. A token packet is not
  supported: CRC-5 needs its own CRC configuration (poly 0x05, width 5), and the pair has one CRC.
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
- The EOP's SE0 is 80 cycles, then the wrap to `start` drives J.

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
  **Open:** the chip-level USB packet is marked strict xfail. The RX reads a constant line through
  the uio pads (0xFF bytes), while the same program passes the pgsim loopback. Not yet isolated.

## lcu.md points that made these programs awkward

- `crc_poly` is in the normal notation (0x8005 for CRC-16/USB), and pgasm reflects it. The lcu.md
  table gives the hardware form (0xA001), so a reader who copies the table gets the wrong `.lcu`
  value. The check value 0xB4C8 is what catches it.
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
