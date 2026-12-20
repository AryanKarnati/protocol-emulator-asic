"""ps2 host side: the keyboard behind the ps2 link layer (CLK = pin 6, DATA = pin 7, open drain).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip model, where the
test passes `run_clocks`. The program is only the link layer: it clocks out the frames the host pushes, aborts
and repeats a frame when the PC inhibits (holds CLK low), and receives a PC command after a request to send
(CLK low, DATA low, CLK released). The host decides everything else: what to send, and what to answer.

Source for every rule below: Adam Chapweske, "The PS/2 Mouse/Keyboard Protocol" (burtonsys.com/ps2_chapweske.htm),
sections "Device to host communication", "Host to device communication" and the keyboard command set.
"""

import json
import os


def _here(name):
    """The file next to this module. MicroPython on the RP2 port has no os.path or __file__: then the
    plain name is used (the program is run from its own folder there)."""
    try:
        return os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    except (NameError, AttributeError):
        return name

import polyglot as pg

PROGRAM = _here("ps2.json")

PIN_CLK, PIN_DATA = 6, 7
CLKDIV = 300.0  # one tick is 5 us at 60 MHz; a clock phase is 7 ticks (35 us), the period 70 us (14.3 kHz)
TICK_US = 5
RX_FIRST_BIT = 22  # the first of the 10 received bits (data bit 0) is bit 22 of the RX word

RESEND, ACK, SELF_TEST_OK, ECHO = 0xFE, 0xFA, 0xAA, 0xEE
HAS_ARGUMENT = (0xED, 0xF0, 0xF3)  # set LEDs, set scan code set, set typematic rate: one argument byte follows


def parity_bit(b):
    """The parity bit of a byte: odd parity over the 8 data bits and the parity bit."""
    return 0 if bin(b & 0xFF).count("1") % 2 else 1


def frame_bits(b):
    """The 11 bits of a device frame: start 0, data LSB first, odd parity, stop 1."""
    return [0] + [(b >> k) & 1 for k in range(8)] + [parity_bit(b), 1]


def frame_word(b):
    """The TX word for the program: bit i = 1 pulls DATA low, so it is the inverse of frame bit i (open drain).
    Bit 0 is the start bit, so the word is never 0."""
    w = 0
    for i, bit in enumerate(frame_bits(b)):
        w |= (1 - bit) << i
    return w


def _public_labels(text):
    return json.loads(text)["programs"][0]["publicLabels"]


def decode_command(word):
    """(byte, parity_ok, stop_ok) from an RX word: the 10 bits after the request to send, data bit 0 first."""
    bits = [(word >> (RX_FIRST_BIT + k)) & 1 for k in range(10)]
    byte = sum(bits[k] << k for k in range(8))
    parity_ok = parity_bit(byte) == bits[8]
    return byte, parity_ok, bits[9] == 1


class Ps2Device(object):
    """A PS/2 keyboard on SM `sm` (default 0). The program is the link layer; this class is the keyboard."""

    def __init__(self, chip, sm=0, path=None, run_clocks=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        entry = _public_labels(text)["done"]  # the instruction that clears Y, then the idle loop
        self.loaded = chip.load(text)
        self.sm.init(
            prog=self.loaded,
            clkdiv=CLKDIV,
            sideset_base=PIN_CLK,
            set_base=PIN_DATA,
            set_count=1,
            out_base=PIN_DATA,
            out_count=1,
            in_base=PIN_DATA,
            jmp_pin=PIN_CLK,
            in_shiftdir=1,
            out_shiftdir=1,
            push_thresh=32,
            pull_thresh=32,
            autopush=False,
            autopull=False,
            entry=entry,
        )
        self.run_clocks = run_clocks or (lambda cycles: None)
        self.last_sent = None  # for the resend command
        self.expect_argument = False
        self.sm.active(1)

    # -- device to host ---------------------------------------------------------------------------------------
    def send(self, byte):
        """Queue one byte (a scancode or a reply). The program sends it when the bus is free."""
        while self.sm.tx_fifo() >= 4:  # FIFO depth 4
            self.run_clocks(200)
        self.sm.put(frame_word(byte))
        if byte != RESEND:
            self.last_sent = byte

    # -- host to device ---------------------------------------------------------------------------------------
    def poll_command(self):
        """The next command the PC sent, as (byte, parity_ok, stop_ok), or None."""
        if self.sm.rx_fifo() == 0:
            return None
        return decode_command(self.sm.get() & 0xFFFFFFFF)

    def replies_for(self, command):
        """What a keyboard answers to a command (a (byte, parity_ok, stop_ok) triple), as a list of bytes.
        Chapweske: 0xFE (resend) when the parity is wrong, 0xFA to a command or an argument, 0xFA then 0xAA
        (the self test passed) to 0xFF reset, 0xEE to 0xEE echo, 0xFA 0xAB 0x83 to 0xF2 read ID, and the last
        byte again to 0xFE resend."""
        byte, parity_ok, stop_ok = command
        if not parity_ok or not stop_ok:
            self.expect_argument = False
            return [RESEND]
        if self.expect_argument:  # the argument of 0xED, 0xF0 or 0xF3
            self.expect_argument = False
            return [ACK]
        if byte == 0xFF:
            return [ACK, SELF_TEST_OK]
        if byte == ECHO:
            return [ECHO]
        if byte == 0xF2:
            return [ACK, 0xAB, 0x83]
        if byte == RESEND:
            return [self.last_sent if self.last_sent is not None else ACK]
        if byte in HAS_ARGUMENT:
            self.expect_argument = True
        return [ACK]

    def service(self):
        """Answer one pending command, if any. Returns the command, or None."""
        cmd = self.poll_command()
        if cmd is None:
            return None
        for b in self.replies_for(cmd):
            self.send(b)
        return cmd
