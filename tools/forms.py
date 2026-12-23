#!/usr/bin/env python3
"""Every instruction in the table with many operands, in 16, 32 and 64-bit code, against NASM.

    tools/forms.py [--mode 64] [--names add,mov] [--show 40] [--three]

Lines NASM takes have to have the same bytes from phiasm; lines NASM refuses phiasm should refuse too.
Each line starts on a multiple of 16 bytes, so one that differs doesn't move the others.
--three adds a third operand (for the instructions whose rows have one).
"""
import argparse, collections, concurrent.futures as cf, hashlib, os, pickle, random, re, subprocess, sys, tempfile, threading

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KEPT = os.path.join(HERE, 'build/nasm')
PHIASM = os.environ.get('PHIASM', os.path.join(HERE, 'build/macos/phiasm'))

OPERANDS = {
    16: ['al', 'cl', 'bh', 'ax', 'cx', 'dx', 'si', 'eax', 'ebx', 'esp', 'ds', 'es', 'cs', 'fs', 'cr0', 'st0', 'st3', 'xmm0', 'xmm5',
         '[bx]', '[bp]', '[bx+si+5]', '[0x1234]', '[eax+4]', '[es:di]', '[byte bx]', '[word bp+5]', '[dword 5]',
         'byte [bx]', 'word [bx]', 'dword [bx]', 'qword [bx]', 'tword [bx]', 'oword [bx]', 'far [bx]', 'dword [here]', 'word [here+2]',
         '1', '5', '-1', '200', '0x1234', '0xFFFF', '0xFFFFFFFF', '-128', '-129', 'here', 'later', 'byte 5', 'word 5', 'dword 5', 'here-start', 'strict word 5'],
    32: ['al', 'cl', 'bh', 'ax', 'cx', 'dx', 'si', 'eax', 'ebx', 'esp', 'ebp', 'ds', 'es', 'cs', 'fs', 'cr3', 'dr7', 'st0', 'st3', 'to st2', 'xmm0', 'xmm5',
         '[ebx]', '[ebp]', '[esp+4]', '[0x1234]', '[ebx*2]', '[eax+ecx*4+500]', '[bx]', '[ds:ebx]', '[fs:0]', '[byte ebx]', '[dword ebp+5]', '[word 5]',
         'byte [ebx]', 'word [ebx]', 'dword [ebx]', 'qword [ebx]', 'tword [ebx]', 'oword [ebx]', 'far [ebx]', 'dword [here]', 'byte [ebx-128]',
         '1', '5', '-1', '200', '0x1234', '0xFFFF', '0xFFFFFFFF', '-128', '-129', '0xFFFFFF80', '0xFF80', 'here', 'later', 'byte 5', 'word 5', 'dword 5', 'here-start', 'strict dword 5'],
    64: ['al', 'cl', 'bh', 'sil', 'r8b', 'ax', 'cx', 'dx', 'r9w', 'eax', 'ebx', 'r10d', 'rax', 'rbx', 'rsp', 'r12', 'r13', 'ds', 'fs', 'cr3', 'cr8', 'dr7', 'st0', 'st3', 'xmm0', 'xmm5', 'xmm12',
         '[rbx]', '[rbp]', '[rsp+4]', '[0x1234]', '[rbx*2]', '[rax+r9*4+500]', '[r13]', '[r12+8]', '[ebx]', '[fs:0]', '[rel here]', '[abs here]', '[byte rbx]', '[dword rbp+5]', '[dword 5]', '[qword here]', '[qword abs 0x123456789A]',
         'byte [rbx]', 'word [rbx]', 'dword [rbx]', 'qword [rbx]', 'tword [rbx]', 'oword [rbx]', 'far [rbx]', 'dword [rel later]', 'qword [r8*8+rbx-128]',
         '1', '5', '-1', '200', '0x1234', '0xFFFF', '0x7FFFFFFF', '0x80000000', '0xFFFFFFFF', '0x123456789A', '-128', '-129', '0xFFFFFF80', '0xFFFFFFFFFFFFFF80', '-0x80000000', '-0x80000001',
         'here', 'later', 'byte 5', 'word 5', 'dword 5', 'qword 5', 'here-start', 'strict dword 5', 'dword here', 'qword here'],
}
FEW = {
    16: ['al', 'cx', 'eax', 'ebx', '[bx]', 'word [bx]', 'xmm0', 'xmm5', '1', '5', '0x1234', '-1', 'cl'],
    32: ['al', 'cx', 'eax', 'ebx', '[ebx]', 'word [ebx]', 'dword [ebx+500]', 'xmm0', 'xmm5', '1', '5', '0x1234', '-1', 'cl', '0xFFFFFF80'],
    64: ['al', 'cx', 'eax', 'ebx', 'r9d', 'rax', 'r12', '[rbx]', 'word [rbx]', 'dword [r9+500]', '[rel here]', 'qword [rel later]', 'xmm0', 'xmm5', 'xmm12', '1', '5', '0x1234', '-1', 'cl', '0xFFFFFF80', '0x80000000'],
}


def names():
    """Each instruction's numbers of operands, and one instruction of each group with the same rows."""
    rows, takes = collections.OrderedDict(), collections.defaultdict(set)
    for i, row in enumerate(re.findall(r"^\t\t'(.*)'", open(os.path.join(HERE, 'src/asm/table.phi')).read(), re.M)):
        who, operands, _ = row.split(':')
        for n in who.split():
            n = n.split('*')[0]
            rows.setdefault(n, []).append(i)
            takes[n].add(len(operands.split()))
    first = {}
    for n, which in rows.items():
        first.setdefault(tuple(which), n)
    return takes, set(first.values())


def assemble(tool, mode, lines, folder, who):
    """The bytes of each line (None if it's refused), 32 bytes a line."""
    keep = list(range(len(lines)))
    out = [None] * len(lines)
    source, target = os.path.join(folder, who + '.asm'), os.path.join(folder, who + '.o')
    while keep:
        text = [f'bits {mode}', 'org 0x1000', 'start: times 32 db 0x90', 'here: times 32 db 0x90']
        for i in keep:
            text += ['align 32, db 0xCC', lines[i]]
        text += ['align 32, db 0xCC', 'later: db 0', '']
        text = '\n'.join(text)
        kept = os.path.join(KEPT, hashlib.sha256(text.encode()).hexdigest()[:32] + '.forms') if who == 'nasm' else ''
        if kept and os.path.exists(kept):                  # (NASM's answer doesn't change)
            code, errors, data = pickle.load(open(kept, 'rb'))
        else:
            open(source, 'w').write(text)
            p = subprocess.run([*tool, '-f', 'bin', '-o', target, source], capture_output=True, text=True, errors='replace')
            code, errors, data = p.returncode, p.stderr, b'' if p.returncode else open(target, 'rb').read()
            if kept and code in (0, 1):
                part = f'{kept}.{os.getpid()}.{threading.get_ident()}'
                pickle.dump((code, errors, data), open(part, 'wb'))
                os.replace(part, kept)
        if code == 0:
            data = data[64:]
            for k, i in enumerate(keep):
                out[i] = data[k * 32:k * 32 + 32]
            return out
        bad = {(int(m) - 6) // 2 for m in re.findall(r':(\d+): (?:error|fatal)', errors)}
        if not bad:
            print(who, 'stopped:', errors[-500:])
            return out
        keep = [i for k, i in enumerate(keep) if k not in bad]
    return out


def short(b):
    return 'refused' if b is None else b.hex().rstrip('c') if b.hex().rstrip('c') else 'nothing'


def one(job):
    mode, lines = job
    with tempfile.TemporaryDirectory() as folder:
        theirs = assemble(['nasm', '-w-all'], mode, lines, folder, 'nasm')
        mine = assemble([PHIASM, '--all-errors'], mode, lines, folder, 'phiasm')
        # what both take, once more in one file, so that every label is in the same place in both
        both = [i for i in range(len(lines)) if theirs[i] and mine[i]]
        if [bool(t) for t in theirs] != [bool(m) for m in mine]:
            few = [lines[i] for i in both]
            for i, a, b in zip(both, assemble(['nasm', '-w-all'], mode, few, folder, 'nasm'), assemble([PHIASM, '--all-errors'], mode, few, folder, 'phiasm')):
                theirs[i], mine[i] = a, b
    return [(mode, l, a, b) for l, a, b in zip(lines, theirs, mine)]


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--mode', type=int)
    a.add_argument('--names')
    a.add_argument('--show', type=int, default=40)
    a.add_argument('--out', help='every difference, a line each, in this file')
    a.add_argument('--three', action='store_true')
    a.add_argument('--lines', type=int, default=1200, help='lines in a file')
    a.add_argument('--jobs', type=int, default=6, help='files at a time')
    o = a.parse_args()
    takes, first = names()
    if o.names:
        takes = {n: takes[n] for n in o.names.split(',')}
        first = set(takes)
    chance = random.Random(1)
    jobs = []
    for mode in [o.mode] if o.mode else [16, 32, 64]:
        lines = []
        for n in takes:
            some, few = [x for x in OPERANDS[mode] if 'far' not in x or n in ('call', 'jmp')], FEW[mode]
            if o.three:
                if 3 in takes[n] and n in first:
                    lines += [f'{n} {x}, {y}, {z}' for x in few for y in few for z in few]
                continue
            lines += [n] + [f'{n} {x}' for x in some]
            if 2 in takes[n]:
                # (the others of a group differ in one number: a sample of the pairs will do)
                pairs = [(x, y) for x in some for y in some]
                lines += [f'{n} {x}, {y}' for x, y in (pairs if n in first else chance.sample(pairs, 60))]
        jobs += [(mode, lines[i:i + o.lines]) for i in range(0, len(lines), o.lines)]
    out = open(o.out, 'w') if o.out else None
    seen, groups, wrong = 0, collections.OrderedDict(), collections.Counter()
    with cf.ThreadPoolExecutor(o.jobs) as pool:
        for rows in pool.map(one, jobs):
            for mode, line, theirs, mine in rows:
                seen += theirs is not None
                if theirs == mine:
                    continue
                kind = 'bytes' if theirs and mine else 'refuses' if theirs else 'accepts'
                wrong[kind] += 1
                if out:
                    print(f'{kind:8}{mode} {line:42} NASM {short(theirs):24} phiasm {short(mine)}', file=out)
                groups.setdefault((kind, mode, line.split()[0]), []).append((line, short(theirs), short(mine)))
    order = {'bytes': 0, 'refuses': 1, 'accepts': 2}
    for (kind, mode, name), rows in sorted(groups.items(), key=lambda g: order[g[0][0]])[:o.show]:
        line, theirs, mine = rows[0]
        print(f'{kind:8}{mode} {len(rows):5} x  {line:42} NASM {theirs:24} phiasm {mine}')
    print(f"{seen} lines NASM takes: {wrong['bytes']} have other bytes, {wrong['refuses']} are refused; "
          f"{wrong['accepts']} are taken that NASM refuses")
    sys.exit(1 if wrong else 0)


if __name__ == '__main__':
    main()
