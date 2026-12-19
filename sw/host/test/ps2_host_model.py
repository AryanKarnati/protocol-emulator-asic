"""A PS/2 host model for the ps2 tests, written from the PS/2 interface (not from the program).

The device generates CLK. The host samples DATA on CLK falling edges (device-to-host). For host-to-device
bytes the host drives DATA while CLK is low, and the device samples on CLK rising edges. Both lines are
open drain: a line is low when either side pulls it low, and the pull-up makes it high otherwise.

The model can also act as the host's request-to-send (CLK held low for `hold` cycles, then released with
DATA low) and as an inhibit (CLK held low during a device transmission, from the k-th falling edge).
"""

CLK_BIT, DATA_BIT = 6, 7
US = 60  # sysclk cycles per microsecond


def frame_of(b):
    """start 0, data bits LSB first, odd parity, stop 1."""
    data = [(b >> k) & 1 for k in range(8)]
    parity = 0 if bin(b).count("1") % 2 else 1
    return [0] + data + [parity, 1]


class Ps2Host(object):
    def __init__(self, bits=None, rts=False, inhibit_at=None, inhibit_us=100, rts_us=100,
                 idle_inhibit_us=None):
        self.bits = bits  # the host's DATA bits for the device's clocks (receive)
        self.rts = rts  # a request to send: CLK low for rts_us, then released with DATA low
        self.inhibit_at = inhibit_at  # device falling-edge index at which the host inhibits
        self.inhibit_cycles = inhibit_us * US
        self.n = 0  # cycles seen
        self.rts_end = (rts_us * US) if rts else 0
        self.idle_end = (idle_inhibit_us * US) if idle_inhibit_us else 0
        self.inhib_until = 0
        self.clk = 1  # last observed CLK level
        self.dev_low = 0  # the device drove CLK low in the last cycle
        self.data_line = 1
        self.host_data = 0 if rts else 1
        self.k = 0  # device falling edges so far
        self.falls = []  # (cycle, DATA line level) at each falling edge
        self.rises = []  # (cycle, DATA line level) at each rising edge
        self.clk_rise_cycles = []
        self.clk_fall_cycles = []
        self.data_changes = []  # (cycle, CLK level) for each DATA line change

    def host_outputs(self):
        """(host pulls CLK low, host pulls DATA low) for the coming cycle."""
        clk_low = self.n < self.rts_end or self.n < self.idle_end or self.n < self.inhib_until
        return clk_low, (0 if self.host_data == 0 else 1)

    def observe(self, clk, data_line, dev_clk_low):
        """Called once per cycle with the observed CLK and DATA lines and whether the device drives CLK low.
        Device falling and rising edges are counted; a fall or rise caused only by the host is not a device
        edge. Returns the host's new DATA level (0 or 1) at a device falling edge, else None."""
        self.n += 1
        if data_line != self.data_line:
            self.data_changes.append((self.n, clk))
        self.data_line = data_line
        prev = self.clk
        prev_dev = self.dev_low
        self.clk = clk
        self.dev_low = dev_clk_low
        if clk == prev:
            return None
        if clk == 0:
            if not dev_clk_low:  # the host pulled CLK low: not a device clock edge
                return None
            self.falls.append((self.n, data_line))
            self.clk_fall_cycles.append(self.n)
            k = self.k
            self.k += 1
            if self.inhibit_at is not None and k == self.inhibit_at:
                self.inhib_until = self.n + self.inhibit_cycles
            if self.bits is not None:
                nd = self.bits[k] if k < len(self.bits) else 1
                self.host_data = nd
                return nd
            return None
        # CLK rose: a device edge when the device had been driving CLK low and has now released it
        if prev_dev and not dev_clk_low:
            self.clk_rise_cycles.append(self.n)
            self.rises.append((self.n, data_line))
        return None
