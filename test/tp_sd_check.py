# SPDX-License-Identifier: Apache-2.0
#
# What happened on the SD pads, decoded from the waveform alone: it shares no code with the host side (tp_sd.py, a port of
# sd_card.c) or the card model (tp_sdcard.py). Frame formats and CRCs are from the SD Physical Layer Simplified
# Specification (command: start 0, transmission 1, index 6, argument 32, CRC7, end 1; response: start 0, transmission 0;
# R1/R6/R7 echo the index and carry a CRC7, R3 has index field 111111 and CRC field 1111111, R2 is 136 bits with the CRC7
# over its 120 bits; data block: start 0, data, CRC16 per data line, end 1). The spec text is not in this checkout, so the
# frame layouts are recalled from it (SECONDARY: sigrok's sdcard_sd decoder source agrees and is the second decoder).
#
# Samples are taken at each rising CLK edge (just before it): that is when a card or a host samples a line.
import bisect


def crc7(bits):
    """Remainder of bits * x^7 divided by x^7 + x^3 + 1 (polynomial long division)."""
    v = list(bits) + [0] * 7
    poly = [1, 0, 0, 0, 1, 0, 0, 1]  # x^7 + x^3 + 1
    for i in range(len(bits)):
        if v[i]:
            for j in range(8):
                v[i + j] ^= poly[j]
    return int("".join(map(str, v[-7:])), 2)


def crc16(bits):
    """Remainder of bits * x^16 divided by x^16 + x^12 + x^5 + 1."""
    v = list(bits) + [0] * 16
    poly = [1] + [0] * 3 + [1] + [0] * 6 + [1] + [0] * 4 + [1]  # 17 coefficients: x^16, x^12, x^5, 1
    assert len(poly) == 17 and poly[0] == 1 and poly[4] == 1 and poly[11] == 1 and poly[16] == 1
    for i in range(len(bits)):
        if v[i]:
            for j in range(17):
                v[i + j] ^= poly[j]
    return int("".join(map(str, v[-16:])), 2)


def num(bits):
    return int("".join(map(str, bits)), 2) if bits else 0


def sample(hist, clk_rises, lead=0.3):
    """Level of a pin history [(cycle, level)] just before each rising clock edge."""
    cs = [c for c, _ in hist]
    out = []
    for r in clk_rises:
        i = bisect.bisect_right(cs, r - lead) - 1
        out.append(hist[i][1] if i >= 0 else 1)
    return out


def decode_cmd_line(s):
    """Frames on the CMD line from its rising-edge samples. Returns a list of dicts in order:
    {'dir': 'cmd', 'k', 'idx', 'arg', 'crc_ok', 'end_ok', 'acmd'} and {'dir': 'resp', 'k', 'ncr', 'kind', ...}."""
    out = []
    k, n = 0, len(s)
    acmd = False
    while k < n:
        if s[k] != 0:
            k += 1
            continue
        if k + 48 > n:
            break
        f = s[k:k + 48]
        if f[1] != 1:  # a response with no command before it: framing error for this checker
            out.append({"dir": "stray", "k": k})
            k += 1
            continue
        idx, arg = num(f[2:8]), num(f[8:40])
        fr = {"dir": "cmd", "k": k, "idx": idx, "arg": arg, "crc": num(f[40:47]), "crc_ok": num(f[40:47]) == crc7(f[:40]), "end_ok": f[47] == 1,
              "acmd": acmd}
        out.append(fr)
        end_k = k + 47
        k += 48
        was_acmd, acmd = acmd, idx == 55
        if idx == 0 or not fr["crc_ok"]:  # CMD0 has no response; a card ignores a frame with a bad CRC
            continue
        length = 136 if (idx == 2 and not was_acmd) else 48
        while k < n and s[k] != 0:
            k += 1
        if k + length > n or k - end_k > 70:
            out.append({"dir": "resp", "k": k, "missing": True})
            continue
        g = s[k:k + length]
        r = {"dir": "resp", "k": k, "ncr": k - end_k, "tx_ok": g[1] == 0}
        if length == 136:
            r.update(kind="R2", idx_field=num(g[2:8]), reg=num(g[8:135]) if False else g[8:136], end_ok=g[135] == 1)
            body = g[8:128]  # the 120 bits the CRC7 covers
            r["crc_ok"] = num(g[128:135]) == crc7(body)
            r["cid"] = bytes(num(g[8 + 8 * i:16 + 8 * i]) for i in range(15))
        elif idx == 41 and was_acmd:
            r.update(kind="R3", idx_field=num(g[2:8]), ocr=num(g[8:40]), crc_field=num(g[40:47]), end_ok=g[47] == 1)
            r["crc_ok"] = r["idx_field"] == 0x3F and r["crc_field"] == 0x7F
        else:
            r.update(kind="R1/6/7", idx_field=num(g[2:8]), arg=num(g[8:40]), end_ok=g[47] == 1)
            r["crc_ok"] = num(g[40:47]) == crc7(g[:40]) and r["idx_field"] == idx
        out.append(r)
        k += length
    return out


def decode_block(dat_samples, after_k, nlines):
    """The first data block after clock index after_k: start bit 0 on every line, 4096 bits per line (1 line: 4096 on DAT0;
    4 lines: 1024 per line), CRC16 per line, end bit 1 per line. Returns (bytes, [crc_ok per line], end_ok, start_k)."""
    n = len(dat_samples[0])
    k = after_k
    while k < n and dat_samples[0][k] != 0:
        k += 1
    per = 4096 // nlines
    if k + 1 + per + 16 + 1 > n:
        return None
    lines = []
    ok = []
    for ln in range(nlines):
        d = dat_samples[ln][k + 1:k + 1 + per]
        c = dat_samples[ln][k + 1 + per:k + 1 + per + 16]
        ok.append(num(c) == crc16(d))
        lines.append(d)
    end_ok = all(dat_samples[ln][k + 1 + per + 16] == 1 for ln in range(nlines))
    if nlines == 1:
        bits = lines[0]
    else:  # nibble j of the block: DAT3..DAT0 = bits 3..0, high nibble first
        bits = []
        for j in range(per):
            for ln in (3, 2, 1, 0):
                bits.append(lines[ln][j])
    data = bytes(num(bits[8 * i:8 * i + 8]) for i in range(512))
    return data, ok, end_ok, k
