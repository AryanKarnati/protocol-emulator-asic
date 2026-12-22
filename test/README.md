# Polyglot tests

The cocotb testbench for the Tiny Tapeout project. `tb.v` instantiates `tt_um_aryankarnati_polyglot` (in `src/project.v`). The RTL simulation also compiles `src/polyglot.v`, which is generated from `hw/`.

`test.py` tests the block 3 chip as [docs/chip.md](../docs/chip.md) specifies it, through the top-level pins only. The host is a `cocotbext-spi` SPI master (mode 0, MSB first, pinned in `requirements.txt`), so the framing is not written by the project's own code. The PIO programs are assembled with the official pioasm, and their words are in `test.py`. `tb.v` exposes the SPI pins as plain regs, and resolves the uio pads (open-drain and pull-ups).

`GATES=yes make` runs a short subset (`GL_SUBSET` in `test.py`: ID and HWCFG, SCRATCH, one program run, a program with EXT written (IMEM depth 32), the SM3 absent test, one RX burst at clk/4, and the two reset tests). The full suite runs at RTL only, in CI.

`pio_block_reset/` is a cocotb test of the generated `pio_block`, run on its own (see `.github/workflows/pio_reset.yaml`).

`test_debug.py` holds the block 4 directed tests of HALT, STEP (`DBG_CTRL`) and `PAD_INV` (engine.md section 10, chip.md 8.1 and 9.2).

`test_proto_*.py` are the protocol tests of [docs/protocols.md](../docs/protocols.md) section 5. Each loads its program over the host link (`proto_common.py`) and checks the protocol at a far end nobody on this project wrote: `cocotbext-uart`, `cocotbext-i2c`, `cocotbext-spi`, and for WS2812 a decoder written from the WS2812B datasheet table. The `uio` I2C lines are open-drain (a wired AND of the chip's pad and the far end, with a pull-up in `tb.v`). `ws2812` also goes to sigrok's `rgb_led_ws281x` decoder.

Protocol tests marked for sigrok are decoded by `sigrok-cli` (`sigrok_check.py`). Each runs alone, with `PROTO=1`, which dumps the testbench's own signals to a VCD. Run them with:

```sh
make proto-sigrok
```

Each test checks the chip on its own pins in Python first (the bytes, the bit time and SCK/SCL period measured on the pin, and the frame grid). The rate checks allow 2% on the median period, but for UART the frame-grid check is the binding limit: it is stricter than 2% (a 1.5% bit-time error fails at the stop bit of byte 1); the sigrok decode is a second, independent decoder on the same waveform. A decode lists the annotation classes it checks: `uart` rx-data and rx-warnings (no frame error), `spi` mosi-data and miso-data (per mode, with `cpol` and `cpha`), and `i2c` start, address, ack, nack, stop and data.

Two decodes are stimulus checks, not chip checks. `test_uart_rx_115200` decodes the far end's own `UartSource` waveform on pin 19 (rx-data), and `test_spi_target_mode0_1mhz` decodes the far end's MOSI from its `SpiMaster` (mosi-data, pin 17). They confirm the far end's waveform and the decoder, and they say nothing about the chip beyond what the Python assertions in the same tests check. The other decodes read the chip's own pins.

Without sigrok-cli the decode is skipped with a message. Set `REQUIRE_SIGROK=1` to make a missing sigrok-cli an error (CI does). `SIGROK_CLI` names a binary, and otherwise `sigrok-cli` on `PATH` or `~/.local/sigrok/sigrok-cli` is used. CI installs it with `apt-get install sigrok-cli`.
Without root: `apt-get download` the Ubuntu 24.04 `sigrok-cli` and `libsigrok*`/`libsigrokdecode*` debs, `dpkg -x` each into `~/.local/sigrok`, and put a wrapper that sets `LD_LIBRARY_PATH` to `~/.local/sigrok/usr/lib/x86_64-linux-gnu` and `SIGROKDECODE_DIR` to `~/.local/sigrok/usr/share/libsigrokdecode/decoders` on `PATH` (as `~/.local/polyglot-bin/sigrok-cli` does).

The gate-level subset for protocol tests is `GL_PROTO_SUBSET` in `proto_common.py` (one test per family). `GATES=yes make` runs those, and the `GL_SUBSET` of `test.py`.

## Block 6 checks: USB low speed and 10BASE-T (tests lane B, phase 1)

- `usb_ls.py` is a USB low-speed host bus-functional model with no simulator dependency: the
  encoder (sync, PID, NRZI, bit stuffing from the sync on, EOP, CRC5 for tokens, CRC16 for data)
  and a decoder that runs the reverse steps. Written from USB 2.0 chapters 7 and 8, checked against
  the spec text (orchestrator/specs/usb_20.txt): the section numbers in the module header are the
  ones the text gives. The response window is 2 to 6.5 bit times (7.1.18.1) and the device timeout
  window is 16 to 18 bit times (7.1.19.1), both in `test_proto_usb_host.py`.
- `test_proto_usb_host.py` drives D+ and D- through the pad vector (the pull-up on D- is
  modelled, so an undriven bus idles at J). It decodes the chip's `lcu_usb_tx` packets with
  the decoder, sends DATA packets to `lcu_usb_rx` and checks the CRC residue and the EOP word,
  and times out a token with no device. Three of these are decoded by sigrok-cli
  (`usb_signalling`, `usb_packet`) in `make proto-sigrok`.
- `eth10.py` is a 10BASE-T receiver model with no simulator dependency: Manchester decode with
  the IEEE 802.3 polarity (1 is low then high, as Wikipedia states the 802.3 convention;
  the standard was not available, so no subclause is cited and the numbers are unverified), SFD search, FCS by `zlib.crc32`, Ethernet II, IPv4 header
  checksum, UDP, and link-pulse and idle measurements.
- `test_proto_eth.py` checks the model with a synthetic UDP broadcast frame and a bad FCS, and
  decodes the frame `programs/lcu_manch_tx` sends on pin 11 (1 Mbit/s here: no 10 Mbit/s
  transmitter exists yet). The pin is single-ended, so TD- is taken as its complement.

## Block 7 checks (tests lane B): sigrok decoders, citations, 1-Wire, JTAG, SWD

**sigrok builds.** sigrok-cli 0.7.2 with libsigrok 0.5.2 and libsigrokdecode 0.5.3/6:1:2
(Ubuntu 24.04 debs, `~/.local/sigrok`, via `polyglot-bin/sigrok-cli`). Decoder sources used as
evidence (sha256 of `pd.py`): dmx512 `58dc6746...395364`, ps2 `a9e76649...300aea8`, uart
`51a29d0e...e97da62`.

**DMX512 slots: decoded by uart, not dmx512.** On the model's packet (break 100 us, MAB 12 us,
start code 0x00, data 0xA5 0x5A 0x01) the uart decoder (250 kbit/s, 8 data bits, no parity, LSB
first, idle high) reads `00 A5 5A 01`, the model's slots, and the model's own receiver agrees. The
dmx512 decoder reports each data slot one bit late (0x55 as 0xAA, 0xA5 as 0xD2). Its source samples
each slot at `run_start + (bit + 1) * skip_per_bit` (pd.py, READ BYTE, lines 107 to 113), one bit
period after the start of the bit it is reading. That matches the shift; it was not separately
proven by instrumenting the decoder. dmx512 is still used for the break, MAB and start-code checks,
which agree. The uart `stop_bits` option accepts 0.0, 0.5, 1.0 and 1.5 in the list sigrok prints;
the test uses 1.0 (the start-bit edge is all the decoder needs). 2 stop bits gave the same output.
Test: `test_bus_models.DmxCheck.test_slot_values_by_uart_decode`.

**PS/2 back-to-back frames: a decoder limit, per-slice decodes are exact.** A capture of two frames
with two flush pulses after each (0x1C, then 0xF0 after an idle gap) decodes exactly in one run. The
limit shows when a frame's start bit falls on the first clock edge after the previous frame's stop bit
(no clock pulse between them): sigrok reads `0 0 0 0 1 1 1 1 1 1 1` for 0xF0 where the frame is
`0 0 0 0 0 1 1 1 1 1 1`. The ps2 decoder emits a word on the first falling edge after its 11th bit
and discards that edge (pd.py, lines 85 to 93 and 115), so a frame that starts on that edge loses its
start bit. The model's receiver reads both frames. The test cuts each frame from the capture at the
idle gap (`bus_models.cut_wave`) and decodes it alone; every slice decodes exactly.

**Expected failures: none.** The two `expectedFailure` tests are replaced by the two checks above.

**tb.v CAN latch.** `can_tx_seen` (the pin 11 pad's first TX, which sets the bus recessive until then)
was never cleared, so a CAN test's bus level depended on earlier tests. `proto_common.start()` now
pulses `can_tx_clr` before each protocol test; the latch is cleared there. Gate runs: see the report.

**Citations, and what could not be verified.** Clause numbers were removed from the code comments
and replaced with topic names. The sources were not reachable from this lane:
- ANSI E1.11 (DMX512-A, tsp.esta.org): HTTP 403 to WebFetch. The transmitter minimums (break, MAB,
  slot) of E1.11's timing table are not verified. The chip-side DMX model (`dmx_packet_wave`) uses a
  100 us break and a 12 us MAB, above the receiver minimums of 88 us and 8 us the code had from
  memory. The table reference is not given.
- Analog Devices / Maxim AN126 (1-Wire standard-speed slots): the fetch timed out. The reset low
  (480 to 500 us), write-1 low (6 us), write-0 low (60 us), read low (6 us), sample time and the
  slot minimum (60 us) are from memory, and the `owire` program's NOTES cite the same values.
  `test_prog_owire.test_owire_slot_timing` checks the chip against them.
- DS18B20 datasheet (1-Wire timing table): the fetch timed out. Not checked.
- ARM IHI 0031 (ADIv5 SWD): developer.arm.com redirects to support.arm.com, whose page gives the
  title only (ADIv5.0 to ADIv5.2); no clause text. The request byte values (DPIDR read 0xA5, CTRL/STAT
  write 0xA9), the ACK encodings (OK 001, WAIT 010, FAULT 100 read LSB first), the 56-clock line
  reset and the 0xE79E switch are from memory; the program's NOTES give the same values. The
  request address fields were checked by hand (A[2:3] are address bits 2 and 3, found and fixed in
  `bus_models.swd_request_bits`).
- IEEE 1149.1 (JTAG): not free, and not opened here. Only topics are cited (TAP state machine, IR
  capture 0001, BYPASS, IDCODE). The TAP state table is from memory.
- Bosch CAN 2.0 Part A and ISO 11898-1 (CAN): not opened in this session. Topics only.
- The PS/2 device clock range (10 to 16.7 kHz) and frame layout are from a public description, not
  the IBM technical reference.

**1-Wire, JTAG and SWD end to end (phase 2 part A).** `test_prog_owire.py`, `test_prog_jtag.py`,
`test_prog_swd.py` run the programs of `programs/owire`, `programs/jtag` and `programs/swd` on
`src/polyglot.v`, against `bus_models.OneWireSlave`, `JtagTap` and `SwdPhy` (reactive models on the
pads, changing their inputs only at falling clk edges). `prog_load.py` loads a program's words and
its pgsim register config at page 0. The host sequences follow the programs' NOTES; the programs'
`host.py` runs on MicroPython and against `polyglot`, so it was mirrored, not run. Pads the program
does not drive: JTAG pins 1 to 3 are set as outputs with the forced instruction 0xE087 (the host does
this at init); SWD sets its own directions in each phase.

**Block 7 sources (phase 2 part B, fix round 1).** Every number in the block 7 modules is labelled in
its header or here as one of:
- **primary**: fetched from the standard or datasheet, with URL and section. None of the primaries
  was fetched in this round (see the attempts below), so no number is labelled primary.
- **secondary**: from a named secondary source (named here, not opened as a primary).
- **from memory**: unverified; the number is the test's own choice or was recalled.

Fetch attempts this round: DS18B20 datasheet (analog.com PDF) and Maxim/Analog AN126 (analog.com):
both timed out (WebFetch, 30 s). ESTA E1.11 (tsp.esta.org): HTTP 403 earlier. ARM IHI 0031: landing
page only. IEEE 1149.1: not free. Bosch CAN 2.0 and ISO 11898-1: not opened.

The modules and their numbers:
- `test_prog_dmx512.py`: break 92 us (transmitter minimum) and the break-to-break 1204 us minimum:
  secondary (OpenLighting DMX wiki, Microchip PIC DMX application note; ESTA text not reachable). MAB
  12 us transmitter minimum: secondary (the same two). Slot 44 us (11 bits at 4 us): from the
  program's NOTES. The MAB regression value 12.5 us (50 ticks) is the program's measured pin value:
  regression only, not a spec value. Break 96.5 us: the program's value (386 ticks), regression only.
  The 1 s break-to-break bound is the test's own choice (from memory).
- `test_prog_can.py` and `can_node.py`: bit timing from the program's NOTES (125 and 500 kbit/s); the
  ACK tolerance (0.1 bit, 12 cycles at 500 kbit/s) is derived from the oscillator tolerance
  (1.58 %) times the longest edge-free run (6 bits), from memory. CAN 2.0A frame layout, CRC-15 polynomial
  0x4599 and CRC-15 known answer 0x059E for "123456789": from memory (Bosch CAN 2.0 not opened).
  Frame layout and CRC checks use the ST_* flags of `sw/host/can.py`.
- `test_prog_ps2.py`: device clock range (10 to 16.7 kHz), frame layout, host inhibit of at least
  100 us, request-to-send and ACK: secondary, the Chapweske PS/2 page (burtonsys.com), fetched and
  verified in an earlier round. Command replies (0xFF, 0xEE, 0xFE) and the resend rule (0xFE sends the
  last byte the device sent): from memory; the page does not cover the command set.
- `test_prog_swd.py`: request byte values (DPIDR read 0xA5, CTRL/STAT read 0x8D), the ACK encodings and
  the 0xE79E switch: from memory (ARM IHI 0031 page gave the title only). The host bit sequences come
  from `programs/swd/host.py` (Swd) run through the bridge; the target model is `bus_models.SwdPhy`.
- `test_prog_jtag.py`: TCK period 6 x clkdiv and TDO delay 5 to 25 ns plus pad: from the program's NOTES
  and the task's realism rules (from memory). The TAP table (16 states, both TMS values) and IDCODE
  0x11234157: from memory (IEEE 1149.1 not opened). Pause-DR and Exit2-DR paths: from the same table.
- `test_prog_owire.py`: standard-speed 1-Wire slot and presence timings (reset low 480 us, presence
  sample 60 to 75 us, write-1 low 6 us, write-0 low 60 us, read low 6 us, sample 13 us, slot 60 us): from
  memory (AN126 and DS18B20 not opened). The presence and read variants (15 us, 60 us, 240 us) are the
  test's own stimuli.

Unverified items are listed in the sources note above. A failing test stays failing (no expected
failures) and is reported with stimulus and values.

## Host bridge and USB device tests (block 6, phase 2)

- `host_bridge.py` runs the real host library (`sw/host/polyglot.py`, `usbdev.py`) unmodified
  against the chip's SPI link. `LinkTransport.xfer` runs one SPI frame on test.py's `Link`; the
  library runs in a cocotb bridge thread (`run_on_host`). In cocotb 2.0.1 `bridge` and `resume`
  are not top-level exports, so they are imported from `cocotb._bridge`.
- `test_host_bridge.py`: self-test. The pgasm JSON of ws2812 (`programs/ws2812/ws2812.json`,
  name `ws2812`) is loaded through the library; the pixel is checked on pin 13.
- `test_eth_bridge.py`: the real `ethernet.py` `send()` and `burst_send()` over the bridge at clk/4,
  four back-to-back frames (82, 84, 85, 88 bytes), decoded from the wire and checked against the
  standards. `test_eth_bridge_burst_back_to_back` runs; `send()` and `min_room=6` are skipped
  (`SKIP_SEND`, `SKIP_ROOM6`), see the paragraph below.
- `test_proto_usb_dev.py`: the USB device (`programs/usb_dev`) with `usbdev.py` as the firmware
  and the `LsBus` BFM as the host. Checks SETUP ACK timing, NAK, OUT ACK, silence for other
  address, endpoint, bad CRC5 and bad CRC16, keep-alive, and enumeration. All nine pass on RTL
  (the SETUP split across two `read_packets` passes is fixed on main).
- `test_reset_path.py`: the rst_n path (chip.md 6.1, 6.6, 9.2, 10). PAD_OD and PAD_INV at reset
  on the cycle rst_n falls and after release; the release edge with CS_N low: a dropped rise
  (slot 2) and a counted rise (slot 3), each followed by a SCRATCH write frame.
- `test_eth_diff.py` with `eth_diff_host.py` and `eth_diff_serve.py`: the Ethernet link
  differential (step 4). The same host code (`micro`: one transaction of each kind; `burst`:
  `burst_send` of two 82-byte frames) runs on the RTL through the bridge and on
  `pgsim chip-serve` through `SimTransport` (`sck_half` 2, `cs_setup` 2, `cs_gap` 2). The RTL
  side prints `ETH_DIFF_RTL`, the chip-serve side (`eth_diff_serve.py PGSIM_CLI micro|burst`)
  prints `ETH_DIFF_SERVE`. Clock units differ (rising edges vs chip-serve cycles).
  `test_eth_bridge.py`: the same host code on the wire, through `fast_link.py`. `FastLink` drives
  the pins with exact timing (cs_setup + 8 * bytes * 2 * sck_half + cs_gap); the cocotbext master
  of test.py adds a full SCK period before and after each byte, which made bursts underrun. The
  default `burst_send` test passes (four frames decoded). `send()` and `min_room=6` stay skipped
  (`SKIP_SEND`, `SKIP_ROOM6`): both TXSTALL on frame 0 on the RTL and on chip-serve, with the same
  transactions and FLEVEL values, so the limit is in the host library's round sizes, not the chip.
- `fast_link.py`: the link master for the bridge runs, at the chip-serve timing model. cs_setup
  must be at least 3 (chip.md section 6, H-CS), cs_gap at least 2.

## COVERAGE_VCD (block 6 ruling 3)

```sh
make COVERAGE_VCD=1
```

Each chip test (every test that calls `test.start`) writes `test/cov_vcd/<test>.vcd`. Signals:

- inputs, unchanged identifiers: `clk`, `rst_n`, `ena`, `ui_in`, `uio_in` of `tt_um_aryankarnati_polyglot`;
- outputs, with an `out_` prefix so they stay apart: `out_uo_out`, `out_uio_out`, `out_uio_oe`.

Sampling: one sample per edge of `clk` (both rising and falling), taken in the cocotb `ReadOnly`
phase of that simulation time step, after the edge and after the testbench's writes of that step.
So inputs and outputs in one sample are the values the chip sees and drives at that edge. The
first sample is the first rising edge seen after the recorder starts, at timestamp 0 (clk = 1).
Timestamps are ps from that edge. Values with X or Z are written as 0.

`$comment edge_aligned_inputs=N $end` in the header counts the changes of the test-driven inputs
`rst_n`, `ena`, `ui_in` and the far-end level `ext_uio` that are first seen in a sample where clk is 1,
excluding t = 0 (one count per signal per sample). It is an upper bound on the changes at a rising
edge: a change made in the middle of a low phase is first seen at the next rising-edge sample and
counts too (the checker's count for `test_uart_rx_115200` was 9, against 27 here). A change at a rising-edge timestamp is the case
a replay can order differently. `$comment edge_feedback=M $end` counts the `uio_in` changes at a
rising edge with `ext_uio` unchanged: they come from the chip's own pad outputs through tb.v
(`uio_in` is `uio_out` where `uio_oe` is 1, ANDed with `ext_uio`), which the chip cannot sample at
that edge, and they are reported apart.

Accepted edge-aligned writes: an edge-aligned test-driven write (rst_n, ena, ui_in, ext_uio) is
accepted when the recording's Verilator replay matches its outputs, since Verilator schedules
independently and agreement shows the ordering did not change behaviour. At 88cd5fa, 65 of the 139
recordings have `edge_aligned_inputs` > 0. Moving the remaining BFMs (the Link master, ExtBit and
the far ends) to one falling-edge writer is backlog, not a block 6 gate.

Determinism: a plain-SPI test (`test_id_hwcfg`, no bridge) records byte-identical files on two runs.
A test that drives the library through the host bridge (`host_bridge.py`) does not: the bridge
thread sends each SPI frame to the simulator in real time, so a frame can start one cycle later
on one run (the input `ui_in` SPI lines move by a sample; observed in
`test_host_bridge_ws2812_runs_through_library`). Such files are not byte-reproducible and should
not be used as a golden replay.

The VCD is written by `cov_vcd.py`, not by the simulator. The Flow & proofs lane replays the files
in Verilator for toggle coverage. Off by default; without the variable nothing is recorded and the
runs are unchanged. Tests that never start the chip (the encoder and the synthetic receiver checks)
record nothing. The files are git-ignored.

## Setup

Install the Python packages:

```sh
pip install -r requirements.txt
```

Install Icarus Verilog (`iverilog` and `vvp`).

If you use the OSS CAD Suite, use wrappers for `iverilog` and `vvp` that don't set `PYTHONHOME`, and put them first on `PATH`. The suite's own environment can break cocotb's Python.

On this machine (WSL2, OSS CAD Suite `vvp`) the simulator loads its own `libexpat`, which breaks cocotb's embedded libpython. Run the suite with the system copy preloaded:

```sh
LD_PRELOAD=/lib/x86_64-linux-gnu/libexpat.so.1 make -B
```

The test suite is not changed for this; the variable only picks which `libexpat` the simulator loads (commit b182fcb has the same setting for the mutation runs).

## RTL simulation

```sh
make -B
```

This writes `results.xml` and `tb.fst`. Check the results with:

```sh
python -m cocotb_tools.check_results results.xml
```

## Gate-level simulation

First harden the design. Copy the post-PnR netlist `runs/wokwi/results/final/verilog/gl/tt_um_aryankarnati_polyglot.v` to `test/gate_level_netlist.v`, then run:

```sh
make -B GATES=yes
```

The `PDK_ROOT` variable must point at the PDK install. CI copies the netlist from the GDS job itself.

## Waveforms

The simulation writes `tb.fst`. View it with GTKWave:

```sh
gtkwave tb.fst tb.gtkw
```

Or with Surfer:

```sh
surfer tb.fst
```

To write VCD instead of FST, run `make -B FST=` and change `$dumpfile` in `tb.v` to `tb.vcd`.
