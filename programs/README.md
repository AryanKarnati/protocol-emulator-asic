# programs/: protocol program library

One directory per protocol (DESIGN.md §16, §18). Each holds:

| File | What it is |
| --- | --- |
| `<name>.pio` | PIO source, unmodified from its upstream file (licence header kept) |
| `<name>.pioasm.json` | JSON written by the official pioasm 2.3.1 from `<name>.pio` (the oracle) |
| `<name>.json` | JSON written by pgasm from `<name>.pio`. The test requires it to equal `<name>.pioasm.json` |
| `<name>.config.json` | Fixed register configuration for pgsim (clock divider, pins, shift settings) |
| `<name>.trace` | Expected trace: pgsim `--trace` output, one line per sysclk cycle |
| `NOTES.md` | Source and tag, the stimulus, what the trace should show, and the hand check |
| `dune` | The tests (below) |

`LICENSE.pico-examples.TXT` is the upstream licence (BSD-3-Clause) for the pico-examples programs.

## Programs

| Directory | Upstream | Pins (program) and divider | Notes |
| --- | --- | --- | --- |
| `uart_tx/` | `pico-examples/pio/uart_tx/uart_tx.pio`, tag `sdk-2.3.1` | TX 12; 60 MHz / (8 × baud) | 8n1 transmit. Trace at 1 Mbaud |
| `uart_rx/` | `pico-examples/pio/uart_rx/uart_rx.pio`, tag `sdk-2.3.1` | RX 19; as `uart_tx` | Program `uart_rx`. `uart_rx_mini` is in the file, not tested. Framing errors raise IRQ 4 |
| `spi/` | `pico-examples/pio/spi/spi.pio`, tag `sdk-2.3.1` | SCK 8, MOSI 9, MISO 16; 60 MHz / (4 × f_SCK) | Programs `spi_cpha0`, `spi_cpha1`. CPOL 1 is PAD_INV (HWCFG 2). The `*_cs` programs are in the file, not tested |
| `i2c/` | `pico-examples/pio/i2c/i2c.pio`, tag `sdk-2.3.1` | SDA 0, SCL 1; 60 MHz / (32 × f_SCL) | Program `i2c`. `set_scl_sda` is the table sent through the FIFO. OE_INV is PAD_INV (HWCFG 2) |
| `ws2812/` | `pico-examples/pio/ws2812/ws2812.pio`, tag `sdk-2.3.1` | DATA 13; 60 MHz / (800 kHz × 10) = 7.5 | Program `ws2812`. `ws2812_parallel` is in the file, not tested |
| `logic_analyser/` | own, after `pico-examples/pio/logic_analyser/logic_analyser.c` | capture 16 to 19, trigger 16; divider 1 | The one-instruction `in pins, 4` that the C code builds at run time |
| `spi_target/` | own (not from pico-examples) | SCK 16, MOSI 17, CS_N 18, MISO 10; divider 1 | SPI mode 0 target, one SM, 16 words. Has `host.py` (self-test on `pgsim chip-serve`). See its NOTES.md for the one-byte TX prefetch and the 5 MHz limit |
| `i2c_target/` | own (not from pico-examples) | SDA 2, SCL 3; divider 1 | I2C 7-bit target, one SM, 32 words (the full IMEM). The host decides each byte's ACK and next state by a word per byte. Has `host.py` (register-file target; self-test on `pgsim chip-serve`). START and repeated START are marked to the host in RX. See its NOTES.md for the word format and the hold deviation from UM10204 |

The upstream commit is `0d62f75bafc2c8120d3276c3343d1a9195e909e9` (see `sw/pgasm/test/corpus/MANIFEST.md`).
The pins and dividers are protocols.md section 3.

Each program directory has the block 2 layout (`<name>.pio`, `.pioasm.json`, `.json`, `.config.json`,
`.trace`, `NOTES.md`, `dune`) and, from block 4, a `host.py` for MicroPython and a PC. Programs with two
or more programs in one `.pio` keep the whole file in the JSON and name the tested program in the
config and the trace (`spi_cpha0`, `spi_cpha1`, `i2c`, `ws2812`, `uart_rx`).

`uart_tx` and `ws2812` were updated in block 4 to the section 3 pins and dividers, and their traces
were regenerated (see their `NOTES.md`).

## Tests

`dune test --root .` runs, for each program:

1. pgasm assembles `<name>.pio`, and the output equals `<name>.json`.
2. `<name>.json` equals `<name>.pioasm.json`, the official pioasm 2.3.1 output.
3. pgsim (`sw/pgsim/cli/pgsim_cli.exe`), with `<name>.config.json` and the stimulus in `NOTES.md`,
   gives output equal to `<name>.trace`.

The official pioasm is not run during the tests. Its output is committed as `<name>.pioasm.json`.
To regenerate it, run `~/.cache/polyglot/pioasm-build/pioasm -o json <name>.pio <name>.pioasm.json`.

To update an expected file after a deliberate change, copy the new output from
`_build/default/programs/<name>/<name>.actual.trace` (or `.actual.json`) over the committed file, and
review the diff by hand against NOTES.md.

## Host scripts

Each program's `host.py` loads the program and configures the SM and pins as the pico-examples C init
does, and offers the C helper functions. The FIFO word formats and every deviation from the C code are in
the program's `NOTES.md`. They run on MicroPython with `sw/host/polyglot.py`, and on a PC against
`pgsim chip-serve`. The tests are in `sw/host/test/` (`test_prog_*.py`).

Third-party programs from three pinned code bases (pico-extras, Adafruit_CircuitPython_PIOASM, MicroPython), run unmodified, are in `third_party/` and reported in [docs/third_party.md](../docs/third_party.md).
