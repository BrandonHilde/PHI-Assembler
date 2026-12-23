; mistakes that only show once every label has a place
bits 32
extern outside
    jmp short far_away         ; short jump is out of range
    times 200 nop
far_away:
    dd outside                 ; a flat file can't use a label that's outside it (extern)
