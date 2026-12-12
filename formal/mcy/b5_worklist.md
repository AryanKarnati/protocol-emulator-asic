# Block 5 open survivors: worklist for block 6

The 52 mutants below survive both benches, and an unbounded PDR check from reset finds a difference on a non-debug LCU output (debug-excluded run, `formal/mcy/REPORT.md` block 5). Each row gives the first differing output and the cycle from reset (step 0 is the first cycle with `rst_n` low). Debug outputs (`dbg_*`) are not counted, as they reach no host register.

The instance is the mcy module path of the mutated LCU (`sm.lcu`, `sm_0.lcu` or `sm_1.lcu`, the names in the mcy database). Contract-level meanings are from `docs/lcu.md`; `dm` is not named there and is marked.

Counts: in_val 29, dm 10, crc 5, level 3, cfg_rd+in_val+vpins 2, level+no_shift+stuff_out+vpins 1, no_shift+stuff_out 1, vpins 1.

## Group: in_val (29)

What a test would need to observe: the word that `in lcu, n` reads (host check: program `in lcu, n` after a staged RX stream, read DBG_ISR or DBG_OSR, or a later pin).

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 3 | `sm_0.lcu` | const0 | in_val | 3 |
| 13 | `sm_0.lcu` | const0 | in_val | 12 |
| 14 | `sm_1.lcu` | const0 | in_val | 3 |
| 23 | `sm_0.lcu` | const0 | in_val | 4 |
| 25 | `sm.lcu` | const0 | in_val | 3 |
| 26 | `sm.lcu` | const0 | in_val | 4 |
| 30 | `sm_0.lcu` | const0 | in_val | 3 |
| 33 | `sm.lcu` | const0 | in_val | 3 |
| 36 | `sm_0.lcu` | const1 | in_val | 0 |
| 40 | `sm.lcu` | const0 | in_val | 4 |
| 48 | `sm_1.lcu` | const1 | in_val | 4 |
| 67 | `sm.lcu` | const0 | in_val | 10 |
| 69 | `sm.lcu` | const1 | in_val | 0 |
| 76 | `sm_0.lcu` | cnot1 | in_val | 11 |
| 86 | `sm_0.lcu` | cnot0 | in_val | 0 |
| 87 | `sm_1.lcu` | cnot0 | in_val | 0 |
| 105 | `sm.lcu` | const0 | in_val | 8 |
| 111 | `sm.lcu` | const1 | in_val | 1 |
| 132 | `sm.lcu` | const0 | in_val | 4 |
| 133 | `sm_1.lcu` | inv | in_val | 1 |
| 139 | `sm_0.lcu` | cnot1 | in_val | 4 |
| 141 | `sm_0.lcu` | const0 | in_val | 3 |
| 143 | `sm_1.lcu` | const0 | in_val | 4 |
| 147 | `sm_0.lcu` | const0 | in_val | 4 |
| 149 | `sm_1.lcu` | cnot1 | in_val | 3 |
| 164 | `sm_1.lcu` | cnot1 | in_val | 5 |
| 184 | `sm_1.lcu` | cnot0 | in_val | 1 |
| 192 | `sm.lcu` | cnot0 | in_val | 4 |
| 195 | `sm_1.lcu` | inv | in_val | 0 |

## Group: dm (10)

What a test would need to observe: the 32-bit source-100 data word on the SM data path (`in lcu` or `mov` from the LCU); not named in lcu.md, read from src/polyglot.v as `dm = _786`.

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 2 | `sm.lcu` | const0 | dm | 2 |
| 5 | `sm_0.lcu` | cnot1 | dm | 2 |
| 46 | `sm.lcu` | inv | dm | 2 |
| 63 | `sm.lcu` | const1 | dm | 2 |
| 126 | `sm.lcu` | const1 | dm | 2 |
| 127 | `sm_1.lcu` | inv | dm | 2 |
| 144 | `sm_0.lcu` | const0 | dm | 2 |
| 151 | `sm_1.lcu` | const0 | dm | 2 |
| 176 | `sm_1.lcu` | const0 | dm | 2 |
| 200 | `sm_1.lcu` | inv | dm | 2 |

## Group: crc (5)

What a test would need to observe: the CRC register (LCU_CRC at 0x028 read-back, or `mov osr, crc` after a frame with CRC_EN).

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 31 | `sm_1.lcu` | cnot0 | crc | 4 |
| 37 | `sm_0.lcu` | const0 | crc | 3 |
| 70 | `sm_1.lcu` | const0 | crc | 4 |
| 77 | `sm_1.lcu` | const1 | crc | 4 |
| 122 | `sm.lcu` | const0 | crc | 3 |

## Group: level (3)

What a test would need to observe: the NRZI TX line level (tx_level) on the TX pin, seen as the pin waveform of coded NRZI OUTs.

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 39 | `sm_0.lcu` | inv | level | 3 |
| 110 | `sm_0.lcu` | const1 | level | 3 |
| 146 | `sm_1.lcu` | const1 | level | 2 |

## Group: cfg_rd + in_val + vpins (2)

What a test would need to observe: the LCU_CFG read-back (0x01C, bits 27:24 read-only enable bits); the word that `in lcu, n` reads (host check: program `in lcu, n` after a staged RX stream, read DBG_ISR or DBG_OSR, or a later pin); the virtual pins 24 to 31 read by `in pins`, `wait pin` or `jmp pin` (LCU line state).

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 15 | `sm.lcu` | cnot0 | cfg_rd,in_val,vpins | 5 |
| 17 | `sm.lcu` | cnot0 | cfg_rd,in_val,vpins | 7 |

## Group: level + no_shift + stuff_out + vpins (1)

What a test would need to observe: the NRZI TX line level (tx_level) on the TX pin, seen as the pin waveform of coded NRZI OUTs; the coded-OUT no-shift decision (OSR not consumed on a coded OUT), seen as the OSR count after a coded OUT; the coded-OUT stuff-bit decision, seen as the TX pin sequence with STUFF_EN; the virtual pins 24 to 31 read by `in pins`, `wait pin` or `jmp pin` (LCU line state).

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 18 | `sm_0.lcu` | const0 | level,no_shift,stuff_out,vpins | 4 |

## Group: no_shift + stuff_out (1)

What a test would need to observe: the coded-OUT no-shift decision (OSR not consumed on a coded OUT), seen as the OSR count after a coded OUT; the coded-OUT stuff-bit decision, seen as the TX pin sequence with STUFF_EN.

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 125 | `sm_0.lcu` | const0 | no_shift,stuff_out | 4 |

## Group: vpins (1)

What a test would need to observe: the virtual pins 24 to 31 read by `in pins`, `wait pin` or `jmp pin` (LCU line state).

| id | instance | mutation | first differing output | cycle from reset |
| --- | --- | --- | --- | --- |
| 172 | `sm_1.lcu` | cnot0 | vpins | 3 |

