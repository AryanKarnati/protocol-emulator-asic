"""Independent 1-Wire target model and bus stepper for the owire tests (written from AN126 timings).

The bus is open drain: it is low when the master's output is driven low (uio_oe[0] with uio_out[0]
= 0) or when the slave pulls it down. The testbench pull-up makes it high otherwise. The stepper
runs the chip in 30-cycle steps (0.5 us), reads the pads, updates the slave, and writes the external
level back, so the slave reacts to the program's waveform.

Slave behaviour (plain English from AN126, not from the program):
  - A low longer than 400 us, released, is a reset: the slave answers with a presence pulse that
    starts 30 us after release and lasts 120 us (presence is sampled at 60 to 240 us).
  - A low of 15 us or more, released, is a write-0 slot. The slave reads 0.
  - A low shorter than 15 us is a write-1 slot, or a read slot. In a read slot (read_queue not
    empty) the slave pulls the bus low from the release until 30 us after the master's falling edge (real slaves
    release 15 to 60 us after it; AN126, DS18B20) if the next bit is 0.
"""

CYCLES_PER_US = 60
STEP = 30  # cycles per step (0.5 us)


class SlaveModel(object):
    def __init__(self, rom=None):
        self.rom = list(rom or [0x28, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0])
        self.read_queue = []  # bits the slave sends in read slots, in order
        self.written = []  # (time_us, bit) of write slots
        self.presence_t = None  # (start, end) of a presence pulse, in us
        self.pulse_t = None  # (start, end) of a read-slot response, in us
        self.drive = False
        self.t = 0.0
        self.low_since = None
        self.last_bus = 1
        self.resets = 0
        self.slot_bit = None  # the bit of the read slot in progress
        self.release_after_us = 30.0  # a 0 bit: the slave holds the bus low until this long after the fall

    def _rom_bits(self):
        bits = []
        for byte in self.rom:
            for k in range(8):
                bits.append((byte >> k) & 1)
        return bits

    def update(self, t_us, bus_low):
        """Advance the slave to t_us with the bus level bus_low (True = low)."""
        self.t = t_us
        if bus_low and self.last_bus:
            self.low_since = t_us  # falling edge
            if self.read_queue:  # a read slot: the slave answers from the falling edge, overlapping the master's low
                self.slot_bit = self.read_queue.pop(0)
                if self.slot_bit == 0:  # holds the bus until release_after_us after the fall (15 to 60 us)
                    self.pulse_t = (t_us + 1.0, t_us + self.release_after_us)
        if (not bus_low) and not self.last_bus:
            pass
        if (not bus_low) and self.last_bus and self.low_since is not None:
            d = t_us - self.low_since  # rising edge: a slot or reset ended
            if d > 400:
                self.resets += 1
                lo, hi = getattr(self, "presence_window", (30.0, 150.0))
                self.presence_t = (t_us + lo, t_us + hi)
            elif d >= 15:
                self.written.append((self.low_since, 0))
            else:
                if self.slot_bit is not None:
                    self.slot_bit = None  # the read slot is over
                else:
                    self.written.append((self.low_since, 1))
            self.low_since = None
        self.last_bus = 0 if bus_low else 1
        drive = False
        if self.presence_t and self.presence_t[0] <= t_us < self.presence_t[1]:
            drive = True
        if self.pulse_t and self.pulse_t[0] <= t_us < self.pulse_t[1]:
            drive = True
        self.drive = drive
        return drive


def step_chip(t, slave, n_steps=1, log=None):
    """Run n_steps of STEP cycles through the transport t, stepping the slave and driving the
    external pad level (uio[0] low while the slave pulls the bus down). Returns nothing; if log is
    a list, appends (us, bus_level) per step."""
    for _ in range(n_steps):
        t.run(STEP)
        uo, uio_out, uio_oe = t.pads()
        master_low = bool(uio_oe & 1) and not (uio_out & 1)
        now_us = t.cycle() / float(CYCLES_PER_US)
        drive = slave.update(now_us, master_low)
        t.ext(0, 0xFE if drive else 0xFF)
        if log is not None:
            log.append((now_us, 0 if (master_low or drive) else 1))


def vcd_signals(path, names):
    """Read value changes of the named VCD signals. Returns {name: [(time, int), ...]}.
    Time is the VCD timestamp (pgsim writes one unit per cycle)."""
    ids = {}
    scope_names = {}
    out = {n: [] for n in names}
    with open(path) as f:
        in_defs = True
        now = 0
        for line in f:
            line = line.strip()
            if in_defs:
                if line.startswith("$var"):
                    parts = line.split()
                    ident, name = parts[3], parts[4]
                    if name in out:
                        ids.setdefault(ident, []).append(name)
                elif line.startswith("$enddefinitions"):
                    in_defs = False
                continue
            if not line:
                continue
            if line[0] == "#":
                now = int(line[1:])
            elif line[0] == "b":
                val, ident = line[1:].split()
                for name in ids.get(ident, []):
                    out[name].append((now, int(val, 2)))
            elif line[0] in "01xz":
                for name in ids.get(line[1:], []):
                    out[name].append((now, 1 if line[0] == "1" else 0))
    return out
