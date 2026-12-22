#!/usr/bin/env python3
"""Turn a failed cocotb run into GitHub Actions error annotations.

Job logs of this repository can be read only by its admins, but annotations are public (the
check-runs API), so a failure in CI can be diagnosed by anyone, including the AI lanes.

  python ci_annotate.py RESULTS_XML [MAKE_LOG]

One annotation per failed or errored test case in the JUnit file (cocotb writes the names there, not
the reasons), then one with the error lines of MAKE_LOG (assertions, tracebacks, FAIL lines) and one
with its last lines. Always exits 0: the caller keeps its own status.
"""
import os
import sys
import xml.etree.ElementTree as ET

MAX_TEXT = 3000
MAX_ANNOTATIONS = 10  # GitHub keeps at most 10 error annotations per step


def esc(s):
    return s.replace('%', '%25').replace('\r', '').replace('\n', '%0A')


def failures(path):
    out = []
    try:
        root = ET.parse(path).getroot()
    except (OSError, ET.ParseError):
        return None
    for case in root.iter('testcase'):
        for kind in ('failure', 'error'):
            for el in case.findall(kind):
                name = f"{case.get('classname', '')}.{case.get('name', '')}".strip('.')
                msg = el.get('message', '') or ''
                text = (el.text or '').strip()
                out.append((name, kind, msg, text))
    return out


def error_lines(text):
    """Assertion and error lines of the log, without the simulator's own traceback frames."""
    keys = ('AssertionError', 'Error:', 'ERROR', 'FAIL', 'failed', 'Exception', 'assert ')
    out = []
    for line in text.splitlines():
        line = ' '.join(line.split())
        if 'site-packages' in line or not any(k in line for k in keys):
            continue
        out.append(line)
    return '\n'.join(out[-30:])


def main():
    if len(sys.argv) < 2:
        print('usage: ci_annotate.py RESULTS_XML [MAKE_LOG]')
        return 0
    res, log = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else None)
    found = failures(res)
    for name, kind, msg, text in (found or [])[:MAX_ANNOTATIONS - 2]:
        body = (msg + '\n' + text).strip() or 'see the log annotations below'
        print(f'::error title={esc(name)} ({kind})::{esc(body[:MAX_TEXT])}')
    if found is None:
        print(f'::error title=no results file::{res} was not written (the simulator stopped early)')
    log_text = ''
    if log and os.path.exists(log):
        with open(log, errors='replace') as f:
            log_text = f.read()
    if log_text:
        print(f'::error title=error lines of the log::{esc(error_lines(log_text)[-MAX_TEXT:])}')
        tail = '\n'.join(log_text.splitlines()[-40:])
        print(f'::error title=end of the log::{esc(tail[-MAX_TEXT:])}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
