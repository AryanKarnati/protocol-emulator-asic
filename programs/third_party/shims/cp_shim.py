# SPDX-License-Identifier: Apache-2.0
#
# A thin CircuitPython environment for the unmodified examples/*.py scripts of the pinned
# Adafruit_CircuitPython_PIOASM tree (block 7, ruling 5), run under CPython.
#
#   adafruit_pioasm   the vendored adafruit_pioasm.py of 1.3.8, unchanged, assembles every program
#   rp2pio            StateMachine is backend.CPStateMachine (the chip binding or the recorder)
#   board, microcontroller, digitalio, time   the minimum the scripts touch
#
# Any attribute of board and microcontroller.pin is a pin object. The backend maps pin names to
# chip pins. A script that imports a library this tree does not have (adafruit_pixelbuf, ulab,
# adafruit_ticks, adafruit_motor, rainbowio, supervisor) cannot be run unchanged: the import
# fails and the caller records it.
import importlib.util
import os
import sys
import types

HERE = os.path.dirname(os.path.abspath(__file__))
PIOASM_PY = os.path.join(HERE, "..", "Adafruit_CircuitPython_PIOASM", "adafruit_pioasm.py")


class StopScript(BaseException):
    """Raised by a backend to end a script that would run forever (a bounded run)."""


class BoardPin(object):
    def __init__(self, name):
        self.name = name

    def __repr__(self):
        return "<pin %s>" % self.name


class _PinModule(types.ModuleType):
    """A module whose every attribute is a BoardPin."""

    def __getattr__(self, name):
        if name.startswith("__"):
            raise AttributeError(name)
        p = BoardPin(name)
        setattr(self, name, p)
        return p


_NAMES = ("board", "microcontroller", "rp2pio", "digitalio", "time", "adafruit_pioasm")
_saved = {}


def uninstall():
    for n in _NAMES:
        if n in _saved:
            old = _saved.pop(n)
            if old is None:
                sys.modules.pop(n, None)
            else:
                sys.modules[n] = old


def install(backend):
    for n in _NAMES:
        _saved.setdefault(n, sys.modules.get(n))

    board = _PinModule("board")
    sys.modules["board"] = board

    mcu = types.ModuleType("microcontroller")
    mcu.pin = _PinModule("microcontroller.pin")
    sys.modules["microcontroller"] = mcu

    rp = types.ModuleType("rp2pio")
    rp.StateMachine = backend.CPStateMachine

    def pins_are_sequential(pins):
        nums = [backend.chip_pin(p) for p in pins]
        return all(b == a + 1 for a, b in zip(nums, nums[1:]))

    rp.pins_are_sequential = pins_are_sequential
    sys.modules["rp2pio"] = rp

    dio = types.ModuleType("digitalio")

    class DigitalInOut(object):
        def __init__(self, pin):
            self.pin = pin
            self._v = False

        def switch_to_output(self, value=False, **kw):
            self._v = value
            backend.dio_set(self.pin, value)

        def switch_to_input(self, **kw):
            pass

        @property
        def value(self):
            return self._v

        @value.setter
        def value(self, v):
            self._v = v
            backend.dio_set(self.pin, v)

    dio.DigitalInOut = DigitalInOut
    sys.modules["digitalio"] = dio

    tm = types.ModuleType("time")
    tm.sleep = backend.sleep
    tm.monotonic = backend.now
    tm.monotonic_ns = lambda: int(backend.now() * 1e9)
    tm.time = backend.now
    sys.modules["time"] = tm

    sys.modules.pop("adafruit_pioasm", None)
    spec = importlib.util.spec_from_file_location("adafruit_pioasm", PIOASM_PY)
    mod = importlib.util.module_from_spec(spec)
    sys.modules["adafruit_pioasm"] = mod
    spec.loader.exec_module(mod)
    return mod


def run_script(path, backend, stdin_lines=None, after_install=None):
    """Run the script at path, unmodified, as __main__. Returns (namespace, error or None)."""
    mod = install(backend)
    if after_install is not None:
        after_install(mod)
    src = open(path).read()
    ns = {"__name__": "__main__", "__file__": path}
    err = None
    inputs = list(stdin_lines or [])
    import builtins

    old_input = builtins.input

    def fake_input(prompt=""):
        if not inputs:
            raise StopScript()
        return inputs.pop(0)

    builtins.input = fake_input
    try:
        exec(compile(src, path, "exec"), ns)
    except StopScript:
        pass
    except Exception as e:  # ImportError of a library outside the three trees, or a CPython-only difference
        err = e
    finally:
        builtins.input = old_input
        uninstall()
    return ns, err
