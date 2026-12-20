# SPDX-License-Identifier: Apache-2.0
#
# An S/PDIF (IEC 60958) biphase-mark subframe decoder for the pad waveform, written from the standard's frame format and
# sharing no code or table with the stimulus builder in test_tp_pe.py. Sources: subframe layout (preamble 4 slots, 24 audio
# bits LSB first in slots 4..27, V, U, C, P in slots 28..31, even parity over slots 4..31, a frame is two subframes, a block
# is 192 frames) is IEC 60958-1 (primary: the layout; the standard's text itself was not available, so the preamble half-cell
# patterns below are SECONDARY: the S/PDIF table in Wikipedia and sigrok's spdif decoder source, which agree).
# Preamble B (block start, channel 1): SECONDARY, UNVERIFIED against IEC 60958 (the stimulus builder in test_tp_pe.py takes the
# same table, and sigrok's spdif decoder cannot be used as a second source for B: it mislearns the pulse widths when a capture starts
# at a B preamble and labels the first subframes wrongly; M and W are cross-checked by sigrok's annotations).
# Preamble B, M (channel 1), W (channel 2); each is 8 half-cells, patterns for a preceding level
# of 0 (they are inverted when the preceding level is 1).
PREAMBLE = {"B": (1, 1, 1, 0, 1, 0, 0, 0), "M": (1, 1, 1, 0, 0, 0, 1, 0), "W": (1, 1, 1, 0, 0, 1, 0, 0)}


def decode(levels_at, t_first_rise, cell, nsub):
    """levels_at(t) -> pad level at time t (cycles). The first rising edge of the capture is half-cell 3 of the first
    subframe (every preamble starts 0,0,0,1 after the inversion for a preceding level of 1). Returns one dict per subframe:
    preamble, audio (24-bit int), v, u, c, parity_ok."""
    t0 = t_first_rise - 3 * cell
    out = []
    for n in range(nsub):
        hc = [levels_at(t0 + (64 * n + k + 0.5) * cell) for k in range(64)]
        # 64 half-cells per subframe: 8 preamble + 56 for 28 slots
        pre = tuple(hc[:8])
        norm = pre if pre[0] == 1 else tuple(1 - x for x in pre)
        name = next((k for k, v in PREAMBLE.items() if v == norm), None)
        bits = [int(hc[8 + 2 * i] != hc[9 + 2 * i]) for i in range(28)]  # slots 4..31, a 1 has a mid-cell transition
        # every cell boundary must have a transition (biphase mark)
        prev = hc[7]
        bmc_ok = True
        for i in range(28):
            if hc[8 + 2 * i] == prev:
                bmc_ok = False
            prev = hc[9 + 2 * i]
        audio = sum(b << i for i, b in enumerate(bits[:24]))
        out.append({"pre": name, "audio": audio, "v": bits[24], "u": bits[25], "c": bits[26],
                    "parity_ok": sum(bits) % 2 == 0, "bmc_ok": bmc_ok})
    return out
