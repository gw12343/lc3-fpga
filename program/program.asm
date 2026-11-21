        .ORIG x3000

        LD   R1, PTR        ; R1 = xFE06 (DDR)
        LEA  R2, STR1        ; R2 = address of string
LOOP    LDR  R0, R2, #0     ; R0 = next char
        BRz  DONE           ; null terminator -> finish
        STR  R0, R1, #0     ; write char to DDR
        ADD  R2, R2, #1     ; src++
        BRnzp LOOP
DONE    HALT                ; TRAP x25

PTR     .FILL xFE06
STR1     .STRINGZ "HELLO WORLD!"

        .END