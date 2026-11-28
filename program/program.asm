        .ORIG x0400

;-------------------------------------------------
; Subroutine: GETC_IMPL
;-------------------------------------------------
GETC_IMPL
        LD   R2, KBSR_REG
        LD   R4, KBDR_REG
LOOP    LDR  R3, R2, #0 ; load status
        BRzp LOOP
        LDR  R3, R4, #0 ; load char
        JMP R7
        HALT

KBSR_REG     .FILL xFE00 ; negative when another char present
KBDR_REG     .FILL xFE02 ; last char typed
DSR_REG     .FILL xFE04 ; negative when ready
DDR_REG     .FILL xFE06 ; ascii to be printed

PADD
        .BLKW 11261
        
 ; .ORIG x3000

        TRAP x20

        AND R5, R5, #0
        ADD R5, R5, R3

        HALT

        .END