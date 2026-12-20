# SPDX-License-Identifier: Apache-2.0
#
# The chip binding for mp_shim and cp_shim (block 7, ruling 5). A script's own
# StateMachine(...) arguments become the chip configuration, through the real host library
# (sw/host/polyglot.py): the program is loaded into IMEM, the divider comes from the
# library's own formula for the 60 MHz chip clock, pins are mapped by `pinmap`.
#
# It runs in a bridge thread (test/host_bridge.py). `sim` is the simulator side:
#   sim.sleep_cycles(n)   blocks the thread while the simulation advances n clock cycles
#   sim.cycle()           clock cycles since the test started
#   sim.uart_write(...)   optional far end for machine.UART
# Deliberate assumptions, all listed in docs/third_party.md:
#   - the chip has no pull-ups: pull_in_pin_up and Pin.PULL_UP are ignored (the testbench idles
#     the pad high);
#   - a requested PIO frequency above 60 MHz is clamped to divider 1 (the script's own formula
#     then reads the real frequency from StateMachine.frequency);
#   - sleep() advances the simulated clock by seconds / sleep_scale; this is host idle time and
#     does not change any PIO setting;
#   - freq_scale multiplies the requested PIO frequency (default 1: the divider the formula
#     gives at 60 MHz). Tests leave it at 1.
import array

import polyglot as pg

from cp_shim import StopScript as CpStop
from mp_shim import StopScript as MpStop

CHIP_HZ = 60000000


class Stop(MpStop, CpStop):
    pass


def _bswap(w):
    return int.from_bytes(w.to_bytes(4, "little"), "big")


class ChipBackend(object):
    def __init__(self, transport, sim, pinmap, sleep_scale=1.0, freq_scale=1.0, max_cycles=None,
                 max_sleeps=None, chunk=20000):
        self.chip = pg.Chip(transport)
        self.sim = sim
        self.pinmap = pinmap
        self.sleep_scale = sleep_scale
        self.freq_scale = freq_scale
        self.max_cycles = max_cycles
        self.max_sleeps = max_sleeps
        self.sleeps = 0
        self.chunk = chunk
        self.absent = set()
        self.cfg = {}  # sm id -> what the script configured (for the tests' expectations)
        self.handlers = {}
        self.sm_info = {}
        self.bg = []
        self.outputs = {}
        self.irq_calls = []  # (sm id, cycle) of every MicroPython handler call
        self.CPStateMachine = _make_cp_class(self)

    # ---- time -------------------------------------------------------------------------
    def check_budget(self):
        if self.max_cycles is not None and self.sim.cycle() >= self.max_cycles:
            raise Stop()

    def now(self):
        return self.sim.cycle() / float(CHIP_HZ) * self.sleep_scale

    def sleep(self, s):
        self.sleeps += 1
        left = int(s * CHIP_HZ / self.sleep_scale)
        while left > 0:
            self.check_budget()
            self.service()
            n = min(left, self.chunk)
            if self.max_cycles is not None:
                n = max(1, min(n, self.max_cycles - self.sim.cycle()))
            self.sim.sleep_cycles(n)
            left -= n
        self.check_budget()
        if self.max_sleeps is not None and self.sleeps >= self.max_sleeps:
            raise Stop()

    def idle(self, n=200):
        self.check_budget()
        self.sim.sleep_cycles(n)

    def service(self):
        for b in list(self.bg):
            b.feed()
        if self.handlers:
            fl = self.chip.irq()
            for sm_id, h in list(self.handlers.items()):
                if fl & (1 << sm_id):
                    self.chip.irq_clear(1 << sm_id)
                    self.irq_calls.append((sm_id, self.sim.cycle()))
                    h()

    # ---- pins ---------------------------------------------------------------------------
    def chip_pin(self, p):
        if isinstance(p, int):
            key = p
        elif hasattr(p, "id"):
            key = p.id
        else:
            key = p.name
        if key not in self.pinmap:
            raise KeyError("script pin %r has no chip pin in the pin map" % (key,))
        return self.pinmap[key]

    def dio_set(self, pin, v):
        name = getattr(pin, "name", pin)
        self.outputs[name] = bool(v)
        if hasattr(self.sim, "dio_set"):
            self.sim.dio_set(name, bool(v))

    def pin_new(self, id, mode, pull):
        pass

    def pin_value(self, id, v):
        if v is not None:
            self.dio_set(id, v)
            return None
        return 0

    def uart_write(self, id, baud, kw, data):
        return self.sim.uart_write(id, baud, kw, data)

    # ---- MicroPython StateMachine -------------------------------------------------------
    def sm_new(self, id):
        if id >= self.chip.num_sms:
            self.absent.add(id)

    def _kw_pins(self, kw):
        out = {}
        for k, v in kw.items():
            if k in ("in_base", "out_base", "set_base", "sideset_base", "jmp_pin") and v is not None:
                out[k] = self.chip_pin(v)
            elif k == "freq":
                out[k] = min(int(v * self.freq_scale), CHIP_HZ) if v > 0 else v
            else:
                out[k] = v
        return out

    def sm_init(self, id, prog, kw):
        if id in self.absent:
            self.cfg[id] = {"absent": True, "kw": dict(kw)}
            return
        if not len(prog[0]):  # empty @asm_pio program: a NOP stands in; the script never enables it
            prog = [array.array("H", [0xA042])] + list(prog[1:])
        k = self._kw_pins(kw)
        self.sm_info[id] = {"prog": prog, "kw": k}
        h = self.chip.sm(id).init(prog, **k)
        self.cfg[id] = {"kw": k, "loaded": h, "orig_kw": dict(kw)}

    def sm_sideset(self, id):
        p = pg.program_from_rp2(self.sm_info[id]["prog"])
        if not p.side_count:
            return (0, False)
        return (p.side_count - (1 if p.side_opt else 0), bool(p.side_opt))

    def sm_active(self, id, v):
        if id in self.absent:
            return 0
        s = self.chip.sm(id)
        if v is None:
            return int(s.active())
        s.active(v)
        return None

    def sm_restart(self, id):
        if id not in self.absent:
            self.chip.sm(id).restart()

    def sm_exec(self, id, instr):
        if id not in self.absent:
            self.chip.sm(id).exec(instr)

    def _tx_depth(self, id):
        sc = self.chip._shadow.get(0x200 + 0x40 * id + 0x08, 0)
        return 8 if (sc >> 30) & 1 else 4

    def _push_words(self, id, words):
        pos = 0
        while pos < len(words):
            self.check_budget()
            self.service()
            free = self._tx_depth(id) - self.chip.fifo_levels(id)[0]
            if free <= 0:
                self.idle()
                continue
            n = min(free, len(words) - pos)
            self.chip.write(pg.REG_TXF + 4 * id, words[pos:pos + n], fixed=n > 1)
            pos += n

    def sm_put(self, id, value, shift):
        if id in self.absent:
            return
        if isinstance(value, int):
            vals = [value & 0xFFFFFFFF]
        else:
            vals = [int(x) for x in memoryview(value).tolist()]
        self._push_words(id, [((v << shift) & 0xFFFFFFFF) for v in vals])

    def sm_get(self, id, buf, shift):
        if id in self.absent:
            return 0

        def one():
            while True:
                self.check_budget()
                self.service()
                if self.chip.fifo_levels(id)[1] > 0:
                    return self.chip.sm(id).get() >> shift
                self.idle()

        if buf is None:
            return one()
        for i in range(len(buf)):
            buf[i] = one()
        return buf

    def sm_rx_fifo(self, id):
        return 0 if id in self.absent else self.chip.fifo_levels(id)[1]

    def sm_tx_fifo(self, id):
        return 0 if id in self.absent else self.chip.fifo_levels(id)[0]

    def sm_irq(self, id, handler, trigger):
        if handler is None:
            self.handlers.pop(id, None)
        else:
            self.handlers[id] = handler
        return None


# ---- CircuitPython rp2pio.StateMachine -------------------------------------------------
def _isz(mv):
    """Element size as CircuitPython sees it: 'L' and 'l' are 4 bytes there (8 on 64-bit CPython)."""
    return 4 if mv.format in ("L", "l") else mv.itemsize


def _elems(buf, start=0, end=None):
    mv = memoryview(buf)
    size = _isz(mv)
    vals = [int(x) for x in mv.tolist()]
    end = len(vals) if end is None else end
    return [v & ((1 << (8 * size)) - 1) for v in vals[start:end]], size


def _replicate(v, size):
    return {1: v * 0x01010101, 2: v * 0x00010001, 4: v}[size] & 0xFFFFFFFF


def _make_cp_class(be):
    class CPStateMachine(object):
        _next = [0]

        def __init__(self, program, frequency, *, init=None, may_exec=None, first_out_pin=None,
                     out_pin_count=1, initial_out_pin_state=0, initial_out_pin_direction=0xFFFFFFFF,
                     first_in_pin=None, in_pin_count=1, pull_in_pin_up=0, pull_in_pin_down=0,
                     jmp_pin=None, first_set_pin=None, set_pin_count=1, initial_set_pin_state=0,
                     initial_set_pin_direction=0x1F, first_sideset_pin=None, sideset_pin_count=1,
                     initial_sideset_pin_state=0, initial_sideset_pin_direction=0x1F,
                     sideset_enable=False, sideset_pindirs=False, wait_for_txstall=True,
                     auto_pull=False, pull_threshold=32, out_shift_right=True, auto_push=False,
                     push_threshold=32, in_shift_right=True, wrap_target=0, wrap=-1, offset=-1,
                     user_interruptible=False, pio_version=0, fifo_type="auto", **ignored):
            if pio_version != 0:
                raise NotImplementedError("PIO version %d programs are not supported by this chip" % pio_version)
            self.be = be
            self.id = CPStateMachine._next[0] % be.chip.num_sms
            CPStateMachine._next[0] += 1
            chip = be.chip
            words = [int(w) for w in program]
            if wrap < 0:
                wrap = len(words) - 1
            side_count = 0
            if first_sideset_pin is not None and sideset_pin_count:
                side_count = sideset_pin_count + (1 if sideset_enable else 0)
            sc = (((pull_threshold & 31) << 25) | ((push_threshold & 31) << 20)
                  | ((1 if out_shift_right else 0) << 19) | ((1 if in_shift_right else 0) << 18)
                  | ((1 if auto_pull else 0) << 17) | ((1 if auto_push else 0) << 16))
            prog = pg.Program(words, name="cp%d" % self.id, wrap_target=wrap_target, wrap=wrap,
                              side_count=side_count, side_opt=bool(sideset_enable) and side_count > 0,
                              side_pindir=bool(sideset_pindirs), shiftctrl=sc,
                              origin=offset if offset >= 0 else -1)
            self.wait_for_txstall = wait_for_txstall
            self.push_threshold = push_threshold
            self.in_shift_right = in_shift_right
            f = min(int(frequency * be.freq_scale), CHIP_HZ)
            kw = {"freq": f}
            if first_in_pin is not None:
                kw["in_base"] = be.chip_pin(first_in_pin)
            if first_out_pin is not None:
                kw["out_base"] = be.chip_pin(first_out_pin)
                kw["out_count"] = out_pin_count
            if first_set_pin is not None:
                kw["set_base"] = be.chip_pin(first_set_pin)
                kw["set_count"] = set_pin_count
            if first_sideset_pin is not None and side_count:
                kw["sideset_base"] = be.chip_pin(first_sideset_pin)
            if jmp_pin is not None:
                kw["jmp_pin"] = be.chip_pin(jmp_pin)
            self.sm = chip.sm(self.id)
            self.handle = self.sm.init(chip.load(prog), **kw)
            self.kw = kw
            be.cfg[self.id] = {"kw": kw, "loaded": self.handle, "prog": prog}
            for (first, cnt, state, direction) in (
                (first_out_pin, out_pin_count, initial_out_pin_state, initial_out_pin_direction),
                (first_set_pin, set_pin_count, initial_set_pin_state, initial_set_pin_direction),
                (first_sideset_pin, sideset_pin_count, initial_sideset_pin_state, initial_sideset_pin_direction),
            ):
                if first is None:
                    continue
                base = be.chip_pin(first)
                mask = ((1 << cnt) - 1) << base
                self.sm.set_pins_with_mask((state << base) & mask, mask)
                self.sm.set_pindirs_with_mask((direction << base) & mask, mask)
            if init is not None:
                for ins in init:
                    self.sm.exec(int(ins))
            self.sm.active(1)
            self._bg = None

        @property
        def frequency(self):
            div = be.chip._shadow.get(0x200 + 0x40 * self.id, 0x00010000)
            return int(round(CHIP_HZ * 256.0 / (div >> 8)))  # CircuitPython: an int

        @frequency.setter
        def frequency(self, f):
            f = min(int(f * be.freq_scale), CHIP_HZ)
            self.sm._wr(0, pg._divider(f, None))

        @property
        def txstall(self):
            return self.sm.txstall()

        def clear_txstall(self):
            self.sm.clear_txstall()

        @property
        def rxstall(self):
            return bool((be.chip._reg_read(pg.REG_FDEBUG) >> self.id) & 1)

        @property
        def in_waiting(self):
            be.check_budget()
            return be.chip.fifo_levels(self.id)[1]

        @property
        def pending(self):
            return be.chip.fifo_levels(self.id)[0]

        def clear_rxfifo(self):
            while self.in_waiting:
                self.sm.get()
            be.chip._reg_write(pg.REG_FDEBUG, (1 << 8 << self.id) | (1 << self.id))

        def write(self, buf, start=0, end=None):
            vals, size = _elems(buf, start, end)
            words = [_replicate(v, size) for v in vals]
            be._push_words(self.id, words)
            if self.wait_for_txstall:
                # cleared after the last word is queued: a stall seen from here on is a real one
                # (all words consumed), not the idle stall before the data arrived
                self.sm.clear_txstall()
                while not self.sm.txstall():
                    be.idle()
                    be.service()

        def _in_value(self, w):
            t = self.push_threshold
            if t >= 32:
                return w
            return (w >> (32 - t)) if self.in_shift_right else (w & ((1 << t) - 1))

        def readinto(self, buf, start=0, end=None):
            mv = memoryview(buf)
            size = _isz(mv)
            n = len(mv) if end is None else end
            for i in range(start, n):
                while True:
                    be.check_budget()
                    be.service()
                    if be.chip.fifo_levels(self.id)[1] > 0:
                        break
                    be.idle()
                v = self._in_value(self.sm.get()) & ((1 << (8 * size)) - 1)
                if mv.format in ("b", "h", "i", "l") and v >= 1 << (8 * size - 1):
                    v -= 1 << (8 * size)
                mv[i] = v
            return n - start

        def write_readinto(self, out_buf, in_buf, out_start=0, out_end=None, in_start=0, in_end=None):
            vals, size = _elems(out_buf, out_start, out_end)
            words = [_replicate(v, size) for v in vals]
            mv = memoryview(in_buf)
            isz = _isz(mv)
            want = (len(mv) if in_end is None else in_end) - in_start
            got = 0
            pos = 0
            while got < want:
                be.check_budget()
                be.service()
                if pos < len(words):
                    free = be._tx_depth(self.id) - be.chip.fifo_levels(self.id)[0]
                    if free > 0:
                        n = min(free, len(words) - pos)
                        be.chip.write(pg.REG_TXF + 4 * self.id, words[pos:pos + n], fixed=n > 1)
                        pos += n
                if be.chip.fifo_levels(self.id)[1] > 0:
                    mv[in_start + got] = self._in_value(self.sm.get()) & ((1 << (8 * isz)) - 1)
                    got += 1
                else:
                    be.idle(50)

        def background_write(self, once=None, loop=None, swap=False):
            if self._bg is not None:
                be.bg.remove(self._bg)
                self._bg = None
            data = loop if loop is not None else once
            if data is None:
                return
            mv = memoryview(data)
            size = _isz(mv)
            msk = (1 << (8 * size)) - 1
            me = self

            def word(i):  # read live, as DMA does: later changes to the buffer are seen
                w = _replicate(int(mv[i]) & msk, size)
                return _bswap(w) if swap else w

            class BG(object):
                pos = 0

                def feed(b):
                    while len(mv):
                        be.check_budget()  # a looped buffer drained as fast as it is refilled would never leave this loop
                        free = be._tx_depth(me.id) - be.chip.fifo_levels(me.id)[0]
                        if free <= 0:
                            return
                        if b.pos >= len(mv):
                            if loop is None:
                                be.bg.remove(b)
                                return
                            b.pos = 0
                        n = min(free, len(mv) - b.pos)
                        be.chip.write(pg.REG_TXF + 4 * me.id, [word(b.pos + k) for k in range(n)], fixed=n > 1)
                        b.pos += n

            self._bg = BG()
            be.bg.append(self._bg)
            self._bg.feed()

        def stop_background_write(self):
            self.background_write()

        def stop(self):
            self.sm.active(0)

        def restart(self):
            self.sm.restart()

        def run(self, instructions):
            for i in instructions:
                self.sm.exec(int(i))

        def deinit(self):
            self.background_write()
            self.sm.active(0)

        def __enter__(self):
            return self

        def __exit__(self, *a):
            self.deinit()

    return CPStateMachine
