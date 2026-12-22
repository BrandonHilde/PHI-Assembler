#!/usr/bin/env python3
"""Assembles files with phiasm and compares each with what NASM makes of it, byte for byte.

    tools/check.py FILE.asm ...            these files
    tools/check.py --list corpus/all.txt   the files named in a list
        --min KB, --max KB   only files of these sizes     --jobs N   at once (6)
        --few N       only every Nth             --show N   differences to explain (5)

If the .bin beside the .asm (phi's build left it there) is the same, that's enough. Otherwise NASM
assembles it now, and what it makes is kept in build/nasm by the text's hash. For a file that differs, the first
line that does is named, with both assemblers' bytes for it.
"""
import argparse, bisect, concurrent.futures as cf, hashlib, os, re, subprocess, sys, tempfile, threading, time

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PHIASM = os.path.abspath(os.environ.get('PHIASM', os.path.join(HERE, 'build/macos/phiasm')))
NASM = os.environ.get('NASM', 'nasm')
QUICK = False
KEPT = os.path.join(HERE, 'build/nasm')
NEEDS = {b'PHI_KERNEL_SECTORS': '-dPHI_KERNEL_SECTORS=300', b'PHI_STAGE2_SECTORS': '-dPHI_STAGE2_SECTORS=16'}


def defines(text):
    return [d for name, d in NEEDS.items() if name in text]


def form(text):
    """The -f a file is for: phi's libraries (whose methods are sections of their own) are objects."""
    if b'progbits alloc exec' not in text:
        return 'bin'
    return 'elf64' if re.search(rb'^bits 64', text, re.M) else 'elf32'


def run(command, limit=900):
    # (in a folder of its own: a [map] line in the text has NASM leave a file where it's run)
    p = subprocess.run(command, cwd=KEPT, capture_output=True, text=True, errors='replace', timeout=limit)
    return p.returncode, p.stdout + p.stderr


def beside(path, extra):
    """What a build left next to it, which may be from NASM's -O1 (PHI's tests are built with that)."""
    out = path[:-4] + '.bin'
    if not extra and os.path.exists(out) and os.path.getmtime(out) >= os.path.getmtime(path):
        return open(out, 'rb').read()


def nasm(path, text, extra):
    """What NASM makes of it: (bytes or None, its messages)."""
    kind = form(text)
    if kind != 'bin':
        text += (kind + path).encode()               # (an object has its source's name in it)
    key = os.path.join(KEPT, hashlib.sha256(text + ' '.join(extra).encode()).hexdigest()[:32])
    if os.path.exists(key):
        return open(key, 'rb').read(), ''
    new = f'{key}.{threading.get_ident()}'          # (two files can have the same text)
    code, said = run([NASM, '-Ox', '-f', kind, *extra, '-o', new, path], 3600)
    if code:
        return None, said
    os.replace(new, key)
    return open(key, 'rb').read(), said


def check(path):
    text = open(path, 'rb').read()
    extra = defines(text)
    with tempfile.TemporaryDirectory() as folder:
        out = os.path.join(folder, 'o')
        began = time.time()
        try:
            code, mine = run([PHIASM, '-f', form(text), *extra, '-o', out, path], 120)
        except subprocess.TimeoutExpired:
            return path, 'fails', 'took more than two minutes', 0
        took = time.time() - began
        got = None if code else open(out, 'rb').read()
    if got is not None and got == beside(path, extra):
        return path, 'same', '', took
    if QUICK and not code:
        return path, 'unsure', '', took
    if code and os.path.exists(path[:-4] + '.bin'):
        return path, 'fails', mine.strip() or f'exit code {code}', took
    want, said = nasm(path, text, extra)
    if want is None:
        return (path, 'same', 'both refuse it', took) if code else (path, 'differs', 'NASM refuses it: ' + said, took)
    if code:
        return path, 'fails', mine.strip() or f'exit code {code}', took
    if got == want:
        return path, 'same', '', took
    n = min(len(got), len(want))
    at = next((i for i in range(n) if got[i] != want[i]), n)
    return path, 'differs', (at, len(want), len(got), want[at:at + 12].hex(' '), got[at:at + 12].hex(' ')), took


def line_at(path, offset):
    """The line whose bytes NASM put at this offset in the file."""
    text = open(path, 'rb').read()
    with tempfile.TemporaryDirectory() as folder:
        source, listing, sections = (os.path.join(folder, n) for n in ('s.asm', 's.lst', 's.map'))
        open(source, 'wb').write(b'[map sections s.map]\n' + text)
        subprocess.run([NASM, '-f', 'bin', *defines(text), '-o', 'o', '-l', listing, source], cwd=folder, capture_output=True)
        if not os.path.exists(listing):
            return 0, 0, '(no listing)'
        starts = {}
        for row in open(sections, errors='replace'):
            m = re.match(r'\s*([0-9A-F]+)\s+([0-9A-F]+)\s+([0-9A-F]+)\s+([0-9A-F]+)\s+(progbits|nobits)\s+(\S+)', row)
            if m:
                starts[m[6]] = (int(m[2], 16), int(m[3], 16))
        base = min((s[0] for s in starts.values()), default=0)
        section, rows = '.text', []
        for row in open(listing, errors='replace'):
            source_part = row[40:].strip()
            m = re.match(r'\s*(\d+) ([0-9A-F]{8}) ', row)
            if re.match(r'(section|segment)\s', source_part):
                section = source_part.split()[1]
            if m and section in starts:
                rows.append((starts[section][0] - base + int(m[2], 16), int(m[1]) - 1, source_part))
    rows.sort(key=lambda r: r[0])
    i = bisect.bisect_right([r[0] for r in rows], offset) - 1
    return rows[i] if i >= 0 else (0, 0, '(before the first line)')


def main():
    a = argparse.ArgumentParser()
    a.add_argument('files', nargs='*')
    a.add_argument('--list')
    a.add_argument('--min', type=float, default=0)
    a.add_argument('--max', type=float, default=1e9)
    a.add_argument('--jobs', type=int, default=6)
    a.add_argument('--few', type=int, default=1)
    a.add_argument('--show', type=int, default=5)
    a.add_argument('--quick', action='store_true', help="don't run NASM: say which are the same as what a build left, and which can't be told")
    o = a.parse_args()
    global QUICK
    QUICK = o.quick
    files = [os.path.abspath(f) for f in o.files]
    if o.list:
        files += [f for f in open(o.list).read().split('\n') if f]
    files = [f for f in files if o.min * 1024 <= os.path.getsize(f) <= o.max * 1024][::o.few]
    files.sort(key=os.path.getsize, reverse=True)
    os.makedirs(KEPT, exist_ok=True)
    began = time.time()
    with cf.ThreadPoolExecutor(o.jobs) as pool:
        results = list(pool.map(check, files))
    bad = [r for r in results if r[1] != 'same'][::-1]          # the smallest first
    if QUICK:
        for r in results:
            print(f'{r[1]:8}{r[3]:6.2f} s {os.path.getsize(r[0]) / 1e6:6.1f} MB  {r[0]}')
    messages = {}
    for path, kind, what, _ in bad:
        if kind == 'fails':
            for line in what.split('\n')[:50]:
                key = re.sub(r"^.*?:\d+: error: ", '', line)
                messages.setdefault(key, [0, line])[0] += 1
    for key, (n, line) in sorted(messages.items(), key=lambda m: -m[1][0])[:o.show * 3]:
        print(f'{n:6} x {line[-230:]}')
    for path, kind, what, _ in [b for b in bad if b[1] == 'differs'][:o.show]:
        print(path)
        if isinstance(what, str):
            print('   ', what.strip()[:400])
            continue
        at, want, got, theirs, mine = what
        where, number, source = line_at(path, at)
        print(f'    byte {at} of {want}' + (f' ({got} here)' if got != want else '') + f', line {number}: {source}')
        print(f'    NASM   {theirs}   (the line starts {at - where} bytes before)\n    phiasm {mine}')
    for path, kind, what, _ in [b for b in bad if b[1] == 'differs'][o.show:]:
        print('differs too:', path)
    count = {k: sum(r[1] == k for r in results) for k in ('same', 'differs', 'fails', 'unsure')}
    print(f"{count['same']} of {len(results)} the same, {count['differs']} differ, {count['fails']} fail" + (f", {count['unsure']} can't be told without NASM" if QUICK else '') + '; '
          f"phiasm took {sum(r[3] for r in results):.1f} s, all of it {time.time() - began:.1f} s")
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
