#!/usr/bin/env python3
"""Every instruction in the table with many operands, in 16, 32 and 64-bit code, against NASM.

    tools/forms.py [--mode 64] [--names add,mov] [--show 40] [--three | --rows [--each 12]]

Lines NASM takes have to have the same bytes from phiasm; lines NASM refuses phiasm should refuse too.
Each line starts on a multiple of 16 bytes, so one that differs doesn't move the others.
--three adds a third operand (for the instructions whose rows have one).
--rows goes by the table instead: operands each row takes, for each of its names, --each times with
others, and as many with one operand that's something else. It's the check for AVX, with 700 names.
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


REGISTERS = {
    'r8': 'al cl dl bl ah bh sil r8b r13b', 'r16': 'ax cx bx sp si r8w r12w', 'r32': 'eax ecx ebx esp ebp edi r8d r13d', 'r64': 'rax rcx rbx rsp rbp rdi r8 r12 r15',
    'xmm': 'xmm0 xmm1 xmm4 xmm7 xmm8 xmm13 xmm15', 'ymm': 'ymm0 ymm2 ymm5 ymm7 ymm9 ymm12 ymm15',
}
SIZES = {8: 'byte', 16: 'word', 32: 'dword', 64: 'qword', 80: 'tword', 128: 'oword', 256: 'yword'}


def address(chance, mode, index=None):
    """Something in brackets."""
    big, small = (REGISTERS['r64'], REGISTERS['r32']) if mode == 64 else (REGISTERS['r32'], REGISTERS['r32'])
    regs = [r for r in chance.choice([big, big, big, small]).split() if mode == 64 or r[1] not in '0123456789']
    parts = []
    if index:
        if chance.random() < 0.8:
            parts.append(chance.choice(regs))
        parts.append(chance.choice([r for r in REGISTERS[index].split() if mode == 64 or int(r[3:]) < 8]) + chance.choice(['', '*2', '*4', '*8']))
        chance.shuffle(parts)
    elif mode == 16 and chance.random() < 0.6:
        parts.append(chance.choice(['bx', 'bp', 'si', 'bx+di', 'bp+si', '0x1234']))
    elif chance.random() < 0.15:
        return chance.choice(['[here]', '[later]', '[rel later]', '[rel here+4]'] if mode == 64 else ['[here]', '[later]', '[0x1234]'])
    else:
        parts.append(chance.choice(regs))
        if chance.random() < 0.4:
            parts.append(chance.choice([r for r in regs if r not in ('rsp', 'esp')]) + chance.choice(['', '*2', '*4', '*8']))
    return '[' + '+'.join(parts) + chance.choice(['', '', '+5', '-128', '+128', '+0x1000', '+later' if mode == 64 else '+4']) + ']'


def operand(chance, mode, kind):
    """One that a row's operand takes."""
    kind = kind.rstrip('?')
    kind = {'rv': 'r32', 'rmv': 'rm32', 'mv': 'm32', 'av': 'eax', 'ibsv': 'imm'}.get(kind, kind)
    if m := re.fullmatch(r'([xy])(32|64)', kind):
        return chance.choice(['', '', SIZES[int(m[2])] + ' ']) + address(chance, mode, m[1] + 'mm')
    if m := re.fullmatch(r'(r32m|xm|ym|rm|m)(\d+)', kind):
        first, size = {'r32m': 'r32', 'xm': 'xmm', 'ym': 'ymm', 'rm': 'r' + m[2], 'm': None}[m[1]], int(m[2])
        if first and chance.random() < 0.5:
            return operand(chance, mode, first)
        return chance.choice(['', '', SIZES[size] + ' ']) + address(chance, mode)
    if kind in REGISTERS:
        return chance.choice([r for r in REGISTERS[kind].split() if mode == 64 or not re.search(r'r\d|sil|mm(8|9|1\d)', r)] or ['rax'])
    if kind in ('imm', 'ibs16', 'ibs32', 'ibs64', 'ids', 'idu', 'immw', 'immd', 'ibs16w', 'ibs32d'):
        return chance.choice(['0', '1', '5', '0x7f', '0x80', '255', '-1'])
    return {'one': '1', 'm': address(chance, mode), 'mu': address(chance, mode), 'offs': '[here]', 'rel': 'here', 'sti': 'st3', 'stito': 'to st3', 'sreg': 'ds',
            'cr': 'cr3', 'dr': 'dr7', 'far': '5:here', 'mfar': 'far [here]'}.get(kind, kind)


def by_row(mode, only, each):
    """Lines for every row and each of its names."""
    chance, lines = random.Random(mode), []
    kinds = ['r8', 'r16', 'r32', 'r64', 'xmm', 'ymm', 'imm', 'm8', 'm16', 'm32', 'm64', 'm128', 'm256', 'x32', 'y64']
    for row in re.findall(r"^\t\t'(.*)'", open(os.path.join(HERE, 'src/asm/table.phi')).read(), re.M):
        if row.count(':') != 2:
            continue
        who, takes, _ = [p.strip() for p in row.split(':')]
        takes = takes.split()
        ways = [[k.replace('mvec', a).replace('vecm', b).replace('vec', c) for k in takes] for a, b, c in (('m128', 'xm128', 'xmm'), ('m256', 'ym256', 'ymm'))] if 'vec' in takes or 'vec?' in takes else [takes]
        for name in who.split():
            name = name.split('*')[0]
            if only and name not in only:
                continue
            for way in ways:
                if not way:
                    lines.append(name)
                    continue
                for i in range(each * 2):
                    now = [k for k in way if not (k.endswith('?') and chance.random() < 0.3)]
                    if i >= each:
                        now[chance.randrange(len(now))] = chance.choice(kinds)
                    lines.append(name + ' ' + ', '.join(operand(chance, mode, k) for k in now))
    return list(dict.fromkeys(lines))


def names():
    """Each instruction's numbers of operands, and one instruction of each group with the same rows."""
    rows, takes = collections.OrderedDict(), collections.defaultdict(set)
    for i, row in enumerate(re.findall(r"^\t\t'(.*)'", open(os.path.join(HERE, 'src/asm/table.phi')).read(), re.M)):
        if row.count(':') != 2:                            # (the words that are in no row)
            continue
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
    a.add_argument('--rows', action='store_true')
    a.add_argument('--each', type=int, default=6)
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
        lines = by_row(mode, set(o.names.split(',')) if o.names else None, o.each) if o.rows else []
        for n in [] if o.rows else takes:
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
