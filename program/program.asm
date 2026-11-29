        .ORIG x0400

;-------------------------------------------------
; Subroutine: GETC_IMPL
; Out: R0 - ascii character
;-------------------------------------------------
GETC_IMPL
        LDI  R0, KBSR_REG ; load status
        BRzp GETC_IMPL
        LDI  R0, KBDR_REG ; load char
        JMP R7
        HALT
;-------------------------------------------------
; Subroutine: OUT_IMPL
; Input: R0 - ascii character (7 bits)
;-------------------------------------------------
OUT_IMPL
        ST R1, SAVE_R1_VAL      ; save r1 value
        LDI R1, DSR_REG         ; load status
        BRzp OUT_IMPL           ; wait until bit 15 set
        STI R0, DDR_REG         ; store character in ddr
        LD R1, SAVE_R1_VAL      ; restore r1
        JMP R7                  ; return
        HALT
;-------------------------------------------------
; Subroutine: PUTS
; Input: R0 - ptr to start of null-terminated string
; clobbers R1
;-------------------------------------------------
PUTS_IMPL  
        ST R1, SAVE_R1_VAL      ; save r1 value
        ST R2, SAVE_R2_VAL      ; save r2 value
        AND R1, R1, #0
        ADD R1, R1, R0          ; move ptr to R1
PLOOP   LDR R0, R1, #0          ; load next char
        BRz DONEP               ; done if null
WAIT_R2 LDI R2, DSR_REG         ; load status
        BRzp WAIT_R2            ; wait until bit 15 set
        STI R0, DDR_REG         ; store character in ddr
        ADD R1, R1, #1          ; increment ptr
        BRnzp PLOOP
DONEP
        LD R2, SAVE_R2_VAL      ; restore r2 value
        LD R1, SAVE_R1_VAL      ; restore r1 value
        JMP R7                  ; return
        HALT

KBSR_REG     .FILL xFE00 ; negative when another char present
KBDR_REG     .FILL xFE02 ; last char typed
DSR_REG     .FILL xFE04 ; negative when ready
DDR_REG     .FILL xFE06 ; ascii to be printed

SAVE_R1_VAL .BLKW 1
SAVE_R2_VAL .BLKW 1
SAVE_R3_VAL .BLKW 1

PADD
        .BLKW 11277
        
 ; .ORIG x3000

LOOP
        GETC
        OUT
        ADD R0, R0, #-10
        BRnp LOOP
DONE
        LEA R0, DONEMSG
        PUTS
        HALT

DONEMSG .STRINGZ "DONE YAY!"

        .END