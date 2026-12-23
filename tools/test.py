#!/usr/bin/env python3
"""phiasm's own tests: tools/test.py [--save]

The good files in tests/ have to give the bytes, listing and map kept in tests/expected, which are NASM 3.02's
(--save makes them again, with NASM); where that NASM is here, they're compared with what it makes now.
Each line of tests/mistakes.asm and tests/late.asm that ends in a comment has to be refused in those words, and no other line.
"""
import os, re, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TESTS, KEPT = os.path.join(HERE, 'tests'), os.path.join(HERE, 'tests/expected')
PHIASM = os.environ.get('PHIASM', os.path.join(HERE, 'build/macos/phiasm'))
GOOD = [('flat', 'bin', []), ('flat', 'bin', ['-dCOUNT=70']), ('object32', 'elf32', []), ('object64', 'elf64', []), ('vectors', 'bin', [])]
bad = 0


def fail(what):
    global bad
    bad += 1
    print('FAILS:', what)


def run(tool, name, form, more):
    """What a tool makes of a test, as {file: bytes}"""
    with tempfile.TemporaryDirectory() as t:
        shutil.copy(os.path.join(TESTS, name + '.asm'), t)
        p = subprocess.run([*tool, '-f', form, *more, '-o', name + '.out', '-l', name + '.lst', name + '.asm'], cwd=t, capture_output=True, text=True, timeout=20)
        if p.returncode:
            fail(f'{tool[0]} {name} {form}: {p.stderr[:500]}')
            return {}
        return {f: open(os.path.join(t, f), 'rb').read() for f in sorted(os.listdir(t)) if not f.endswith('.asm')}


def rows(listing):
    """A listing without a macro's own lines, whose words are phiasm's own, but with their bytes."""
    return [l[7:35].rstrip() if re.match(r'.{35}[ -]<\d>( |$)', l) else l.rstrip() for l in listing.decode().split('\n')
            if not re.match(r'.{35} <\d>( |$)', l) or l[7:15].strip()]


def labels(text):
    parts = [l.split() for l in text.decode().split('\n')]
    return sorted((p[2], p[1]) for p in parts if len(p) == 3 and re.fullmatch('[0-9A-F]+', p[1]))


nasm = shutil.which(os.environ.get('NASM', 'nasm'))
if nasm and 'version 3.02' not in subprocess.run([nasm, '-v'], capture_output=True, text=True).stdout:
    print('(the NASM here is another version, so only what is kept is compared with)')
    nasm = None
for i, (name, form, more) in enumerate(GOOD):
    title, folder = ' '.join([name, form, *more]), os.path.join(KEPT, f'{i}-{name}')
    mine = run([PHIASM], name, form, more)
    now = run([nasm, '-w-all'], name, form, more) if nasm else None
    if '--save' in sys.argv:
        os.makedirs(folder, exist_ok=True)
        for f, data in now.items():
            open(os.path.join(folder, f), 'wb').write(data)
    kept = {f: open(os.path.join(folder, f), 'rb').read() for f in sorted(os.listdir(folder))}
    for whose, theirs in [('what is kept', kept)] + ([("this NASM's", now)] if now else []):
        for f in theirs:
            view = {'lst': rows, 'map': labels}.get(f.split('.')[-1], lambda b: b)
            if view(theirs[f]) != view(mine.get(f, b'')):
                fail(f'{title}: {f} is not the same as {whose}')
                a, b = view(theirs[f]), view(mine.get(f, b''))
                k = next((k for k in range(min(len(a), len(b))) if a[k] != b[k]), min(len(a), len(b)))
                print(f'    at {k}: {a[k:k + 12] if isinstance(a, bytes) else a[k:k + 1]}\n    here  {b[k:k + 12] if isinstance(b, bytes) else b[k:k + 1]}')

count = 0
for name in ('mistakes', 'late'):
    source = os.path.join(TESTS, name + '.asm')
    wanted = {n: l.split(' ; ', 1)[1].strip() for n, l in enumerate(open(source).read().split('\n'), 1) if ' ; ' in l}
    count += len(wanted)
    with tempfile.TemporaryDirectory() as t:
        p = subprocess.run([PHIASM, '--all-errors', '-f', 'bin', '-o', os.path.join(t, 'x'), source], capture_output=True, text=True, timeout=20)
        if p.returncode != 1 or os.listdir(t):
            fail(f'{name}.asm: ended with {p.returncode} and made {os.listdir(t)}')
    got = {}
    for l in p.stderr.strip().split('\n'):
        m = re.match(r'.*?:(\d+): error: (.*)', l)
        got.setdefault(int(m[1]) if m else 0, []).append(m[2] if m else l)
    for n in sorted(set(wanted) | set(got)):
        if got.get(n) != [wanted.get(n)]:
            fail(f'{name}.asm:{n}: wanted {wanted.get(n)!r}\n{"":15}got {got.get(n)}')
print(f'{len(GOOD)} files and {count} mistakes: ' + (f'{bad} fail' if bad else 'all as they should be'))
sys.exit(1 if bad else 0)
