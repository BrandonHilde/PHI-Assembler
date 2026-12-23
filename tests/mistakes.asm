bits 32
start:
    inc [ebx]              ; the size of the memory has to be said (byte, word, dword or qword before the bracket)
    bogus eax              ; 'bogus' isn't an instruction this assembler knows (a label has a ':' after it)
    mov eax, nowhere       ; symbol 'nowhere' isn't defined
    mov eax,               ; an operand is missing after the comma
    mov eax, 5 6           ; the end of the line was expected, and this is 6
    mov eax, [ebx          ; a ']' was expected, and this is the end of the line
    db "open               ; text in quotes that isn't closed on its line
    dd 5 / 0               ; a division by zero
    dd (5                  ; a ')' is missing
    times -5 nop           ; TIMES value -5 is negative
    align 3                ; align takes a power of 2
    bits 31                ; bits is 16, 32 or 64
    dd 0xZZ                ; '0xZZ' isn't a number
start: nop                 ; label 'start' is defined twice (first on line 2)
    bogus [ebx]            ; 'bogus' isn't an instruction this assembler knows (a label has a ':' after it)
    mov eax, [ebx * 3 + ecx]   ; a register in an address can be multiplied by 1, 2, 4 or 8
    %bogus 5               ; %bogus isn't something this assembler knows
    %define F(x) x         ; a %define that takes arguments isn't something this assembler knows
    section .a follows=.z  ; follows= names a section there isn't (yet)
    [bits 32               ; the ] is missing
    section .text align==16    ; a value was expected after the =
    mov eax, [byte ebx + 500]  ; the number in the address doesn't fit in the byte it's said to be
    mov eax, [word ebx]    ; the size said in the brackets doesn't go with the registers
    global                 ; a name was expected
    jmp ,                  ; a number or a name was expected, and this is ,
section .bss
    nop                    ; this section only has room in it (resb and the like): what's written here wouldn't be in the file
