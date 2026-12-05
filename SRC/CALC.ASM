;==============================================================================
;  CALC.ASM  -  Stand-Alone Menu-Driven 8086 Calculator
;==============================================================================
;  Course   : Development of a Menu-Driven 8086 Assembly Application Using
;             Conditional Branching, Looping and Algorithmic Control
;  Group 5  : Salmo Mohamed Said        R/1921/17
;             Shadia Abdikarim Ahmed    R/1925/17
;             Istahil Abdirashid Sharif R/1316/17
;             Ahmed Dahir Hassan        R/1884/17
;             Abdullahi Mahamud Ahmed   R/1880/17
;
;  Assembler: Microsoft MASM 6.11 (ML.EXE + LINK.EXE) inside DOSBox 0.74-3
;  Build    : ML /c CALC.ASM      then   LINK CALC.OBJ;
;  Run      : CALC.EXE
;
;  FEATURES
;  --------
;    * menu repeats until the user chooses Exit
;    * addition, subtraction, multiplication and division
;    * subtraction can produce a negative (signed) answer
;    * division reports both quotient and remainder
;    * every number is validated (digits only, 0..65535)
;    * division by zero and 16-bit overflow are trapped
;
;  CONTROL FLOW USED
;  ------------------
;    CMP + JE/JNE  -> choose an operation
;    CMP + JB/JA   -> validate menu choice and input range
;    JC / JNC      -> catch overflow and the borrow that means "negative"
;    LOOP          -> digit output and the answer wait loop
;==============================================================================

.MODEL SMALL
.STACK 100h

;------------------------------------------------------------------------------
; SHOW - print a '$'-terminated string.  AX and DX are preserved so that a
; number can be kept in AX while a label or message is printed.
;------------------------------------------------------------------------------
SHOW MACRO text
    PUSH AX
    PUSH DX
    LEA  DX, text
    MOV  AH, 09h
    INT  21h
    POP  DX
    POP  AX
ENDM

.DATA

APP_TITLE   DB '==============================================',13,10
            DB '        8086 MENU-DRIVEN CALCULATOR',13,10
            DB '==============================================',13,10,'$'

MENUTXT     DB 13,10
            DB '  1. Addition        (+)',13,10
            DB '  2. Subtraction     (-)',13,10
            DB '  3. Multiplication  (*)',13,10
            DB '  4. Division        (/)',13,10
            DB '  5. Exit',13,10
            DB '----------------------------------------------',13,10
            DB '  Select operation (1-5): $'

MSG_NUM1    DB 13,10,'  Enter first number  (0-65535): $'
MSG_NUM2    DB 13,10,'  Enter second number (0-65535): $'
MSG_RESULT  DB '  Result = $'
MSG_NEG     DB '  Result = -$'
MSG_QUOT    DB '  Quotient  = $'
MSG_REM     DB 13,10,'  Remainder = $'
MSG_BYE     DB 13,10,13,10,'  Calculator closed. Goodbye!',13,10,'$'
MSG_ENTER   DB 13,10,13,10,'  Press Enter to continue...$'

MSG_BADOPT  DB 13,10,'  Invalid option! Enter a number from 1 to 5.',13,10,'$'
MSG_BADNUM  DB 13,10,'  Invalid number! Use digits only (0-65535).',13,10,'$'
MSG_DIVZERO DB 13,10,'  Error: division by zero is not allowed.',13,10,'$'
MSG_OVFLOW  DB 13,10,'  Error: the result does not fit in 16 bits.',13,10,'$'

CRLF        DB 13,10,'$'

INBUF       DB 8, 0, 8 DUP(0)
NUM1        DW 0
NUM2        DW 0
RESULT      DW 0
REMAIN      DW 0

.CODE

MAIN PROC
    MOV  AX, @DATA
    MOV  DS, AX

MENU_LOOP:
    CALL CLRSCR
    SHOW APP_TITLE

MENU_SHOW:
    SHOW MENUTXT
    CALL READ_CHOICE
    JC   BAD_OPTION
    MOV  BL, AL                 ; BL = operation (DOS 09h may overwrite AL)

    CMP  BL, '5'
    JE   EXIT_APP
    CMP  BL, '1'
    JB   BAD_OPTION
    CMP  BL, '4'
    JA   BAD_OPTION

    SHOW MSG_NUM1
    CALL READ_NUM
    JC   BAD_NUMBER
    MOV  NUM1, AX

    SHOW MSG_NUM2
    CALL READ_NUM
    JC   BAD_NUMBER
    MOV  NUM2, AX

    CMP  BL, '1'
    JE   DO_ADD
    CMP  BL, '2'
    JE   DO_SUB
    CMP  BL, '3'
    JE   DO_MUL
    JMP  DO_DIV

DO_ADD:
    MOV  AX, NUM1
    ADD  AX, NUM2
    JC   OVERFLOW
    SHOW MSG_RESULT
    CALL PRINT_NUM
    SHOW CRLF
    JMP  PAUSE

DO_SUB:
    MOV  AX, NUM1
    SUB  AX, NUM2
    JNC  SUB_POS
    MOV  AX, NUM2               ; result is negative: print sign then size
    SUB  AX, NUM1
    MOV  RESULT, AX
    SHOW MSG_NEG
    MOV  AX, RESULT
    CALL PRINT_NUM
    SHOW CRLF
    JMP  PAUSE
SUB_POS:
    SHOW MSG_RESULT
    MOV  AX, NUM1
    SUB  AX, NUM2
    CALL PRINT_NUM
    SHOW CRLF
    JMP  PAUSE

DO_MUL:
    MOV  AX, NUM1
    MUL  NUM2
    OR   DX, DX
    JNZ  OVERFLOW
    SHOW MSG_RESULT
    CALL PRINT_NUM
    SHOW CRLF
    JMP  PAUSE

DO_DIV:
    CMP  NUM2, 0
    JE   DIV_ZERO
    MOV  AX, NUM1
    XOR  DX, DX
    DIV  NUM2
    MOV  RESULT, AX
    MOV  REMAIN, DX
    SHOW MSG_QUOT
    MOV  AX, RESULT
    CALL PRINT_NUM
    SHOW MSG_REM
    MOV  AX, REMAIN
    CALL PRINT_NUM
    SHOW CRLF
    JMP  PAUSE

OVERFLOW:
    SHOW MSG_OVFLOW
    JMP  PAUSE

DIV_ZERO:
    SHOW MSG_DIVZERO
    JMP  PAUSE

BAD_NUMBER:
    SHOW MSG_BADNUM
    JMP  PAUSE

BAD_OPTION:
    CALL CLRSCR
    SHOW APP_TITLE
    SHOW MSG_BADOPT
    JMP  MENU_SHOW

PAUSE:
    CALL WAIT_ENTER
    JMP  MENU_LOOP

EXIT_APP:
    CALL CLRSCR
    SHOW MSG_BYE
    MOV  AX, 4C00h
    INT  21h
MAIN ENDP

;------------------------------------------------------------------------------
; READ_LINE - DOS buffered input into INBUF, then finish the display line.
;------------------------------------------------------------------------------
READ_LINE PROC
    LEA  DX, INBUF
    MOV  AH, 0Ah
    INT  21h
    SHOW CRLF                   ; DOS echoes CR only
    RET
READ_LINE ENDP

;------------------------------------------------------------------------------
; READ_CHOICE - exactly one character in AL; CF = 1 if empty or too long.
;------------------------------------------------------------------------------
READ_CHOICE PROC
    CALL READ_LINE
    CMP  BYTE PTR [INBUF+1], 1
    JNE  RC_BAD
    MOV  AL, [INBUF+2]
    CLC
    RET
RC_BAD:
    STC
    RET
READ_CHOICE ENDP

;------------------------------------------------------------------------------
; READ_NUM - AX = unsigned decimal value, CF = 0; CF = 1 on any error.
;------------------------------------------------------------------------------
READ_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH BP

    CALL READ_LINE

    MOV  CL, [INBUF+1]
    XOR  CH, CH
    JCXZ RN_BAD
    CMP  CX, 5
    JA   RN_BAD

    LEA  SI, INBUF+2
    XOR  AX, AX
    MOV  BX, 10

RN_LOOP:
    MOV  DX, AX
    MOV  AL, [SI]
    CMP  AL, '0'
    JB   RN_BAD
    CMP  AL, '9'
    JA   RN_BAD
    SUB  AL, '0'
    XOR  AH, AH
    MOV  BP, AX

    MOV  AX, DX
    MUL  BX
    OR   DX, DX
    JNZ  RN_BAD
    ADD  AX, BP
    JC   RN_BAD
    INC  SI
    LOOP RN_LOOP

    CLC
    JMP  RN_DONE
RN_BAD:
    STC
RN_DONE:
    POP  BP
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    RET
READ_NUM ENDP

;------------------------------------------------------------------------------
; PRINT_NUM - print AX in decimal.
;------------------------------------------------------------------------------
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  BX, 10
    XOR  CX, CX
    CMP  AX, 0
    JNE  PN_DIVIDE
    MOV  DL, '0'
    MOV  AH, 02h
    INT  21h
    JMP  PN_DONE

PN_DIVIDE:
    XOR  DX, DX
    DIV  BX
    PUSH DX
    INC  CX
    CMP  AX, 0
    JNE  PN_DIVIDE

PN_PRINT:
    POP  DX
    ADD  DL, '0'
    MOV  AH, 02h
    INT  21h
    LOOP PN_PRINT

PN_DONE:
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PRINT_NUM ENDP

;------------------------------------------------------------------------------
; WAIT_ENTER - let the user read the result before the screen is cleared.
;------------------------------------------------------------------------------
WAIT_ENTER PROC
    SHOW MSG_ENTER
    CALL READ_LINE
    RET
WAIT_ENTER ENDP

;------------------------------------------------------------------------------
; CLRSCR - clear the text screen and home the cursor.
;------------------------------------------------------------------------------
CLRSCR PROC
    MOV  AX, 0600h
    MOV  BH, 07h
    MOV  CX, 0000h
    MOV  DX, 184Fh
    INT  10h
    MOV  AH, 02h
    XOR  BH, BH
    XOR  DX, DX
    INT  10h
    RET
CLRSCR ENDP

END MAIN
