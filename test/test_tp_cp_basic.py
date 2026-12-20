# SPDX-License-Identifier: Apache-2.0
#
# Block 7 ruling 5, third-party programs: CircuitPython examples of Adafruit_CircuitPython_PIOASM 1.3.8,
# run through cp_shim and the chip binding (programs/third_party/shims). Basic programs: LED-style
# outputs, the UART classes, and the PIO-assembler demos. The script file is the vendored one,
# byte for byte; docs/third_party.md lists what each test checks and where the expected values come from.
import cocotb
from cocotb.triggers import ClockCycles

import tp_common as tp
from tp_common import PadLog, run_script, run_thread, load_cp, runs, start, uart_decode, ws2812_frames, bits_to_bytes
from proto_common import ExtBit, ext_reset
from tp_common import tp_test

EX = "Adafruit_CircuitPython_PIOASM/examples/"


def tol(n, want, t=3):
    return abs(n - want) <= t


@tp_test(ms=40)
async def test_tp_cp_simpletest(dut):
    """pioasm_simpletest.py: `set pins 1; set pins 0` at frequency=2000 on D13. CLKDIV is 60e6/2000 = 30000.
    The pin is high for one PIO cycle and low for one (30000 chip cycles each)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_simpletest.py", {"D13": 0},
                                          max_cycles=260000)
    assert err is None, err
    assert be.chip._shadow[0x200] == 30000 << 16
    r = runs(log.pin(0))
    assert len(r) >= 6, r
    for lv, c, n in r[-6:]:
        assert tol(n, 30000), ("run length", lv, c, n)
    assert [x[0] for x in r[-6:]] in ([0, 1] * 3, [1, 0] * 3)
    log.stop()


@tp_test(ms=40)
async def test_tp_cp_hello(dut):
    """pioasm_hello.py (pull; out pins,1): the pin follows the written byte, 1 then 0. frequency=4000 (CLKDIV 15000).
    Host sleeps (0.5 s) are scaled by 1/1000."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_hello.py", {"LED": 0},
                                          max_cycles=400000, sleep_scale=1000, max_sleeps=2)
    assert be.chip._shadow[0x200] == 15000 << 16
    levels = [v for _, v in log.pin(0)]
    assert levels[-3:] == [0, 1, 0], levels
    log.stop()


@tp_test(ms=40)
async def test_tp_cp_led_brightness(dut):
    """pioasm_led_brightness.py: three programs at frequency=10000 (CLKDIV 6000). Duty cycles are 1/4
    (`set pins 0 [2]; set pins 1`), 1/2 and always on. Host sleeps (1 s) scaled by 1/1000."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (ns, err), be, sim = await run_script(dut, link, "cp", EX + "pioasm_led_brightness.py", {"LED": 0},
                                          max_cycles=260000, sleep_scale=1000, max_sleeps=3)
    assert be.chip._shadow[0x200] == 6000 << 16
    r = [x for x in runs(log.pin(0)) if x[2] > 1000]
    hi = [n for lv, c, n in r if lv == 1]
    lo = [n for lv, c, n in r if lv == 0]
    # quarter: high 1 tick, low 3 ticks; half: 1 and 1
    assert any(tol(n, 6000) for n in hi) and any(tol(n, 18000) for n in lo), r
    assert any(tol(n, 6000) for n in lo[1:]) or len([n for n in lo if tol(n, 6000)]) >= 1, r
    assert log.pin(0)[-1][1] == 1  # full brightness: ends high
    log.stop()


def _wrap_hand(be, sim):
    import cp_shim
    ns = load_cp(be, EX + "pioasm_wrap.py")
    try:
        prog = ns["program"]
        sm = be.CPStateMachine(prog.assembled, 1000000, first_set_pin=be.pinmap and type("P", (), {"name": "X"})(),
                               **prog.pio_kwargs)
        be.sleep(0.0005)
    finally:
        cp_shim.uninstall()
    return list(prog.assembled)


@tp_test(ms=40)
async def test_tp_cp_wrap(dut):
    """pioasm_wrap.py (assembler demo, no host code): `set pindirs,1` then a wrapped `set pins 0; set pins 1`.
    Program unchanged, run by the test through the script's own `program` object at 1 MHz (hand config,
    set pin 0). Expect a 50% square wave of 60 chip cycles per level."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    words, be, sim = await run_thread(dut, link, _wrap_hand, max_cycles=60000, pinmap={"X": 0})
    assert words == [0xE081, 0xE000, 0xE001]
    r = runs(log.pin(0))
    assert len(r) >= 5 and all(tol(n, 60) for _, _, n in r[-5:]), r
    log.stop()


def _print_c_hand(be, sim):
    import cp_shim, io, contextlib
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        ns = load_cp(be, EX + "pioasm_print_c_program.py")
    printed = buf.getvalue()
    try:
        prog = ns["program"]  # last assembled: build_debuginfo=False
        sm = be.CPStateMachine(prog.assembled, 4800000, first_sideset_pin=type("P", (), {"name": "X"})(),
                               auto_pull=True, out_shift_right=False, pull_threshold=8, **prog.pio_kwargs)
        sm.write(bytes([0xA5, 0x3C]))
        be.sleep(0.0002)
    finally:
        cp_shim.uninstall()
    return printed, list(prog.assembled)


@tp_test(ms=40)
async def test_tp_cp_print_c_program(dut):
    """pioasm_print_c_program.py: the printed C words equal the assembled words, and the program (a WS2812
    bit stream at 6 PIO cycles per bit: 1 = 4 high, 0 = 2 high, per its comment: 2/3 and 1/3 duty) run on the chip
    at 4.8 MHz (hand config: side-set pin 0, shift left, autopull 8) sends 0xA5 0x3C."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (printed, words), be, sim = await run_thread(dut, link, _print_c_hand, max_cycles=40000, pinmap={"X": 8})
    assert words == [0x6121, 0x1123, 0x1100, 0xA142]
    for w in words:
        assert "0x%04x" % w in printed
    div = 12.5  # 60 MHz / 4.8 MHz
    fr = ws2812_frames(log.pin(8), sim.cycle(), thr_cycles=3 * div, reset_cycles=10 * div * 6)
    got = bits_to_bytes(fr[0]) if fr else []
    assert got[:2] == [0xA5, 0x3C], (got, [x for x in runs(log.pin(8))][:6])
    log.stop()


def _txuart(be, sim):
    import cp_shim
    ns = load_cp(be, EX + "pioasm_txuart.py")
    try:
        u = ns["TXUART"](tx=type("P", (), {"name": "TX"})(), baudrate=115200)
        data = bytes([0x48, 0x69, 0x00, 0xFF, 0x55, 0xA5])
        u.write(data)
        be.sleep(0.0002)
        return data, u.baudrate
    finally:
        cp_shim.uninstall()


@tp_test(ms=40)
async def test_tp_cp_txuart(dut):
    """pioasm_txuart.py, through its own TXUART class at 115200 baud on pin 12: 8n1 frames decoded by
    sigrok's uart decoder and by the test's decoder. baudrate reads 115200 (frequency 8x baud)."""
    link = await start(dut, sck_half=2, cs_high=2)
    log = PadLog(dut)
    (data, baud), be, sim = await run_thread(dut, link, _txuart, max_cycles=200000, pinmap={"TX": 12})
    h = log.pin(12)
    got, errs = uart_decode(h, sim.cycle(), 115200)
    assert bytes(got) == data and not errs, (got, errs)
    # frequency = 8 * baud; at 60 MHz the divider is 65.1 so the reported baud is within 0.5%
    assert abs(baud - 115200) / 115200 < 0.005, baud
    sg = tp.sigrok_decode({"tx": h}, sim.cycle(), "uart", "baudrate=115200:rx=tx", "rx-data")
    if sg is not None:
        assert [int(x, 16) for x in sg] == list(data), sg
    log.stop()


def _rxuart(be, sim):
    import cp_shim
    ns = load_cp(be, EX + "pioasm_rxuart.py")
    try:
        u = ns["RXUART"](type("P", (), {"name": "RX"})(), baudrate=115200)
        got = bytes(u.read(5))
        return got
    finally:
        cp_shim.uninstall()


@tp_test(ms=40)
async def test_tp_cp_rxuart(dut):
    """pioasm_rxuart.py, through its own RXUART class at 115200 baud on pin 19: bytes sent by cocotbext-uart's
    UartSource are read back in order by RXUART.read(5)."""
    from cocotbext.uart import UartSource
    link = await start(dut, sck_half=2, cs_high=2)
    ext_reset(dut, ui=1 << 3, uio=0xFF)
    src = UartSource(ExtBit(dut, "ext_ui", 3), baud=115200, bits=8)
    sent = bytes([0xC3, 0x00, 0xFF, 0x5A, 0x81])

    async def feed():
        await ClockCycles(dut.clk, 30000)
        await src.write(sent)

    cocotb.start_soon(feed())
    got, be, sim = await run_thread(dut, link, _rxuart, max_cycles=150000, pinmap={"RX": 19})
    assert got == sent, (got.hex(), sent.hex())
