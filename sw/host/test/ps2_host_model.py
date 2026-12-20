"""A PS/2 host (the PC) model for the ps2 tests, written from Adam Chapweske's "The PS/2 Mouse/Keyboard
Protocol" (burtonsys.com/ps2_chapweske.htm), not from the program.

Both lines are open drain: a line is low when the device or the host pulls it low, and the pull-up makes it
high otherwise. The model is stepped once per sysclk cycle with what the device drives (pad_oe) and returns
the line levels that the chip's pads must show in the next cycle.

Device to host (Chapweske, "Device to host communication"): the device generates CLK. The host reads DATA on
each CLK falling edge. Frame: start 0, 8 data bits LSB first, odd parity, stop 1. The host can inhibit by
holding CLK low for at least 100 us; the device then aborts the frame and sends it again after the release.

Host to device: the host holds CLK low for at least 100 us, pulls DATA low (the start bit, "request to send"),
and releases CLK. The device then generates 11 clocks; the host changes DATA after each falling edge (bit 0
after the first one). Clocks 1 to 8 carry the data, 9 the parity, 10 the stop bit (DATA released), and on the
11th the device pulls DATA low (ACK) and releases both lines when it is done.

The model also acts as the host's inhibit (CLK held low after the k-th rising edge of a device frame, with an
optional request to send right after it) and as the idle request to send. It records the line edges, the
device's DATA changes (with the CLK level at that moment) and every complete device frame it read.
"""

CLK_BIT, DATA_BIT = 6, 7
US = 60  # sysclk cycles per microsecond


def odd_parity(b):
    """The parity bit that makes the number of ones in data plus parity odd."""
    return 0 if bin(b & 0xFF).count("1") % 2 else 1


def frame_of(b):
    """start 0, data bits LSB first, odd parity, stop 1."""
    return [0] + [(b >> k) & 1 for k in range(8)] + [odd_parity(b), 1]


def byte_of(frame):
    """The byte of a device frame, or None if the start, parity or stop bit is wrong."""
    if len(frame) != 11 or frame[0] != 0 or frame[10] != 1:
        return None
    b = sum(frame[1 + k] << k for k in range(8))
    return b if frame[9] == odd_parity(b) else None


class Ps2Pc(object):
    def __init__(self, cmd=None, cmd_bad_parity=False, rts_at_us=None, rts_hold_us=120,
                 inhibit_after_rise=None, inhibit_delay_us=8, inhibit_us=120, rts_after_inhibit=False,
                 idle_inhibit_at_us=None, idle_inhibit_us=100):
        self.cmd = cmd  # the command byte to send after a request to send
        self.cmd_bits = None
        if cmd is not None:
            parity = odd_parity(cmd) ^ (1 if cmd_bad_parity else 0)
            self.cmd_bits = [(cmd >> k) & 1 for k in range(8)] + [parity, 1]
        self.rts_at = None if rts_at_us is None else int(rts_at_us * US)
        self.rts_hold = int(rts_hold_us * US)
        self.inhibit_after_rise = inhibit_after_rise  # k: inhibit in the high phase after the k-th rise (0: start bit)
        self.inhibit_delay = int(inhibit_delay_us * US)
        self.inhibit_len = int(inhibit_us * US)
        self.rts_after_inhibit = rts_after_inhibit
        self.idle_inhibit_at = None if idle_inhibit_at_us is None else int(idle_inhibit_at_us * US)
        self.idle_inhibit_len = int(idle_inhibit_us * US)
        # the host's drive in the coming cycle
        self.host_clk_low = False
        self.host_data_low = False
        # state
        self.n = 0
        self.clk = 1
        self.data = 1
        self.dev_clk_low = 0
        self.dev_data_low = 0
        self.mode = "idle"  # idle, cmd (host to device)
        self.cmd_falls = 0
        self.ack_data_low = None  # DATA line level at the 11th clock's falling edge
        self.frame = []  # bits read so far in the current device frame
        self.rises_in_frame = 0
        self.frames = []  # (cycle of the first falling edge, bits) of every complete device frame
        self.partials = []  # bits read before each inhibit
        self.clk_edges = []  # (cycle, line level, 'dev' or 'host')
        self.dev_data_changes = []  # (cycle, device drives DATA low?, CLK line level)
        self.timers = []  # [cycle, action]
        self.inhibit_done = False
        self.rts_started = False
        self.host_release_cycles = []  # cycles at which the host released CLK after pulling it low
        self.cmd_done_cycle = None
        if self.idle_inhibit_at is not None:
            self._at(self.idle_inhibit_at, lambda: self._pull_clk(self.idle_inhibit_len))

    # -- scheduling -----------------------------------------------------------------------------------------
    def _at(self, cycle, fn):
        self.timers.append([cycle, fn])

    def _pull_clk(self, length, rts=False):
        self.host_clk_low = True
        if rts:
            self._at(self.n + length - 10 * US, lambda: setattr(self, "host_data_low", True))
        self._at(self.n + length, lambda: self._release_clk(rts))

    def _release_clk(self, rts):
        self.host_clk_low = False
        self.host_release_cycles.append(self.n)
        if rts:
            self.mode = "cmd"
            self.cmd_falls = 0
            self.frame = []

    # -- one cycle ------------------------------------------------------------------------------------------
    def step(self, dev_clk_low, dev_data_low):
        """One sysclk cycle. dev_*_low: the device pulls the line low in this cycle. Returns (clk, data), the
        line levels (the pads) for this cycle; the host's own drive for the next cycle is in host_clk_low and
        host_data_low."""
        self.n += 1
        self.maybe_start()
        clk = 0 if (dev_clk_low or self.host_clk_low) else 1
        data = 0 if (dev_data_low or self.host_data_low) else 1
        if dev_data_low != self.dev_data_low:
            self.dev_data_changes.append((self.n, dev_data_low, clk))
        prev_clk = self.clk
        prev_dev = self.dev_clk_low
        self.clk, self.data = clk, data
        self.dev_clk_low, self.dev_data_low = dev_clk_low, dev_data_low
        if clk != prev_clk:
            if clk == 0:
                self._fall(dev_clk_low, data)
            else:
                self._rise(prev_dev, dev_clk_low)
        # the start bit of a device frame: the device pulls DATA low while CLK is high
        if (self.inhibit_after_rise == 0 and not self.inhibit_done and self.mode == "idle" and clk == 1
                and dev_data_low and not self.frame and not self.host_clk_low):
            self.inhibit_done = True
            self._at(self.n + self.inhibit_delay, lambda: self._inhibit())
        due = [t for t in self.timers if t[0] <= self.n]
        self.timers = [t for t in self.timers if t[0] > self.n]
        for _, fn in due:
            fn()
        return clk, data

    def _inhibit(self):
        self.partials.append(list(self.frame))
        self.frame = []
        self.rises_in_frame = 0
        self._pull_clk(self.inhibit_len, rts=self.rts_after_inhibit)

    def _fall(self, dev_clk_low, data):
        if not dev_clk_low:  # the host pulled CLK low
            self.clk_edges.append((self.n, 0, "host"))
            return
        self.clk_edges.append((self.n, 0, "dev"))
        if self.mode == "cmd":
            self.cmd_falls += 1
            if self.cmd_falls <= 10:  # the host changes DATA after the falling edge
                self.host_data_low = (self.cmd_bits[self.cmd_falls - 1] == 0)
            else:  # the 11th clock: the device's ACK
                self.ack_data_low = data
            return
        self.frame.append(data)
        if len(self.frame) == 11:
            self.frames.append((self.n, list(self.frame)))
            self.frame = []
            self.rises_in_frame = 10  # the next rise ends the frame

    def _rise(self, prev_dev, dev_clk_low):
        who = "dev" if prev_dev and not dev_clk_low else "host"
        self.clk_edges.append((self.n, 1, who))
        if who == "host":
            return
        if self.mode == "cmd":
            if self.cmd_falls == 11:  # the device releases after the ACK clock: the command is done
                self.mode = "idle"
                self.host_data_low = False
                self.cmd_done_cycle = self.n
            return
        if self.frame:
            self.rises_in_frame = len(self.frame)
            if (self.inhibit_after_rise is not None and self.inhibit_after_rise > 0 and not self.inhibit_done
                    and len(self.frame) == self.inhibit_after_rise):
                self.inhibit_done = True
                self._at(self.n + self.inhibit_delay, lambda: self._inhibit())

    # -- helpers for the tests ------------------------------------------------------------------------------
    def start_rts(self):
        """Begin a request to send now (the host pulls CLK low for rts_hold, then DATA low, then releases CLK)."""
        self._pull_clk(self.rts_hold, rts=True)

    def maybe_start(self):
        if self.rts_at is not None and not self.rts_started and self.n >= self.rts_at:
            self.rts_started = True
            self.start_rts()

    def bytes_read(self):
        """The bytes of the complete device frames (None for a frame with a wrong start, parity or stop)."""
        return [byte_of(bits) for _, bits in self.frames]
