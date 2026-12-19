# SPDX-License-Identifier: Apache-2.0
#
# A host-link master with the contract's timing, for the bridge runs (eth_diff, eth_bridge).
#
# test.py's Link uses cocotbext-spi, whose SpiMaster waits one SCK period before and after every
# byte (about 2 * 2 * sck_half clk cycles of overhead per byte, even in burst mode). At sck_half 2
# that is 8 cycles per byte, on top of the 32 cycles per byte of the bits. FastLink drives the pins
# itself, one slot per falling clk edge, so a frame takes exactly
#
#     cs_setup + 8 * bytes * 2 * sck_half + cs_gap        clk cycles
#
# which is the chip-serve model (pgsim chip-serve, cs_setup and cs_gap as given). The measured
# totals match that formula for the 1-word read and the 1, 4, 8-word writes (eth_diff_host.py).
#
# Timing of one frame, from the rising edge where it starts (chip.md section 6):
#   - CS_N falls at the first falling edge, and SCK rises cs_setup cycles later (H-CS: at least
#     3 cycles from CS_N falling to the first SCK rise; cs_setup 3 is the contract value);
#   - each bit: SCK low for sck_half cycles (MOSI changes here), then high for sck_half cycles;
#     MISO is sampled 1 cycle after the rise (chip.md section 6, Sampling);
#   - CS_N stays low through the bits, then is high for cs_gap cycles (H-CS: at least 2 between
#     frames).
# The call returns at the rising edge that ends the last slot, so its clock delta is the frame's
# cycle count.
#
# MSB first, mode 0 (CPOL 0, CPHA 0), the same as test.py's Link.

from cocotb.triggers import FallingEdge, RisingEdge


class FastLink(object):
    def __init__(self, dut, sck_half, cs_setup=3, cs_gap=2):
        if sck_half < 2:
            raise ValueError("sck_half must be at least 2 (H-SCK)")
        if cs_setup < 3:
            raise ValueError("cs_setup must be at least 3 (chip.md section 6, H-CS)")
        if cs_gap < 2:
            raise ValueError("cs_gap must be at least 2 (chip.md section 6, H-CS)")
        self.dut = dut
        self.clk = dut.clk
        self.sck_half = sck_half
        self.cs_setup = cs_setup
        self.cs_gap = cs_gap
        self.last = (b"", b"")

    def frame_cycles(self, nbytes):
        return self.cs_setup + 8 * nbytes * 2 * self.sck_half + self.cs_gap

    async def frame(self, tx):
        tx = bytes(tx)
        bits = [(b >> (7 - i)) & 1 for b in tx for i in range(8)]
        H = self.sck_half
        setup, nbits, gap = self.cs_setup, len(bits), self.cs_gap
        total = setup + nbits * 2 * H + gap
        rx_bits = []
        for s in range(total):
            await FallingEdge(self.clk)
            cs, sck, mosi = 1, 0, 0
            if s < setup:
                cs = 0
            elif s < setup + nbits * 2 * H:
                r = s - setup
                k, p = divmod(r, 2 * H)
                cs = 0
                sck = 1 if p >= H else 0
                mosi = bits[k]
                if p == H + 1:  # one cycle after the SCK rise
                    rx_bits.append(int(self.dut.spi_miso.value))
            self.dut.spi_cs_n.value = cs
            self.dut.spi_sck.value = sck
            self.dut.spi_mosi.value = mosi
        await RisingEdge(self.clk)
        rx = bytes(int("".join(map(str, rx_bits[i:i + 8])), 2) for i in range(0, nbits, 8))
        self.last = (tx, rx)
        return rx
