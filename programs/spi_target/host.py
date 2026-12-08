"""spi_target host side: load the SPI target program, configure SM0, move bytes.

Runs on MicroPython with sw/host/polyglot.py (the board), and on CPython for the PC self-test
(`python3 host.py --pgsim PATH`), which runs the whole-chip model through `pgsim chip-serve`
and bit-bangs an SPI controller on the protocol pins (ui_in[2:0] = CS_N, MOSI, SCK: pins 18,
17, 16; MISO is uo_out[2], pin 10).

Interface (NOTES.md has the formats and limits):
  TX word: the byte in bits 31:24, pushed to the SM's TX FIFO (byte << 24).
  RX word: the byte in bits 7:0 (bits 31:8 are zero).
  Filler: 0xFF is sent when the TX FIFO is empty at a byte boundary.
"""

import polyglot as pg

PROGRAM = "spi_target.json"  # the pgasm JSON that the dune test checks

CS_N = 18
SCK = 16
MOSI = 17
MISO = 10

SET_PINDIRS_1 = 0xE081  # set pindirs, 1: MISO is an output (SET base 10, count 1)


def _program_text(path=None):
    with open(path or PROGRAM) as f:
        return f.read()


class SpiTarget(object):
    """One SPI mode 0 target on SM `sm` (default 0)."""

    def __init__(self, chip, sm=0, path=None):
        self.chip = chip
        self.sm = chip.sm(sm)
        self.loaded = chip.load(_program_text(path))
        self.sm.init(
            prog=self.loaded,
            clkdiv=1.0,  # one tick per sysclk; SCK up to 5 MHz at 60 MHz
            in_base=MOSI,
            out_base=MISO,
            set_base=MISO,
            out_count=1,
            set_count=1,
            jmp_pin=CS_N,
            in_shiftdir=0,  # left: MSB first
            out_shiftdir=0,  # left: MSB first
            push_thresh=8,
            pull_thresh=8,
            autopush=False,
            autopull=False,
        )
        self.sm.exec(SET_PINDIRS_1)

    def start(self):
        self.sm.active(1)

    def stop(self):
        self.sm.active(0)

    def send(self, data):
        """Queue bytes for the next frames. TX FIFO depth is 4; a full FIFO raises."""
        for b in data:
            if self.sm.tx_fifo() >= pg.FIFO_DEPTH:
                raise RuntimeError("TX FIFO full: read the frames first")
            self.sm.put((b & 0xFF) << 24)

    def recover(self):
        """Resynchronise after a partial byte: force `jmp sync` (word 0 at the load offset) while
        CS_N is high. That drops the partial byte's bits and the word prefetched in OSR, and loads
        the next TX word (NOTES.md, frame rules). Call it after every partial frame."""
        self.sm.exec(0x0000 | self.loaded.offset)

    def received(self):
        """Pop every received byte (RX FIFO, oldest first)."""
        out = []
        while self.sm.rx_fifo() > 0:
            out.append(self.sm.get() & 0xFF)
        return out


def _selftest(pgsim_path):
    """Bit-bang SPI on the PC model. Asserts each frame; prints a summary."""
    t = pg.SimTransport(pgsim=pgsim_path)
    chip = pg.Chip(t)
    try:
        chip.check()
        spi = SpiTarget(chip)
        # The first byte is loaded when the SM starts, so push before start() (NOTES.md, TX).
        spi.send([0xA5, 0x3C])
        spi.start()
        ctl = _Controller(t)
        ctl.idle(20)

        # Frame 1: two bytes; the target sends the TX words pushed before it.
        got = ctl.frame([0x5A, 0xC3])
        assert got == [0xA5, 0x3C], got
        assert spi.received() == [0x5A, 0xC3]

        # Frame 2: the byte boundary after frame 1 already loaded the filler (0xFF).
        got = ctl.frame([0x81])
        assert got == [0xFF], got
        assert spi.received() == [0x81]

        # Frame 3: a partial byte, CS_N high, then SCK with CS_N high (ignored), then frame 4.
        spi.send([0x7E])
        ctl.partial([1, 1, 1], pulse_while_high=True)
        ctl.idle(20)
        got = ctl.frame([0x6B])
        assert got == [0x7E], got
        assert spi.received() == [0x6B]

        # Frame 5: a partial byte with CS_N high and SCK low (no abort), then recover(). The next
        # frame must be aligned: it sends the TX head loaded by recover() and receives its byte.
        spi.send([0x11, 0x22])
        ctl.partial([1, 1, 1])
        spi.recover()
        ctl.idle(20)
        got = ctl.frame([0x6B])
        assert got == [0x11], got
        assert spi.received() == [0x6B], spi.received()
        # 0x22 was prefetched by the byte boundary inside frame 5 (the 7th falling edge), so the
        # next frame sends it.
        got = ctl.frame([0x00])
        assert got == [0x22], got
        assert spi.received() == [0x00]
        print("spi_target self-test: 6 frames OK (frame 5: partial byte, recover, aligned)")
    finally:
        t.close()


class _Controller(object):
    """SPI mode 0 controller on the chip's ui_in pins, 5 MHz SCK (12 cycles per period)."""

    def __init__(self, t):
        self.t = t
        self.ui = 1 << 2  # CS_N high

    def _set(self, sck, mosi, cs):
        self.ui = (sck << 0) | (mosi << 1) | (cs << 2)
        self.t.ext(self.ui, 0)

    def idle(self, cycles):
        self._set(0, 0, 1)
        self.t.run(cycles)

    def _byte(self, value):
        got = 0
        for i in range(8):
            mosi = (value >> (7 - i)) & 1
            self._set(0, mosi, 0)  # data and SCK low; MISO changes after the fall
            self.t.run(6)
            self._set(1, mosi, 0)  # SCK rises: sample MISO
            self.t.run(1)
            uo, _, _ = self.t.pads()
            got = (got << 1) | ((uo >> 2) & 1)
            self.t.run(5)
        return got

    def frame(self, mosi_bytes):
        self._set(0, 0, 0)  # CS_N low
        self.t.run(6)
        out = []
        for b in mosi_bytes:
            out.append(self._byte(b))
        self._set(0, 0, 1)  # CS_N high after the last fall
        self.t.run(6)
        return out

    def partial(self, bits, pulse_while_high=False):
        self._set(0, 0, 0)
        self.t.run(6)
        for mosi in bits:
            self._set(0, mosi, 0)
            self.t.run(6)
            self._set(1, mosi, 0)
            self.t.run(6)
        self._set(0, 0, 0)
        self.t.run(6)
        self._set(0, 0, 1)  # CS_N high mid-byte
        self.t.run(6)
        if pulse_while_high:
            self._set(1, 0, 1)
            self.t.run(6)
            self._set(0, 0, 1)
            self.t.run(6)


if __name__ == "__main__":
    import sys

    if len(sys.argv) >= 3 and sys.argv[1] == "--pgsim":
        _selftest(sys.argv[2])
    else:
        print("usage: host.py --pgsim PATH (PC self-test); on the board, import SpiTarget")
