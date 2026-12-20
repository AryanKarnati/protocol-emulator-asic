"""swd host side: an ARM SWD host (ADIv5, IHI 0031) on the swd program (SWCLK = pin 4, SWDIO = pin 5).

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython against the whole-chip model,
where the test passes `run_clocks` (a stepper that runs the chip and the target cycle by cycle).

Every phase is one TX header (count - 1, bit 5 = write) and, for a write, one data word. A read phase
returns one RX word. The host sends the line reset, the JTAG-to-SWD switch, requests, turnarounds and
data. ACK values: OK = 0b001, WAIT = 0b010, FAULT = 0b100 (bit 0 first on the wire).
"""

import os


def _here(name):
    """The file next to this module. MicroPython on the RP2 port has no os.path or __file__: then the
    plain name is used (the program is run from its own folder there)."""
    try:
        return os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    except (NameError, AttributeError):
        return name

import polyglot as pg

PROGRAM = _here("swd.json")

PIN_SWCLK, PIN_SWDIO = 4, 5
CLOCK_TICKS = 4  # ticks per SWCLK period in swd.pio
ACK_OK, ACK_WAIT, ACK_FAULT = 0b001, 0b010, 0b100
ACK_NAMES = {ACK_OK: "OK", ACK_WAIT: "WAIT", ACK_FAULT: "FAULT"}
SWITCH_JTAG_TO_SWD = 0xE79E  # 16 bits, LSB first (ADIv5 section 5.3)


class ParityError(Exception):
    pass


def request_byte(apndp, rnw, addr):
    """The 8-bit request packet, LSB first: start 1, APnDP, RnW, A[2:3], parity (even over the four
    bits above), stop 0, park 1."""
    a2 = (addr >> 2) & 1
    a3 = (addr >> 3) & 1
    parity = (apndp + rnw + a2 + a3) & 1
    return 1 | (apndp & 1) << 1 | (rnw & 1) << 2 | a2 << 3 | a3 << 4 | parity << 5 | 1 << 7


def data_parity(value):
    """Even parity over the 32 data bits (the parity bit makes the total number of ones even)."""
    return bin(value & 0xFFFFFFFF).count("1") & 1


class Swd(object):
    """An SWD host on SM `sm` (default 0), clock divider `clkdiv` (SWCLK = 60 MHz / (4 x clkdiv))."""

    def __init__(self, chip, sm=0, clkdiv=2.0, path=None, run_clocks=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        with open(path or PROGRAM) as f:
            text = f.read()
        self.loaded = chip.load(text)
        self.clkdiv = clkdiv
        self.sm.init(
            prog=self.loaded,
            clkdiv=clkdiv,
            sideset_base=PIN_SWCLK,
            set_base=PIN_SWCLK,
            set_count=2,
            out_base=PIN_SWDIO,
            out_count=1,
            in_base=PIN_SWDIO,
            in_shiftdir=1,
            out_shiftdir=1,
            push_thresh=32,
            pull_thresh=32,
            autopush=False,
            autopull=False,
        )
        self.sm.set_pindirs_with_mask(0b11 << PIN_SWCLK, 0b11 << PIN_SWCLK)  # SWCLK and SWDIO driven
        self.run_clocks = run_clocks or (lambda cycles: None)
        self.sm.active(0)

    def _phase_cycles(self, n):
        return int(n * CLOCK_TICKS * self.clkdiv + 60)

    def _write_phase(self, n, value):
        """A host write phase of n bits (LSB first from value). No RX word."""
        self.sm.active(0)
        self.sm.put((n - 1) | (1 << 5))
        self.sm.put(value & ((1 << n) - 1) if n < 32 else value & 0xFFFFFFFF)
        self.sm.active(1)
        self.run_clocks(self._phase_cycles(n))

    def _read_phase(self, n):
        """A target-driven phase of n bits (the turnaround is a 1-bit read that is discarded). Returns the bits,
        LSB first, as an integer."""
        self.sm.active(0)
        self.sm.put(n - 1)
        self.sm.active(1)
        self.run_clocks(self._phase_cycles(n))
        while self.sm.rx_fifo() == 0:
            self.run_clocks(40)
        v = self.sm.get() & 0xFFFFFFFF
        return (v >> (32 - n)) & ((1 << n) - 1) if n < 32 else v

    def _turnaround(self):
        """The turnaround clock from the target to the host: one clock with SWDIO released by the host. The
        target holds its last bit (ACK[2], or the read parity) until this clock's rising edge, so the host
        must not drive during it (ADIv5 turnaround; CMSIS-DAP SW_DP.c clocks it with SWDIO an input, then
        enables the output). The host drives only in the next phase, at least 9 ticks (about 300 ns at
        clkdiv 2) after the rising edge. The RX word of the clock is discarded."""
        self._read_phase(1)

    def line_reset(self):
        """At least 50 cycles of SWDIO high (56 here), then SWDIO low (2 cycles idle)."""
        self._write_phase(32, 0xFFFFFFFF)
        self._write_phase(26, 0x00FFFFFF)

    def jtag_to_swd(self):
        self._write_phase(16, SWITCH_JTAG_TO_SWD)

    def _request(self, apndp, rnw, addr):
        self._write_phase(8, request_byte(apndp, rnw, addr))

    def read(self, apndp, addr):
        """A DP (apndp 0) or AP (apndp 1) read. Returns (ack, value); value is None unless ack is OK.
        Raises ParityError if the data's parity is wrong."""
        self._request(apndp, 1, addr)
        self._read_phase(1)  # turnaround: the target takes the bus
        ack = self._read_phase(3) & 0x7
        if ack != ACK_OK:
            self._turnaround()  # the target releases at this clock's rising edge; no data phase
            return ack, None
        value = self._read_phase(32)
        par = self._read_phase(1)
        self._turnaround()  # the target releases at this clock's rising edge
        if par != data_parity(value):
            raise ParityError("read parity: data %08x, parity bit %d" % (value, par))
        return ack, value

    def write(self, apndp, addr, value):
        """A DP or AP write. Returns the ACK. The data phase is sent only after an OK ACK: with ORUNDETECT
        clear, the host does one turnaround after a WAIT or FAULT and stops (CMSIS-DAP SW_DP.c)."""
        self._request(apndp, 0, addr)
        self._read_phase(1)  # turnaround
        ack = self._read_phase(3) & 0x7
        self._turnaround()  # released clock: the target holds ACK[2] until its rising edge
        if ack != ACK_OK:  # ORUNDETECT clear: no data phase after WAIT or FAULT (CMSIS-DAP SW_DP.c)
            return ack
        self._write_phase(32, value)
        self._write_phase(1, data_parity(value))
        return ack

    def read_dpidr(self):
        """Line reset, JTAG-to-SWD switch, line reset, then DPIDR (address 0) read."""
        self.line_reset()
        self.jtag_to_swd()
        self.line_reset()
        return self.read(0, 0x0)
