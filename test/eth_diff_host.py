# SPDX-License-Identifier: Apache-2.0
#
# The host side of the Ethernet link differential (step 4). The same code runs against the RTL
# (test_eth_diff.py, through the cocotb bridge) and against `pgsim chip-serve` (eth_diff_serve.py,
# through SimTransport). Nothing here knows which side it is on: the transport and a clock are
# passed in. sw/host is used unmodified.
#
# Each link transaction is logged with the clock before and after it (clock units are the
# transport's own: rising clk edges on the RTL, chip-serve cycles on chip-serve). The request and
# reply bytes are kept so FLEVEL reads can be picked out of the trace.
#
# Setup is the one in test_eth_bridge.py (eth_udp_tx.json, SM0 at clkdiv 1.0, joined 8-word TX
# FIFO, LCU from the program JSON), so both sides run the same program with the same registers.

import json
from pathlib import Path

import ethernet as ef  # sw/host, on sys.path via the caller
import polyglot as pg

PROGRAM = Path(__file__).resolve().parent.parent / "programs" / "eth_udp_tx" / "eth_udp_tx.json"
JOINED_DEPTH = 8
MAC_SRC = bytes([0x02, 0x00, 0x00, 0x00, 0x00, 0x01])  # as test_proto_eth_tx.MAC_SRC
FLEVEL_HDR = "800014"  # one-word read of REG_FLEVEL: command 0x80, address 0x0014


class Logged(object):
    """Transport wrapper: logs each xfer with the clock before and after it."""

    def __init__(self, inner, clock):
        self.inner = inner
        self.clock = clock
        self.log = []

    def xfer(self, data, timeout_us=None):
        data = bytes(data)
        t0 = self.clock()
        rx = bytes(self.inner.xfer(data))
        t1 = self.clock()
        self.log.append({"t0": t0, "t1": t1, "req": data.hex(), "rep": rx.hex()})
        return rx

    def close(self):
        pass


def setup(chip):
    """Load eth_udp_tx and configure SM0 and its LCU, as test_eth_bridge._host_eth does."""
    data = json.loads(PROGRAM.read_text())
    lcu = data["programs"][0]["lcu"]
    chip.load(data, page=0, offset=0, name="eth_udp_tx")
    shift = 0x0008_0000 | 0x0002_0000 | (0x4000_0000 if JOINED_DEPTH == 8 else 0)
    pinctrl = 6 | (6 << 5) | (2 << 26) | (1 << 20)
    chip._reg_write(pg.REG_SM + pg.SM_CLKDIV, 0x0001_0000)
    chip._reg_write(pg.REG_SM + pg.SM_EXECCTRL, 31 << 12)
    chip._reg_write(pg.REG_SM + pg.SM_SHIFTCTRL, shift)
    chip._reg_write(pg.REG_SM + pg.SM_PINCTRL, pinctrl)
    chip._reg_write(pg.REG_SM + pg.SM_EXT, 0)
    chip.lcu_write_cfg(0, lcu["LCU_CFG"] & 0x00FF_FFFF)
    chip.lcu_write_poly(0, lcu["LCU_POLY"])
    chip.lcu_write_rxcfg(0, lcu["LCU_RXCFG"])
    return chip.sm(0)


def describe(entry):
    """Kind and size of one logged transaction, from its request bytes."""
    req = entry["req"]
    if req.startswith(FLEVEL_HDR):
        return "flevel_read", 1
    fixed = req.startswith("40")
    n = (len(req) // 2 - 3) // 4
    return ("txf_write_fixed" if fixed else "txf_write"), n


def flevel_value(entry):
    """The FLEVEL word of a FLEVEL read reply (bytes 4 to 8 of the reply)."""
    return int(entry["rep"][8:16], 16)


def _since(chip_log, n0):
    out = []
    for e in chip_log[n0:]:
        kind, n = describe(e)
        out.append({"kind": kind, "words": n, "cycles": e["t1"] - e["t0"],
                    "t0": e["t0"], "t1": e["t1"],
                    "flevel": flevel_value(e) if kind == "flevel_read" else None})
    return out


def micro(chip, transport, sm):
    """One transaction of each kind, three times each, on the idle SM (no program running)."""
    addr = pg.REG_TXF + 4 * sm.n
    ops = [
        ("flevel_read", lambda: chip._reg_read(pg.REG_FLEVEL)),
        ("txf_write_1", lambda: chip.write(addr, [0x11], fixed=True)),
        ("txf_write_4", lambda: chip.write(addr, [1, 2, 3, 4], fixed=True)),
        ("txf_write_8", lambda: chip.write(addr, list(range(8)), fixed=True)),
    ]
    res = {}
    for name, fn in ops:
        runs = []
        for _ in range(3):
            n0 = len(transport.log)
            fn()
            runs.append(_since(transport.log, n0))
        res[name] = runs
    return res


def _sender(kind):
    """The library call for a send mode: send(), burst_send() with the default room, or
    burst_send() with min_room 6."""
    import ethernet as lib

    if kind == "send":
        return lambda chip, sm, eth: lib.send(chip, sm, eth, depth=JOINED_DEPTH)
    if kind == "burst":
        return lambda chip, sm, eth: lib.burst_send(chip, sm, eth, depth=JOINED_DEPTH)
    if kind == "burst6":
        return lambda chip, sm, eth: lib.burst_send(chip, sm, eth, depth=JOINED_DEPTH, min_room=6)
    raise ValueError(kind)


def burst(chip, transport, sm, frames, kind="burst"):
    """Each frame sent back to back with the library call for kind. Records every transaction, the
    FLEVEL reads in order, and the error (if any) with the transaction index where it happened."""
    send_fn = _sender(kind)
    out = {"frames": []}
    for i, eth in enumerate(frames):
        n0 = len(transport.log)
        err = None
        try:
            send_fn(chip, sm, eth)
        except pg.ChipError as e:
            err = str(e)
        txns = _since(transport.log, n0)
        out["frames"].append({
            "frame": i, "length": len(eth), "error": err,
            "tx_fifo_after": sm.tx_fifo(), "txstall": sm.txstall(),
            "txns": txns,
            "flevel_seq": [t["flevel"] for t in txns if t["kind"] == "flevel_read"],
        })
        if err:
            break
    return out


def plan():
    """Two 82-byte frames (the frame of test_eth_bridge, unaligned)."""
    f = ef.frame(bytes(range(40)), MAC_SRC)
    return [f, f]


def run(chip, transport, mode):
    """One measurement on one side, on a clean chip: mode "micro" (one transaction of each kind)
    or "burst" (burst_send of the plan). The two modes need separate clean chips, because the
    micro writes leave junk in the TX FIFO and the program cannot be loaded twice."""
    sm = setup(chip)
    if mode == "micro":
        return {"micro": micro(chip, transport, sm)}
    if mode in ("burst", "send", "burst6"):
        return {mode: burst(chip, transport, sm, plan(), kind=mode)}
    raise ValueError(mode)
