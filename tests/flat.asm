; a flat file: each thing phiasm reads, at least once. Compared with NASM's to the byte.
[map symbols flat.map]
%ifndef COUNT
%define COUNT 3
%endif
bits 16
org 0x7C00
%macro twice 1-2 7
    mov eax, %1
%%here: cmp eax, %2
    jne %%here
  %if %0 = 2 && %2 > 100
    nop
  %else
    hlt
  %endif
%endmacro
%macro name_it 1
    lea si, [value_%1]
%endmacro
section .text
boot:
    cli
    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7C00
    lgdt [table.pointer]
    o32 ret
    jmp far 0x08:start
    jmp dword 0x08:start
    call near boot
    rep movsb
    es lodsb
    mov al, [es:di]
    in al, 0x64
    name_it five
    times 40 - ($ - $$) % 40 db 0x90
use32
start:
.again:
    twice 5
    twice 5, 200
    jz .again
    jz .done
    jmp near .done
    times 130 nop
.done:
    lock cmpxchg [ebx], ecx
    mov dword [value_five + ecx * 4], later - start
    add dword [ebp + 8], strict dword 5
    push byte 5
    push later - start
    lea eax, [ebx * 2]
    lea eax, [ebx + ebx * 4 + 1000]
    imul eax, ebx, 100
    shl dword [esp + 4], 1
    fld qword [ebx]
    fstp st1
    fstcw [ebx]
    movd xmm1, eax
    pshufd xmm2, xmm1, 0x4E
    align 16
bits 64
default rel
long_mode:
    mov rax, 5
    mov rax, -1
    mov rax, 0x123456789A
    mov rax, long_mode
    mov r9, [value_five]
    mov r9d, [abs value_five]
    lea r8, [rel later]
    add qword [r13], 0x7F
    cvttsd2si rax, xmm9
    movzx r10d, byte [rsp + r12 * 8 - 128]
    syscall
    mov eax, [byte rbx]
    mov eax, [dword rbx + 5]
    mov al, [qword abs value_five]
    a32 mov eax, [abs value_five]
  later:
    ret
section .data follows=.text align=4096
    dd '', 1
    db `tab\t, \x41\101 \u20ac \`\q`
    dd `\n`
value_five: dd 5, 0x10, 0b101, 0FFh, 1_000, 'four'
    db "text with 'quotes'; and this", 13, 10, 0
    dq 1.5, -0.1, 1e300, value_five
    dd 3.14159, 1.0e-10
    dw 'ab', $ - $$, -1
    times COUNT dd value_five
%rep 3
  %assign at_now COUNT * 2
    db at_now
%endrep
%macro parts 1-4 7, {8, 9}
    db %0, %1, %2, %3
%endmacro
    parts 1
    parts (1), 2
    parts {1, 2}, 3, 4,
%macro all_of 1-2+ 5
    dw %2
%endmacro
    all_of 1
    all_of 1, 2, 3, 'x,y'
    dq 1e5, 12e-2
    align 8, db 0
table:
    dq 0, 0x00CF9A000000FFFF
.pointer: dw $ - table - 1
    dd table
size equ $ - table
    dd size, (size + 3) & ~3, size << 2, -size >> 1, size / 3, size % 3, size ^ 1, !size
    resb 5
    resb 20
    times 3 resw 1
