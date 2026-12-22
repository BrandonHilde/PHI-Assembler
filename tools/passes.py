#!/usr/bin/env python3
"""passes.py FILE.asm TRACING_PHIASM: the first place, in the earliest pass, where NASM's layout and phiasm's part.

NASM's listing of every pass (-Lp) gives the address of a `times` line in each. So instructions whose
length is fixed are replaced by `times N nop` of the same length, which moves nothing, with a label
..@zzN in front, whose place in each pass the phiasm given prints (PASS LINE ADDRESS).
"""
import re, subprocess, sys, tempfile
path, tracing = sys.argv[1:3]
lines = open(path, errors='surrogateescape').read().split('\n')
with tempfile.TemporaryDirectory() as t:
    subprocess.run(['nasm', '-w-all', '-f', 'bin', '-o', 'o', '-l', 'l', path], cwd=t, check=True)
    size, in_macro = {}, False
    for row in open(t + '/l', errors='replace'):
        m = re.match(r' *(\d+) ([0-9A-F]{8}) ([0-9A-F]+) +(\S.*)', row)
        if m and row[40:41] != '<':
            size[int(m[1])] = len(m[3]) // 2
    n = 0
    for i, l in enumerate(lines):
        c = l.split(';')[0].strip()
        if re.match(r'%macro', c): in_macro = True
        if re.match(r'%endmacro', c): in_macro = False
        if in_macro or not re.match(r'(mov|xor|add|sub|test|push|cmp|movsxd|lea|pop|mul|imul|shl|shr|sar|and|or) ', c): continue
        words = re.findall(r'[A-Za-z_.][\w.]*', c.split(None, 1)[1])
        if any(not re.match(r'(r\w\w?|e\w\w|[abcd][lhx]|[sd]il?|[sd]pl|xmm\d+|r\d+[dwb]?|byte|word|dword|qword)$', w) for w in words) or size.get(i + 1, 0) < 2: continue
        lines[i] = f'..@zz{i + 1}: times {size[i + 1]} nop'
        n += 1
    open(t + '/p.asm', 'w', errors='surrogateescape').write('\n'.join(lines))
    listing = subprocess.run(['nasm', '-w-all', '-Lp', '-f', 'bin', '-o', 'o', '-l', '/dev/stdout', 'p.asm'], cwd=t, capture_output=True, text=True, errors='replace').stdout
    theirs, k, last = {}, 0, 1 << 30
    for row in listing.split('\n'):
        m = re.match(r' *(\d+) ([0-9A-F]{8}) \S+(?: 2?h?>)?.*\.\.@zz(\d+):', row)
        if m:
            if int(m[1]) <= last: k += 1
            last = int(m[1])
            theirs[k, int(m[1])] = int(m[2], 16)
    said = subprocess.run([tracing, '-f', 'bin', '-o', 'o2', 'p.asm'], cwd=t, capture_output=True, text=True).stderr
    mine = {}
    for row in said.split('\n'):
        m = re.match(r'(\d+) (\d+) (\d+)$', row)
        if m: mine[int(m[1]), int(m[2])] = int(m[3])
import pickle, os
if os.environ.get('KEEP'):
    pickle.dump((theirs, mine, lines), open(os.environ['KEEP'], 'wb'))
print(n, 'probes; passes', max(k for k, _ in theirs), 'and', max(k for k, _ in mine))
for p in range(1, max(k for k, _ in theirs) + 1):
    bad = [(l, theirs[p, l], mine.get((p, l))) for l in sorted(l for q, l in theirs if q == p) if theirs[p, l] != mine.get((p, l))]
    if bad:
        print('pass', p, 'is the first that differs, at', len(bad), 'of them')
        l, a, b = bad[0]
        before = max((q for q in (x for y, x in theirs if y == p) if q < l), default=0)
        print(f'between line {before} and {l}: NASM {a}, phiasm {b}')
        print('\n'.join(f'{i + 1:6} {lines[i]}' for i in range(max(0, before - 1), l)))
        break
