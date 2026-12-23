#!/usr/bin/env python3
"""jumps.py FROM TO [--big] [--against PHIASM]: a program made at random from each number, full of jumps that only just are or
aren't short, with aligns, times, equs and sections in between, assembled by phiasm and by NASM (or by another phiasm, as an
older one, which is quicker and says the same words for a mistake). NASM gives up on some that phiasm finds an answer for.
"""
import concurrent.futures, os, random, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PHIASM = os.environ.get('PHIASM', os.path.join(HERE, 'build/macos/phiasm'))
args = sys.argv[1:]
big = '--big' in args
other = args[args.index('--against') + 1] if '--against' in args else None


def make(seed):
    """-f's name, and the program"""
    r = random.Random(seed)
    n = r.choice([8000, 20000, 40000] if big else [30, 100, 300, 1000, 3000])
    style = r.choice(['near', 'mix', 'far', 'aligned', 'sections'])
    form = r.choice(['bin', 'bin', 'elf64', 'elf32'])
    bits = {'elf64': 64, 'elf32': 32}.get(form) or r.choice([16, 32, 64])
    out = [f'bits {bits}']
    if form == 'bin' and r.random() < .3: out.append('org 0x7c00')
    if form != 'bin': out.append('section .text')
    labels = max(2, n // r.choice([2, 3, 5, 9]))
    spots = sorted(r.randrange(n) for _ in range(labels))
    reach = r.choice([4, 12, 40, labels])
    k = equs = 0
    for i in range(n):
        while k < labels and spots[k] == i:
            out.append(f'l{k}:')
            k += 1
        q = r.random()
        if q < .62:
            to = max(0, min(labels - 1, k + r.randint(-reach, reach))) if r.random() < .93 else r.randrange(labels)
            out.append(f"    {r.choice(['jmp', 'je', 'jne', 'jb', 'jg'])} l{to}{r.choice(['', '', '', '', '+1', '-3', '+120', '-100'])}")
        elif q < .80 or style == 'near' and q < .9: out.append(f'    times {r.choice([1, 2, 3, 7, 20, 60, 110, 125])} nop')
        elif q < .86 and style in ('aligned', 'mix'): out.append(f'    align {r.choice([2, 4, 8, 16, 64])}')
        elif q < .90 and style in ('mix', 'far') and k:
            out.append(f'    times {r.choice([1, 5])}*(($-l{r.randrange(k)})&{r.choice([1, 3, 7])}) nop')
        elif q < .93 and k:
            out.append(f"e{equs} equ $-l{r.randrange(k)}{r.choice(['', '+1'])}")
            equs += 1
        elif q < .95 and equs: out.append(f'    dd e{r.randrange(equs)}')
        elif q < .96 and equs and bits != 16: out.append(f'    add eax, e{r.randrange(equs)}')
        elif q < .965 and equs: out.append(f'    times (e{r.randrange(equs)}&3) db 1')
        elif q < .98 and bits != 16:
            name = r.choice([f'late{r.randrange(9)}', f'l{r.randrange(labels)}', f'l{r.randrange(labels)}-l{r.randrange(labels)}', 'late1-late2+3'])
            out.append('    ' + r.choice(['cmp eax, {}', 'mov ecx, [edx+{}]', 'add esi, {}', 'push {}', 'mov dword [ebx+{}], 7', 'cmp dword [ecx-8], {}']).format(name))
        elif style == 'sections' and q < .995: out.append(f"section {r.choice(['.text', '.data', '.other'])}")
        elif q < .99: out.append(f'    jmp short $+{r.randint(2, 60)}' if r.random() < .5 else f'    jmp near l{r.randrange(labels)}')
        else: out.append('    times 400 nop')
    out += [f'l{i}:' for i in range(k, labels)]
    return form, '\n'.join(out + [f'late{i} equ {n}' for i, n in enumerate((0, 1, 8, 127, 128, 255, 70000, -5, -200))]) + '\n'


def one(seed):
    form, text = make(seed)
    with tempfile.TemporaryDirectory() as t:
        open(t + '/p.asm', 'w').write(text)
        made = []
        for tool in ([PHIASM], [other] if other else ['nasm', '-w-all']):
            p = subprocess.run([*tool, '-f', form, '-o', 'p.out', '-l', 'p.lst', 'p.asm'], cwd=t, capture_output=True, text=True)
            made.append((p.returncode, p.stderr) + tuple(open(f'{t}/{f}', 'rb').read() if os.path.exists(f'{t}/{f}') else b'' for f in ('p.out', 'p.lst')))
            for f in ('p.out', 'p.lst'):
                if os.path.exists(f'{t}/{f}'): os.remove(f'{t}/{f}')
    mine, its = made
    if other: return seed, 'same' if mine == its else 'differ'
    if its[0]: return seed, 'NASM gave up'
    return seed, 'same' if mine[0] == 0 and mine[2] == its[2] else 'differ'


if not other and not shutil.which('nasm'): sys.exit('nasm isn\'t here: --against takes another phiasm')
said = {}
with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
    for seed, what in pool.map(one, range(int(args[0]), int(args[1]))): said.setdefault(what, []).append(seed)
print(', '.join(f'{len(v)} {k}' for k, v in sorted(said.items())), said.get('differ', [])[:20])
sys.exit('differ' in said)
