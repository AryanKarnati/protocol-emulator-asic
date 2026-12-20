# SPDX-License-Identifier: Apache-2.0
#
# Pin-agnostic models for the block 7 protocols the chip was not designed around (JTAG, SWD,
# PS/2, 1-Wire and DMX512). Each model makes waveforms and/or checks them. Nothing here imports
# the programs, pgsim or the RTL: every timing and encoding is from the standard named in the
# section comment. The waveforms go to a VCD (write_vcd) and sigrok's decoder checks them
# (test_bus_models.py). Times are integer picoseconds unless a section says otherwise.
#
# A model is a function of its own state and the bus; it has no pin names, so a cocotb test can
# drive the same waveform on whichever pins the programs are given.

US = 1_000_000  # ps per microsecond


class Wave:
    """Level changes of named one-bit channels, built in time order. Every channel starts with a
    change at time 0 (its idle level)."""

    def __init__(self, idle):
        self.changes = {c: [(0, v)] for c, v in idle.items()}
        self.level = dict(idle)
        self.t = 0

    def at(self, t):
        if t < self.t:
            raise ValueError("time goes back")
        self.t = t

    def set(self, ch, v):
        if self.level[ch] != v:
            self.changes[ch].append((self.t, v))
            self.level[ch] = v

    def end(self, t):
        self.t = max(self.t, t)
        return self


def cut_wave(w, t0, t1):
    """The part of a Wave in [t0, t1), moved to start at 0. Each channel starts at its level at
    t0, so a slice cut in an idle gap decodes on its own (the frames in it are the capture's)."""
    events = sorted(
        (t, c, v) for c, ch in w.changes.items() for t, v in ch if t0 < t < t1
    )
    out = Wave({c: level_at(ch, t0) for c, ch in w.changes.items()})
    for t, c, v in events:
        out.at(t - t0)
        out.set(c, v)
    return out.end(t1 - t0)


def write_vcd(path, wave, end_ps, rename=None, timescale_line="1ps"):
    """A VCD of the channels, with the timescale line sigrok_check.py rescales (1ps). rename maps
    a channel to its VCD name (the tests use probe_<channel>, as the cocotb probes are named)."""
    rename = rename or {}
    names = list(wave.changes)
    ids = {n: chr(33 + i) for i, n in enumerate(names)}
    lines = ["$timescale", f"\t{timescale_line}", "$end", "$scope module tb $end"]
    for n in names:
        lines.append(f"$var wire 1 {ids[n]} {rename.get(n, n)} $end")
    lines += ["$upscope $end", "$enddefinitions $end"]
    events = {}
    for n in names:
        for t, v in wave.changes[n]:
            events.setdefault(t, []).append(f"{v}{ids[n]}")
    for t in sorted(events):
        lines.append(f"#{t}")
        lines += events[t]
    lines.append(f"#{end_ps}")
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def level_at(changes, t):
    """The level of a channel's change list at time t."""
    v = changes[0][1]
    for ct, cv in changes:
        if ct > t:
            break
        v = cv
    return v


def edges(changes, kind):
    """Times of the rising ('r') or falling ('f') edges of a change list."""
    out = []
    prev = changes[0][1]
    for t, v in changes[1:]:
        if prev == 0 and v == 1 and kind == "r":
            out.append(t)
        if prev == 1 and v == 0 and kind == "f":
            out.append(t)
        prev = v
    return out


# ---------------------------------------------------------------------------
# 1-Wire (Analog Devices / Maxim 1-Wire bus; the standard-speed time slots of the DS18B20
# datasheet, "1-Wire Bus System", and the Dallas CRC-8 of the 1-Wire ROM code, AN 27). The bus
# is open drain: a low is driven by the master or by the slave, a release is high.
# ---------------------------------------------------------------------------
OW_RESET_LOW = 480 * US
OW_RESET_HIGH = 700 * US      # after the presence window: 480 us minimum; sigrok needs more (see test_bus_models)
OW_PRESENCE_DELAY = 30 * US   # slave: presence pulse 15 to 60 us after the rising edge
OW_PRESENCE_LOW = 120 * US    # slave: presence pulse 60 to 240 us
OW_W1_LOW = 6 * US            # write 1: low 1 to 15 us
OW_W0_LOW = 60 * US           # write 0: low 60 to 120 us
OW_SLOT = 70 * US             # a write or read slot is at least 60 us, 70 here
OW_READ_LOW = 6 * US          # read slot: the master's low, then the slave's
OW_READ_SAMPLE = 15 * US      # the master samples here (the slave's 0 is still low)


def crc8_dallas(data):
    """1-Wire CRC-8 (poly x^8 + x^5 + x^4 + 1, reflected 0x8C, initial 0, LSB first)."""
    crc = 0
    for byte in data:
        for _ in range(8):
            mix = (crc ^ byte) & 1
            crc >>= 1
            if mix:
                crc ^= 0x8C
            byte >>= 1
    return crc


def ow_rom(family=0x28, serial=0xA1B2C3D4E5F6):
    """A 64-bit ROM code: family code (LSB), 48-bit serial, CRC-8 of the first seven bytes."""
    body = [family] + [(serial >> (8 * i)) & 0xFF for i in range(6)]
    return body + [crc8_dallas(body)]


class OneWireSlave:
    """A 1-Wire slave with a fixed ROM. Commands: Read ROM (0x33), Match ROM (0x55), Skip ROM
    (0xCC). After a match or skip, a read returns one byte, SLAVE_BYTE. Nothing else is
    implemented (no search, no alarm search, no overdrive)."""

    SLAVE_BYTE = 0xA5

    def __init__(self, rom=None):
        self.rom = ow_rom() if rom is None else rom
        self.cmd = None
        self.state = "cmd"
        self.bits = []
        self.out = []  # bits to send on read slots
        self.selected = False

    def _rom_bits(self):
        return [(b >> i) & 1 for b in self.rom for i in range(8)]

    def presence(self):
        return True

    def read_bit(self):
        """What the slave drives on a read slot: a 0 pulls the bus low. After a match or skip,
        reads return SLAVE_BYTE, LSB first."""
        if not self.out and self.selected:
            self.out = [(self.SLAVE_BYTE >> i) & 1 for i in range(8)]
        if self.out:
            return self.out.pop(0)
        return 1

    def write_bit(self, b):
        self.bits.append(b)
        if self.state == "match":
            if len(self.bits) == 64:
                value = [sum(bit << i for i, bit in enumerate(self.bits[8 * k: 8 * k + 8])) for k in range(8)]
                self.selected = value == list(self.rom)
                self.bits, self.state = [], "cmd"
            return
        if len(self.bits) < 8:
            return
        cmd = sum(bit << i for i, bit in enumerate(self.bits))
        self.bits = []
        if cmd == 0x33:  # Read ROM: the ROM follows on the read slots
            self.out = self._rom_bits()
            self.selected = False
        elif cmd == 0x55:  # Match ROM: the next 64 bits are compared
            self.state = "match"
            self.selected = False
        elif cmd == 0xCC:  # Skip ROM
            self.selected = True
        else:
            self.selected = False


def ow_transaction(master_ops, slave=None):
    """Run master operations on one slave and return (wave, log). master_ops is a list of
    ("reset",), ("w", bit), ("r",) or ("w8", byte) / ("r8",). log has the master's view: the
    presence flag of each reset and the bits read (LSB first per byte).

    The wave has channel "owr": 0 when the master or the slave drives low."""
    slave = OneWireSlave() if slave is None else slave
    w = Wave({"owr": 1})
    t = 0
    log = {"presence": [], "bits_read": [], "bits_written": [], "seq": []}

    def low(start, dur):
        w.at(start)
        w.set("owr", 0)
        w.at(start + dur)
        w.set("owr", 1)

    ops = []
    for op in master_ops:
        if op[0] == "w8":
            ops += [("w", (op[1] >> i) & 1) for i in range(8)]
        elif op[0] == "r8":
            ops += [("r",)] * 8
        else:
            ops.append(op)

    for op in ops:
        if op[0] == "reset":
            low(t, OW_RESET_LOW)
            t += OW_RESET_LOW
            # the slave answers 30 us after the master releases, with a 120 us low
            present = slave.presence()
            if present:
                low(t + OW_PRESENCE_DELAY, OW_PRESENCE_LOW)
            log["presence"].append(present)
            t += OW_RESET_HIGH
            w.at(t)
        elif op[0] == "w":
            b = op[1]
            low(t, OW_W1_LOW if b else OW_W0_LOW)
            slave.write_bit(b)
            log["bits_written"].append(b)
            log["seq"].append(b)
            t += OW_SLOT
            w.at(t)
        elif op[0] == "r":
            low(t, OW_READ_LOW)
            drive = slave.read_bit()
            if drive == 0:
                # the slave holds the bus low until the slot's end (through the sample point)
                w.at(t + OW_READ_LOW)
                w.set("owr", 0)
                w.at(t + OW_READ_LOW + 54 * US)
                w.set("owr", 1)
            log["bits_read"].append(drive)
            log["seq"].append(drive)
            t += OW_SLOT
            w.at(t)
    return w.end(t + 10 * US), log


# ---------------------------------------------------------------------------
# DMX512 (ANSI E1.11 transmitter timing; the DMX line as RS-485 signalling at 250 kbit/s,
# 8 data bits, 2 stop bits, no parity). A packet is a BREAK (low, at least 88 us), a MAB (high,
# at least 8 us), then the start code slot and up to 512 data slots, each slot 11 bit times
# (start bit 0, 8 data bits LSB first, 2 stop bits 1).
# ---------------------------------------------------------------------------
DMX_BIT = 4 * US
DMX_BREAK_MIN = 88 * US
DMX_MAB_MIN = 8 * US


def dmx_packet_wave(data, start_code=0x00, gap=4 * US):
    """A DMX packet: data is the list of slot values (1 to 512 of them). Returns the wave and
    the expected slot values (start code first)."""
    if not 1 <= len(data) <= 512:
        raise ValueError("1 to 512 slots")
    slots = [start_code] + list(data)
    w = Wave({"dmx": 1})
    t = 0
    w.at(t)
    w.set("dmx", 0)
    t += 100 * US  # BREAK, longer than the minimum
    w.at(t)
    w.set("dmx", 1)
    t += 12 * US  # MAB, longer than 8 us
    for v in slots:
        bits = [0] + [(v >> i) & 1 for i in range(8)] + [1, 1]
        for b in bits:
            w.at(t)
            w.set("dmx", b)
            t += DMX_BIT
    w.at(t + gap)
    return w.end(t + gap), slots


def dmx_receive(changes, t_end):
    """A DMX receiver. Finds each BREAK (a low of at least 88 us) and the MAB after it (a high
    of at least 8 us), then reads the slots after the MAB, each one a start bit, 8 data bits and
    two stops. Returns a list of packets: {"break_us", "mab_us", "slots"}; a slot whose start bit
    is not 0, or whose stop bits are not 1, raises ValueError (a framing error)."""
    packets = []
    # the segments of the line between level changes
    segs = []
    for i, (t, v) in enumerate(changes):
        t_next = changes[i + 1][0] if i + 1 < len(changes) else t_end
        if t_next > t:
            segs.append((t, t_next, v))
    k = 0
    while k < len(segs):
        t0, t1, v = segs[k]
        if v == 0 and (t1 - t0) >= DMX_BREAK_MIN:
            brk = (t1 - t0) / US
            if k + 1 >= len(segs) or segs[k + 1][2] != 1:
                raise ValueError("no MAB after the BREAK")
            mab = (segs[k + 1][1] - segs[k + 1][0]) / US
            if segs[k + 1][1] - segs[k + 1][0] < DMX_MAB_MIN:
                raise ValueError(f"MAB {mab} us, minimum 8")
            t = segs[k + 1][1]
            slots = []
            while True:
                if t + DMX_BIT * 11 > t_end:
                    break
                start = level_at(changes, t + DMX_BIT // 2)
                if start != 0:
                    break  # the line is idle (no start bit): the packet has ended
                bits = [level_at(changes, t + DMX_BIT * (1 + i) + DMX_BIT // 2) for i in range(8)]
                stops = [level_at(changes, t + DMX_BIT * (9 + i) + DMX_BIT // 2) for i in range(2)]
                if stops != [1, 1]:
                    raise ValueError("framing error: stop bits")
                slots.append(sum(b << i for i, b in enumerate(bits)))
                t += DMX_BIT * 11
                if len(slots) == 513:
                    break
            packets.append({"break_us": brk, "mab_us": mab, "slots": slots})
            # continue after the slots
            k = next((j for j, s in enumerate(segs) if s[0] >= t), len(segs))
            continue
        k += 1
    return packets


# ---------------------------------------------------------------------------
# JTAG (IEEE 1149.1, TAP controller; clause numbers not cited, see test/README.md): the TAP
# controller state machine (the 16-state diagram: the next state is a function of the current state and TMS, sampled at the rising
# edge of TCK). TDI is sampled at the rising edge; TDO changes at the falling edge. The TAP
# has an instruction register (IR), a BYPASS register (1 bit) and an
# IDCODE register (32 bits, LSB is 1). After TEST-LOGIC-RESET the IDCODE is selected
# if the device has one.
# ---------------------------------------------------------------------------
TAP_NEXT = {
    "TLR": ("RTI", "TLR"),
    "RTI": ("RTI", "SDR"),
    "SDR": ("CDR", "SIR"),
    "CDR": ("SHDR", "EDR1"),
    "SHDR": ("SHDR", "EDR1"),
    "EDR1": ("PDR", "UDR"),
    "PDR": ("PDR", "EDR2"),
    "EDR2": ("SHDR", "UDR"),
    "UDR": ("RTI", "SDR"),
    "SIR": ("CIR", "TLR"),
    "CIR": ("SHIR", "EIR1"),
    "SHIR": ("SHIR", "EIR1"),
    "EIR1": ("PIR", "UIR"),
    "PIR": ("PIR", "EIR2"),
    "EIR2": ("SHIR", "UIR"),
    "UIR": ("RTI", "SDR"),
}


def tap_next(state, tms):
    return TAP_NEXT[state][tms]


class JtagTap:
    """A TAP with IDCODE (default instruction after reset), BYPASS (all ones) and a 4-bit IR.
    The capture value of the IR has its two LSBs 01 (IEEE 1149.1, Capture-IR)."""

    IR_BITS = 4
    IR_IDCODE = 0b0010
    IR_BYPASS = 0b1111
    IDCODE = (0x1 << 28) | (0x1234 << 12) | (0x0AB << 1) | 1

    def __init__(self):
        self.state = "TLR"
        self.ir = self.IR_IDCODE
        self.ir_shift = 0
        self.dr_shift = 0
        self.dr_len = 32
        self.bypass = 0

    def _dr_value(self):
        return self.IDCODE if self.ir == self.IR_IDCODE else self.bypass

    def tck_rise(self, tms, tdi):
        """The rising edge: TMS selects the next state; the shift registers take TDI."""
        s = self.state
        if s == "SHIR":
            self.ir_shift = (self.ir_shift >> 1) | (tdi << (self.IR_BITS - 1))
        elif s == "SHDR":
            if self.ir == self.IR_IDCODE:
                self.dr_shift = (self.dr_shift >> 1) | (tdi << 31)
            else:
                self.bypass = tdi
        if s == "CIR":
            self.ir_shift = 0b0001
        if s == "UIR":
            self.ir = self.ir_shift
        if s == "CDR":
            self.dr_shift = self._dr_value()
            if self.ir != self.IR_IDCODE:
                self.bypass = 0  # BYPASS captures 0 (IEEE 1149.1, BYPASS)
        if s == "TLR":
            self.ir = self.IR_IDCODE
        self.state = tap_next(s, tms)

    def tdo(self):
        """TDO as the TAP drives it in the current state (the LSB of the shift register)."""
        if self.state == "SHIR":
            return self.ir_shift & 1
        if self.state == "SHDR":
            if self.ir == self.IR_IDCODE:
                return self.dr_shift & 1
            return self.bypass
        return 0


def jtag_run(tap, tms_tdi):
    """Clock the TAP: tms_tdi is a list of (TMS, TDI) per TCK cycle. Returns the TDO value each
    cycle (the value the host samples on the TCK rising edge after the falling edge that
    changed it: TDO is sampled before the rising edge, as the host reads it)."""
    tdo = []
    for tms, tdi in tms_tdi:
        tdo.append(tap.tdo())
        tap.tck_rise(tms, tdi)
    return tdo


def jtag_wave(tap, ops, half=500_000):
    """The TAP's pins for a host sequence of (TMS, TDI) cycles at TCK = 1 MHz. The host changes
    TMS and TDI while TCK is low; the TAP samples them on the rising edge; TDO is the TAP's
    value while TCK is low (it changes at the falling edge). Returns the wave and the TDO value
    the host samples on each rising edge."""
    w = Wave({"tck": 0, "tms": 1, "tdi": 0, "tdo": 0})
    t = 0
    sampled = []
    for tms, tdi in ops:
        w.at(t)
        w.set("tck", 0)
        w.set("tms", tms)
        w.set("tdi", tdi)
        w.set("tdo", tap.tdo())
        sampled.append(tap.tdo())
        t += half
        w.at(t)
        w.set("tck", 1)
        tap.tck_rise(tms, tdi)
        t += half
    w.at(t)
    w.set("tck", 0)
    return w.end(t + half), sampled


def jtag_read_idcode_ops():
    """The host's (TMS, TDI) per TCK cycle for: Test-Logic-Reset to Run-Test/Idle, load IDCODE
    through Shift-IR (4 bits), then read 32 bits through Shift-DR, and back to Run-Test/Idle.
    The TMS values are the path TAP_NEXT gives, so the sequence is the standard's by
    construction; the test checks the states reached."""
    ir = JtagTap.IR_IDCODE
    ops = [(0, 0)]                                   # TLR -> RTI
    ops += [(1, 0), (1, 0), (0, 0), (0, 0)]          # RTI -> SelectDR -> SelectIR -> CaptureIR -> ShiftIR
    for i in range(4):                               # shift IR, exit on the last bit
        ops.append((1 if i == 3 else 0, (ir >> i) & 1))
    ops += [(1, 0), (0, 0)]                          # Exit1-IR -> UpdateIR -> RTI
    ops += [(1, 0), (0, 0), (0, 0)]                  # RTI -> SelectDR -> CaptureDR -> ShiftDR
    for i in range(32):                              # shift DR, exit on the last bit
        ops.append((1 if i == 31 else 0, 0))
    ops += [(1, 0), (0, 0)]                          # Exit1-DR -> UpdateDR -> RTI
    return ops


# ---------------------------------------------------------------------------
# SWD (ARM Debug Interface Architecture Specification ADIv5, SWD protocol): a request is 8 bits
# (start 1, APnDP, RnW, A[2:3] LSB first, even parity of those four, stop 0, park 1), then a
# turnaround (1 bit), the 3-bit ACK (LSB first: OK 001, WAIT 010, FAULT 100), then 32 data bits
# LSB first and an even parity bit. On a read the target drives the data right after the ACK;
# on a write the host drives the data after a turnaround. The target samples SWDIO on the rising
# edge of SWCLK, and the host changes SWDIO after the falling edge.
# ---------------------------------------------------------------------------
SWD_ACK = {"OK": 0b001, "WAIT": 0b010, "FAULT": 0b100}
SWD_LINE_RESET = [1] * 56
SWD_JTAG_TO_SWD = [0, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 1]  # 0xE79E, LSB first (ADIv5, JTAG-to-SWD switch)


def swd_parity(bits):
    return sum(bits) & 1  # even parity: the parity bit makes the number of ones even


class SwdTarget:
    """A serial wire DP with a DPIDR (read at address 0 with APnDP = 0) and a CTRL/STAT (address 4)
    register. wait_acks lists ACKs to return before the next normal one (for WAIT tests)."""

    def __init__(self, dpidr=0x2BA01477, wait_acks=()):
        self.dpidr = dpidr
        self.ctrl = 0
        self.wait_acks = list(wait_acks)
        self.ready = False

    def ack_for(self, apndp, rnw, addr):
        if self.wait_acks:
            return SWD_ACK[self.wait_acks.pop(0)]
        return SWD_ACK["OK"]


def swd_request_bits(apndp, rnw, addr):
    """The 8 request bits (start to park), LSB-first fields as ADIv5 defines them."""
    fields = [apndp, rnw, (addr >> 2) & 1, (addr >> 3) & 1]  # A[2:3] are address bits 2 and 3
    return [1] + fields + [swd_parity(fields)] + [0] + [1]


def swd_read_wave(target, apndp, addr, clk_ps=2 * US // 10):
    """The waveform for a read of one register from the target: request (host), turnaround,
    ACK and data (target), turnaround. Returns (wave with SWCLK and SWDIO, value, ack name).
    Each bit is one SWCLK period: the host changes SWDIO after the falling edge, and the target
    samples on the rising edge. The value is None unless the ACK is OK."""
    half = clk_ps // 2
    w = Wave({"swclk": 0, "swdio": 1})
    t = [0]

    def bit(level, drive_host=True):
        # one period: SWDIO changes at the falling edge, SWCLK rises mid-bit
        w.at(t[0])
        w.set("swclk", 0)
        w.set("swdio", level)
        t[0] += half
        w.at(t[0])
        w.set("swclk", 1)
        t[0] += half
        w.at(t[0])
        w.set("swclk", 0)

    for b in SWD_LINE_RESET:
        bit(b)
    for b in SWD_JTAG_TO_SWD:
        bit(b)
    for b in SWD_LINE_RESET:
        bit(b)
    bit(0)  # the idle clocks
    for b in swd_request_bits(apndp, 1, addr):
        bit(b)
    bit(1)  # turnaround: the host releases SWDIO; the target drives from here
    ack = target.ack_for(apndp, 1, addr)
    ack_name = next(k for k, v in SWD_ACK.items() if v == ack)
    for i in range(3):
        bit((ack >> i) & 1)
    value = None
    if ack_name == "OK":
        value = target.dpidr if (apndp == 0 and addr == 0) else target.ctrl
        bits = [(value >> i) & 1 for i in range(32)]
        for b in bits:
            bit(b)
        bit(swd_parity(bits))
    bit(0)  # turnaround back to the host
    w.end(t[0] + clk_ps)
    return w, value, ack_name


# ---------------------------------------------------------------------------
# PS/2 (the IBM PS/2 keyboard and auxiliary device interface: device-to-host frames of 11 bits,
# start 0, eight data bits LSB first, odd parity, stop 1; host-to-device inhibit and request to
# send; the device's ACK bit after a command byte). The device clock is 10 to 16.7 kHz with a
# 30 to 50 % duty cycle; the model uses 12.5 kHz (40 us half-periods, 50 % duty). A device frame
# changes DATA when CLK is high and the host samples on the falling edge of CLK; for a host
# command, the host changes DATA while CLK is low and the device samples on the rising edge.
# ---------------------------------------------------------------------------
PS2_HALF = 40 * US  # 12.5 kHz: inside the 10 to 16.7 kHz the interface allows
PS2_INHIBIT = 100 * US   # the host holds CLK low for at least 100 us to inhibit (request to send)


def ps2_odd_parity(byte):
    return 1 - (bin(byte).count("1") & 1)


def ps2_device_frame(w, t, byte, clk="clk", dat="dat"):
    """Append one device-to-host frame at time t (the device drives both lines). Returns t after
    the frame."""
    bits = [0] + [(byte >> i) & 1 for i in range(8)] + [ps2_odd_parity(byte), 1]
    for b in bits:
        # DATA changes while CLK is high, then CLK falls (the host samples here) and rises
        w.at(t)
        w.set(dat, b)
        w.set(clk, 1)
        t += PS2_HALF
        w.at(t)
        w.set(clk, 0)
        t += PS2_HALF
        w.at(t)
        w.set(clk, 1)
    t += PS2_HALF
    w.at(t)
    return t


def ps2_host_command(w, t, byte, dev_ack=True, clk="clk", dat="dat"):
    """The host's request to send (inhibit: CLK low 100 us, then DATA low with CLK released),
    then the command byte: 8 data bits, odd parity, stop, and the device's ACK bit (0)."""
    w.at(t)
    w.set(clk, 0)
    w.set(dat, 1)
    t += PS2_INHIBIT
    w.at(t)
    w.set(dat, 0)           # request to send: DATA low ...
    t += PS2_HALF
    w.at(t)
    w.set(clk, 1)           # ... then CLK released; the device starts clocking
    t += PS2_HALF
    bits = [(byte >> i) & 1 for i in range(8)] + [ps2_odd_parity(byte), 1]
    if dev_ack:
        bits.append(0)  # the device pulls DATA low for its ACK on the 11th clock
    for b in bits:
        w.at(t)
        w.set(clk, 0)   # the host changes DATA while CLK is low
        w.set(dat, b)
        t += PS2_HALF
        w.at(t)
        w.set(clk, 1)
        t += PS2_HALF
    w.at(t)
    return t


def ps2_tail_pulse(w, t, clk="clk", dat="dat"):
    """One more clock pulse after the last frame. sigrok's ps2 decoder emits a frame when the
    next falling edge of CLK arrives, so a trace that ends on a frame needs this pulse. DATA is
    held at its idle level (high)."""
    w.at(t)
    w.set(clk, 0)
    t += PS2_HALF
    w.at(t)
    w.set(clk, 1)
    t += PS2_HALF
    w.at(t)
    return t


def ps2_frames_from_wave(changes_clk, changes_dat, t_end):
    """A host's decoder: a device frame is read on each falling CLK edge while data is valid.
    Returns the list of (byte, parity_ok, stop_ok) per frame, in order."""
    frames = []
    fall = edges(changes_clk, "f")
    bits = [level_at(changes_dat, t - 1) for t in fall]
    i = 0
    while i + 11 <= len(bits):
        f = bits[i: i + 11]
        if f[0] != 0:
            i += 1
            continue
        byte = sum(b << k for k, b in enumerate(f[1:9]))
        parity_ok = f[9] == ps2_odd_parity(byte)
        frames.append((byte, parity_ok, f[10] == 1))
        i += 11
    return frames


# ---------------------------------------------------------------------------
# SWD target, reactive (ADIv5 serial wire, bit level). The test's bus driver calls on_falling(oe)
# at each SWCLK falling edge and on_rising(oe, bit) at each rising edge, with oe the chip's SWDIO
# output enable: oe 1 means the host drives the bit, oe 0 the target (or nobody, in a turnaround).
# The target expects a direction for every bit; a bit in the other direction is recorded in errors.
# ---------------------------------------------------------------------------
SWD_SWITCH_BITS = 0xE79E  # JTAG-to-SWD, LSB first (ADIv5)


class SwdPhy:
    """The target's bit protocol. Each transaction is a queue of bit slots: ('tgt', tag, bit) the
    target drives, ('rel', tag, None) nobody drives (the turnaround after a request), ('hold', tag, bit)
    the target keeps driving its last bit through the turnaround clock and releases at its rising
    edge (silicon holds the last bit until the turnaround's rising edge), ('host', tag, None) the host
    drives. overlap counts clocks where the chip drives SWDIO while the target drives it (or holds)."""

    def __init__(self, dpidr=0x2BA01477, wait_acks=()):
        self.dpidr = dpidr
        self.ctrl = 0
        self.wait_acks = list(wait_acks)
        self.switched = False
        self.window = 0
        self.ones = 0
        self.armed = False
        self.collecting = None  # the request bits being read, or None
        self.queue = []  # bit slots of the current transaction
        self.wbits = []  # host data bits of a write
        self.wpar = None  # host parity bit of a write
        self.txn = None  # the transaction being run: dict
        self.nok_mode = False  # after WAIT or FAULT on a write: host bits are line traffic
        self.nok_bits = 0
        self.log = []  # one dict per transaction: apndp, rnw, addr, ack, data, parity_ok
        self.errors = []
        self.overlap = []  # slots where the chip and the target both drove SWDIO

    def _ack_name(self, ack):
        return {v: k for k, v in SWD_ACK.items()}[ack]

    def on_falling(self, oe):
        """What the target drives for the next bit slot: 0 or 1, or None (released). Called at the
        SWCLK falling edge; the chip's oe is its SWDIO output enable."""
        if not self.queue:
            return None
        who, tag, value = self.queue[0]
        if who in ("tgt", "hold"):
            if oe == 1:
                self.overlap.append(tag)
            return value
        return None

    def on_rising(self, oe, bit):
        """The sample at the SWCLK rising edge: the host's bit when oe is 1, the target's bit when 0."""
        if not self.queue:
            return self._idle(oe, bit)
        who, tag, value = self.queue.pop(0)
        if who == "host" and oe != 1:
            self.errors.append(f"{tag}: the target expected the host to drive, the chip released SWDIO")
        if who in ("tgt", "rel") and oe != 0:
            self.errors.append(f"{tag}: the target drives, but the chip is driving SWDIO")
        if tag == "wdata":
            self.wbits.append(bit)
        elif tag == "wpar":
            self.wpar = bit
        if not self.queue:
            self._finish()
        return None

    def _idle(self, oe, bit):
        # after WAIT or FAULT with ORUNDETECT clear the host's clocks are line traffic: idle lows, then
        # a header or a line reset. No window is counted here: the first 1 after the turnaround starts a
        # request, and _request flags a request whose start, stop or park is wrong (a data phase whose
        # low bits cannot parse as a header is therefore an error, as the coordinator specified).
        if oe != 1:
            self.errors.append("the chip released SWDIO outside a transaction")
            return None
        self.ones = self.ones + 1 if bit else 0
        if not self.switched:
            self.window = (self.window >> 1) | (bit << 15)  # oldest bit at bit 0
            if self.window == SWD_SWITCH_BITS:
                self.switched = True
                self.armed = False
            return None
        if self.ones >= 50:  # line reset: the next 1 after the zeros starts a request
            self.armed = False
            self.collecting = None
            return None
        if self.collecting is not None:
            self.collecting.append(bit)
            if len(self.collecting) == 8:
                req, self.collecting = self.collecting, None
                self._request(req)
            return None
        if bit == 0:
            self.armed = True
        elif self.armed:
            self.armed = False
            self.collecting = [bit]
        return None

    def _request(self, req):
        start, apndp, rnw, a2, a3, par, stop, park = req
        addr = (a2 << 2) | (a3 << 3)
        if start != 1 or stop != 0 or park != 1 or (apndp + rnw + a2 + a3 + par) % 2:
            self.errors.append(f"bad request {req}")
        if self.wait_acks:
            ack = SWD_ACK[self.wait_acks.pop(0)]
        else:
            ack = SWD_ACK["OK"]
        ack_bits = [(ack >> i) & 1 for i in range(3)]
        self.txn = {"apndp": apndp, "rnw": rnw, "addr": addr, "ack": self._ack_name(ack), "data": None,
                    "parity_ok": None}
        q = [("rel", "turn", None)] + [("tgt", "ack", b) for b in ack_bits]
        if rnw:
            reg = (self.dpidr if addr == 0 else self.ctrl) if apndp == 0 else 0
            self.txn["data"] = reg
            if ack == SWD_ACK["OK"]:
                par = swd_parity([(reg >> i) & 1 for i in range(32)])
                q += [("tgt", "data", (reg >> i) & 1) for i in range(32)]
                q += [("tgt", "par", par), ("hold", "turn_hold", par)]
            else:
                q += [("hold", "turn_hold", ack_bits[2])]
        else:
            q += [("hold", "turn_hold", ack_bits[2])]
            if ack == SWD_ACK["OK"]:
                q += [("host", "wdata", None)] * 32 + [("host", "wpar", None)]
        self.queue = q
        self.wbits = []
        self.wpar = None

    def _finish(self):
        t = self.txn
        if t is None:
            return
        if not t["rnw"]:
            data_bits = self.wbits[:32]
            value = sum(b << i for i, b in enumerate(data_bits))
            t["data"] = value
            t["parity_ok"] = self.wpar == swd_parity(data_bits) if self.wpar is not None else None
            if t["ack"] == "OK" and t["apndp"] == 0 and t["addr"] == 4:
                self.ctrl = value
        self.log.append(t)
        self.txn = None
        if not t["rnw"] and t["ack"] != "OK":
            self.nok_bits = 0  # no data phase is expected: the next 1 must start a valid header
        self.armed = True  # the next 1 after the host's bits starts a request
