# SPDX-License-Identifier: Apache-2.0
#
# Bridge from the real host library (sw/host/polyglot.py, usbdev.py) to the chip's SPI link in
# the cocotb testbench (test.py's Link). The library is blocking Python; the simulator is not.
# So the library runs in a bridge thread (cocotb's sync bridge), and each Chip transfer is handed
# back to the simulator with cocotb's resume call, which runs one SPI frame and returns the MISO
# bytes to the thread. Nothing in the library is changed.
#
# cocotb 2.0.1 does not re-export the bridge at top level: bridge and resume live in
# cocotb._bridge (checked against cocotb/_bridge.py in the venv). The rules of that module apply:
# a bridge thread must either finish or block on a resume call before the simulator runs again,
# which holds here because every thread action is a Chip transfer.
import sys
from pathlib import Path

from cocotb._bridge import bridge, resume

from cov_vcd import mark_bridge  # marks this test's VCD as a non-golden bridge run

SW_HOST = Path(__file__).resolve().parent.parent / "sw" / "host"
if str(SW_HOST) not in sys.path:
    sys.path.insert(0, str(SW_HOST))


@resume
async def _frame(link, data):
    """One SPI frame on the testbench link, run from the simulator side."""
    return await link.frame(data)


class LinkTransport(object):
    """The transport polyglot.Chip needs: xfer(bytes) -> bytes, one SPI frame per call.

    link is test.py's Link. The call blocks the bridge thread until the frame has run in
    simulation, so the library sees ordinary synchronous register access.
    """

    def __init__(self, link):
        self.link = link
        self.frames = 0

    def xfer(self, data, timeout_us=None):
        self.frames += 1
        return _frame(self.link, bytes(data))

    def close(self):
        pass


def _call(fn, *args, **kwargs):
    return fn(*args, **kwargs)


# run_on_host(fn, *args) is awaited from a cocotb test: fn runs in a bridge thread and its return
# value is the await result. Exceptions raised in fn are re-raised in the test.
_run_on_thread = bridge(_call)


async def run_on_host(fn, *args):
    """Awaited from a test: fn runs in a bridge thread. Marks the test's COVERAGE_VCD (if any)."""
    mark_bridge()
    return await _run_on_thread(fn, *args)
