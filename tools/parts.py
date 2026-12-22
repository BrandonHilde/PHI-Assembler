#!/usr/bin/env python3
"""parts.py BITS FILE.asm [START]: where NASM's code and phiasm's part in length, by their listings of
instructions (from ndisasm), leaving out what only differs in an address."""
import difflib, os, subprocess, sys, tempfile
bits, path = sys.argv[1:3]
start = sys.argv[3] if len(sys.argv) > 3 else '0'
here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
phiasm = os.path.abspath(os.environ.get('PHIASM', here + '/build/macos/phiasm'))
sides = []
with tempfile.TemporaryDirectory() as t:
    for tool in ('nasm', phiasm):
        subprocess.run([tool, '-f', 'bin', '-o', t + '/o', os.path.abspath(path)], cwd=t, check=True, capture_output=True)
        rows = subprocess.run(['ndisasm', '-b', bits, '-e', start, t + '/o'], capture_output=True, text=True).stdout.split('\n')
        sides.append([(r[:8], r[10:26].strip(), r[28:]) for r in rows if len(r) > 28])
keys = [[f"{len(r[1])} {r[2].split(' ')[0]}" for r in s] for s in sides]
shown = 0
for tag, a, b, c, d in difflib.SequenceMatcher(None, *keys, autojunk=False).get_opcodes():
    if tag != 'equal' and b - a < 8:
        print('NASM  ', *sides[0][a:b], '\nphiasm', *sides[1][c:d])
        shown += 1
        if shown == 6:
            break
