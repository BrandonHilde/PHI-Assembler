#!/usr/bin/env python3
"""How long NASM takes an instruction to be in its first pass, when a name in it isn't defined yet.

NASM's jumps show it. A jz over D bytes comes after the instruction. If the code before it is s bytes
shorter in the second pass than it was in the first, the jump sees D + s, and is made long if that's
over 127. It stays long if D + 4 is over 127 too. So with D from 124 to 127 a long jump says that s is
at least 128 - D; and with instructions in front that are known to shrink by 3 each, that the
instruction's own is at least any number we like, below 0 as well (one that grows).
"""
import os, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CASES = """mov rax, [rdx + F8]
mov rax, [rdx + F32]
mov [rdx + F8], rax
add rsi, F8
add rsi, F32
add rax, F8
cmp dword [rdi + F8], F8
cmp dword [rdi + 8], F8
cmp dword [rdi + F8], 5
cmp dword [rdi], F8
cmp dword [rdi + F8 + F8], F8
mov eax, F8
mov rax, F8
mov rax, F32
push F8
push F32
push strict F8
add rax, F32
add rbx, F32
add eax, F32
add eax, F8
cmp ecx, F32
shl eax, F8
mov dword [rbx], F32
mov qword [rbx], F8
mov rax, L2
mov rax, FL
mov eax, L2
add ecx, L2
add rcx, L2
push L2
cmp dword [rbx], L2
mov eax, [rbx + L2]
mov qword [rbx], L2
test eax, L2
add ecx, dword L2
mov rax, strict dword L2
mov rax, dword L2
cmp byte [rdx], F8
cmp al, F8
and rsp, F32
imul eax, ebx, F8
lea rax, [rbx + F8]
lea rax, [rbx + rcx*4 + F8]
mov rax, [F8]
mov qword [rdx + F8], 5
add dword [rdx + F8], 5
add eax, L2 - L1
add ebx, L2 - L1
mov eax, [rbx + L2 - L1]
mov eax, [rbx + L2 - L1 + 4]
mov eax, [rbx + (L2 - L1)*2]
mov eax, [rbx + F8 - F0]
mov eax, [rbx + F8 + 5]
mov eax, [rbx + 40 - F8]
mov eax, [rbx - F8]
mov eax, [rbx + F8*2]
mov eax, [rbx + F8/2]
mov eax, [rbx + F8 + F8 - F8]
mov eax, [rbx + F0]
mov eax, [rbx + rcx + L2 - L1]
mov eax, [rbx + L2 - $]
mov eax, [rbx + F8 + L2 - L1]
mov eax, [rbx + (F8|3)]
mov eax, [rbx + (L2 - L1)/2]
shl eax, F1
test eax, F8
mov byte [rbx + F8], F8
mov ax, F8
mov eax, F0
mov [rbx + F0], eax
mov eax, [rbp + F0]
jmp FL
jz FL
call FL""".split('\n')


def at_least(tool, bits, case, s):
    """Does the instruction shrink by s or more after the first pass? (None if it's refused.)"""
    front = max(0, -((s - 1) // 3))
    d = 128 - s - 3 * front
    text = (f"bits {bits}\n" + "mov eax, [ebx + F8]\n" * front + f"{case}\njz over\ntimes {d} db 0x90\nover:\n"
            "F0 equ 0\nF1 equ 1\nF8 equ 16\nF32 equ 0x1234\nL1: times 9 db 1\nL2:\nFL:\n")
    with tempfile.TemporaryDirectory() as t:
        open(t + '/i', 'w').write(text)
        p = subprocess.run([*tool, '-f', 'bin', '-o', t + '/o', t + '/i'], capture_output=True, text=True)
        if p.returncode:
            return None
        return b'\x0f\x84' + (d).to_bytes(4 if bits != '16' else 2, 'little') in open(t + '/o', 'rb').read()


def shrinks(tool, bits, case):
    if at_least(tool, bits, case, 1) is None:
        return 'refused'
    return next((s for s in range(4, -10, -1) if at_least(tool, bits, case, s)), -10)


mine = [os.environ.get('PHIASM', HERE + '/build/macos/phiasm')]
bits = sys.argv[1] if len(sys.argv) > 1 else '64'
for case in CASES:
    a = [shrinks(t, bits, case) for t in (['nasm', '-w-all'], mine)]
    print(f'{case:34} NASM {a[0]:3}   phiasm {a[1]:3}', '' if a[0] == a[1] else '   <<<')
