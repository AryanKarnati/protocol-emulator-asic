"""An IEEE 1149.1 TAP controller model for the jtag tests (written from the standard's state table).

It samples TCK, TMS and TDI on each rising TCK edge and changes TDO on each falling edge, as 1149.1
requires. Instructions: IR is 4 bits. The opcodes are IDCODE (0001, the reset instruction) and
BYPASS (1111). The data registers are the 32-bit IDCODE and the 1-bit bypass register.
"""

TLR, RTI = "TLR", "RTI"
SEL_DR, CAP_DR, SHIFT_DR, EXIT1_DR, PAUSE_DR, EXIT2_DR, UPDATE_DR = (
    "SelDR", "CapDR", "ShDR", "Ex1DR", "PauDR", "Ex2DR", "UpdDR")
SEL_IR, CAP_IR, SHIFT_IR, EXIT1_IR, PAUSE_IR, EXIT2_IR, UPDATE_IR = (
    "SelIR", "CapIR", "ShIR", "Ex1IR", "PauIR", "Ex2IR", "UpdIR")

NEXT = {
    TLR: (RTI, TLR),
    RTI: (RTI, SEL_DR),
    SEL_DR: (CAP_DR, SEL_IR),
    CAP_DR: (SHIFT_DR, EXIT1_DR),
    SHIFT_DR: (SHIFT_DR, EXIT1_DR),
    EXIT1_DR: (PAUSE_DR, UPDATE_DR),
    PAUSE_DR: (PAUSE_DR, EXIT2_DR),
    EXIT2_DR: (SHIFT_DR, UPDATE_DR),
    UPDATE_DR: (RTI, SEL_DR),
    SEL_IR: (CAP_IR, TLR),
    CAP_IR: (SHIFT_IR, EXIT1_IR),
    SHIFT_IR: (SHIFT_IR, EXIT1_IR),
    EXIT1_IR: (PAUSE_IR, UPDATE_IR),
    PAUSE_IR: (PAUSE_IR, EXIT2_IR),
    EXIT2_IR: (SHIFT_IR, UPDATE_IR),
    UPDATE_IR: (RTI, SEL_DR),
}  # NEXT[state][tms]

IDCODE_VALUE = 0x2B1D10F5  # LSB 1, as 1149.1 requires of IDCODE
OP_IDCODE, OP_BYPASS = 0x1, 0xF


class TapModel(object):
    def __init__(self, idcode=IDCODE_VALUE, tco_cycles=0):
        # tco_cycles: extra sysclk cycles between the TCK falling edge at the pad and TDO changing at the pad
        # (the TAP's clock-to-out plus the pad delay; real TAPs: 5 to 25 ns, plus about 10 ns, so 1 to 3 cycles
        # at 60 MHz). The stepper itself adds one cycle between a pad change and the model's answer.
        self.tco = tco_cycles
        self.pending = []  # [cycles left, TDO value]
        self.idcode = idcode
        self.state = TLR
        self.ir = OP_IDCODE
        self.sr = 0
        self.sr_len = 32
        self.last_tck = 0
        self.tdo = 0
        self.edges = []  # cycles of the rising TCK edges, with the cycle count given to step()
        self.clock = 0

    def _dr_len(self):
        return 32 if self.ir == OP_IDCODE else 1

    def step(self, tck, tms, tdi):
        """Advance by one sysclk cycle with the pins as the chip drives them. Returns TDO."""
        self.clock += 1
        for item in self.pending:
            item[0] -= 1
        while self.pending and self.pending[0][0] <= 0:
            self.tdo = self.pending.pop(0)[1]
        if tck and not self.last_tck:  # rising edge: sample TMS and TDI, act, change state
            self.edges.append(self.clock)
            st = self.state
            if st == CAP_DR:
                self.sr = self.idcode if self.ir == OP_IDCODE else 0
                self.sr_len = self._dr_len()
            elif st == CAP_IR:
                self.sr = 0b0001  # the standard's IR capture pattern (LSBs 01)
                self.sr_len = 4
            elif st == SHIFT_DR:
                self.sr = (self.sr >> 1) | (tdi << (self.sr_len - 1))
            elif st == SHIFT_IR:
                self.sr = (self.sr >> 1) | (tdi << 3)
            nxt = NEXT[st][tms]
            if nxt == UPDATE_IR:
                self.ir = self.sr & 0xF
            if nxt == TLR:
                self.ir = OP_IDCODE
            self.state = nxt
        if (not tck) and self.last_tck:  # falling edge: TDO changes
            new = (self.sr & 1) if self.state in (SHIFT_DR, SHIFT_IR) else 0
            if self.tco <= 0:
                self.tdo = new
            else:
                self.pending.append([self.tco, new])
        self.last_tck = tck
        return self.tdo
