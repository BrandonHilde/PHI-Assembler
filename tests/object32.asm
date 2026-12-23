; an elf32 object: every way an address can be used, from its own section, another and outside
bits 32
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
	mov eax, dword [dat]
	mov eax, dat
	mov ebx, alpha
	push dat
	mov al, [abs dat]
..@spec: nop
	mov eax, endd - dat
	jmp start
section .t0 progbits alloc exec nowrite align=1
zed: ret
later_equ equ dat + 4
	dd later_equ
section .data align=16
dat: dd dat, alpha, ext_a, zed, 0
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
db 5
mov eax,[ebx+dat]
mov al,[dat]
mov word [dat], 5
mov ax, dat
mov byte [ebx+dat], 7
global glob2
section .bss
r: resd 4
section .comment
    db 'made by', 0
section .odd write
    dd dat
section .more align=32 exec
    nop
