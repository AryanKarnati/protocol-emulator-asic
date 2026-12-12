#!/usr/bin/env python3
# lockstep_only.py CONFIG: rewrites an mcy config in place so that only the lockstep test runs:
# the [test cocotb] section goes, and the [logic] classification uses lockstep alone. The strict
# kill rule is unchanged (FAIL kills; ABORT and ERROR are not kills). Used by run.sh with
# LOCKSTEP_ONLY=1, for the lockstep half before the cocotb bench is ready.
import re
import sys

path = sys.argv[1]
text = open(path).read()
text = re.sub(r"\[test cocotb\].*?(?=\[test lockstep\])", "", text, flags=re.S)
rules = [
    ('co = result("cocotb")\n', ''),
    ('if co == "FAIL" or ls == "FAIL":', 'if ls == "FAIL":'),
    ('    if co == "FAIL" and ls == "FAIL":\n        tag("KILLED_BOTH")\n    elif co == "FAIL":\n        tag("KILLED_COCOTB")\n    else:\n        tag("KILLED_LOCKSTEP")\n',
     '    tag("KILLED_LOCKSTEP")\n'),
    ('elif co == "ERROR" or ls == "ERROR":', 'elif ls == "ERROR":'),
]
for old, new in rules:
    if text.count(old) != 1:
        sys.exit("lockstep_only.py: pattern not found once: %r" % old[:50])
    text = text.replace(old, new)
open(path, "w").write(text)
