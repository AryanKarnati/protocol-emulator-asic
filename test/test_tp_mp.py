# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: MicroPython v1.29.0 examples/rp2/*.py, run unmodified through mp_shim
# (the real ports/rp2/modules/rp2.py assembles every program) and the chip binding. pwm_fade.py is not PIO and is
# excluded. Expected values come from each script's own source and comments.
import cocotb
from cocotb.triggers import ClockCycles, Edge

import tp_common as tp
from tp_common import (PadLog, run_script, runs, start, uart_decode, ws2812_frames, bits_to_bytes, SLOW, HZ,
                       CLK_PERIOD_PS)
from proto_common import ExtBit, ext_reset
from tp_common import tp_test
import test_tp_cp_proto as cpp

EX = "micropython/examples/rp2/"


def tol(n, want, t=3):
    return abs(n - want) <= t


@tp_test(ms=40)
async def test_tp_mp_pio_1hz(dut):
    """pio_1hz.py at real rate, bounded window: freq=2000 gives CLKDIV 30000 (60 MHz / 2000). `irq(rel(0))` runs
    first, so the IRQ handler is called within a few ticks, and `set pins 1` one tick later: the pin rises about 1
    tick (30000 cycles) after the SM starts and stays high (the high phase is 1000 ticks = 30 M cycles; see the
    POLYGLOT_SLOW test)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_1hz.py", {25: 0}, max_cycles=150000,
                                          tail_cycles=150000)
    assert be.chip._shadow[0x200] == 30000 << 16
    assert be.irq_calls and be.irq_calls[0][0] == 0, be.irq_calls
    assert "\n" in be.printed  # handler printed ticks_ms
    h = log.pin(0)
    # pad history: 1 (released pad), 0 once set_init drives it low, then the single rise of `set pins 1`
    lows = [c for c, v in h if v == 0]
    rises = [c for (c, v), (c0, v0) in zip(h[1:], h) if v == 1 and v0 == 0]
    assert len(lows) == 1 and len(rises) == 1, h
    assert h[-1][1] == 1 and rises[0] - lows[0] > 20000, h
    log.stop()


@tp_test(ms=40)
async def test_tp_mp_pio_exec(dut):
    """pio_exec.py: an empty program, `exec("set(pins, 1)")`, sleep 0.5 s, `exec("set(pins, 0)")`. The pin goes
    0 -> 1 -> 0 (set_init OUT_LOW first). Host sleep scaled by 1/1000 (host idle only)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_exec.py", {25: 0}, max_cycles=300000,
                                          sleep_scale=1000)
    levels = [v for _, v in log.pin(0)]
    assert levels[-3:] == [0, 1, 0], levels
    up = [c for c, v in log.pin(0) if v == 1][0]
    down = [c for c, v in log.pin(0) if v == 0][-1]
    assert down - up >= 0.5 * HZ / 1000 * 0.9, (up, down)  # the host held it for the (scaled) 0.5 s
    log.stop()


@tp_test(ms=40)
async def test_tp_mp_pio_pinchange(dut):
    """pio_pinchange.py: two SMs with the same program, in_base pins 16 and 17. A low on pin 16 (then pin 17) raises
    IRQ flag 0 (then 1): each handler runs once, for its own SM, after its own pin's falling edge, and not for a
    pin that stays high."""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0b11, uio=0xFF)  # both pins pulled up

    async def stim():
        await ClockCycles(dut.clk, 30000)
        dut.ext_ui.value = 0b10  # pin 16 low
        tp_ext = dut.ext_ui
        await ClockCycles(dut.clk, 4000)
        tp_ext.value = 0b11
        await ClockCycles(dut.clk, 8000)
        tp_ext.value = 0b01  # pin 17 low
        await ClockCycles(dut.clk, 4000)
        tp_ext.value = 0b11

    cocotb.start_soon(stim())
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_pinchange.py", {16: 16, 17: 17},
                                          max_cycles=80000, tail_cycles=80000, chunk=1500)
    calls = be.irq_calls
    assert [c[0] for c in calls] == [0, 1], calls
    assert 30000 <= calls[0][1] < 38000 and 42000 <= calls[1][1] < 50000, calls  # edge at 30000 / 42000, polled every 1500
    assert [l.split()[1] for l in be.printed.splitlines()] and len(be.printed.splitlines()) == 2


def pwm_widths_ticks(values):
    """High time in PIO ticks of one pwm_prog period for count value x: nop(side 1) + jmp y-- + 2 per
    remaining iteration + the pull that clears it = 2x + 2 (derived from the program text of pio_pwm.py)."""
    return [2 * x + 2 for x in values]


@tp_test(ms=60, slow=True)
async def test_tp_mp_pio_pwm(dut):
    """pio_pwm.py: PWM with max_count 65535 at count_freq 10 MHz, `freq=2*count_freq` = 20 MHz (CLKDIV 3.0). The script
    sets i**2 (0, 1, 4, 9 ...). A period is 3 + 2*65536 + 1 ticks = 393228 cycles; the high time for value x is
    2x + 2 ticks. Checks the first three periods' pulse widths and the period."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_pwm.py", {25: 0}, max_cycles=1_250_000,
                                          sleep_scale=1000)
    assert be.chip._shadow[0x200] == 3 << 16
    r = runs(log.pin(0), sim.cycle())
    highs = [(c, n) for lv, c, n in r if lv == 1][1:]  # the first period starts unaligned (X = 0 until the first push)
    assert len(highs) >= 3, r
    rises = [c for c, _ in highs]
    per = [b - a for a, b in zip(rises, rises[1:])]
    assert all(tol(p, 3 * (3 + 2 * 65536 + 1), 6) for p in per), per
    P = 3 * (3 + 2 * 65536 + 1)
    xs = [(n / 3 - 2) / 2 for _, n in highs[:4]]  # high time is 2x + 2 ticks, so x from the width
    print("PWM widths", [n for _, n in highs[:4]], "x", xs, "rises", rises[:4])
    assert all(x == int(x) for x in xs), xs
    squares = {i * i for i in range(256)} | {0}
    assert all(int(x) in squares for x in xs), xs  # only the script's own values i**2 appear
    assert xs == sorted(xs)
    # the rise lies 3 + 2*(65535 - x) ticks into its period and the periods are exactly P apart
    for k in range(len(xs) - 1):
        assert tol(rises[k + 1] - rises[k], P - 6 * (xs[k + 1] - xs[k]), 4), (k, rises[:4], xs)
    log.stop()


@tp_test(ms=40)
async def test_tp_mp_pio_quadrature_encoder(dut):
    """pio_quadrature_encoder.py: in_base pin 16 (A) and 17 (B), 160 kHz (CLKDIV 375), IRQ handler pops the RX FIFO
    and counts with the script's own table. The far end walks the Gray code eight steps one way and four back. The
    printed counter (after the script's sleep(2), scaled by 1/1000) equals the script's table run over the states
    driven, starting from the idle state 3 it reads first (+2 for that first read, as the script's rule gives)."""
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=0b11, uio=0xFF)
    cocotb.start_soon(cpp.quad_drive(dut, 30000, 6000))
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_quadrature_encoder.py", {2: 16},
                                          max_cycles=260000, sleep_scale=1000, tail_cycles=260000, chunk=1500)
    assert be.chip._shadow[0x200] == 375 << 16
    lut = ns["state_look_up_table"]
    want = cpp.lut_model(lut, [3] + cpp._quad_states())
    nums = [int(x) for x in be.printed.split()]
    assert nums and nums[-1] == want, (be.printed, want)


async def _uart_check(dut, log, sim, be, pins_texts, baud=115200):
    end = sim.cycle()
    for pin, text in pins_texts:
        got, errs = uart_decode(log.pin(pin), end, baud)
        assert bytes(got).decode("latin1") == text and not errs, (pin, bytes(got), text, errs)
        sg = tp.sigrok_decode({"tx": log.pin(pin)}, end, "uart", f"baudrate={baud}:rx=tx", "rx-data")
        if sg is not None:
            assert bytes(int(x, 16) for x in sg).decode("latin1") == text, (pin, sg)


@tp_test(ms=40)
async def test_tp_mp_pio_uart_tx(dut):
    """pio_uart_tx.py: eight UART transmitters on program pins 10..17, SM 0 to 7, 115200 baud (freq 921600, CLKDIV
    65.1015625). PARTIAL: the chip has three SMs, so SM 0..2 run (on chip pins 8, 9, 10, mapped from 10, 11, 12) and SM 3..7
    are out of scope (more than 3 SMs); the script still runs unchanged (puts to an absent SM are dropped).
    Each of the three lines must carry 'Hello from UART n!\\n' exactly, decoded by the test and by sigrok uart."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_uart_tx.py", {10: 8, 11: 9, 12: 10},
                                          max_cycles=330000, tail_cycles=330000)
    assert be.absent == {3, 4, 5, 6, 7}
    assert be.chip._shadow[0x200] == (65 << 16) | (0x01 << 8) or be.chip._shadow[0x200] >> 16 == 65
    await _uart_check(dut, log, sim, be, [(8, "Hello from UART 0!\n"), (9, "Hello from UART 1!\n"),
                                          (10, "Hello from UART 2!\n")])
    log.stop()


@tp_test(ms=40)
async def test_tp_mp_pio_uart_rx_bounded(dut):
    """pio_uart_rx.py, first 2 characters: 9600 baud (freq 76800, CLKDIV 781.25), RX on pin 19, the script's own hard
    UART (a far-end cocotbext-uart UartSource) sends its text; uart_rx_mini echoes 'He' first. The full text for both
    programs is test_tp_mp_pio_uart_rx_full (POLYGLOT_SLOW)."""
    from cocotbext.uart import UartSource
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=1 << 3, uio=0xFF)
    src = UartSource(ExtBit(dut, "ext_ui", 3), baud=9600, bits=8)
    hooks = {"uart": lambda id, baud, kw, data: src.write_nowait(data)}
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_uart_rx.py", {3: 19, 4: 4}, max_cycles=420000,
                                          hooks=hooks)
    assert be.chip._shadow[0x200] == (781 << 16) | (0x40 << 8), hex(be.chip._shadow[0x200])
    assert be.printed.startswith("He"), repr(be.printed)


@tp_test(ms=40)
async def test_tp_mp_pio_ws2812(dut):
    """pio_ws2812.py: 8 LEDs, freq 8 MHz (CLKDIV 7.5), side-set pin (script pin 22 -> chip pin 8), autopull 24, shift
    left. The first three frames of 8 x 24 bits equal the script's own pixel words (r << 16 | b, brightness divided by
    8 except the lit pixel), decoded by the test and by sigrok rgb_led_ws281x. A 1 is 7 ticks high, a 0 is 2 (875 ns
    and 250 ns), 10 ticks per bit. Host sleeps (50 ms) scaled by 1/100."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "mp", EX + "pio_ws2812.py", {22: 8}, max_cycles=150000,
                                          sleep_scale=100)
    assert be.chip._shadow[0x200] == (7 << 16) | (0x80 << 8)
    h = log.pin(8)
    end = sim.cycle()
    r = [x for x in runs(h, end) if x[0] == 1 and x[2] < 200]
    hi1 = [n for _, _, n in r if n > 30]
    hi0 = [n for _, _, n in r if n <= 30]
    assert all(tol(n, 52.5, 2) for n in hi1) and all(tol(n, 15, 2) for n in hi0), (hi1[:4], hi0[:4])
    fr = ws2812_frames(h, end, thr_cycles=30, reset_cycles=3000)
    assert len(fr) >= 3, [len(f) for f in fr]

    def pixels(i, n=8):
        out = []
        for j in range(n):
            r_ = j * 100 // (n - 1)
            b_ = 100 - j * 100 // (n - 1)
            if j != i % n:
                r_ >>= 3
                b_ >>= 3
            out.append(r_ << 16 | b_)
        return out

    for i in range(3):
        b = fr[i]
        words = [int("".join(map(str, b[24 * k:24 * k + 24])), 2) for k in range(8)]
        assert words == pixels(i), (i, [hex(w) for w in words], [hex(w) for w in pixels(i)])
    sg = tp.sigrok_decode({"din": h}, end + 4000, "rgb_led_ws281x", "din=din", "rgb")
    if sg is not None:
        want = []
        for i in range(3):
            for w in pixels(i):
                g, r_, b_ = (w >> 16) & 255, (w >> 8) & 255, w & 255
                want.append("#%02x%02x%02x" % (r_, g, b_))
        assert sg[:24] == want, (sg[:8], want[:8])
    log.stop()
