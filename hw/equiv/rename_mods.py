# rename_mods.py IN OUT SUFFIX: suffix the module names only (declarations and instances),
# leaving every wire and port name as it is, so equiv_make can still match signals.
import re, sys
src, dst, suf = sys.argv[1], sys.argv[2], sys.argv[3]
mods = []
text = open(src).read().splitlines()
for line in text:
    m = re.match(r'^module (\w+)', line)
    if m: mods.append(m.group(1))
out = []
for line in text:
    m = re.match(r'^module (\w+)(.*)$', line)
    if m:
        out.append(f'module {m.group(1)}{suf}{m.group(2)}'); continue
    m = re.match(r'^(\s+)(\w+)(\s*$|\s+\S+\s*\()', line)
    if m and m.group(2) in mods:
        out.append(f'{m.group(1)}{m.group(2)}{suf}{m.group(3)}'); continue
    out.append(line)
open(dst, 'w').write('\n'.join(out) + '\n')
print('modules:', mods)
