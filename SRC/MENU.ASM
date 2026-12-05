;==============================================================================
;  MENU.ASM  -  Menu-Driven 8086 Assembly Application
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
;  Build    : ML /c MENU.ASM      then   LINK MENU.OBJ;
;  Run      : MENU.EXE
;
;  PURPOSE
;  -------
;  This program shows the four control-flow ideas required by the project:
;     * decisions        -> CMP + JE / JNE / JA / JB / JAE / JBE / JC / JNC
;     * repetition       -> LOOP and conditional backward jumps
;     * a menu           -> a loop that reads, validates and dispatches a choice
;     * validation       -> every keyboard input is checked before it is used
;
;  MENU OPTIONS
;  ------------
;    1. Simple calculator   (+ - * /)
;    2. Factorial of N       (LOOP demonstration)
;    3. Sum of 1..N          (counter demonstration)
;    4. Multiplication table (nested loops)
;    5. Prime number checker (algorithmic control)
;    6. Exit
;
;  All numbers are unsigned 16-bit values (0..65535) unless a menu option
;  states a smaller legal range.  Every limit is checked, so the program
;  never divides by zero and never prints a value that overflowed 16 bits.
;==============================================================================

.MODEL SMALL
.STACK 100h

;------------------------------------------------------------------------------
; SHOW - print a '$'-terminated string.
; Clobbers AX and DX.  Used only for fixed text, never for numbers.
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

;------------------------------ screen text -----------------------------------
TITLE1      DB '==============================================',13,10
            DB '     8086 MENU-DRIVEN APPLICATION SUITE',13,10
            DB '==============================================',13,10,'$'

MENUTXT     DB 13,10
            DB '  1. Simple Calculator    (+ - * /)',13,10
            DB '  2. Factorial of N       (LOOP demo)',13,10
            DB '  3. Sum of 1..N          (counter demo)',13,10
            DB '  4. Multiplication Table (nested loops)',13,10
            DB '  5. Prime Number Checker (algorithm)',13,10
            DB '  6. Exit',13,10
            DB '----------------------------------------------',13,10
            DB '  Select option (1-6): $'

MSG_INVALID DB 13,10,'  Invalid choice! Enter a number from 1 to 6.',13,10,'$'

CRLF        DB 13,10,'$'
MSG_X       DB ' x $'
MSG_EQ      DB ' = $'
MSG_RESULT  DB '  Result = $'

;------------------------------ calculator ------------------------------------
CALC_TITLE  DB '==============================================',13,10
            DB '             SIMPLE CALCULATOR',13,10
            DB '==============================================',13,10,'$'

CALC_MENUTXT DB 13,10
            DB '  1. Addition        (+)',13,10
            DB '  2. Subtraction     (-)',13,10
            DB '  3. Multiplication  (*)',13,10
            DB '  4. Division        (/)',13,10
            DB '  5. Back to main menu',13,10
            DB '----------------------------------------------',13,10
            DB '  Select operation (1-5): $'

MSG_NUM1    DB 13,10,'  Enter first number  (0-65535): $'
MSG_NUM2    DB 13,10,'  Enter second number (0-65535): $'
MSG_QUOT    DB 13,10,'  Quotient  = $'
MSG_REM     DB 13,10,'  Remainder = $'
MSG_BADNUM  DB 13,10,'  Invalid number! Use digits only (0-65535).',13,10,'$'
MSG_DIVZERO DB 13,10,'  Error: division by zero is not allowed.',13,10,'$'
MSG_OVFLOW  DB 13,10,'  Error: the result does not fit in 16 bits.',13,10,'$'
MSG_NEG     DB '  Result = -$'
MSG_BADOPT  DB 13,10,'  Invalid option! Enter a number from 1 to 5.',13,10,'$'

;------------------------------ factorial -------------------------------------
FACT_TITLE  DB '==============================================',13,10
            DB '             FACTORIAL OF N',13,10
            DB '==============================================',13,10,'$'
FACT_PROMPT DB 13,10,'  Enter N (0-8): $'
FACT_RANGE  DB 13,10,'  Out of range! N must be from 0 to 8.',13,10,'$'
FACT_LABEL  DB 13,10,'  N! = $'

;------------------------------ sum 1..N --------------------------------------
SUM_TITLE   DB '==============================================',13,10
            DB '             SUM OF 1..N',13,10
            DB '==============================================',13,10,'$'
SUM_PROMPT  DB 13,10,'  Enter N (1-255): $'
SUM_RANGE   DB 13,10,'  Out of range! N must be from 1 to 255.',13,10,'$'
SUM_LABEL   DB 13,10,'  Sum = $'

;------------------------------ multiplication table ---------------------------
TAB_TITLE   DB '==============================================',13,10
            DB '          MULTIPLICATION TABLE',13,10
            DB '==============================================',13,10,'$'
TAB_PROMPT  DB 13,10,'  Enter N (1-20): $'
TAB_RANGE   DB 13,10,'  Out of range! N must be from 1 to 20.',13,10,'$'
TAB_HEAD1   DB 13,10,'  Table for $'
TAB_HEAD2   DB ':',13,10,13,10,'$'
TAB_INDENT  DB '  $'

;------------------------------ prime checker ---------------------------------
PRM_TITLE   DB '==============================================',13,10
            DB '          PRIME NUMBER CHECKER',13,10
            DB '==============================================',13,10,'$'
PRM_PROMPT  DB 13,10,'  Enter N (2-65535): $'
PRM_RANGE   DB 13,10,'  N must be 2 or greater.',13,10,'$'
PRM_YES1    DB 13,10,'  $'
PRM_YES2    DB ' is a PRIME number.',13,10,'$'
PRM_NO1     DB 13,10,'  $'
PRM_NO2     DB ' is NOT a prime number.',13,10,'$'
PRM_FACTOR  DB 13,10,'  (divisible by $'
PRM_CLOSE   DB ')',13,10,'$'

;------------------------------ misc ------------------------------------------
MSG_BYE     DB 13,10,13,10,'  Thank you for using the 8086 suite. Goodbye!',13,10,'$'
MSG_ENTER   DB 13,10,13,10,'  Press Enter to continue...$'

;------------------------------ variables -------------------------------------
INBUF       DB 8, 0, 8 DUP(0)   ; DOS buffered-input record (max 7 chars)
NUM1        DW 0                ; first operand / general input
NUM2        DW 0                ; second operand
RESULT      DW 0                ; calculated value
REMAIN      DW 0                ; division remainder
PROD        DW 0                ; table product
DIVISOR     DW 0                ; factor that proved a number composite

.CODE

;==============================================================================
; MAIN - display the menu, validate the choice and dispatch to a feature.
;==============================================================================
MAIN PROC
    MOV  AX, @DATA
    MOV  DS, AX

MENU_LOOP:
    CALL CLRSCR
    SHOW TITLE1

MENU_SHOW:
    SHOW MENUTXT
    CALL READ_CHOICE            ; AL = character, CF = 1 if not one character
    JC   MENU_BAD               ; empty line or "12" -> invalid
    MOV  BL, AL                 ; keep the choice: DOS 09h may overwrite AL

    CMP  BL, '1'
    JE   DO_CALC
    CMP  BL, '2'
    JE   DO_FACT
    CMP  BL, '3'
    JE   DO_SUM
    CMP  BL, '4'
    JE   DO_TABLE
    CMP  BL, '5'
    JE   DO_PRIME
    CMP  BL, '6'
    JE   DO_EXIT

MENU_BAD:                       ; anything else (e.g. '9', 'A', blank)
    CALL CLRSCR
    SHOW TITLE1
    SHOW MSG_INVALID
    JMP  MENU_SHOW

DO_CALC:
    CALL CALCULATOR
    JMP  MENU_LOOP

DO_FACT:
    CALL FACTORIAL
    JMP  MENU_LOOP

DO_SUM:
    CALL SUMN
    JMP  MENU_LOOP

DO_TABLE:
    CALL TABLE
    JMP  MENU_LOOP

DO_PRIME:
    CALL PRIMECHK
    JMP  MENU_LOOP

DO_EXIT:
    CALL CLRSCR
    SHOW MSG_BYE
    MOV  AX, 4C00h              ; DOS: terminate, exit code 0
    INT  21h
MAIN ENDP

;==============================================================================
; CALCULATOR - sub-menu, two validated operands, one of four operations.
; Loops until the user chooses 5 (back to the main menu).
;==============================================================================
CALCULATOR PROC
CALC_LOOP:
    CALL CLRSCR
    SHOW CALC_TITLE

CALC_SHOW:
    SHOW CALC_MENUTXT
    CALL READ_CHOICE
    JC   CALC_BAD
    MOV  BL, AL                 ; BL = chosen operation (keep it safe)

    CMP  BL, '5'
    JE   CALC_BACK
    CMP  BL, '1'
    JB   CALC_BAD
    CMP  BL, '4'
    JA   CALC_BAD

    SHOW MSG_NUM1
    CALL READ_NUM               ; AX = value, CF = 1 if invalid
    JC   CALC_BADNUM
    MOV  NUM1, AX

    SHOW MSG_NUM2
    CALL READ_NUM
    JC   CALC_BADNUM
    MOV  NUM2, AX

    CMP  BL, '1'
    JE   CALC_ADD
    CMP  BL, '2'
    JE   CALC_SUB
    CMP  BL, '3'
    JE   CALC_MUL
    JMP  CALC_DIV

;------------------------------ addition --------------------------------------
CALC_ADD:
    MOV  AX, NUM1
    ADD  AX, NUM2
    JC   CALC_OVERFLOW          ; carry out of bit 15 -> > 65535
    SHOW MSG_RESULT
    CALL PRINT_NUM
    SHOW CRLF
    JMP  CALC_PAUSE

;------------------------------ subtraction -----------------------------------
; CF after SUB tells us whether the true result is negative.  This is an
; unsigned (borrow) test, which is exactly what we want for magnitudes.
CALC_SUB:
    MOV  AX, NUM1
    SUB  AX, NUM2
    JNC  CALC_SUB_POS           ; no borrow -> num1 >= num2
    MOV  AX, NUM2               ; negative: print '-' then |num1-num2|
    SUB  AX, NUM1
    MOV  RESULT, AX
    SHOW MSG_NEG
    MOV  AX, RESULT
    CALL PRINT_NUM
    SHOW CRLF
    JMP  CALC_PAUSE
CALC_SUB_POS:
    SHOW MSG_RESULT
    MOV  AX, NUM1
    SUB  AX, NUM2
    CALL PRINT_NUM
    SHOW CRLF
    JMP  CALC_PAUSE

;------------------------------ multiplication --------------------------------
CALC_MUL:
    MOV  AX, NUM1
    MUL  NUM2                   ; DX:AX = NUM1 * NUM2
    OR   DX, DX                 ; high word must be zero
    JNZ  CALC_OVERFLOW
    SHOW MSG_RESULT
    CALL PRINT_NUM              ; AX already holds the product
    SHOW CRLF
    JMP  CALC_PAUSE

;------------------------------ division --------------------------------------
CALC_DIV:
    CMP  NUM2, 0
    JE   CALC_DIVZERO
    MOV  AX, NUM1
    XOR  DX, DX                 ; clear high word before DIV
    DIV  NUM2                   ; AX = quotient, DX = remainder
    MOV  RESULT, AX
    MOV  REMAIN, DX
    SHOW MSG_QUOT
    MOV  AX, RESULT
    CALL PRINT_NUM
    SHOW MSG_REM
    MOV  AX, REMAIN
    CALL PRINT_NUM
    SHOW CRLF
    JMP  CALC_PAUSE

;------------------------------ error / exit paths ----------------------------
CALC_OVERFLOW:
    SHOW MSG_OVFLOW
    JMP  CALC_PAUSE

CALC_DIVZERO:
    SHOW MSG_DIVZERO
    JMP  CALC_PAUSE

CALC_BADNUM:
    SHOW MSG_BADNUM
    JMP  CALC_PAUSE

CALC_BAD:
    CALL CLRSCR
    SHOW CALC_TITLE
    SHOW MSG_BADOPT
    JMP  CALC_SHOW              ; show the operation menu again

CALC_PAUSE:
    CALL WAIT_ENTER
    JMP  CALC_LOOP

CALC_BACK:
    RET
CALCULATOR ENDP

;==============================================================================
; FACTORIAL - N! for 0..8 using LOOP.  (8! = 40320, the largest that fits.)
;==============================================================================
FACTORIAL PROC
    CALL CLRSCR
    SHOW FACT_TITLE
    SHOW FACT_PROMPT
    CALL READ_NUM
    JC   FACT_BADNUM
    CMP  AX, 8
    JA   FACT_BADRANGE          ; unsigned compare: > 8
    MOV  CX, AX                 ; CX = N (loop counter)
    MOV  AX, 1                  ; accumulator
    JCXZ FACT_DONE              ; 0! = 1, skip the loop
FACT_LOOP:
    MUL  CX                     ; AX = AX * CX
    LOOP FACT_LOOP              ; CX = CX - 1, repeat while CX <> 0
FACT_DONE:
    MOV  NUM1, AX               ; PRINT_NUM preserves AX, but keep a copy
    SHOW FACT_LABEL
    MOV  AX, NUM1
    CALL PRINT_NUM
    SHOW CRLF
    CALL WAIT_ENTER
    RET

FACT_BADNUM:
    SHOW MSG_BADNUM
    CALL WAIT_ENTER
    RET
FACT_BADRANGE:
    SHOW FACT_RANGE
    CALL WAIT_ENTER
    RET
FACTORIAL ENDP

;==============================================================================
; SUMN - sum 1+2+...+N with LOOP.  N is limited to 255 so the sum (32640)
; still fits in 16 bits.
;==============================================================================
SUMN PROC
    CALL CLRSCR
    SHOW SUM_TITLE
    SHOW SUM_PROMPT
    CALL READ_NUM
    JC   SUM_BADNUM
    CMP  AX, 1
    JB   SUM_BADRANGE           ; 0 is not allowed
    CMP  AX, 255
    JA   SUM_BADRANGE
    MOV  CX, AX                 ; counter = N
    XOR  AX, AX                 ; running total
SUM_LOOP:
    ADD  AX, CX                 ; total = total + counter
    LOOP SUM_LOOP               ; repeat for N, N-1, ..., 1
    MOV  NUM1, AX
    SHOW SUM_LABEL
    MOV  AX, NUM1
    CALL PRINT_NUM
    SHOW CRLF
    CALL WAIT_ENTER
    RET

SUM_BADNUM:
    SHOW MSG_BADNUM
    CALL WAIT_ENTER
    RET
SUM_BADRANGE:
    SHOW SUM_RANGE
    CALL WAIT_ENTER
    RET
SUMN ENDP

;==============================================================================
; TABLE - N x 1 ... N x 10 using two counters (nested repetition).
; CX is the LOOP counter and BX is the row number.
;==============================================================================
TABLE PROC
    CALL CLRSCR
    SHOW TAB_TITLE
    SHOW TAB_PROMPT
    CALL READ_NUM
    JC   TAB_BADNUM
    CMP  AX, 1
    JB   TAB_BADRANGE
    CMP  AX, 20
    JA   TAB_BADRANGE
    MOV  NUM1, AX

    SHOW TAB_HEAD1
    MOV  AX, NUM1
    CALL PRINT_NUM              ; prints N
    SHOW TAB_HEAD2

    MOV  CX, 10                 ; ten rows
    MOV  BX, 1                  ; row number i
TAB_LOOP:
    SHOW TAB_INDENT
    MOV  AX, NUM1
    MUL  BX                     ; AX = N * i   (DX is always 0 here)
    MOV  PROD, AX

    MOV  AX, NUM1
    CALL PRINT_NUM
    SHOW MSG_X
    MOV  AX, BX
    CALL PRINT_NUM
    SHOW MSG_EQ
    MOV  AX, PROD
    CALL PRINT_NUM
    SHOW CRLF

    INC  BX
    LOOP TAB_LOOP               ; CX = CX - 1 until ten rows are printed
    CALL WAIT_ENTER
    RET

TAB_BADNUM:
    SHOW MSG_BADNUM
    CALL WAIT_ENTER
    RET
TAB_BADRANGE:
    SHOW TAB_RANGE
    CALL WAIT_ENTER
    RET
TABLE ENDP

;==============================================================================
; PRIMECHK - trial division.  Even numbers are rejected at once; then only
; odd divisors 3,5,7,... are tried while divisor*divisor <= N.
;==============================================================================
PRIMECHK PROC
    CALL CLRSCR
    SHOW PRM_TITLE
    SHOW PRM_PROMPT
    CALL READ_NUM
    JC   PRM_BADNUM
    CMP  AX, 2
    JB   PRM_BADRANGE
    MOV  NUM1, AX

    CMP  AX, 2
    JE   PRM_YES                ; 2 is prime
    TEST AX, 1
    JZ   PRM_NO                 ; any other even number is composite

    MOV  BX, 3                  ; first odd divisor to test
PRM_CHECK:
    MOV  AX, BX
    MUL  BX                     ; DX:AX = divisor * divisor
    OR   DX, DX
    JNZ  PRM_YES                ; square > 65535 > N, so N is prime
    CMP  AX, NUM1
    JA   PRM_YES                ; divisor*divisor > N -> no factor found
    MOV  AX, NUM1
    XOR  DX, DX
    DIV  BX                     ; AX = N / divisor, DX = remainder
    OR   DX, DX
    JZ   PRM_FOUND              ; exact division -> composite
    ADD  BX, 2                  ; next odd divisor
    JMP  PRM_CHECK

PRM_YES:
    SHOW PRM_YES1
    MOV  AX, NUM1
    CALL PRINT_NUM
    SHOW PRM_YES2
    CALL WAIT_ENTER
    RET

PRM_NO:
    SHOW PRM_NO1
    MOV  AX, NUM1
    CALL PRINT_NUM
    SHOW PRM_NO2
    CALL WAIT_ENTER
    RET

PRM_FOUND:
    MOV  DIVISOR, BX            ; show the factor that proved it composite
    SHOW PRM_NO1
    MOV  AX, NUM1
    CALL PRINT_NUM
    SHOW PRM_NO2
    SHOW PRM_FACTOR
    MOV  AX, DIVISOR
    CALL PRINT_NUM
    SHOW PRM_CLOSE
    CALL WAIT_ENTER
    RET

PRM_BADNUM:
    SHOW MSG_BADNUM
    CALL WAIT_ENTER
    RET
PRM_BADRANGE:
    SHOW PRM_RANGE
    CALL WAIT_ENTER
    RET
PRIMECHK ENDP

;==============================================================================
; READ_LINE - read one line with DOS function 0Ah into INBUF.
; INBUF+1 receives the length, INBUF+2.. the characters (no CR).
;==============================================================================
READ_LINE PROC
    LEA  DX, INBUF
    MOV  AH, 0Ah
    INT  21h
    SHOW CRLF                   ; DOS echoes CR only; finish the line
    RET
READ_LINE ENDP

;==============================================================================
; READ_CHOICE - read exactly one visible character.
; Returns AL = character and CF = 0, or CF = 1 for an empty / too-long line.
;==============================================================================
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

;==============================================================================
; READ_NUM - read an unsigned decimal number.
; Returns AX = value with CF = 0, or CF = 1 if the text is empty, contains a
; non-digit, has more than 5 digits, or is greater than 65535.
;==============================================================================
READ_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH BP

    CALL READ_LINE

    MOV  CL, [INBUF+1]          ; CL = number of characters typed
    XOR  CH, CH
    JCXZ RN_BAD                 ; empty line
    CMP  CX, 5
    JA   RN_BAD                 ; 6+ digits cannot fit in 16 bits

    LEA  SI, INBUF+2
    XOR  AX, AX                 ; AX = accumulator
    MOV  BX, 10

RN_LOOP:
    MOV  DX, AX                 ; keep the accumulator
    MOV  AL, [SI]               ; next character
    CMP  AL, '0'
    JB   RN_BAD                 ; below '0'
    CMP  AL, '9'
    JA   RN_BAD                 ; above '9'
    SUB  AL, '0'
    XOR  AH, AH
    MOV  BP, AX                 ; BP = digit value

    MOV  AX, DX
    MUL  BX                     ; DX:AX = accumulator * 10
    OR   DX, DX
    JNZ  RN_BAD                 ; overflow past 65535
    ADD  AX, BP
    JC   RN_BAD                 ; overflow when adding the digit
    INC  SI
    LOOP RN_LOOP                ; repeat for every character

    CLC                         ; success flag
    JMP  RN_DONE
RN_BAD:
    STC                         ; failure flag
RN_DONE:
    POP  BP
    POP  SI
    POP  DX
    POP  CX
    POP  BX
    RET
READ_NUM ENDP

;==============================================================================
; PRINT_NUM - print AX as an unsigned decimal number.
; Digits are produced by repeated DIV 10, pushed, then popped in reverse.
;==============================================================================
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  BX, 10
    XOR  CX, CX                 ; digit count
    CMP  AX, 0
    JNE  PN_DIVIDE
    MOV  DL, '0'                ; special case: zero
    MOV  AH, 02h
    INT  21h
    JMP  PN_DONE

PN_DIVIDE:
    XOR  DX, DX
    DIV  BX                     ; AX = quotient, DX = remainder
    PUSH DX                     ; save this digit
    INC  CX
    CMP  AX, 0
    JNE  PN_DIVIDE

PN_PRINT:
    POP  DX
    ADD  DL, '0'                ; remainder -> ASCII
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

;==============================================================================
; WAIT_ENTER - give the user time to read the result.
;==============================================================================
WAIT_ENTER PROC
    SHOW MSG_ENTER
    CALL READ_LINE
    RET
WAIT_ENTER ENDP

;==============================================================================
; CLRSCR - clear the 80x25 text screen and put the cursor at the top left.
;==============================================================================
CLRSCR PROC
    MOV  AX, 0600h              ; scroll whole window, blank it
    MOV  BH, 07h                ; normal attribute
    MOV  CX, 0000h              ; upper left
    MOV  DX, 184Fh              ; lower right (row 24, column 79)
    INT  10h
    MOV  AH, 02h                ; set cursor position
    XOR  BH, BH
    XOR  DX, DX
    INT  10h
    RET
CLRSCR ENDP

END MAIN
