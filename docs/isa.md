# Polyglot ISA reference: the assembler extensions

This is the reference for the syntax that `pgasm` accepts beyond pioasm 2.3.1, and for the
JSON it writes for them. The encodings are fixed by [DESIGN.md](../DESIGN.md) §9.1 and §9.2.
The semantics are fixed by the LCU contract, [lcu.md](lcu.md), and this document cites its
sections rather than copying them. Everything else (the PIO version 0 instruction set, the
syntax, the output formats) is pioasm's, and a program that uses none of the extensions
assembles byte for byte as pioasm does (sw/pgasm/README.md).

## 1. The extensions at a glance

| Syntax | Encoding (bits 15:0) | Instruction | Semantics |
| --- | --- | --- | --- |
| `in lcu, n` | `010 DDDDD 100 nnnnn` | IN, source 100 | lcu.md §4.3 |
| `mov dst, crc` | `101 DDDDD ddd 00 100` | MOV, source 100 | lcu.md §4.2 |
| `mov dst, ~crc` | `101 DDDDD ddd 01 100` | MOV, op invert | lcu.md §4.2 |
| `mov dst, ::crc` | `101 DDDDD ddd 10 100` | MOV, op bit-reverse | lcu.md §4.2 |
| `set lcu, imm` | `111 DDDDD 011 iiiii` | SET, destination 011 | lcu.md §4.1 |

`DDDDD` is the delay/side-set field (bits 12:8), as for every instruction. The MOV operation
field is the one pioasm uses for any MOV source, so `~crc` and `::crc` are the same operations as
for `pins` or `osr`. `in lcu` and `set lcu` are IN and SET forms, so they take the usual
`side` and `[delay]` (DESIGN.md §9.2). The encodings are reserved in PIO version 1 and in
blocks without the LCU, so they can never appear by accident (DESIGN.md §9.1).

Two more pieces of the LCU are not syntax, but programs use them:

- A coded `out pins, 1` (lcu.md §4.4). It is the ordinary `out pins, 1` while `TXCODE_EN` is 1.
- The virtual pins 24 to 31 (lcu.md §4.7). A program reads them with `in pins`, `wait pin`,
  `jmp pin` and `mov … pins`, as any pin. Pin 28 is `STUFF_DUE`, which lcu.md §4.7 defines.

## 2. `in lcu, n`

- **Syntax.** `in lcu, n`, where `n` is 1 to 32. pgasm rejects `in lcu, 0`, as it rejects
  `in pins, 0`. Write `in lcu, 32` for 32 bits: the source says 32, and the encoding stores it as
  0, the same as pioasm's `in x, 32`. lcu.md §4.3's "0 means 32" describes that encoding field,
  not the source operand.
- **Semantics.** lcu.md §4.3: it stalls with reason 8 until `n` decoded bits are in the staging
  register (a stall for reason 8 sets no FDEBUG flag). Then it is one IN of `n` bits, shifting,
  counting and autopushing as `in x, n` does. At most one autopush happens, after all `n` bits.
  The staging register drops the `n` bits at the end of the cycle (lcu.md §4.3).
- **Text.** The JSON instruction text is `in     lcu, 3` and so on, from `Isa.to_string`.

## 3. `mov dst, crc`, `mov dst, ~crc`, `mov dst, ::crc`

- **Syntax.** The destination is any MOV destination that pioasm 2.3.1 accepts for PIO version 0
  (`pins`, `x`, `y`, `exec`, `pc`, `isr`, `osr`). `mov pindirs` and `mov rxfifo` are PIO version 1
  forms, and pgasm rejects them for version 0, as pioasm does. The source is `crc`. The operation
  is `~` (or `!`) for invert, `::` for bit-reverse, or none. This is the same operand order as
  pioasm's MOV (`mov osr, ~crc`).
- **Semantics.** lcu.md §4.2: the source is the CRC register at the start of the cycle.
- **Text.** The JSON text is `mov    x, ~crc` and so on.

## 4. `set lcu, imm`

- **Syntax.** Either a number or an expression, as for any SET (`set lcu, 0x1F`,
  `set lcu, 1 | 2`), or **named bits** joined by `|`:

  | Name | Bit of `imm` | Enable bit written (`LCU_CFG`[27:24]) |
  | --- | --- | --- |
  | `crc` | 0 | CRC_EN |
  | `stuff` | 1 | STUFF_EN |
  | `tx` | 2 | TXCODE_EN (coded `out pins, 1`) |
  | `rx` | 3 | RX_EN |
  | `clr` | 4 | CLR (a pulse) |

  The names are case-insensitive, and a name may appear once. Names cannot be mixed with
  numbers in one operand: `set lcu, crc | 4` is an error. Write `set lcu, 5` for the number, or
  `set lcu, crc | rx` for the names. `tx` and `rx` are also FIFO keywords, and they work as bit
  names here.
- **Semantics.** lcu.md §4.1. Every `set lcu` writes all four enable bits from `imm`[3:0], so a
  bit that is not named becomes 0. `set lcu, clr` therefore turns every enable off, and
  `set lcu, crc | stuff | tx | rx | clr` turns every enable on and clears the LCU state.
- **CLR** is the bit 4 of the operand. CLR itself resets the CRC to its initial value, the RX
  decoder (NRZI level, DPLL phase, runs, Manchester arming), the TX line state and runs, the
  staging register and ERR (lcu.md §4.0). It does not change the configuration. The enable bits
  are written by the enclosing `set lcu`, not by CLR (lcu.md §4.1). Programs use CLR at the
  start of a frame, not in the middle (lcu.md §4.1, notes):
  - To start the CRC after a header, `set lcu, clr` with CRC_EN = 0 at the start of the frame,
    then `set lcu, crc | …` with CRC_EN = 1 and no `clr`. The CRC holds its initial value while
    CRC_EN = 0.
  - After a CLR the first NRZ or NRZI sample comes PERIOD/2 later. A receiver that starts on a
    start edge must CLR within the first half of the first bit, or set RX_RESYNC (§6).
- **Text.** The JSON text is the number, as in `set lcu, 9` (`crc | rx` is 9).

## 5. `.page n`

- **Syntax.** `.page 0` or `.page 1`, once per program, before the first instruction.
- **Meaning.** The program is loaded into page `n` of the IMEM, the 32-word page `EXT.PAGE`
  selects (DESIGN.md §9.3). The page is a property of the program, so every SM that runs it
  runs it from that page.
- **JSON.** The key `"page": n` appears only when the directive is given, so programs without it
  keep pioasm's keys. With the key present:
  - the program's first word goes to IMEM index `32 × page + load offset`. The load offset is
    `origin` when `.origin` is given (it is then the offset within the page), and otherwise the
    loader chooses one;
  - `wrapTarget`, `wrap` and every JMP target stay relative to the first instruction of the
    program, as pioasm writes them. The loader adds the load offset to them (pico-sdk's rule),
    and the hardware reads them within the page. A page changes none of these numbers.
- **Origin bounds.** With `.page`, `.origin` is an offset within the page, so it must be 0 to 31,
  and the origin plus the instruction count must be at most 32. Both are checked at assembly
  time: `.page: .origin N is outside the 32-word page (0 to 31)`, and `.page: a program of N
  instructions at .origin M runs past the end of its page`.
- **Errors.** `.page must be 0 or 1, not N`; `.page was already specified at …`;
  `.page must precede any program instructions`; `.page is invalid outside of a program`.

The host library (`sw/host/polyglot.py`) loads a `"page"` program into that page, and refuses
it on a 32-word chip.

## 6. `.lcu key=value …`

`.lcu` takes protocol parameters and produces the three LCU register values (lcu.md §2, §6).
The keys are read left to right, with blanks or commas between them. A comment after `;` or
`//` is ignored. Several `.lcu` lines in one program accumulate, and a key may appear only once.

Integer values are decimal, `0x` or `0X` hexadecimal, or `0b` or `0B` binary, up to 32 bits (`crc_poly`,
`crc_init` and the small fields). `clock` and `bitrate` take exactly this syntax, and nothing else:

- decimal digits, with an optional fraction of 1 to 6 digits (`60`, `1.5`, `0.000001`);
- then an optional suffix `k` (× 1 000) or `M` (× 1 000 000), as in `1500k`, `1.5M`, `60M`;
- or a `0x` or `0X` hexadecimal integer with no suffix, as in `0x3D0900` or `0X3d0900`.

A leading dot (`.5M`), an exponent (`1e6`), a suffix other than `k` or `M` (`2G`), a fraction of
more than 6 digits, a value of 0, or a value above 1 000 000 000 Hz (1e9) is an error. The value
is exact to 1e-6 Hz, so the PERIOD of `clock=1.5M bitrate=1500k` is exact.

| Key | Value | Default | Register field |
| --- | --- | --- | --- |
| `tx` | `nrz`, `nrzi` or `manchester` (`manch`) | `nrz` | TX_CODE, `LCU_CFG`[1:0] |
| `rx` | `nrz`, `nrzi` or `manchester` (`manch`) | `nrz` | RX_CODE, `LCU_CFG`[10:9] |
| `nrzi_ones` | 0 or 1 | 0 | NRZI_ONES, [2]: 0 toggles on a 0 (USB), 1 toggles on a 1 |
| `manch_inv` | 0 or 1 | 0 | MANCH_INV, [3]: 0 is IEEE 802.3 |
| `tx_diff` | 0 or 1 | 0 | TX_DIFF, [4] |
| `stuff_n` | 0 to 7 | 0 (off) | STUFF_N, [7:5]. USB uses 6, CAN and HDLC use 5 |
| `stuff_same` | 0 or 1 | 0 | STUFF_SAME, [8]: 0 counts 1s (USB, HDLC), 1 counts equal bits (CAN) |
| `se0` | 0 or 1 | 0 | RX_SE0_EN, [11] |
| `crc_dir` | `tx` or `rx` | `tx` | CRC_DIR, [12]. Needs `crc_poly` |
| `crc_poly` | number, up to `crc_width` bits | (none) | `LCU_POLY`, from the catalogue polynomial (§7), normal notation |
| `crc_poly_hw` | number, the exact `LCU_POLY` value | (none) | `LCU_POLY`, as written in lcu.md §5. Right-aligned in the low `crc_width` bits when `crc_refin` is 1, left-aligned in the top `crc_width` bits when it is 0. Give one of `crc_poly` or `crc_poly_hw`, not both |
| `crc_width` | 1 to 32 | (none) | CRC_WIDTH−1, [17:13] |
| `crc_refin` | 0 or 1 | 0 | CRC_REFLECT, [18] |
| `crc_refout` | 0 or 1, equal to `crc_refin` | 0 | (none: the hardware has one reflect bit) |
| `crc_init` | `0`, `ones`, or the all-ones value of the width | 0 | CRC_INIT_ONES, [19] |
| `rx_pin` | 0 to 23 | 0 | RX_PIN, `LCU_RXCFG`[4:0]. 24 to 31 are virtual pins that read 0, so they are an error (§6.4) |
| `clock` | Hz, required | (none) | PERIOD, with `bitrate` |
| `bitrate` | bit/s, required | (none) | PERIOD, with `clock` |
| `rx_resync` | 0 or 1 | 0 | RX_RESYNC, [20] |
| `idle_bits` | 0 to 7 | 0 | IDLE_BITS, [23:21] |

The CRC keys are the `crc_poly` or `crc_poly_hw` pair with `crc_width`. Give the polynomial in
one notation only. `crc_poly` is the normal (MSB-first) polynomial, as in the CRC catalogue, and
`crc_poly_hw` is the register value that lcu.md §5 prints. The two map as follows (the hardware
form is the reflected one when `crc_refin` is 1):

| Catalogue | Width | `crc_poly` (normal) | `crc_poly_hw` (lcu.md §5) |
| --- | --- | --- | --- |
| CRC-5/USB | 5 | `0x05` | `0x14` |
| CRC-16/USB | 16 | `0x8005` | `0xA001` |
| CRC-32/ISO-HDLC | 32 | `0x04C11DB7` | `0xEDB88320` |
| CRC-15/CAN | 15 | `0x4599` | `0x4599 << 17` (`0x8B320000`) |
| CRC-7/MMC | 7 | `0x09` | `0x09 << 25` (`0x12000000`) |

Any CRC key (`crc_poly`, `crc_poly_hw`, `crc_width`, `crc_refin`, `crc_refout`, `crc_init`,
`crc_dir`) needs the polynomial and `crc_width`. Without any of them the CRC is unused: CRC_WIDTH−1 and
`LCU_POLY` are 0, and a program that sets CRC_EN must give the CRC keys.

The enable bits (`LCU_CFG`[27:24]) are never written from `.lcu`. A program sets them with
`set lcu`, or the host sets them with a forced `set lcu` (lcu.md §2).

### 6.1 CRC hardware form (lcu.md §5)

From the catalogue polynomial `p` and width `w`:

- **refin = 1 (reflected).** `LCU_POLY` is `p` with its low `w` bits reversed, right-aligned.
  For CRC-16/USB, `0x8005` becomes `0xA001`.
- **refin = 0 (normal).** `LCU_POLY` is `p << (32 − w)`, left-aligned. For CRC-15/CAN, `0x4599`
  becomes `0x4599 << 17`.

The reveng check value of `"123456789"` is reproduced by the hardware form for the five rows
of lcu.md §5 (CRC-5/USB, CRC-16/USB, CRC-32/ISO-HDLC, CRC-15/CAN and CRC-7/MMC). The tests in
`sw/pgasm/test/test_ext.ml` check this against the table, and the final XOR is the program's
job (`mov …, ~crc`).

`crc_init` must be 0 or the all-ones value of the width. Any other initial value is not in the
hardware (lcu.md §6).

### 6.2 PERIOD (RX bit time)

`PERIOD` is the bit time in clock cycles, `clock / bitrate`, in 16.4 fixed point. It is rounded
to the nearest 1/16 cycle with ties going up: the field is `⌊(32 · clock + bitrate) / (2 · bitrate)⌋`,
so the value is in units of 1/16 cycle. A non-exact value gets a warning from the command line
(`PERIOD is not exact in 16.4`).

The field must lie in `2.0` to `65535.9375` cycles, the raw values 32 to 1048575. Examples at
60 MHz: USB low speed (1.5 Mbit/s) is 40.0; 10BASE-T (10 Mbit/s) is 6.0.

### 6.3 IDLE_BITS, the window and the gap

IDLE asserts after `W = 2 · (IDLE_BITS + 1)` DPLL wraps with no edge (lcu.md §4.6, ruling 13;
§4.7). A wrap is one bit period, so W is in bit times. Whether IDLE can be trusted depends on
the longest run the received line code can have without an edge, the gap G in bit times:

| Receive line code (`rx`) | Stuffing | G (bit times) |
| --- | --- | --- |
| any | `stuff_n` = 0 | unbounded |
| `manchester` | any | 1 (a mid-bit edge in every bit) |
| `nrzi` | `stuff_same` = 1 | N + 1 |
| `nrzi` | `stuff_same` = 0 and `nrzi_ones` = 0 (USB, HDLC) | N + 1 |
| `nrzi` | `stuff_same` = 0 and `nrzi_ones` = 1 | unbounded |
| `nrz` (or 3) | `stuff_same` = 1 (CAN) | N |
| `nrz` (or 3) | `stuff_same` = 0 | unbounded |

N is `stuff_n`. The margin M is 0 with `rx_resync` (the count is then exact in whole bit
periods) and 1 without it (the phase runs free, so IDLE can assert up to one bit period early).

- If G is bounded and `W ≤ G + M`, IDLE can assert in the middle of a frame. `.lcu` warns:
  `warning: program P: IDLE_BITS=1 gives an idle window of 4 bit times, not longer than the
  longest run without an edge (5 bit times for rx=nrz, stuff_n=5, stuff_same=1) plus the margin
  of 1, so IDLE can assert in the middle of a frame (docs/isa.md 6.3)`.
  For CAN (N = 5, `rx_resync` set) IDLE_BITS 1 warns and IDLE_BITS 2 does not.
- If G is unbounded, IDLE cannot be used as an end-of-frame signal for that configuration, and
  `.lcu` prints a note, not a warning: `note: program P: IDLE cannot be relied on: …`.
- The checks apply only to a receiving configuration: one that gives at least one of
  `idle_bits`, `rx`, `se0`, `rx_resync`, or `crc_dir = rx`. A TX-only program gets neither the
  warning nor the note. A Manchester receiver has G = 1 whatever `stuff_n` is.

For USB low speed (`rx=nrzi`, `stuff_n=6`, `nrzi_ones=0`, G = 7) IDLE_BITS 2 warns, IDLE_BITS 3
is quiet with `rx_resync` and warns without it.

### 6.4 The receive pin and SE0

- `rx_pin` is 0 to 23. Pins 24 to 31 are virtual pins that the receiver reads as 0 (lcu.md
  §4.6), so `rx_pin` 24 to 31 is an error.
- `se0=1` watches `rx_pin + 1` as well (lcu.md §4.7, pin 24). With `rx_pin` 23 the partner is
  the virtual pin 24, which reads 0, so SE0 never asserts. `.lcu` warns for that. Use a real
  pin pair, such as `rx_pin` 22 with D- on 23.

## 7. LCU status pins and program notes

The LCU's status is on virtual pins 24 to 27 of each SM, and `LCU_CFG`[31:28] shows the same
four at the start of the cycle of a read (lcu.md §4.7). The pins, from lcu.md §4.7:

| Pin | Signal | Notes |
| --- | --- | --- |
| 24 | SE0 | `RX_SE0_EN` and both lines low. It does not need RX_EN. |
| 25 | BITRDY | at least one staged bit |
| 26 | ERR | sticky. A stuffing error or a staging overrun. Only CLR clears it. |
| 27 | IDLE | RX_EN, and a Manchester code violation (`viol`), or the idle window of §6.3 has passed |
| 28 | STUFF_DUE | TXCODE_EN, a stuff bit is due, and (TX_CODE ≠ 2 or the first half is next). Test with `jmp pin`, then send one more coded `out pins, 1`. |

A Manchester code violation sets IDLE, not ERR. Every frame ends in one, so as ERR it would be set
by every clean frame (lcu.md §4.6, ruling 10). Frames are checked by their CRC.

Program notes (lcu.md §4.6, §4.7; they add no rules):

- **USB end of packet.** SE0 makes D+ fall, and the DPLL samples that fall about PERIOD/2 later as
  one more bit. That bit is decoded, unstuffed, fed to the CRC and staged, and may set ERR. So
  within about PERIOD/2 of seeing pin 24, a USB receiver reads the CRC and ERR, or clears RX_EN.
- **CAN end of frame.** A CAN receiver keeps STUFF_EN on through the CRC delimiter. A stuff bit
  after the last data bit is then dropped without an error, rather than taken as the delimiter.
  With IDLE_BITS 3 (an 8-bit window, §6.3), IDLE asserts at the end of the EOF.
- **Manchester jitter.** At PERIOD 6 the margin is on the interval between consecutive edges:
  an interval 1.5 cycles or more off nominal is misclassified, and each edge's jitter counts
  twice. A receiver tolerates per-edge jitter of under 0.5 cycle before it synchronises.
  NRZ and NRZI with RX_RESYNC tolerate much more.

## 8. The LCU_CFG and LCU_POLY values in the JSON

When a program has a `.lcu`, its JSON carries the three register values (lcu.md §2):

```
"lcu": {"LCU_CFG": 909505, "LCU_POLY": 40961, "LCU_RXCFG": 163842},
```

These are decimal, as the rest of the JSON. `LCU_CFG` has the bits of §6 (its enable bits are
0), `LCU_POLY` is the hardware form of §6.1, and `LCU_RXCFG` is `rx_pin | PERIOD << 8`.
`LCU_CRC` is not written: it is runtime state.

## 9. Other output

`-o hex`, `-o python` and `-o c-sdk` do not write `.page` or `.lcu`. pgasm warns when a
program with them is written in those formats. Use `-o json` for an LCU program.

The JSON instruction text of an extension instruction is written by `Isa.to_string`. A `.word`
with an extension encoding is still "reserved", as pioasm writes it.

## 10. Errors

Every error names the line and column. The messages are:

- `set lcu bit 'NAME' is given twice`; `expected a set lcu bit name (crc, stuff, tx, rx or clr)`
  (a number after a name, as in `crc | 4`).
- `'in' bit count must be >= 1 and <= 32`, and the pioasm messages for `set` and `mov`.
- `.page must be 0 or 1, not N`; `.page was already specified at …`;
  `.page must precede any program instructions`.
- `.lcu: unknown key 'K' (keys: …)`; `.lcu: key 'K' is given twice (first at …)`;
  `expected key=value after .lcu`; a syntax error for a word without `=`.
- `.lcu: clock is required, because PERIOD is the bit time in clock cycles` (and `bitrate`).
- `.lcu K: 'V' must be a number from LO to HI` for `stuff_n`, `idle_bits`, `rx_pin`, `crc_width`
  and the 0/1 keys; `.lcu K: 'V' must be nrz, nrzi or manchester`; `… must be tx or rx`;
  `… must be a positive number of Hz or bit/s`.
- `.lcu crc_poly: 0xN does not fit in crc_width W bits`.
- `.lcu crc_poly_hw: 0xN does not fit crc_width W with crc_refin=R`, and `.lcu: give crc_poly or crc_poly_hw, not both`.
- `.lcu <key>: the CRC keys need crc_poly (or crc_poly_hw) and crc_width`.
- `.lcu crc_refin=1 and crc_refout=0 differ: the LCU has one reflect bit (docs/lcu.md 5)`:
  refin must equal refout.
- `.lcu crc_init: 'V' is neither 0 nor all ones within crc_width W bits`.
- `.lcu: PERIOD is X cycles per bit (…), outside 2.0 to 65535.9375`.
- `.lcu rx_pin: 24 is a virtual pin, which reads 0 …`: `rx_pin` 24 to 31.
- `.lcu clock: 'V' must be a positive number of Hz or bit/s: …`: the syntax of §6 (fraction,
  suffix, hex, range), which also covers `bitrate`.
- `.page: .origin N is outside the 32-word page (0 to 31)`;
  `.page: a program of N instructions at .origin M runs past the end of its page` (§5).
- `.lcu is invalid outside of a program`; `.page is invalid outside of a program`.

Warnings go to stderr and do not stop the assembly:

- `warning: program P: IDLE_BITS=N gives an idle window of W bit times, not longer than STUFF_N=S, …`
  (§6.3).
- `warning: program P: PERIOD is not exact in 16.4; rounded …` (§6.2).
- `warning: program P: .page and .lcu are not written by -o FORMAT (use -o json)`, for the other
  output formats (§9).
- `warning: program P: stuff_same has no effect when stuff_n is 0`;
  `… nrzi_ones has no effect: neither tx nor rx is nrzi`; `… crc_poly 0: the CRC has no feedback
  taps …` (and `crc_poly_hw 0`); `… rx_pin 23 with se0=1 …` (§6.4).
- `note: program P: IDLE cannot be relied on: …` (§6.3), a note for an unbounded gap.

The rules of lcu.md §6 are the source of these checks. Every `.lcu` field is range-checked, and
the errors above are the ones the assembler makes. It does not check the following; they are
the program's to get right:

- `tx_diff` against OUT_COUNT: with TX_DIFF set, the complement pin (OUT_BASE + 1) is written
  whatever OUT_COUNT says; lcu.md §4.4 allows OUT_COUNT 1 or 2. The assembler does not compare them.
- CRC_EN set in a program with no CRC keys: the CRC then runs with the width-1, POLY-0 values
  of §6, and the assembler does not say so.
- The wrap in a `.config.json`: its `execctrl` WRAP_TOP (bits 16:12) and WRAP_BOTTOM (11:7) are
  written by hand (or by the generator), and nothing ties them to the assembled `wrap`. A stale
  WRAP_TOP after the program grows makes the SM wrap early (the USB TX's end-of-packet SE0 came
  out 32 cycles, not 80, that way). Check the config's wrap against the JSON's `wrap` whenever the
  program length changes. The host, which sets EXECCTRL from the loaded program, is not affected.
- Whether a frame's timing fits the bit rate, or whether a protocol's programs decode each
  other's frames. That is what the tests of block 5 check.

Cheap warnings (stderr, not errors): `stuff_same` with `stuff_n` 0 (no effect); `nrzi_ones`
when neither `tx` nor `rx` is `nrzi` (no effect); `crc_poly` 0 (the CRC has no taps); `rx_pin`
23 with `se0` (§6.4); and the IDLE warning and note (§6.3).

## 11. Not in this syntax

- `in lcu, 0`: write `in lcu, 32` (the encoding of 32 is 0).
- `set lcu` with a bit name and a number in one operand.
- Any `.lcu` key that sets an enable bit. Enable bits come from `set lcu` only (lcu.md §2).
- A `xorout` key. The final XOR is the program's, with `mov …, ~crc` (lcu.md §5).
