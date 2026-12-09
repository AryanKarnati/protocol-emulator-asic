"""programs/ws2812/host.py and programs/logic_analyser/host.py, against pgsim chip-serve.

ws2812: the pad is sampled every 4 cycles and each high pulse is a 1 (45 cycles at 60 MHz and 800 kHz)
or a 0 (23 cycles); the expected bytes are GRB from the pixel values, as the WS2812B wire format sends them.
logic_analyser: the pins are driven per cycle through ext, and the captured words are decoded with the
C code's indexing and compared with the driven pattern, found at its own offset (the input path adds
latency, which the test does not model).
"""

import pytest

from progtest import host_module, make_chip, needs_pgsim, program_path

pytestmark = needs_pgsim


# -- ws2812 --------------------------------------------------------------------


def decode_ws(levels, step):
    """Bits from a sampled data line: a high run of 8 or more samples (32 cycles or more) is a 1."""
    bits = []
    i = 0
    n = len(levels)
    while i < n:
        if levels[i] == 1:
            j = i
            while j < n and levels[j] == 1:
                j += 1
            bits.append(1 if (j - i) * step >= 32 else 0)
            i = j
        else:
            i += 1
    return bits


def bits_to_bytes(bits):
    out = []
    for k in range(0, len(bits), 8):
        b = 0
        for bit in bits[k:k + 8]:
            b = (b << 1) | bit
        out.append(b)
    return out


def test_ws2812_sends_two_pixels_in_grb_order():
    mod = host_module("ws2812")
    t, chip = make_chip()
    try:
        led = mod.Ws2812(chip, sm=0, pin=13, program_path=program_path("ws2812"))
        led.sm.active(0)  # hold the SM while both pixels are queued, so the first bit is in the window
        led.put_pixel(mod.urgb_u32(0x12, 0x34, 0x56))  # R, G, B
        led.put_pixel(mod.urgb_u32(0x9A, 0xBC, 0xDE))
        led.sm.active(1)
        step = 4
        cycles = 48 * 75 + 200
        levels = []
        for _ in range(cycles // step):
            t.run(step)
            levels.append((t.pads()[0] >> 5) & 1)  # uo_out[5] = pad 13 (protocols.md 3)
        bits = decode_ws(levels, step)
        assert len(bits) >= 48
        assert bits_to_bytes(bits[:48]) == [0x34, 0x12, 0x56, 0xBC, 0x9A, 0xDE]
    finally:
        t.close()


def test_ws2812_pixel_word_is_grb_shifted_to_the_top():
    mod = host_module("ws2812")
    assert mod.urgb_u32(0x12, 0x34, 0x56) == 0x00341256  # G in 23:16, R in 15:8, B in 7:0
    t, chip = make_chip()
    try:
        led = mod.Ws2812(chip, sm=0, pin=13, program_path=program_path("ws2812"))
        led.sm.active(0)
        led.put_pixel(0x00341256)  # the word on the bus is the pixel shifted left by 8
        assert led.sm.tx_fifo() == 1
        led.sm.active(1)
    finally:
        t.close()


# -- logic_analyser ------------------------------------------------------------


def test_logic_analyser_decode_follows_the_c_indexing():
    mod = host_module("logic_analyser")
    la = mod.LogicAnalyser.__new__(mod.LogicAnalyser)
    la.pin_count = 4
    # Sample 0 is bits 3:0 of word 0, sample 7 is bits 31:28; pin p of sample s is bit 4s + p.
    word = 0b1011_0001_1100_0100_0010_1111_1010_0101
    samples = la.decode([word], 8)
    for s in range(8):
        nib = (word >> (4 * s)) & 0xF
        assert samples[s] == [(nib >> p) & 1 for p in range(4)]


def test_logic_analyser_wait_encoding_matches_pio_encode_wait_gpio():
    mod = host_module("logic_analyser")
    assert mod.wait_gpio(1, 16) == 0x2090  # WAIT 1 GPIO 16
    assert mod.wait_gpio(0, 19) == 0x2013  # WAIT 0 GPIO 19


def test_logic_analyser_capture_matches_the_driven_pattern_after_the_trigger():
    mod = host_module("logic_analyser")
    t, chip = make_chip()
    try:
        la = mod.LogicAnalyser(chip, sm=0, pin_base=16, pin_count=4, program_path=program_path("logic_analyser"))
        t.ext(0x00, 0)  # the trigger pin (16) is low when the capture is armed
        la.arm(trigger_pin=16, trigger_level=1)
        # 16 patterns of the four pins, one per cycle; the first has pin 16 high (the trigger).
        pattern = [(i * 7 + 3) & 0xF for i in range(16)]  # pattern[0] has pin 16 high: the trigger
        for p in pattern:
            t.ext(p, 0)
            t.run(1)
        t.ext(0, 0)
        t.run(40)
        words = la.capture(3)  # 24 samples
        samples = la.decode(words, 24)
        values = [sum(bit << p for p, bit in enumerate(row)) for row in samples]
        # The capture starts at the first sample after the trigger tick, so pattern[0] (the trigger
        # cycle) is not in it, and the input path can add a cycle or two of latency. The captured
        # samples are then a run of the pattern from some s >= 1, followed by the idle pins.
        starts = [s_ for s_ in range(1, 4) if values[: 16 - s_] == pattern[s_:]]
        assert starts, "the driven pattern was not captured after the trigger: %r" % values
    finally:
        t.close()
