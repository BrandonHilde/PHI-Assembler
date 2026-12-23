; an elf64 object: every way an address can be used, from its own section, another and outside
bits 64
section .text align=16
extern ext_b, ext_a
global zed
global alpha
five equ 5
start:
	mov eax, 1
.loop:
	jmp .loop
	call ext_a
	call zed
	jmp zed
	jz zed
	lea rsi, [rel dat]
	lea rsi, [rel ext_b + 4]
	mov eax, [rel dat + 8]
	mov dword [rel dat + 8], 7
	mov byte [rel alpha], 7
	mov eax, dword [dat]
	mov rax, dat
	mov eax, dat
	mov rax, qword dat
	mov ebx, alpha
	add rcx, dat
	push dat
	mov al, [abs dat]
	mov rdi, [rbx + dat]
..@spec: nop
	mov eax, endd - dat
	jmp start
section .t0 progbits alloc exec nowrite align=1
zed: ret
later_equ equ dat + 4
	dd later_equ
section .data align=16
dat: dq dat, alpha, ext_a, zed, 0
	dd dat, ext_a
	dd dat - $$
	dd zed - $
	dd dat - $, ext_a - $, start - $ + 4
	dw dat
	db 1
alpha: dd 5
endd:
glob2: dd 1
global glob2
section .bss
r: resd 4
section .comment
    db 'made by', 0
section .odd write
    dd dat
section .more align=32 exec
    nop
