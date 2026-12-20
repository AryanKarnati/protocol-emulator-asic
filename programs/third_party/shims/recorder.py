# SPDX-License-Identifier: Apache-2.0
#
# A backend for mp_shim and cp_shim that touches no chip. It records every StateMachine the
# script builds (program and arguments), stops the script at its first sleep (or after
# max_sleeps), and returns zeros for reads. Used for static triage.
from mp_shim import StopScript as MpStop
from cp_shim import StopScript as CpStop


class Stop(MpStop, CpStop):
    pass


class Recorder(object):
    def __init__(self, max_sleeps=1, pin_map=None):
        self.sms = []  # {"api","id","prog","kw"}
        self.assembled = []  # (text, words, kwargs) from adafruit_pioasm
        self.sleeps = 0
        self.max_sleeps = max_sleeps
        self.t = 0.0
        self.pin_map = pin_map or {}
        self.pins = []
        self.cp_calls = []
        outer = self

        class CPStateMachine(object):
            def __init__(self, program, frequency=None, **kw):
                self.rec = {"api": "cp", "words": list(program), "frequency": frequency, "kw": kw}
                outer.sms.append(self.rec)
                self.frequency = frequency

            def __getattr__(self, name):
                if name.startswith("__"):
                    raise AttributeError(name)

                def f(*a, **k):
                    outer.cp_calls.append((name,) + a[:1])
                    return 0

                return f

        self.CPStateMachine = CPStateMachine

    # common
    def sleep(self, s):
        self.sleeps += 1
        self.t += s
        if self.sleeps >= self.max_sleeps:
            raise Stop()

    def now(self):
        return self.t

    def chip_pin(self, p):
        return getattr(p, "id", getattr(p, "name", p))

    def dio_set(self, pin, v):
        pass

    # mp
    def pin_new(self, id, mode, pull):
        self.pins.append((id, mode, pull))

    def pin_value(self, id, v):
        return 0

    def sm_new(self, id):
        pass

    def sm_init(self, id, prog, kw):
        self.sms.append({"api": "mp", "id": id, "prog": prog, "kw": {k: (v.id if hasattr(v, "id") else v) for k, v in kw.items()}})

    def sm_active(self, id, v):
        return 0

    def sm_restart(self, id):
        pass

    def sm_exec(self, id, instr):
        pass

    def sm_sideset(self, id):
        return (0, False)

    def sm_put(self, id, value, shift):
        pass

    def sm_get(self, id, buf, shift):
        self.sleeps += 1
        if self.sleeps >= self.max_sleeps:
            raise Stop()
        return 0

    def sm_rx_fifo(self, id):
        return 0

    def sm_tx_fifo(self, id):
        return 0

    def sm_irq(self, id, handler, trigger):
        return None

    def uart_write(self, id, baud, kw, data):
        pass
