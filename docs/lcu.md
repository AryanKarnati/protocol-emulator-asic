# Block 5 contract: the Line Coding Unit

This is the contract for block 5. [DESIGN.md](../DESIGN.md) §10 describes the Line Coding Unit (LCU) and its purpose. This document fixes its behaviour cycle by cycle, closely enough that the RTL lane and the Model lane can build it separately and meet in the lockstep.

Where this document and DESIGN §10 differ, this document wins. The differences are rulings, listed in §10. [engine.md](engine.md) and [chip.md](chip.md) still hold for everything else. Their block 5 rows point here.

## 1. Scope and parameters

- **`lcu` parameter.** `pio_block`, `chip` and the top take an `lcu : bool` parameter, in the same style as the IMEM depth, and `gen_verilog` takes `--lcu` / `--no-lcu`.
  - With `lcu = false` the circuit behaves exactly as at the end of block 4, except that `HWCFG` reads version 3:
    - the three LCU encodings are reserved (engine.md R12);
    - the LCU registers read 0 and ignore writes;
    - virtual pins 24 to 31 read 0.
  - With `lcu = true` every SM has its own LCU.
- **The shipped chip** is 3 SMs, 64 words and `lcu = true`, unless the routing trial in §9 fails.
- **`HWCFG` goes to version 3** in every build. Bit 24 is the `lcu` parameter, so the shipped chip reads `0x31400304`, and the same chip with `lcu = false` reads `0x30400304`.

Throughout, "cycle k" and "the start of cycle k" mean what they mean in engine.md §5: state at the start of cycle k is the register output in cycle k, and an update "at the end of cycle k" is visible from cycle k+1.

## 2. Registers

These are the SM block offsets from chip.md §8.1, one set per SM. All of them reset to 0. With `lcu = false` they read 0 and ignore writes.

| Offset | Name | Access | Meaning |
| --- | --- | --- | --- |
| +0x1C | `LCU_CFG` | RW [23:0], R [31:24] | [23:0]: the configuration fields of DESIGN §10.1 (TX_CODE … IDLE_BITS). [27:24], read-only: the enable bits CRC_EN (24), STUFF_EN (25), TXCODE_EN (26) and RX_EN (27). Only `set lcu` changes them (§4.1). [31:28], read-only: virtual pins 24 to 27 (SE0, BITRDY, ERR, IDLE, §4.7). Write mask `0x00FFFFFF`. |
| +0x20 | `LCU_POLY` | RW | The CRC polynomial in hardware form (§5). |
| +0x24 | `LCU_RXCFG` | RW | [4:0] RX_PIN. [27:8] PERIOD, cycles per bit in unsigned 16.4 fixed point. Write mask `0x0FFFFF1F`. |
| +0x28 | `LCU_CRC` | RW | The CRC register. A write stores the value ANDed with the CRC window (§5) at the end of the write cycle. That overrides any other change to the CRC in the same cycle (§4.4, §4.6, CLR). |

- A host write takes effect at the end of its cycle, and the LCU uses the new value from the next cycle. Changing a field does not reset any LCU state.
- The host has no direct write to the enable bits. It sets them with a forced `set lcu` (SMn_INSTR), which runs even while the SM is disabled (engine.md F1).
- Unused field values:
  - TX_CODE = 3 behaves as NRZ, and so does RX_CODE = 3.
  - STUFF_N = 0 turns stuffing off, whatever STUFF_EN says.

## 3. `pio_block` ports (additions to engine.md §3)

The LCU's configuration lives inside `pio_block`, next to the engine that uses it. The register block passes host writes in through one shared port. The point is the wire count: routing is the chip's limit (DESIGN §15), and three SMs' worth of LCU configuration as levels would be about 240 more wires into `pio_block`.

**Inputs**

| Port | Bits | Kind | Meaning |
| --- | --- | --- | --- |
| `lcu_write` | 4 | pulse | Host write to an LCU register of SM n (bit n) |
| `lcu_reg` | 2 | level | Which register: 0 `LCU_CFG`, 1 `LCU_POLY`, 2 `LCU_RXCFG`, 3 `LCU_CRC` |
| `lcu_wdata` | 32 | level | The write data. The masks of §2 apply. |

**Outputs.** `dbg_word`i for `dbg_sel` 7 to 10 is now the whole LCU register: `LCU_CFG` as read in §2, then `LCU_POLY`, `LCU_RXCFG` and `LCU_CRC`. The register block's own configuration word for these four offsets is 0, so its read is `dbg_word`i unchanged. With `lcu = false` these words stay 0.

The ports exist for all 4 SMs and in both `lcu` settings, as every port does (engine.md §3).

## 4. Engine semantics with the LCU

### 4.0 LCU state

Each LCU holds:

- **Configuration:** `LCU_CFG`[23:0], `LCU_POLY` and `LCU_RXCFG`.
- **Enable bits:** CRC_EN, STUFF_EN, TXCODE_EN and RX_EN.
- **CRC:** the CRC register (32 bits).
- **TX state:** the NRZI line level `tx_level`, the TX stuffing run `tx_run`, the Manchester half flag `tx_half` (first or second), and the Manchester bit `tx_bit` with a flag `tx_bit_stuff`.
- **RX state:**
  - `rx_prev_in`, the input level of the previous cycle;
  - the DPLL phase P (21 bits, in 1/16 cycle) and its `sampled` flag;
  - the NRZI previous level `rx_level`;
  - the RX stuffing run `rx_run`;
  - for Manchester: the count T since the last accepted edge, and the flags `armed` and `viol`;
  - the idle count I;
  - the staging register (up to 32 bits) and its count;
  - the sticky ERR flag.

**At reset** everything is 0, except `tx_level` = 1, `rx_level` = 1 and `armed` = 1.

**CLR** (§4.1) sets these values at the end of its cycle:

- CRC = the initial value (§5);
- `tx_run` and `rx_run` empty, `tx_level` = 1, `tx_half` = first;
- `rx_level` = 1, P = 0, `sampled` = 0;
- T = 0, `armed` = 1, `viol` = 0, I = 0;
- staging empty (count 0), ERR = 0.

CLR does not change the configuration, the enable bits (the `set lcu` that carries CLR writes them anyway) or `rx_prev_in`. A host write to `LCU_CRC` in the same cycle wins over CLR for the CRC.

The LCU state is not touched by:

- SM_RESTART;
- CLKDIV_RESTART;
- a FIFO flush;
- `sm_enable`;
- HALT and STEP.

### 4.1 `set lcu, imm5` (SET, destination 011)

- It runs like any SET: one cycle, with its own delay and side-set, and from IMEM, EXEC or INSTR alike.
- At the end of its cycle the enable bits become `imm5`[3:0]: CRC_EN = bit 0, STUFF_EN = bit 1, TXCODE_EN = bit 2, RX_EN = bit 3. If `imm5`[4] is 1, CLR also happens at the end of the cycle.
- In the cycle of the `set lcu` itself, the RX chain (§4.6) runs with the old enable bits. CLR then overrides whatever state the RX chain changed in that cycle.

### 4.2 `mov dst, crc` (MOV, source 100)

The source value is the CRC register at the start of the cycle. MOV's operation field applies as for any source: none, invert, or bit-reverse. So `mov osr, ~crc` loads the complemented CRC.

### 4.3 `in lcu, n` (IN, source 100)

A bit count of 0 means 32. Let C be the staging count at the start of the cycle.

- **Stall.** If C < n, the IN stalls with stall reason 8, and nothing changes.
- **Otherwise** it behaves as an IN of n bits, R6 included: with autopush on, an IN that would reach the threshold while the RX FIFO is full stalls with reason 2, and the staging register is left unchanged.
- **Bit order.** It moves the n oldest staging bits into the ISR, with exactly the effect of n successive `in lcu, 1`, oldest bit first, each shifting by IN_SHIFTDIR. Put another way, the source word puts the i-th oldest bit at bit i for a right shift, and at bit n−1−i for a left shift.
- **Staging update.** On completion the staging register drops those n bits at the end of the cycle. A bit delivered by the RX chain in the same cycle is appended after them (§4.6).

### 4.4 TX: the coded `out pins, 1`

The instruction `OUT PINS` with bit count 1, from IMEM, EXEC or INSTR, is **coded** while TXCODE_EN = 1. Every other OUT is raw, and so is this one while TXCODE_EN = 0. A coded OUT has its usual delay and side-set.

Let N be STUFF_N, and let `stuff_due` = STUFF_EN AND N > 0 AND (the length of `tx_run` = N).

**NRZ and NRZI** (TX_CODE 0, 1 or 3):

- If `stuff_due`, the bit b is the stuff bit (§4.5). This is a **stuff-bit OUT**. It does not read the OSR and never stalls: no shift, and the OSR count is unchanged. For R5 it counts as an enabled tick that is not an OUT (bullet 3), so with OSR count ≥ PULL_THRESH and TX not empty it refills the OSR.
- Otherwise the OUT needs one OSR bit, and engine.md R5 applies: with autopull at the threshold it refills or stalls. If it proceeds, b is the bit a raw `out pins, 1` would shift out, and it is shifted out exactly as that OUT would (count + 1, R5's refill at the threshold).
- The line level:
  - NRZ: the level is b;
  - NRZI: `tx_level` toggles when b = NRZI_ONES (so with NRZI_ONES = 0 a 0 toggles, as in USB), and the level is the new `tx_level`.
- `tx_run` takes b (§4.5): as a stuff bit if this was a stuff-bit OUT, otherwise as a data bit.

**Manchester** (TX_CODE 2). Each bit takes two coded OUTs.

- **First half** (`tx_half` = first):
  - If `stuff_due`, b is the stuff bit, and this is a stuff-bit OUT, as above.
  - Otherwise R5 applies as for a consuming OUT, and b is the bit the next shift would take, peeked without shifting: the count and the OSR are unchanged.
  - Store `tx_bit` = b, `tx_bit_stuff` = `stuff_due`, and `tx_half` = second.
  - The level is NOT b XOR MANCH_INV.
- **Second half** (`tx_half` = second):
  - b = `tx_bit`.
  - If `tx_bit_stuff` = 1, this is a stuff-bit OUT, as above.
  - Otherwise this is a consuming OUT under R5, and it may stall as any OUT does. When it proceeds it shifts one bit out of the OSR (count + 1, with R5's refill at the threshold), and that shifted bit is otherwise unused: the line and the CRC use b. In a normal program the two are the same bit.
  - The level is b XOR MANCH_INV, and `tx_half` = first.
  - `tx_run` takes b (§4.5), as a stuff bit if `tx_bit_stuff` = 1, otherwise as a data bit.
  - With MANCH_INV = 0 a 1 is low then high, as in IEEE 802.3.

**The pins.** A coded OUT writes the pins exactly as a raw `out pins, 1` with data = level (zero-extended) would: pins OUT_BASE to OUT_BASE + OUT_COUNT − 1 (mod 32), with the same register, timing and priority against side-set. If TX_DIFF = 1, pin (OUT_BASE + 1) mod 32 is written with NOT level in the same write, whatever OUT_COUNT says, and this replaces whatever the OUT would have written to that pin. Programs set OUT_COUNT to 1, or to 2 with TX_DIFF.

**TX CRC.** The CRC takes a bit when all of these hold:

- CRC_EN = 1 and CRC_DIR = 0;
- the instruction is an `OUT PINS, 1` that proceeds (does not stall) and is not a stuff-bit OUT, and, if it is coded Manchester, it is a second half.

The bit is b for a coded OUT, and the shifted bit for a raw one. So stuff bits are never included, a raw `out pins, 1` can run a CRC over SPI-style data (SD cards), and multi-bit OUTs never feed the CRC.

### 4.5 Stuffing runs (TX and RX)

There are two rules, chosen by STUFF_SAME. A run is updated only while STUFF_EN = 1 and N > 0.

- **STUFF_SAME = 0** (USB, HDLC): the run is a count of consecutive 1s.
  - A data bit 1 adds one, and a data bit 0 resets it to 0.
  - The stuff bit is 0. After a stuff bit the run is 0.
- **STUFF_SAME = 1** (CAN): the run is a value v and a length.
  - A data bit equal to v adds one. Any other data bit d makes the run (d, 1). An empty run (length 0) takes the first bit as (d, 1).
  - The stuff bit is NOT v. After a stuff bit s the run is (s, 1), so a stuff bit starts the next run, as CAN counts it.

A stuff bit is due when the run's length equals N. The run length never exceeds N.

### 4.6 The RX chain

The RX chain runs every cycle in which RX_EN = 1 at the start of the cycle. It runs whatever the state of `sm_enable`, the divider, HALT and the instruction. While RX_EN = 0 the RX state does not change, except `rx_prev_in`.

**Input.** s(k) is the level that an instruction in cycle k would read for pin RX_PIN: the input register path of engine.md R1, with the pin's own `sync_bypass` bit. RX_PIN 24 to 31 gives s = 0.

`rx_prev_in` takes s(k) at the end of every cycle, RX_EN or not. An edge in cycle k means s(k) ≠ `rx_prev_in`.

**NRZ and NRZI** (RX_CODE 0, 1 or 3): the DPLL. Let H = PERIOD >> 1, in 1/16 cycle. In cycle k:

1. If RX_RESYNC = 1 and there is an edge: Pe = 0 and se = 0. Otherwise Pe = P and se = `sampled`.
2. If se = 0 and Pe ≥ H, sample r = s(k), and set se = 1.
3. Pn = Pe + 16. If Pn ≥ PERIOD, then Pn = Pn − PERIOD and se = 0.
4. At the end of the cycle, P = Pn and `sampled` = se.

P is 21 bits and its additions are modulo 2^21. Step 3 subtracts PERIOD at most once per cycle.

So after an edge the sample is taken ⌈H / 16⌉ cycles later. At PERIOD 40.0 that is 20 cycles after the edge. Without RX_RESYNC the phase runs free from CLR.

Decoding the sample r:

- NRZ: d = r.
- NRZI: d = 1 if r = `rx_level` (no transition) when NRZI_ONES = 0. When NRZI_ONES = 1, d = 1 if r ≠ `rx_level`. Then `rx_level` = r.

**Manchester** (RX_CODE 2). T counts cycles since the last accepted edge. In cycle k:

1. An edge is **accepted** if `armed` = 1, or if 64·T > 3·PERIOD. It delivers d = s(k) XOR MANCH_INV, and at the end of the cycle T = 1, `armed` = 0 and `viol` = 0.
2. If no edge is accepted, `armed` = 0 and 64·T ≥ 5·PERIOD, this is a **code violation**. At the end of the cycle ERR = 1, `viol` = 1 and `armed` = 1. While `armed` = 1, the next edge is accepted whatever T is.
3. Otherwise T = T + 1, saturating at 2^17 − 1. Edges that are not accepted are boundary edges, and are ignored.

At PERIOD 6.0 (96 in 1/16 cycle), with the last accepted edge in cycle k0: an edge in cycle k0 + j is accepted when j ≥ 5, so a boundary edge at j = 3 is ignored, and if no edge has been accepted by cycle k0 + 8, that cycle declares a violation.

**Idle count.** I counts cycles since the last edge, saturating at 2^20 − 1: I = 1 at the end of a cycle with an edge, I + 1 otherwise. CLR sets it to 0.

**Delivery of d.** At most one bit is delivered per cycle, and it then goes through these steps in the same cycle:

1. **Unstuff.** If STUFF_EN = 1, N > 0 and `rx_run` has length N, d is a stuff bit. It is dropped, and if it is not the expected stuff bit (§4.5), ERR = 1. Either way `rx_run` becomes what a stuff bit d would make it. Otherwise `rx_run` takes d as a data bit.
2. **CRC.** A data bit that was not dropped goes into the CRC if CRC_EN = 1 and CRC_DIR = 1.
3. **Staging.** The data bit is appended to the staging register, after any bits an `in lcu` takes in the same cycle. If that would make more than 32 bits, the bit is dropped (the CRC has still taken it) and ERR = 1.

Each staged bit is available to `in lcu` and BITRDY from the next cycle.

### 4.7 Virtual pins

Each SM sees its own LCU on pins 24 to 31 of the pin vector it reads. That covers `in pins`, `mov … pins`, `wait pin`, `wait gpio` and `jmp pin`.

- **Timing.** An instruction in cycle k sees the values below as of the start of cycle k. Virtual pins have no input registers: they are not subject to R1 or `sync_bypass`.
- **The pins:**

| Pin | Signal |
| --- | --- |
| 24 | SE0 = RX_SE0_EN AND s(k) = 0 AND s′(k) = 0, where s′ is the §4.6 input for pin (RX_PIN + 1) mod 32 (pins 24 to 31 give 0). It does not need RX_EN. |
| 25 | BITRDY = staging count ≥ 1 |
| 26 | ERR (sticky; only CLR clears it) |
| 27 | IDLE = RX_EN AND (`viol` = 1 OR 16·I ≥ (IDLE_BITS + 1) · 2 · PERIOD) |
| 28 | STUFF_DUE = `stuff_due` (§4.4) AND (TX_CODE ≠ 2 OR `tx_half` = first). A program uses it to send a final stuff bit before an end-of-packet, by testing it with `jmp pin`, then sending one more coded `out pins, 1`. |
| 29 to 31 | 0 |

`LCU_CFG`[31:28] shows pins 24 to 27 at the start of the cycle of the read.

### 4.8 What bypasses the LCU

These are unchanged by the LCU:

- `set pins` and `set pindirs`;
- side-set;
- `mov pins`;
- `out pindirs`;
- every OUT other than a coded `out pins, 1`.

Use them for raw line states such as USB SE0 and J, or Ethernet TP_IDL.

## 5. CRC

The window is the set of CRC bits in use. Let w = CRC_WIDTH−1 + 1.

- **Reflected form** (CRC_REFLECT = 1): the window is bits [w−1:0]. A step with data bit d is `fb = d ^ crc[0]`, then `crc = ((crc >> 1) ^ (fb ? POLY : 0)) & window`.
- **Normal form** (CRC_REFLECT = 0): the window is bits [31:32−w], left-aligned. A step is `fb = d ^ crc[31]`, then `crc = ((crc << 1) ^ (fb ? POLY : 0)) & window`.
- **Initial value:** the whole window set to 1 if CRC_INIT_ONES = 1, else 0.
- **Final XOR:** there is none in hardware. A program gets it with `mov …, ~crc`.

Changing the width does not re-mask the stored CRC until its next step, CLR or host write.

**The exit-check settings.** The toolchain computes POLY from the catalogue parameters. Each row must give the reveng catalogue's check value for the 9 bytes `"123456789"`: fed LSB first in each byte when reflected, MSB first when not, then given the final XOR:

| Catalogue name | w | POLY (hardware form) | Reflect | Init | Final XOR | Check |
| --- | --- | --- | --- | --- | --- | --- |
| CRC-5/USB | 5 | `0x14` | yes | ones | invert | `0x19` |
| CRC-16/USB | 16 | `0xA001` | yes | ones | invert | `0xB4C8` |
| CRC-32/ISO-HDLC | 32 | `0xEDB88320` | yes | ones | invert | `0xCBF43926` |
| CRC-15/CAN | 15 | `0x4599 << 17` | no | zeros | none | `0x059E` (read left-aligned: `0x059E << 17`) |
| CRC-7/MMC | 7 | `0x09 << 25` | no | zeros | none | `0x75` (`0x75 << 25`) |

The Model lane checks these values against the reveng catalogue and, for CRC-32, against `zlib.crc32`. It must not take them from this table.

## 6. Toolchain

`pgasm` gains the extensions of DESIGN §9.1:

- `in lcu, n`;
- `mov dst, crc` and `mov dst, ~crc`;
- `set lcu, imm`, with named bits accepted;
- `.page 0|1`, which places a program in a page of the 64-word IMEM;
- `.lcu …`.

The `.lcu` directive takes protocol-level parameters and outputs the register values (`LCU_CFG`, `LCU_POLY`, `LCU_RXCFG`) in the JSON configuration:

- CRC: polynomial, width, refin and refout, init;
- stuffing: N, and ones or same;
- TX and RX line codes;
- NRZI polarity and Manchester convention;
- differential TX;
- SE0 watch;
- RX pin;
- bit rate and clock, which give PERIOD in 16.4;
- resync;
- IDLE_BITS.

The rules:

- It rejects what the hardware cannot do, with a message: refin ≠ refout, an init other than 0 or all ones, a width over 32, or a PERIOD outside 2.0 to 65535.9375.
- Standard programs (`pioasm` syntax, no extensions) still assemble byte-identically to `pioasm`.
- The ISA reference documents every extension with its encoding, and the host library gains LCU register helpers.

## 7. Lanes for block 5

- **RTL:** the LCU inside `pio_block`, as specified above. It exists only when `lcu = true`, and the `lcu = false` circuit must be unchanged. The register block's LCU write port, `HWCFG` version 3, and `gen_verilog --lcu`.
  - First, an early synthesisable LCU at the shipped config for the routing trial (§9). Then the full implementation.
- **Model & tests A:**
  - the LCU in `pgsim`;
  - LCU operations in the `pio_block` and chip lockstep generators: LCU programs and configurations, RX waveforms with jitter at several PERIODs, stuffing errors, overruns, CLR in the middle of a frame;
  - the CRC tests against reveng and `zlib`;
  - LCU mutants.
- **Model & tests B:** cocotb tests on the top-level, with LCU frames decoded by independent decoders:
  - USB low-speed packets through sigrok's `usb_signalling` and `usb_packet` decoders, which check NRZI, bit stuffing and CRC5 and CRC16;
  - CAN frames through sigrok's `can` decoder;
  - an RX test that sends a frame from an encoder the lane writes from the USB and IEEE specifications, and checks the decoded bytes, ERR and IDLE.
- **ISA & tools:** the `pgasm` extensions, `.lcu` and `.page`, the ISA reference, LCU test programs (USB-like packet TX and RX, CAN TX, Manchester TX and RX), and host library helpers.
- **Flow & proofs:**
  - the routing trial (§9);
  - the LCU properties in SymbiYosys:
    - the stuffing run bound: no more than N equal bits on the wire with stuffing on;
    - decode(encode(x)) = x, through TX coded OUTs looped back into the RX chain;
    - the serial CRC equals a combinational reference CRC over the same bits;
  - re-hardening with the LCU, then the mcy configuration extended to the LCU.

The firewalls of protocols.md §7 apply unchanged. RTL workers never read `pgsim`, `hw/test/` or `test/`, and the Model, tests and tools workers never read `hw/*.ml`.

## 8. Exit check (Dec 23)

- The LCU runs in lockstep, at `pio_block` and chip level, at 3/64 with `lcu = true`, and in the CI configs. The block 4 configs still pass with `lcu = false`.
- Every row of §5 matches its catalogue check value, both in `pgsim` and through the RTL.
- The three LCU properties are proven.
- The chip with the LCU hardens: GDS, precheck, DRC and LVS pass, setup is met at typical and fast, and hold at all three corners.
- The sigrok USB and CAN decodes of the chip's own frames pass.

## 9. Routing trial and fallback order

Routing has been the binding constraint since the block 3 gate. The 3/64 chip without the LCU sits at about 46% utilisation, with Metal3 the only horizontal layer.

So the RTL lane's first deliverable is a synthesisable LCU, which need not be verified yet. The Flow lane hardens it in a trial branch at 3/64 with the current flow settings, and reports:

- utilisation;
- Metal3 use and global-route overflow;
- setup at the three corners, and hold;
- slew violations.

If the full LCU does not route or close typical-corner setup, the orchestrator applies cuts in this order, re-trialling after each:

1. Narrow PERIOD to 12.4 bits (the slowest bit rate becomes about 14.6 kbit/s at 60 MHz) and the idle count to 16 bits.
2. Drop Manchester RX (10BASE-T RX is Tier 2). RX_CODE = 2 then behaves as NRZ, and HWCFG documents the cut.
3. Fit the LCU to SMs 0 and 1 only. HWCFG reports it, and USB then needs a different SM plan.

Each cut is a parameter of the RTL, not a rewrite, and the contract is updated before the cut is made.

## 10. Rulings in this contract

These differ from DESIGN §10 or add to it. They are logged in [ai-usage.md](ai-usage.md).

1. **The LCU registers live inside `pio_block`.** The host writes them through one shared port, so the register block sends 38 wires instead of about 240 (§3).
2. **The enable bits are written only by `set lcu`.** They are visible in `LCU_CFG`[27:24], and the host sets them with a forced `set lcu`.
3. **A coded OUT that sends a stuff bit never stalls and never shifts the OSR** (§4.4). For autopull it counts as a non-OUT tick, so it may refill. Without this rule, a packet whose last data bits complete a run could not send its final stuff bit when the OSR and the TX FIFO are empty, and a refill could shift a bit's timing.
4. **Virtual pin 28, STUFF_DUE**, so that a program can send that final stuff bit (§4.7).
5. **The RX input uses the engine's own input path**, with the same registers and synchronisers as `in pins` (engine.md R1). No new synchronisers are added.
6. **Staging overrun drops the bit and sets ERR** (§4.6). DESIGN did not say what happens.
7. **SM_RESTART and the FIFO flush leave the LCU alone.** Only CLR resets it.
8. **DPLL arithmetic** (§4.6): the sample is taken at the first cycle with phase ≥ PERIOD/2 after a bit start. Manchester accepts an edge when 64·T > 3·PERIOD and declares a violation when 64·T ≥ 5·PERIOD. These are the ¾ and 1¼ of DESIGN, in integers.
9. **A raw `out pins, 1` also feeds the TX CRC** when CRC_EN = 1 and CRC_DIR = 0 (§4.4), so SPI-style links such as SD cards get the CRC without the line coder.
