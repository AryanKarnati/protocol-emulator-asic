"""programs/swd: ARM SWD host against the independent target model (swd_target.py).

The chip is stepped one cycle at a time. The target samples SWDIO on each SWCLK rising edge and drives
its bits after each falling edge (the open-drain pin: it pulls SWDIO low for a 0 and releases for a 1).
Checks: the line reset and the JTAG-to-SWD switch, the DPIDR read, write and read-back, ACK WAIT and
FAULT handling, the request parity and the data parity, and the SWCLK period.
"""

import pytest

from progtest import host_module, make_chip, needs_pgsim
from swd_target import FAULT, OK, WAIT, SwdTarget

SWD = host_module("swd")
SWCLK_BIT, SWDIO_BIT = 4, 5


def _stepper(t, tgt, log):
    """run_clocks(cycles): steps the chip cycle by cycle, edges go to the target model."""
    state = {"clk": 0, "n": 0}

    def run_clocks(cycles):
        for _ in range(int(cycles)):
            t.run(1)
            state["n"] += 1
            _uo, uio_out, uio_oe = t.pads()
            clk = (uio_out >> SWCLK_BIT) & 1
            chip_drv = (uio_oe >> SWDIO_BIT) & 1
            bit = (uio_out >> SWDIO_BIT) & 1
            if clk != state["clk"]:
                if clk == 0:  # falling edge: the target drives the next bit (or holds, or releases)
                    drive = tgt.falling()
                    log.append(("fall", drive))
                else:  # rising edge: the chip's bit is sampled
                    log.append(("rise", state["n"]))
                    tgt.rising(chip_drv, bit)
                # the pad level the target presents: low when it drives 0; a driven 1 or a release is high
                # (the pull-up), and the contention check below uses tgt.drive, not the level
                t.ext(0, 0xFF & ~(1 << SWDIO_BIT) if tgt.drive == 0 else 0xFF)
                state["clk"] = clk
            if chip_drv and tgt.drive is not None:  # both drive SWDIO in this cycle
                tgt.contention.append(state["n"])
    return run_clocks


def _host(tgt, clkdiv=2.0):
    t, chip = make_chip(num_sms=3, imem_depth=64)
    log = []
    s = SWD.Swd(chip, clkdiv=clkdiv, run_clocks=_stepper(t, tgt, log))
    return t, s


@needs_pgsim
def test_read_dpidr_after_line_reset_and_switch():
    tgt = SwdTarget()
    t, s = _host(tgt)
    try:
        ack, value = s.read_dpidr()
        assert ack == OK and value == tgt.idcode
        assert tgt.swd is True
    finally:
        t.close()


@needs_pgsim
def test_write_then_read_back_ctrl_stat():
    tgt = SwdTarget()
    t, s = _host(tgt)
    try:
        s.read_dpidr()
        assert s.write(0, 0x4, 0x50000000) == OK  # CTRL/STAT: CSYSPWRUPREQ | CDBGPWRUPREQ
        ack, value = s.read(0, 0x4)
        assert ack == OK and value == 0x50000000
        assert [e for e in tgt.log if e[0] == "write"][-1][1:] == (4, OK, 0x50000000)
    finally:
        t.close()


@needs_pgsim
def test_wait_ack_is_reported_and_no_data_phase():
    tgt = SwdTarget()
    t, s = _host(tgt)
    try:
        s.read_dpidr()
        tgt.nack = WAIT
        ack, value = s.read(0, 0x0)
        assert ack == WAIT and value is None
        ack, value = s.read(0, 0x0)  # the next transaction succeeds
        assert ack == OK and value == tgt.idcode
    finally:
        t.close()


@needs_pgsim
def test_fault_ack_on_write():
    tgt = SwdTarget()
    t, s = _host(tgt)
    try:
        s.read_dpidr()
        n0 = len(tgt.log)
        tgt.nack = FAULT
        assert s.write(0, 0x4, 0x12345678) == FAULT
        assert tgt.regs[4] == 0  # a FAULT write is not stored
        # no data phase after FAULT: the target parsed no stray request, and the next write works
        assert ("write", 4, FAULT, None) in tgt.log
        assert not [e for e in tgt.log[n0:] if e[0] == "bad-request"], tgt.log[n0:]
        assert s.write(0, 0x4, 0x0) == OK
        assert tgt.regs[4] == 0
    finally:
        t.close()


@needs_pgsim
def test_wait_write_sends_no_data_phase_and_no_stray_request():
    """ORUNDETECT clear: after a WAIT ACK on a write the host sends one turnaround and stops. The 33 bits of the
    old data phase would be parsed by the target as request headers (a bad-request entry in the log)."""
    tgt = SwdTarget()
    t, s = _host(tgt)
    try:
        s.read_dpidr()
        n0 = len(tgt.log)  # the line reset and switch leave their own bad-request entries: check only the write
        tgt.nack = WAIT
        assert s.write(0, 0x8, 0xCAFEBABE) == WAIT
        assert ("write", 8, WAIT, None) in tgt.log
        assert not [e for e in tgt.log[n0:] if e[0] == "bad-request"], tgt.log[n0:]
        assert tgt.regs.get(8, 0) == 0
        assert s.read(0, 0x0)[0] == OK  # the next transaction is a clean read
    finally:
        t.close()


def _traffic(s, tgt):
    """DPIDR, a write and read-back, WAIT and FAULT on a read and on a write, and a parity-1 read."""
    s.read_dpidr()
    s.write(0, 0x4, 0x50000000)
    s.read(0, 0x4)
    for nack in (WAIT, FAULT):
        tgt.nack = nack
        s.read(0, 0x0)
        tgt.nack = nack
        s.write(0, 0x8, 0x1)
    tgt.regs[8] = 0x00000001  # odd number of ones: the read parity bit is 1, the case that used to collide
    s.read(0, 0x8)
    tgt.regs[8] = 0x80000001  # parity bit 0
    s.read(0, 0x8)


@needs_pgsim
@pytest.mark.parametrize("clkdiv", [2.0, 3.0])
def test_host_and_target_never_drive_swdio_together(clkdiv):
    """S1: the target holds its last bit (ACK[2] or the read parity) until the turnaround clock's rising edge
    (silicon), and the host drives only after that clock. In no cycle do both drive SWDIO."""
    tgt = SwdTarget()
    t, s = _host(tgt, clkdiv)
    try:
        _traffic(s, tgt)
        assert [e for e in tgt.log if e[0] == "read"][-1][3] == 0x80000001
        assert tgt.contention == [], tgt.contention[:10]
    finally:
        t.close()


@needs_pgsim
def test_turnaround_check_has_teeth_old_host_collides():
    """The old host drove SWDIO during the turnaround clock (a 1-bit write phase). The same target and check must
    see contention on it, or the check above proves nothing."""
    class OldHost(SWD.Swd):
        def _turnaround(self):
            self._write_phase(1, 0)

    tgt = SwdTarget()
    t, chip = make_chip(num_sms=3, imem_depth=64)
    s = OldHost(chip, clkdiv=2.0, run_clocks=_stepper(t, tgt, []))
    try:
        s.read_dpidr()
        s.read(0, 0x0)
        assert len(tgt.contention) >= 2
    finally:
        t.close()


@needs_pgsim
def test_target_holds_last_bit_until_turnaround_rising_edge():
    """The model itself: after the ACK[2] bit (or the read parity) it is still driven in the turnaround clock's low
    phase, and released at that clock's rising edge."""
    tgt = SwdTarget()
    tgt.regs[0] = 0x2BA01477
    tgt.swd = True
    tgt._start([1, 0, 1, 0, 0, 1, 0, 1])  # DPIDR read request
    tgt.rising(True, 0)  # the turnaround before the ACK
    seen = []
    for _ in range(3 + 33):  # ACK and data + parity
        tgt.falling()
        tgt.rising(False, 0)
    assert tgt.drive is not None  # the last bit is still driven after its rising edge
    assert tgt.falling() is not None  # held through the turnaround clock's falling edge
    tgt.rising(False, 0)  # turnaround rising edge
    assert tgt.drive is None


@needs_pgsim
def test_read_data_parity_error_is_detected():
    tgt = SwdTarget(bad_read_parity=True)
    t, s = _host(tgt)
    try:
        with pytest.raises(SWD.ParityError):
            s.read_dpidr()
    finally:
        t.close()


@needs_pgsim
@pytest.mark.parametrize("clkdiv", [2.0, 12.0])
def test_swclk_period_is_four_ticks_times_clkdiv(clkdiv):
    tgt = SwdTarget()
    t, chip = make_chip(num_sms=3, imem_depth=64)
    log = []
    s = SWD.Swd(chip, clkdiv=clkdiv, run_clocks=_stepper(t, tgt, log))
    try:
        s.read_dpidr()
        rises = [c for kind, c in log if kind == "rise"]
        periods = [b - a for a, b in zip(rises, rises[1:])]
        # SWCLK: 4 ticks per period, one tick is clkdiv sysclk cycles. Between phases the chip waits for
        # the next header, so the gaps are longer: the in-phase periods are the shortest and most common.
        assert len(rises) >= 40
        in_phase = [p for p in periods if p == 4 * clkdiv]
        assert min(periods) == 4 * clkdiv
        assert len(in_phase) >= 0.8 * len(periods), sorted(set(periods))
    finally:
        t.close()


def test_request_byte_matches_adiv5_examples():
    # DPIDR read: APnDP 0, RnW 1, A 0x0: parity over bits 1..4 (0,1,0,0) is 1 -> 0xA5
    assert SWD.request_byte(0, 1, 0x0) == 0xA5
    # CTRL/STAT write: APnDP 0, RnW 0, A 0x4: bits (0,0,1,0) parity 1 -> 0xA9
    assert SWD.request_byte(0, 0, 0x4) == 0xA9
