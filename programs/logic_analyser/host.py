# logic_analyser: host side for the Polyglot chip (MicroPython on the RP2350, or CPython on a PC).
#
# Mirrors pico-examples pio/logic_analyser/logic_analyser.c: logic_analyser_init (the one-instruction
# program `in pins, n`, loaded and configured with a fixed divider), logic_analyser_arm (disable,
# clear the FIFOs and restart, `wait` on the trigger pin as a forced instruction, enable), and the
# decoding that print_capture_buf does. The C code uses DMA to move the FIFO into a buffer; this
# host reads the RX FIFO word by word. See NOTES.md, "Host script".
#
# Usage (MicroPython): copy polyglot.py, logic_analyser.json and this file to the board, then
#     import polyglot as pg, host
#     la = host.LogicAnalyser(chip, sm=0, pin_base=16, pin_count=4)
#     la.arm(trigger_pin=16, trigger_level=1)
#     words = la.capture(4)              # four RX words: 32 samples of 4 pins each... (see decode)
#     samples = la.decode(words, 32)     # samples[s][p] = level of pin pin_base + p at sample s

import polyglot as pg

PROGRAM_FILE = "logic_analyser.json"
PROGRAM_NAME = "logic_analyser"
PIN_BASE = 16  # capture pins 16 to 19 = ui_in[3:0] (protocols.md 3)
PIN_COUNT = 4
SHIFT_REG_WIDTH = 32


def bits_packed_per_word(pin_count):
    """logic_analyser.c bits_packed_per_word: 32 if pin_count divides 32, else fewer, so that no sample
    straddles a FIFO word (the autopush threshold)."""
    return SHIFT_REG_WIDTH - (SHIFT_REG_WIDTH % pin_count)


def wait_gpio(level, pin):
    """pio_encode_wait_gpio(level, pin): WAIT with source GPIO (absolute pin), polarity in bit 7."""
    return 0x2000 | ((level & 1) << 7) | (pin & 0x1F)


def _read_program(path=None):
    with open(path or PROGRAM_FILE) as f:
        return f.read()


class LogicAnalyser(object):
    """logic_analyser_init and logic_analyser_arm, on one SM."""

    def __init__(self, chip, sm=0, pin_base=PIN_BASE, pin_count=PIN_COUNT, clkdiv=1.0, program_path=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        self.pin_base = pin_base
        self.pin_count = pin_count
        self.prog = chip.load(pg.program(_read_program(program_path), name=PROGRAM_NAME))
        self.init(clkdiv)

    def init(self, clkdiv):
        """logic_analyser_init: IN base is the first capture pin, the wrap is the instruction itself,
        shift right with autopush at bits_packed_per_word, RX join. The program's `in pins, 4` is
        built for pin_count 4. A different pin_count needs a different program (NOTES.md)."""
        if self.pin_count != 4:
            raise ValueError("logic_analyser.pio samples 4 pins (`in pins, 4`); see NOTES.md")
        self.sm.init(
            self.prog,
            clkdiv=clkdiv,  # the C code passes div 1.f
            in_base=self.pin_base,  # sm_config_set_in_pins
            in_shiftdir=pg.PIO_SHIFT_RIGHT,  # sm_config_set_in_shift(&c, true, true, bits_packed)
            autopush=True,
            push_thresh=bits_packed_per_word(self.pin_count),
            fifo_join=pg.PIO_JOIN_RX,
        )

    def arm(self, trigger_pin, trigger_level):
        """logic_analyser_arm: disable, clear the FIFOs, restart the SM, arm the trigger as a forced
        WAIT GPIO (the program then samples from the first cycle the trigger holds), then enable."""
        sm = self.sm
        sm.active(0)
        while sm.rx_fifo():  # pio_sm_clear_fifos: the RX FIFO here (the TX FIFO is not used)
            sm.get()
        sm.restart()  # pio_sm_restart: input shift counter cleared, so no partial word is left over
        sm.exec(wait_gpio(trigger_level, trigger_pin))  # pio_sm_exec(pio_encode_wait_gpio(...))
        sm.active(1)

    def capture(self, n_words):
        """Read n_words RX words, blocking, as the DMA in the C code does."""
        out = []
        while len(out) < n_words:
            if self.sm.rx_fifo():
                out.append(self.sm.get())
        return out

    def decode(self, words, n_samples):
        """print_capture_buf's indexing: sample s, pin p is bit (p + s * pin_count) of the capture,
        counted in records of bits_packed_per_word bits, each record left-justified in its word.
        Returns a list of n_samples lists of pin levels, pin 0 first."""
        rec = bits_packed_per_word(self.pin_count)
        shift = SHIFT_REG_WIDTH - rec
        out = []
        for s in range(n_samples):
            row = []
            for p in range(self.pin_count):
                bit = p + s * self.pin_count
                word = words[bit // rec]
                row.append((word >> (bit % rec + shift)) & 1)
            out.append(row)
        return out
