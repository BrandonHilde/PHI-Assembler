#!/usr/bin/env python3
"""listings.py [--list FILE] FILE.asm ...: compares phiasm's listing and symbol map with NASM's.

A listing's rows have to be the same, but for a macro's: those need the same address and bytes, since
phiasm shows them filled in, on the line that calls the macro. For the map, what phi reads of it has
to be: each label's address.
"""
import os, re, subprocess, sys, tempfile, concurrent.futures as cf
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check

def rows(path):
    plain, macro = [], []
    for l in open(path, errors='replace').read().split('\n'):
        if re.match(r'.{35}[ -]<\d>( |$)', l):
            if l[7:15].strip(): macro.append(l[7:35].rstrip())      # (its line's number and words are phiasm's own)
        else:
            plain.append(l.rstrip())
    return plain, macro

def labels(path):
    out = {}
    for l in open(path, errors='replace') if os.path.exists(path) else []:
        p = l.split()
        if len(p) == 3 and re.fullmatch('[0-9A-Fa-f]+', p[1]) and not p[2].startswith('..@'):
            out[p[2]] = int(p[1], 16)
    return out

def one(path):
    text = open(path, 'rb').read()
    if b'[map symbols' not in text: text = b'[map symbols l.map]\n' + text
    else: text = re.sub(rb'\[map symbols .*', b'[map symbols l.map]', text)
    got = []
    with tempfile.TemporaryDirectory() as t:
        for tool in ([check.NASM, '-w-all'], [check.PHIASM]):
            f = os.path.join(t, str(len(got))); os.mkdir(f)
            open(f + '/i.asm', 'wb').write(text)
            p = subprocess.run([*tool, '-f', check.form(text), *check.defines(text), '-l', 'l', '-o', 'o', 'i.asm'], cwd=f, capture_output=True, text=True)
            if p.returncode: return path, p.stderr[:300]
            got.append((rows(f + '/l'), labels(f + '/l.map')))
    (a, am), (b, bm) = got
    for x, y in zip(a[0] + ['(end)'], b[0] + ['(end)']):
        if x != y: return path, f'listing\n    NASM   {x}\n    phiasm {y}'
    for x, y in zip(a[1] + ['(end)'], b[1] + ['(end)']):
        if x != y: return path, f'a macro\'s line\n    NASM   {x}\n    phiasm {y}'
    if am != bm:
        k = next(k for k in list(am) + list(bm) if am.get(k) != bm.get(k))
        return path, f'map: {k} NASM {am.get(k)} phiasm {bm.get(k)}'
    return path, ''

if __name__ == '__main__':
    files = [os.path.abspath(f) for f in sys.argv[1:] if f[:2] != '--']
    if '--list' in sys.argv: files = [f for f in open(files[0]).read().split('\n') if f][::int(os.environ.get('FEW', 1))]
    files = [f for f in files if os.path.getsize(f) < int(os.environ.get('MAX', 300)) * 1024]
    with cf.ThreadPoolExecutor(4) as pool: results = list(pool.map(one, files))
    bad = [r for r in results if r[1]]
    for path, why in bad[:6]: print(path, why)
    print(f'{len(files) - len(bad)} of {len(files)} the same')
