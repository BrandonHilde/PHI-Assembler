#!/usr/bin/env python3
"""tools/broken.py [--seconds 30] [--seed 1] [--jobs 6]: text broken at random, a line or two at a time.

phiasm has to end by itself, with bytes or with a mistake and its line, however wrong the text is. And
where NASM takes a broken line too, the bytes have to be NASM's: a line both take and make different things
of is worse than one that's refused.
"""
import argparse, collections, concurrent.futures as cf, os, random, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PHIASM = os.environ.get('PHIASM', os.path.join(HERE, 'build/macos/phiasm'))
SOURCES = [os.path.join(HERE, 'tests', f) for f in ('flat.asm', 'object32.asm', 'object64.asm', 'vectors.asm')]
BITS = ['[', ']', '(', ')', '{', '}', ',', ':', '%', '%%', '$', '$$', "'", '"', '`', '\\', ';', '+', '-', '*', '/', '~', '!', '<<', '>>', '=', '.', '..@',
        '0', '1', '-1', '255', '256', '65535', '0x', '0xFFFFFFFF', '4294967296', '1e9', '1.5', '0b2', '99999999999999999999',
        'eax', 'rax', 'al', 'ax', 'xmm0', 'st0', 'cs', 'fs', 'cr0', 'byte', 'word', 'dword', 'qword', 'rel', 'abs', 'near', 'short', 'far', 'strict',
        'times', 'equ', 'db', 'dd', 'resb', 'align', 'section', 'bits', 'org', 'global', 'extern', 'lock', 'rep',
        '%macro', '%endmacro', '%if', '%else', '%endif', '%rep', '%endrep', '%define', '%assign', '%1', '%0', '`a\\n`', '`\\x4`', 'start', 'dat', 'nop', 'mov', 'jmp']


# Plan.md, "Where NASM is not followed": in an object, code or a .label comes before any section or label
ODD = re.compile(r'(?!(?:.*\n)*?\s*section \.text)|(?:(?![A-Za-z_]\w*:).*\n)*?\s*\.\w+:|(?:(?!\s*section).*\n)*?\w+: *\w*\n')


def broken(chance, text):
    lines = text.split('\n')
    for _ in range(chance.choice([1, 1, 1, 2, 3])):
        n = chance.randrange(len(lines))
        words = re.findall(r'\s+|\w+|.', lines[n].split(';')[0])
        how = chance.randrange(8)
        if how == 0:
            lines.insert(n, lines[chance.randrange(len(lines))])
        elif how == 1:
            del lines[n]
        elif how == 2:
            lines[n] = ''.join(chance.choice(BITS) + chance.choice(' ,') for _ in range(chance.randint(1, 6)))
        elif words:
            k = chance.randrange(len(words))
            if how == 3:
                del words[k]
            elif how == 4:
                words.insert(k, chance.choice(BITS))
            elif how == 5:
                words[k] = chance.choice(BITS)
            elif how == 6:
                words[k:k] = [words[chance.randrange(len(words))]]
            else:
                words = words[:k]
            lines[n] = ''.join(words)
    return '\n'.join(lines)


def one(seed):
    chance = random.Random(seed)
    path = chance.choice(SOURCES)
    text = broken(chance, open(path).read()).replace('[map symbols flat.map]', '')
    form = 'bin' if 'flat' in path or 'vectors' in path else 'elf32' if '32' in path else 'elf64'
    with tempfile.TemporaryDirectory() as t:
        source = os.path.join(t, 'b.asm')
        open(source, 'w').write(text)
        try:
            p = subprocess.run([PHIASM, '-f', form, '-o', 'p.o', 'b.asm'], cwd=t, capture_output=True, text=True, errors='replace', timeout=10)
        except subprocess.TimeoutExpired:
            return seed, 'hangs', text, ''
        p.stderr = ''.join(l for l in p.stderr.splitlines(True) if not re.match(r'b\.asm:\d+: warning: ', l))
        if p.returncode not in (0, 1) or (p.returncode == 1) != bool(re.match(r'b\.asm:\d+: error: ', p.stderr)):
            return seed, 'crashes', text, f'{p.returncode} {p.stderr[:200]}'
        try:
            q = subprocess.run(['nasm', '-w-all', '-f', form, '-o', 'n.o', 'b.asm'], cwd=t, capture_output=True, text=True, errors='replace', timeout=10)
        except subprocess.TimeoutExpired:
            return seed, 'NASM hangs', '', ''
        if q.returncode == 0 and p.returncode == 0:
            same = open(os.path.join(t, 'p.o'), 'rb').read() == open(os.path.join(t, 'n.o'), 'rb').read()
            if not same and form != 'bin' and ODD.match(text):
                return seed, 'differ in a way that is known', '', ''
            return seed, 'the same' if same else 'other bytes', '' if same else text, ''
        if q.returncode == 0:
            return seed, 'only NASM takes it', text, p.stderr.split('\n')[0]
        return seed, 'both refuse' if p.returncode else 'only phiasm takes it', text, q.stderr.split('\n')[0]


def changed(text):
    """The lines that aren't in any of the good files."""
    good = set(l for s in SOURCES for l in open(s).read().split('\n'))
    return ' | '.join(l.strip() for l in text.split('\n') if l not in good)[:150] or '(a line left out or repeated)'


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--seconds', type=float, default=30)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--jobs', type=int, default=6)
    a.add_argument('--show', type=int, default=8)
    a.add_argument('--keep', help='a folder for the programs that hang, crash or differ')
    o = a.parse_args()
    found, start, seed = collections.defaultdict(list), time.time(), o.seed
    with cf.ThreadPoolExecutor(o.jobs) as pool:
        while time.time() - start < o.seconds:
            for r in pool.map(one, range(seed, seed + 120)):
                found[r[1]].append(r)
            seed += 120
    for kind in ('hangs', 'crashes', 'other bytes', 'only NASM takes it', 'only phiasm takes it'):
        for s, _, text, why in found[kind][:o.show]:
            print(f'{kind:20} {s:6}  {changed(text)}   {why}')
        if o.keep and kind in ('hangs', 'crashes', 'other bytes'):
            for s, _, text, _ in found[kind]:
                open(os.path.join(o.keep, f'{s}.asm'), 'w').write(text)
    print(', '.join(f'{len(v)} {k}' for k, v in found.items()))
    sys.exit(1 if found['hangs'] or found['crashes'] or found['other bytes'] else 0)


if __name__ == '__main__':
    main()
