"""A PS/2 host model for the ps2 tests, written from the PS/2 interface (not from the program).

The device generates CLK. The host samples DATA on CLK falling edges (device-to-host). For host-to-device
bytes the host drives DATA while CLK is low, and the device samples on CLK rising edges. Both lines are
open drain: a line is low when either side drives it low, and the pull-up makes it high otherwise.
"""

CLK_BIT, DATA_BIT = 6, 7


def frame_of(b):
    """start 0, data bits LSB first, odd parity, stop 1."""
    data = [(b >> k) & 1 for k in range(8)]
    parity = 0 if bin(b).count("1") % 2 else 1
    return [0] + data + [parity, 1]


class Ps2Host(object):
    def __init__(self, host_bits=None):
        self.host_bits = host_bits  # list of the host's DATA levels for each clock (None: release)
        self.clk = None
        self.falls = []  # (cycle, DATA level seen on the falling edge)
        self.rises = []  # (cycle, DATA level sampled on the rising edge)
        self.clk_fall_cycles = []
        self.clk_rise_cycles = []
        self.data_changes = []  # (cycle, clk level) for each DATA change, to check it is while CLK is high
        self.ack_seen = []  # for each clock, whether the device drove DATA low
        self.last_data = None
        self.k = 0  # the index of the clock (falling edges so far)

    def drive_for_clock(self, k):
        if self.host_bits is None or k >= len(self.host_bits):
            return None  # release
        return self.host_bits[k]

    def sample(self, cycle, clk, data_line, dev_drives_data):
        """Called each cycle with the CLK level, the DATA line level and whether the device drives DATA low.
        Returns the host's new DATA level (0 or 1) at a falling edge, or None (the level is kept)."""
        if self.last_data is not None and data_line != self.last_data:
            self.data_changes.append((cycle, clk))
        self.last_data = data_line
        prev = self.clk if self.clk is not None else 1  # a first sample in a low phase is a falling edge
        self.clk = clk
        if clk == prev:
            return None
        if clk == 0:  # falling edge: the host samples DATA, and drives its level for the next clock
            self.falls.append((cycle, data_line))
            self.clk_fall_cycles.append(cycle)
            self.ack_seen.append(dev_drives_data)
            k = self.k
            self.k += 1
            return self.drive_for_clock(k)
        self.clk_rise_cycles.append(cycle)  # rising edge: the device samples DATA here
        self.rises.append((cycle, data_line))
        return None
