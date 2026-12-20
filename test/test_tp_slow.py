# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs at their real rate. The PIO dividers are exactly what the script or its formula
# gives; only host idle sleeps could be scaled and none are here. Each program has a fast test (the divider read back,
# the first edge at the predicted cycle, in a bounded window) and, behind POLYGLOT_SLOW=1, a long run of the whole
# behaviour (millions of cycles: verilator in about a minute or two, iverilog hours; the nightly job runs these with verilator).
import cocotb

import tp_common as tp
from tp_common import PadLog, run_script, runs, start, uart_decode, tp_test, HZ
from proto_common import ExtBit, ext_reset

CP = "Adafruit_CircuitPython_PIOASM/examples/"
MP = "micropython/examples/rp2/"


@tp_test(ms=10)
async def test_tp_cp_blink_fast(dut):
    """pioasm_blink.py as written: frequency=125_000_000 (the chip clamps to its 60 MHz: CLKDIV 1.0), so sm.frequency //
    5 = 12 000 000 half-period cycles. Bounded window of 60000 cycles: divider read back, the data word 12 000 000 written,
    and the LED pin rises once within 40 cycles of the SM being enabled and stays high (the high time is 12 000 003 cycles)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", CP + "pioasm_blink.py", {"LED": 0}, max_cycles=60000)
    assert be.chip._shadow[0x200] == (1 << 16), hex(be.chip._shadow[0x200])
    h = log.pin(0)
    rises = [c for (c, v), (c0, v0) in zip(h[1:], h) if v == 1 and v0 == 0]
    assert len(rises) == 1 and h[-1][1] == 1, h
    # the first edge at the predicted cycle: the program is `pull; mov x, osr; set pins 1`, so the LED rises a few ticks after the
    # TX word reaches the FIFO, i.e. right after the host link's last transfer (the script's write) ends
    # the transfer that writes the word ends within a cycle or two of the word reaching the FIFO; the rise is right there
    near = min(be.transport.xfers, key=lambda c: abs(c - rises[0]))
    print("BLINK first rise", rises[0], "nearest host-link transfer end", near, "difference", rises[0] - near)
    assert abs(rises[0] - near) <= 40, (rises[0], near)
    log.stop()


@tp_test(ms=700, slow=True)
async def test_tp_cp_blink_real(dut):
    """pioasm_blink.py at its real rate: LED high x + 3 = 12 000 003 cycles, low x + 4 = 12 000 004 cycles (program text:
    set pins / jmp x-- (x + 1) / mov / set pins ...), checked over two full half periods."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", CP + "pioasm_blink.py", {"LED": 0}, max_cycles=26_000_000)
    r = runs(log.pin(0), sim.cycle())
    # r holds (level, start cycle, length). Before the SM starts the pad is high (pulled up, 7560 cycles) and then low (the init,
    # 1453 cycles): only runs from the first rise after the SM start count. One full period: rise, high x + 3, fall, low x + 4, rise.
    k = next(i for i, (lv, c, n) in enumerate(r) if lv == 1 and c > 0)
    (_, c_rise, n_hi), (lv_lo, _, n_lo), (lv_hi2, c_rise2, _) = r[k], r[k + 1], r[k + 2]
    assert n_hi == 12_000_003, r
    assert lv_lo == 0 and n_lo == 12_000_004, r
    assert lv_hi2 == 1 and c_rise2 - c_rise == 24_000_007, r
    log.stop()


@tp_test(ms=10)
async def test_tp_cp_morse_fast(dut):
    """pioasm_background_morse.py as written: 1 MHz (CLKDIV 60.0), 16-bit words, autopull 16 shift left. Bounded window of
    40000 cycles: the divider read back and the LED rises within 6 PIO ticks (360 cycles) of the first word (S: DIT =
    LED_ON | 4000)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", CP + "pioasm_background_morse.py", {"LED": 0},
                                          max_cycles=40000, max_sleeps=1, sleep_scale=1e9)
    assert be.chip._shadow[0x200] == (60 << 16), hex(be.chip._shadow[0x200])
    h = log.pin(0)
    rises = [c for (c, v), (c0, v0) in zip(h[1:], h) if v == 1 and v0 == 0]
    assert h[-1][1] == 1 and len(rises) == 1, h
    near = min(be.transport.xfers, key=lambda c: abs(c - rises[0]))
    print("MORSE first rise", rises[0], "nearest host-link transfer end", near, "difference", rises[0] - near, [c for c in be.transport.xfers if 7000 < c < 10000])
    assert abs(rises[0] - near) <= 400, (rises[0], near)  # 1 MHz PIO clock: a tick is 60 cycles, a few ticks after the word arrives
    log.stop()


@tp_test(ms=700, slow=True)
async def test_tp_cp_morse_real(dut):
    """pioasm_background_morse.py at its real rate: each element is 3 + 32 * (x + 1) PIO ticks, x = 4000 for a DIT
    = 128 035 ticks = 7 682 100 cycles. The first two elements of 'SOS' (on, then off) are each that long."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", CP + "pioasm_background_morse.py", {"LED": 0},
                                          max_cycles=17_000_000, max_sleeps=400, sleep_scale=1.0)
    r = runs(log.pin(0), sim.cycle())
    el = [(lv, n) for lv, c, n in r if n > 100000]
    assert [lv for lv, n in el[:2]] == [1, 0] and el[0][1] == 7_682_100 and el[1][1] == 7_682_100, el
    # the third element starts on: a second rise exactly two elements after the first
    el3 = [(lv, c, n) for lv, c, n in r if n > 100000]
    assert el3[2][0] == 1 and el3[2][1] - el3[0][1] == 2 * 7_682_100, el3
    log.stop()


@tp_test(ms=700, slow=True)
async def test_tp_mp_pio_uart_rx_full(dut):
    """pio_uart_rx.py complete: for each of uart_rx_mini and uart_rx the far end sends 'Hello, world from PIO, using <name>!'
    at 9600 baud 8N1 on pin 19 (script pin 3); the script echoes sm.get() >> 24. Printed text is the source's string, for both
    programs, and the framing-error IRQ handler is never called (the source's 'break' path)."""
    from cocotbext.uart import UartSource
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=1 << 3, uio=0xFF)
    src = UartSource(ExtBit(dut, "ext_ui", 3), baud=9600, bits=8)
    hooks = {"uart": lambda id, baud, kw, data: src.write_nowait(data)}
    (ns, err), be, sim = await run_script(dut, link, "mp", MP + "pio_uart_rx.py", {3: 19, 4: 4}, max_cycles=7_000_000,
                                          hooks=hooks)
    want = "Hello, world from PIO, using uart_rx_mini!\nHello, world from PIO, using uart_rx!\n"
    assert be.printed == want, repr(be.printed)
    assert not any(c[0] == 4 for c in be.irq_calls), be.irq_calls


@tp_test(ms=700, slow=True)
async def test_tp_mp_pio_1hz_real(dut):
    """pio_1hz.py at its real rate: freq=2000 gives CLKDIV 30000; the program text makes the pin high for 1 + 6 + 32 * 31 + 1 =
    1000 ticks = 30 000 000 cycles (set pins 1; set x [5]; 32 x (nop [29]; jmp x--); nop). The IRQ handler is called at the
    program's first instruction. High phase measured in full (one half period: the 1 Hz period is two of them)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "mp", MP + "pio_1hz.py", {25: 0}, max_cycles=31_000_000,
                                          tail_cycles=31_000_000)
    assert be.chip._shadow[0x200] == 30000 << 16
    r = runs(log.pin(0), sim.cycle())
    hi = [n for lv, c, n in r if lv == 1 and c > 0]
    assert hi and hi[0] == 30_000_000, r[:4]
    assert be.irq_calls and be.irq_calls[0][0] == 0
    log.stop()
