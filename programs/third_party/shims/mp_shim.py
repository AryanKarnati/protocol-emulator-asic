# SPDX-License-Identifier: Apache-2.0
#
# A thin MicroPython environment for the unmodified examples/rp2/*.py scripts of the pinned
# micropython tree (block 7, ruling 5). The script runs under CPython. What it imports is:
#
#   rp2        the real ports/rp2/modules/rp2.py of v1.29.0 (the @asm_pio assembler), unchanged,
#              loaded over a stub of its C half, _rp2
#   _rp2       PIO constants and a StateMachine whose methods call a backend
#   machine    Pin, UART (only what the scripts use)
#   micropython, _thread, time (ticks_ms, sleep_ms, sleep, ...)
#
# The backend is the chip (programs/third_party/shims/chip_backend.py) or a recorder (static
# triage). The scripts' own StateMachine(...) arguments are captured and become the chip
# configuration. Nothing here changes what a script computes: sleep() only advances the
# simulated time.
import importlib.util
import os
import sys
import types

HERE = os.path.dirname(os.path.abspath(__file__))
RP2_PY = os.path.join(HERE, "..", "micropython", "ports", "rp2", "modules", "rp2.py")


class StopScript(BaseException):
    """Raised by a backend to end a script that would run forever (a bounded run)."""


_NAMES = ("micropython", "_rp2", "machine", "_thread", "time", "rp2")
_saved = {}


def uninstall():
    """Put back the modules install() replaced."""
    for n in _NAMES:
        if n in _saved:
            old = _saved.pop(n)
            if old is None:
                sys.modules.pop(n, None)
            else:
                sys.modules[n] = old


def install(backend):
    """Put the stub modules in sys.modules and return the loaded rp2 module."""
    for n in _NAMES:
        _saved.setdefault(n, sys.modules.get(n))
    mp = types.ModuleType("micropython")
    mp.const = lambda x: x
    sys.modules["micropython"] = mp

    rp = types.ModuleType("_rp2")

    class PIO(object):
        SHIFT_LEFT = 0
        SHIFT_RIGHT = 1
        JOIN_NONE = 0
        JOIN_TX = 1
        JOIN_RX = 2
        IN_LOW = 0
        IN_HIGH = 1
        OUT_LOW = 2
        OUT_HIGH = 3

    class StateMachine(object):
        def __init__(self, id, prog=None, **kw):
            self.id = id
            self._b = backend
            backend.sm_new(id)
            if prog is not None:
                self.init(prog, **kw)

        def init(self, prog, **kw):
            self._b.sm_init(self.id, prog, kw)

        def active(self, v=None):
            return self._b.sm_active(self.id, v)

        def restart(self):
            self._b.sm_restart(self.id)

        def exec(self, instr):
            if not isinstance(instr, int):
                import rp2 as _rp2mod

                n, opt = self._b.sm_sideset(self.id)
                instr = _rp2mod.asm_pio_encode(instr, n, opt)
            self._b.sm_exec(self.id, instr)

        def put(self, value, shift=0):
            self._b.sm_put(self.id, value, shift)

        def get(self, buf=None, shift=0):
            return self._b.sm_get(self.id, buf, shift)

        def rx_fifo(self):
            return self._b.sm_rx_fifo(self.id)

        def tx_fifo(self):
            return self._b.sm_tx_fifo(self.id)

        def irq(self, handler=None, trigger=1, hard=False):
            return self._b.sm_irq(self.id, (lambda: handler(self)) if handler is not None else None, trigger)

    rp.PIO = PIO
    rp.StateMachine = StateMachine
    sys.modules["_rp2"] = rp

    mc = types.ModuleType("machine")

    class Pin(object):
        IN = 0
        OUT = 1
        PULL_UP = 2
        PULL_DOWN = 1

        def __init__(self, id, mode=-1, pull=-1, **kw):
            self.id = id
            self.mode = mode
            backend.pin_new(id, mode, pull)

        def value(self, v=None):
            return backend.pin_value(self.id, v)

    class UART(object):
        def __init__(self, id, baudrate=9600, **kw):
            self.id = id
            self.baudrate = baudrate
            self.kw = kw

        def write(self, data):
            if isinstance(data, str):
                data = data.encode()
            return backend.uart_write(self.id, self.baudrate, self.kw, bytes(data))

    mc.Pin = Pin
    mc.UART = UART
    sys.modules["machine"] = mc

    th = types.ModuleType("_thread")
    th.start_new_thread = lambda f, args=(), kw=None: f(*args, **(kw or {}))
    sys.modules["_thread"] = th

    tm = types.ModuleType("time")
    tm.sleep = backend.sleep
    tm.sleep_ms = lambda ms: backend.sleep(ms / 1000.0)
    tm.sleep_us = lambda us: backend.sleep(us / 1e6)
    tm.ticks_ms = lambda: int(backend.now() * 1000) & 0x3FFFFFFF
    tm.ticks_us = lambda: int(backend.now() * 1e6) & 0x3FFFFFFF
    tm.time = lambda: backend.now()
    tm.monotonic = lambda: backend.now()
    sys.modules["time"] = tm

    sys.modules.pop("rp2", None)
    spec = importlib.util.spec_from_file_location("rp2", RP2_PY)
    mod = importlib.util.module_from_spec(spec)
    sys.modules["rp2"] = mod
    spec.loader.exec_module(mod)
    return mod


def run_script(path, backend):
    """Run the script at path, unmodified, as __main__. Returns (namespace, None)."""
    install(backend)
    src = open(path).read()
    ns = {"__name__": "__main__", "__file__": path}
    try:
        exec(compile(src, path, "exec"), ns)
    except StopScript:
        pass
    finally:
        uninstall()
    return ns, None
