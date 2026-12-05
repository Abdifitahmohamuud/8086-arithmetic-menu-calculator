# Development of a Menu-Driven 8086 Assembly Application Using Conditional Branching, Looping and Algorithmic Control

**Course project report — Group 5**

| Member | Registration number |
|---|---|
| Salmo Mohamed Said | R/1921/17 |
| Shadia Abdikarim Ahmed | R/1925/17 |
| Istahil Abdirashid Sharif | R/1316/17 |
| Ahmed Dahir Hassan | R/1884/17 |
| Abdullahi Mahamud Ahmed | R/1880/17 |

**Assembler:** Microsoft MASM 6.11 (`ML.EXE`) with the Microsoft Segmented Executable Linker 5.31.009 (`LINK.EXE`)
**Environment:** DOSBox 0.74-3, 8086 real mode, DOS interrupt `INT 21h` and BIOS `INT 10h`
**Deliverables:** `SRC\MENU.ASM`, `SRC\CALC.ASM`, `BIN\MENU.EXE`, `BIN\CALC.EXE`, automated tests and captured outputs

---

## Abstract

This project develops a menu-driven application for the 8086 microprocessor
that performs five useful operations and exits cleanly. It demonstrates the
control-flow mechanisms required by the brief: decisions made with `CMP` and
conditional jumps, repetition with `LOOP` and conditional backward jumps, and
algorithmic control in the form of factorial, series summation, a multiplication
table and a prime-number test. Every keyboard input is validated before use, so
invalid menu choices, non-numeric text, out-of-range values, division by zero
and 16-bit overflow are all handled with a clear message instead of a crash or a
wrong answer. The program is written in 8086 assembly language, assembled with
Microsoft MASM 6.11 and executed in DOSBox 0.74-3, which is a software
simulation of the processor rather than a physical hardware implementation. A
separate stand-alone calculator is included as an additional deliverable. All 39
scripted test cases pass, including boundary values, and the report records ten
screenshots taken from the running programs. The main result is a complete,
commented and reproducible 8086 application that shows correct use of flags,
conditional branching, loops, procedures and DOS/BIOS interrupts.

---

## Table of contents

1. Chapter One: Introduction
2. Chapter Two: Technical Background
3. Chapter Three: Analysis and Design
4. Chapter Four: Implementation and Testing
5. Chapter Five: Conclusion and Recommendations
6. References
7. Appendix A: Building and running
8. Appendix B: File map
9. Appendix C: Full test-case table
10. Appendix D: Presentation plan
11. Appendix E: Answers to viva questions

---

## Chapter One: Introduction

### 1.1 Background

The 8086 is a 16-bit microprocessor with a 20-bit address bus and a small,
explicit register set. Unlike a high-level language, assembly language does not
hide the machine: the programmer chooses every register, every comparison and
every jump. That makes assembly an excellent vehicle for studying control flow,
but it also means that a single unchecked input or one stale register can produce
a wrong answer or a crash.

Menu-driven programs are the standard way of packaging several operations behind
one interface. The menu itself is a loop; each choice is a comparison; each
operation is a procedure. The same program therefore exercises decisions,
repetition, subroutines and input validation in one coherent piece of work. This
project builds such a program for the 8086 and tests it systematically in a
DOS environment.

### 1.2 Problem statement

A useful assembly application must make decisions, repeat operations and respond
to user choices. The task is to develop a menu-driven application using 8086
control-flow instructions: `CMP`, conditional and unconditional jumps, and
loops. The application must present a menu, validate the user's selection,
perform the selected operation, allow repeated use, and exit on request.

A program that reads a number and divides by it without checking for zero, or
that multiplies two large values and prints the low 16 bits as if they were the
true product, is not acceptable. Validation and correct use of flags are
therefore central to this project, not optional extras.

### 1.3 General objective

To design, implement and test a menu-driven 8086 assembly application that uses
conditional branching, looping and algorithmic control correctly, and to
document the design, the code and the test evidence.

### 1.4 Specific objectives

1. Use `CMP` with conditional jumps (`JE`, `JNE`, `JA`, `JB`, `JAE`, `JBE`,
   `JC`, `JNC`) to implement decisions.
2. Use `LOOP` and counters to repeat operations.
3. Design a menu and validate every user selection.
4. Test program flow for valid and invalid inputs, including boundary values.
5. Demonstrate a looped calculation and the handling of invalid input.
6. Produce complete, commented 8086 source code, a flowchart, test cases and
   sample outputs.
7. Identify the assembler and its version, and state clearly that the work is a
   simulated demonstration rather than a physical hardware build.

### 1.5 Scope

The project covers a text-mode DOS application written for the 8086 in real
mode. It includes:

- a main menu with five operations and an exit choice;
- a calculator with addition, subtraction, multiplication and division on
  unsigned 16-bit operands;
- factorial (0-8), series sum (1-255), multiplication table (1-20) and a prime
  test (2-65535);
- input validation, overflow detection and divide-by-zero detection;
- a stand-alone calculator program built from the same routines;
- a scripted test suite and captured output files;
- this report with diagrams, flowcharts, register and memory examples.

It does **not** include a physical 8086 board, external hardware, a graphical
interface, file storage, floating-point arithmetic, signed input, or 32-bit
results. Those are listed as future work in Chapter Five.

### 1.6 Significance

The work shows how the concepts of the course fit together in a complete
program: the flag register drives every branch, `LOOP` implements repetition,
procedures implement modularity, and DOS/BIOS interrupts provide input and
output. The validation rules demonstrate defensive programming at the machine
level, and the test suite shows that correctness claims can be supported by
captured evidence rather than assertion. The same structure is the basis of
embedded firmware menus, monitor programs and small instrumentation tools.

### 1.7 Team organisation and contribution

The group met to agree the requirements and the interface before any code was
written. Work was divided by module so that each member owned a procedure and its
tests; every member reviewed at least one other member's code, and all members
took part in the final test run and the presentation rehearsal.

| Member | Main responsibility | Evidence in this submission |
|---|---|---|
| Salmo Mohamed Said (R/1921/17) | Group leader; main menu and dispatcher; integration; report editing | `MAIN` and `MENU_LOOP` in `MENU.ASM`; `BUILD.BAT`; Chapters 1 and 5 |
| Shadia Abdikarim Ahmed (R/1925/17) | Calculator module; input validation routines; algorithm design | `CALCULATOR`, `READ_NUM` and `READ_CHOICE`; `CALC.ASM`; tests T2 and T7 |
| Istahil Abdirashid Sharif (R/1316/17) | Factorial, sum and multiplication table; flowcharts | `FACTORIAL`, `SUMN`, `TABLE`; `DOCS\FLOWCHART.md`; Chapter Three diagrams |
| Ahmed Dahir Hassan (R/1884/17) | Prime checker; decimal output; technical background and viva research | `PRIMECHK`, `PRINT_NUM`; Chapter Two; Appendix E |
| Abdullahi Mahamud Ahmed (R/1880/17) | Test harness, DOSBox runs, screenshots and document build | `TESTS\*`, `DOCS\TEST-CASES.md`, `DOCS\screenshots\`; Appendix C |

### 1.8 Report organisation

Chapter One introduces the problem and the objectives. Chapter Two explains the
8086 concepts that the program depends on: registers, flags, segmentation,
addressing modes, instructions and interrupts. Chapter Three presents the
requirements, the architecture, the algorithms, the flowcharts, and the memory,
register and interface design. Chapter Four describes the tools, the
implementation, execution traces, the test results and the screenshots. Chapter
Five concludes, states the limitations honestly and lists realistic
improvements. The references and five appendices follow.

---

## Chapter Two: Technical Background

### 2.1 The 8086 processor

The Intel 8086 is a 16-bit microprocessor introduced in 1978. Its internal
registers are 16 bits wide, its data bus is 16 bits and its address bus is 20
bits, so it can address 1 MB (1 048 576 bytes) of memory. It has two internal
units: the **Bus Interface Unit** fetches instructions and forms addresses, while
the **Execution Unit** decodes and executes them. The two units overlap, so the
next instruction can be fetched while the current one is executing.

The 8086 has no memory protection and no virtual memory. It operates in what is
now called real mode: an address is always formed from a segment register and a
16-bit offset. The 8088 is the same processor with an 8-bit external data bus; it
was used in the original IBM PC. The program in this project uses only
instructions common to both chips, so it runs on either.

### 2.2 Register set

The programmer sees fourteen 16-bit registers. Four are general-purpose and can
be split into two 8-bit halves:

- `AX` (`AH`:`AL`) — accumulator, used by `MUL`, `DIV` and DOS calls;
- `BX` (`BH`:`BL`) — base register, used here for the table row and a divisor;
- `CX` (`CH`:`CL`) — counter, used by `LOOP` and for digit counts;
- `DX` (`DH`:`DL`) — data, used for the high word of `MUL` and the remainder of
  `DIV`.

Four more are pointer and index registers: `SP` (stack pointer), `BP` (base
pointer), `SI` (source index) and `DI` (destination index). The program uses `SP`
implicitly through `CALL`, `PUSH` and `POP`, and uses `SI` to walk through the
input buffer.

Four segment registers select 64 KB windows: `CS` (code), `DS` (data), `SS`
(stack) and `ES` (extra). `IP` holds the offset of the next instruction, and
`FLAGS` holds the condition bits. Chapter Three gives the exact values used by
this program.

![Figure 2.1 - 8086 programmer's model: general, pointer, segment and flag registers](DOCS/registers.png)

### 2.3 Flags and conditional jumps

The 8086 sets flag bits after arithmetic and logic instructions. The bits used in
this project are:

- `CF` (carry flag, bit 0) — set when an unsigned addition carries out of the
  top bit, or when a subtraction borrows;
- `ZF` (zero flag, bit 6) — set when the result is zero;
- `SF` (sign flag, bit 7) — copy of the top bit of the result;
- `OF` (overflow flag, bit 11) — set when a signed result does not fit.

![Figure 2.2 - FLAGS register: CF and ZF are tested directly; SF and OF are maintained but not used](DOCS/flags.png)

Conditional jumps read these bits. The unsigned family (`JA`, `JAE`, `JB`,
`JBE`, `JC`, `JNC`, `JE`, `JNE`) tests `CF` and `ZF`; the signed family (`JG`,
`JGE`, `JL`, `JLE`) tests `SF`, `OF` and `ZF`. Because every quantity in this
program is a magnitude (a count, an address or a value from 0 to 65535), the
unsigned family is the correct one. The distinction matters: the byte `FFh` is
255 unsigned but −1 signed, so `JA` and `JG` disagree about it. This is discussed
again in Appendix E.1.

### 2.4 Memory segmentation and addressing

A segment register holds a 20-bit address divided by 16. To form a physical
address the CPU shifts the segment value left by four bits and adds the offset:

```text
physical address = segment x 10h + offset
```

For example, if `DS = 1000h` and a variable has offset `0848h`, the physical
address is `1000h x 10h + 0848h = 10848h`. Segments overlap: consecutive
paragraphs are only 16 bytes apart, so the same physical byte can be reached by
many segment:offset pairs.

In a MASM `.MODEL SMALL` program the code, data and stack live in separate
segments of up to 64 KB each. The linker builds an `.EXE` file with a relocation
header; DOS loads it and sets `CS` and `SS`, but **not** `DS`, so the program must
execute `MOV AX, @DATA` / `MOV DS, AX` before it touches any variable. This is
done once at the start of `MAIN`.

### 2.5 Addressing modes used

| Mode | Example from the source | Use |
|---|---|---|
| Immediate | `MOV CX, 10` | load a constant |
| Register | `MOV AX, NUM1` | copy a variable through a register |
| Direct | `MOV NUM1, AX` | store to a labelled word |
| Register indirect | `MOV AL, [SI]` | read the next input character |
| Direct with displacement | `CMP BYTE PTR [INBUF+1], 1` | read the length byte of the DOS buffer |
| Based (implied by `LOOP`) | `LOOP FACT_LOOP` | decrement `CX` and branch |

The program deliberately avoids string instructions and indexed arrays, so it
does not depend on `DF` or on `ES`. This keeps the 8086 behaviour easy to trace.

### 2.6 Instruction groups used

| Group | Instructions | Where |
|---|---|---|
| Data transfer | `MOV`, `LEA`, `XCHG` (not used), `PUSH`, `POP` | everywhere; `PUSH`/`POP` protect registers |
| Arithmetic | `ADD`, `SUB`, `MUL`, `DIV`, `INC`, `DEC`, `CMP`, `NEG` (not used) | calculator, loops, validation |
| Logic | `AND`, `OR`, `XOR` | `XOR DX,DX` before `DIV`; `OR DX,DX` after `MUL` |
| Shift/rotate | none | not needed |
| Control transfer | `JMP`, `JE`, `JNE`, `JA`, `JB`, `JAE`, `JBE`, `JC`, `JNC`, `JCXZ`, `LOOP`, `CALL`, `RET` | menu, loops, procedures |
| Flag control | `CLC`, `STC` | `READ_CHOICE` returns success/failure in `CF` |
| Interrupt | `INT 21h`, `INT 10h` | keyboard, screen, program exit |

`CMP a,b` subtracts `b` from `a`, sets the flags exactly as `SUB` would, and
discards the difference. `SUB` is used only where the difference itself is
needed. `MUL r16` produces a 32-bit result in `DX:AX`; `DIV r16` divides `DX:AX`
by the operand and leaves the quotient in `AX` and the remainder in `DX`.

### 2.7 DOS and BIOS interrupts

An interrupt transfers control to a handler whose address is stored in the
interrupt vector table at physical address `0000:0000`. The table has 256
four-byte entries (offset and segment). The program uses two interrupt numbers:

| Interrupt | Function | Purpose in this program |
|---|---|---|
| `INT 21h` | `AH = 09h` | print a `'$'`-terminated string at `DS:DX` |
| `INT 21h` | `AH = 0Ah` | read a line into a DOS buffered-input record |
| `INT 21h` | `AH = 02h` | print one character (used by `PRINT_NUM`) |
| `INT 21h` | `AH = 4Ch` | terminate with a return code |
| `INT 10h` | `AH = 06h` | scroll/clear the text window |
| `INT 10h` | `AH = 02h` | set the cursor position |

DOS function `09h` returns `AL = 24h` (the `'$'` character) on MS-DOS. That side
effect caused a real defect in this project and is the reason the `SHOW` macro
saves and restores `AX` (see Chapter Four). Function `0Ah` fills a buffer whose
first byte is the maximum length, whose second byte receives the actual length,
and whose remaining bytes receive the characters; the terminating carriage
return is not counted in the length.

### 2.8 Simulated demonstration versus physical hardware

This project is a **simulated demonstration**. The executable runs under DOSBox
0.74-3, which emulates an 8086-class CPU, memory, video text mode and DOS
interrupts in software on a modern PC. No physical 8086/8088 chip, switches,
LEDs, breadboard, 8255 port or serial terminal is used. The screenshots in
Chapter Four are captures of the emulated screen, and the register and memory
values in this report were read from the assembler listing and from traces of the
program's logic, not from a logic analyser.

A physical implementation would add hardware that this project does not attempt:
a minimum-mode 8086 board with an address latch and transceivers, ROM containing
a monitor, RAM, an input device and an output device. The same assembly logic
could be reused, but the build, the memory map and the I/O routines would change.
The report states this distinction explicitly so that the demonstration is not
mistaken for a hardware build.

---

## Chapter Three: Analysis and Design

### 3.1 Functional requirements

| ID | Requirement |
|---|---|
| FR-01 | Display a numbered main menu with five operations and an Exit choice. |
| FR-02 | Read the menu choice and accept only a single digit in the range 1-6. |
| FR-03 | Option 1: calculator with `+`, `-`, `*`, `/` on two unsigned 16-bit numbers; show quotient and remainder for division. |
| FR-04 | Option 2: compute N! for N = 0-8 using a `LOOP` counter. |
| FR-05 | Option 3: compute 1+2+...+N for N = 1-255 using a `LOOP` counter. |
| FR-06 | Option 4: print the multiplication table N x 1 ... N x 10 for N = 1-20 using nested loops. |
| FR-07 | Option 5: decide whether N (2-65535) is prime using trial division, and name a divisor when it is not. |
| FR-08 | Option 6: display a farewell message and terminate through DOS function `4Ch`. |
| FR-09 | After each operation, wait for Enter and return to the menu. |
| FR-10 | Reject invalid numbers: empty input, letters/symbols, more than five digits, values above 65535. |
| FR-11 | Reject division by zero and multiplication/addition results that exceed 16 bits. |
| FR-12 | Display negative subtraction results with a minus sign. |
| FR-13 | Provide a stand-alone calculator program (`CALC.EXE`) with the same arithmetic and validation. |

### 3.2 Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-01 | Runs on DOSBox 0.74-3 with MASM 6.11, using only 8086 instructions (no 386+ instructions). |
| NFR-02 | Source is fully commented and divided into named procedures. |
| NFR-03 | No crash, hang or silent wrap-around for any documented test input. |
| NFR-04 | Output fits an 80-column text screen. |
| NFR-05 | Build and run are reproducible through batch files (`BUILD.BAT`, `RUN.BAT`). |
| NFR-06 | Test evidence is preserved as input scripts and captured output files. |

### 3.3 Assumptions and constraints

1. The user has a DOS-compatible environment; the supplied DOSBox configuration
   and batch files are the intended way to run the programs.
2. Input arrives from the keyboard, one line at a time, and is echoed by DOS.
3. All numbers are unsigned magnitudes in the range 0-65535.
4. The screen is 80 columns by 25 rows in text mode; no graphics mode is used.
5. One user runs one copy of the program at a time.
6. The interface language is English.
7. Only the resources of a single `.EXE` under DOS are available: 64 KB per
   segment, no dynamic memory allocation, no file storage.
8. The assembler is Microsoft MASM 6.11 and the linker is version 5.31.009; no
   other toolchain is assumed.

### 3.4 Input validation rules

| Input | Rule | Action on failure |
|---|---|---|
| Menu choice | exactly one character, `'1'..'6'` | "Invalid choice" message, menu again |
| Number | digits only, <= 5 digits, 0-65535 | "Invalid number" message |
| Factorial N | 0-8 | "Out of range" message |
| Sum N | 1-255 | "Out of range" message |
| Table N | 1-20 | "Out of range" message |
| Prime N | 2-65535 | "N must be 2 or greater" |
| Divisor | not zero | "Division by zero" message |
| Result | fits in 16 bits | "Result does not fit in 16 bits" |

### 3.5 System architecture

The program is organised in four layers. The **menu layer** owns the screen and
the dispatch. The **feature layer** contains one procedure per option. The
**service layer** contains the shared routines for input, output, validation and
screen control. The **system layer** is DOS and the BIOS, reached through
interrupts.

![Figure 3.1 - System architecture of MENU.ASM: menu, feature modules, shared services and DOS/BIOS](DOCS/architecture.png)

A menu choice is read once, validated, and converted into a `CALL` to exactly one
feature procedure. When that procedure returns, control goes back to the top of
the menu loop. The feature procedures never call each other, so the only path
between options is through the menu. This makes the flow easy to test and
prevents accidental fall-through.

### 3.6 Program structure

```text
MENU.ASM
├─ MAIN             main menu loop, validation, dispatch, exit
├─ CALCULATOR       operation sub-menu and four arithmetic paths
├─ FACTORIAL        N! with LOOP
├─ SUMN             sum 1..N with LOOP
├─ TABLE            nested loops, 10 rows
├─ PRIMECHK         trial division with odd divisors
├─ READ_LINE        DOS buffered input (INT 21h / AH = 0Ah)
├─ READ_CHOICE      exactly one character, CF = error
├─ READ_NUM         decimal text -> AX, with full validation
├─ PRINT_NUM        AX -> decimal text, digits via stack
├─ WAIT_ENTER       pause so results can be read
└─ CLRSCR           BIOS clear screen + home cursor
```

`CALC.ASM` is a smaller program with the same `READ_LINE`, `READ_CHOICE`,
`READ_NUM`, `PRINT_NUM`, `WAIT_ENTER` and `CLRSCR` helpers and a four-operation
menu. It is intentionally self-contained so it can be demonstrated on its own.

The assembler listing gives the size and role of each procedure:

| Procedure | Bytes | Input | Output / effect |
|---|---|---|---|
| `MAIN` | 143 | keyboard | runs the menu until Exit |
| `CALCULATOR` | 452 | two numbers, operation | result, quotient/remainder, or an error |
| `FACTORIAL` | 117 | N in 0-8 | N! printed |
| `SUMN` | 119 | N in 1-255 | sum printed |
| `TABLE` | 202 | N in 1-20 | ten rows printed |
| `PRIMECHK` | 257 | N in 2-65535 | prime/not-prime message and divisor |
| `READ_LINE` | 21 | keyboard | line in `INBUF`, length in `INBUF+1` |
| `READ_CHOICE` | 17 | keyboard | `AL` = character, `CF` = 0/1 |
| `READ_NUM` | 73 | keyboard | `AX` = value, `CF` = 0/1 |
| `PRINT_NUM` | 48 | `AX` | decimal digits on screen |
| `WAIT_ENTER` | 16 | keyboard | waits for Enter |
| `CLRSCR` | 22 | none | clears the screen, homes the cursor |
| **Total** | **1 487** | | `_TEXT` segment, offsets `0000h`-`05CEh` |

### 3.7 Algorithms

**Main menu**

```text
repeat
    clear screen
    print menu
    read one character
    if not exactly one character: show error, continue
    case character of
        '1': call calculator
        '2': call factorial
        '3': call sum
        '4': call table
        '5': call prime
        '6': print farewell; terminate
        else: show error
until false
```

**Reading and validating a number**

```text
read line into INBUF
if length = 0: fail
if length > 5: fail
value = 0
for each character:
    if character < '0' or character > '9': fail
    digit = character - '0'
    value = value * 10        ; MUL sets DX if the result exceeds 16 bits
    if DX <> 0: fail
    value = value + digit
    if carry: fail
return value with CF = 0
```

The check `DX <> 0` after `MUL` is what stops `99999` from wrapping around, and
the carry check catches the last possible overflow when the digit is added.

**Factorial**

```text
read N
if N > 8: range error
AX = 1
CX = N
if CX = 0: done
repeat:
    AX = AX * CX
    LOOP
print AX
```

**Sum 1..N**

```text
read N
if N < 1 or N > 255: range error
AX = 0
CX = N
repeat:
    AX = AX + CX
    LOOP
print AX
```

**Multiplication table**

```text
read N
if N < 1 or N > 20: range error
CX = 10
BX = 1
repeat:
    PROD = N * BX
    print N, " x ", BX, " = ", PROD
    BX = BX + 1
    LOOP
```

**Prime test**

```text
read N
if N < 2: range error
if N = 2: prime
if N is even: not prime
BX = 3
loop:
    AX = BX * BX
    if BX * BX > N: prime
    AX = N / BX
    if remainder = 0: not prime, remember BX
    BX = BX + 2
```

**Decimal output**

`PRINT_NUM` divides by 10 repeatedly, pushes each remainder, then pops and
prints the digits. `LOOP` uses the digit count in `CX`, so the number of digits
does not need to be known in advance.

### 3.8 Flowcharts

The complete main-program flowchart is shown in Figure 3.3. It is also supplied
as a vector file (`DOCS\flowchart-main.svg`) and as Mermaid source
(`DOCS\FLOWCHART.md`).

![Figure 3.3 - Main program flowchart: menu loop, validation, dispatch and the single exit](DOCS/flowchart-main.png)

Summary of the main flow:

```text
START -> initialise DS -> show menu -> read choice
      -> valid 1..6?  --No--> error message -> show menu
      -> yes -> choice 6? --Yes--> farewell -> END
      -> no  -> choice 1? --Yes--> calculator -> show menu
      -> no  -> choice 2? --Yes--> factorial  -> show menu
      -> no  -> choice 3? --Yes--> sum        -> show menu
      -> no  -> choice 4? --Yes--> table      -> show menu
      -> no  -> choice 5? --Yes--> prime      -> show menu
      -> no  -> invalid message -> show menu
```

The validation path of `READ_NUM` is the most detailed control flow in the
program, so it is drawn separately in Figure 3.4. Every failure leaves through
the right-hand rail and returns `CF = 1`; only a fully valid string reaches the
success box.

![Figure 3.4 - READ_NUM validation flowchart: length, digit, overflow and carry checks](DOCS/flowchart-readnum.png)

### 3.9 Memory design

The data segment holds every message and every variable at a fixed offset. The
offsets below are taken from `SRC\MENU.LST`, the assembler listing produced by
`ML /Fl`.

![Figure 3.2 - Memory design: code, data and stack segments, and the data segment detail](DOCS/memory-map.png)

| Symbol | Offset | Size | Purpose |
|---|---|---|---|
| `TITLE1` | `0000h` | 89 bytes | title block |
| `MENUTXT` | `008Ah` | 269 bytes | main menu text |
| `MSG_INVALID` | `01A6h` | 47 bytes | invalid-choice message |
| `MSG_BADNUM` | `03A7h` | 47 bytes | invalid-number message |
| `INBUF` | `083Eh` | 10 bytes | DOS input record |
| `NUM1` | `0848h` | 2 bytes | first operand / general input |
| `NUM2` | `084Ah` | 2 bytes | second operand |
| `RESULT` | `084Ch` | 2 bytes | arithmetic result |
| `REMAIN` | `084Eh` | 2 bytes | division remainder |
| `PROD` | `0850h` | 2 bytes | table product |
| `DIVISOR` | `0852h` | 2 bytes | factor found by the prime test |

The data segment therefore occupies `0000h`-`0853h`, which is 2 132 bytes. The
code segment occupies `0000h`-`05CEh` (1 487 bytes) and the stack is 256 bytes,
declared by `.STACK 100h`.

**Little-endian example.** `NUM1 = 0125h` is stored with the low byte first:
`25h` at `0848h` and `01h` at `0849h`. A word read with `MOV AX, NUM1` reassembles
the value as `0125h`.

**Stack example.** Suppose `SS:SP` is `1000:0100` before `TABLE` calls
`PRINT_NUM`. `CALL` pushes the 2-byte return address, so `SP` becomes `00FEh`.
`PRINT_NUM` then pushes `AX`, `BX`, `CX` and `DX` (8 bytes), so `SP` becomes
`00F6h`. The pops and `RET` restore `SP` to `0100h`. This is why the table loop's
row number in `BX` and count in `CX` survive the call.

### 3.10 Register design

| Register | Main use in this program |
|---|---|
| `AX` | accumulator; input value; arithmetic; DOS function number |
| `BX` | divisor in the prime test; row number in the table; base 10 |
| `CX` | `LOOP` counter; digit count in `PRINT_NUM` |
| `DX` | high word of `MUL`, remainder of `DIV`, string offset for `INT 21h` |
| `SI` | pointer to the next input character |
| `BP` | temporary digit value (preserved across `MUL`) |
| `DS` | data segment, loaded from `@DATA` at start-up |
| `SS:SP` | stack, 256 bytes declared by `.STACK 100h` |

`PRINT_NUM` preserves `AX`, `BX`, `CX` and `DX`; `READ_NUM` preserves `BX`,
`CX`, `DX`, `SI` and `BP`. This lets the menu and the table loops keep their
counters and values in registers across calls.

**Register trace: `READ_NUM` on the text "125".** The routine walks `SI` from
`INBUF+2` to the last character, multiplying the accumulator by 10 each time.

| Step | Character | `AX` before `MUL` | `DX:AX` after `MUL BX` | `AX` after `ADD` | `SI` after `INC` |
|---|---|---|---|---|---|
| 1 | `'1'` | 0 | `0000:0000` | 1 | `INBUF+3` |
| 2 | `'2'` | 1 | `0000:000A` | 12 (`000Ch`) | `INBUF+4` |
| 3 | `'5'` | 12 | `0000:0078` | 125 (`007Dh`) | end |

`DX` is zero at every step, so the overflow test passes. For the text `99999`
the third multiplication already produces a non-zero `DX` and the routine fails
instead of returning a wrapped value.

**Register trace: division `100 / 7`.** `AX` is loaded with 100, `DX` is cleared,
and `DIV` divides the 32-bit pair `0000:0064h` by 7. The quotient `000Eh` (14)
goes to `AX` and the remainder `0002h` (2) to `DX`. Clearing `DX` is essential:
a stale high word can make the quotient exceed 65535 and raise interrupt 0.

### 3.11 Interface design

The interface is a plain 80x25 text screen. Every screen begins with a title,
then a numbered list, then a prompt. Results are separated from the prompt by a
blank line, and `Press Enter to continue...` holds the screen until the user has
read it. Errors are short, specific and always return to a known menu.

```text
  +------------------------------------------------------------------+
  |  MENU-DRIVEN 8086 APPLICATION SUITE                              |
  |  Conditional branching, looping and algorithmic control          |
  +------------------------------------------------------------------+

    1. Simple Calculator    (+ - * /)
    2. Factorial            (N!)
    3. Sum 1..N
    4. Multiplication table
    5. Prime number check
    6. Exit

  Select option (1-6):
```

![Figure 3.5 - The main menu as it appears in DOSBox 0.74-3](DOCS/screenshots/01-main-menu.png)

The design rules are:

- one decision per line, so a mistyped key never triggers two operations;
- the prompt always states the accepted range;
- every error names the problem and the accepted range;
- the exit is always option 6 on the main menu and option 5 in the calculator;
- no screen depends on colour, so the program is readable in monochrome.

### 3.12 Methodology

The group followed an incremental, test-first style of development:

1. **Requirements and interface** agreed in a group meeting and written down as
   FR/NFR tables.
2. **Design on paper**: procedure list, register allocation, screen layout and
   the two flowcharts.
3. **Implementation in small steps**: `READ_LINE`, `READ_CHOICE`, `READ_NUM` and
   `PRINT_NUM` first, because every feature depends on them; then one feature at
   a time, assembling after each change.
4. **Desk checking**: tracing register values through the listing before running.
5. **Execution in DOSBox** with scripted input files, capturing the screen to a
   `.OUT` file.
6. **Defect fixing and regression**: after each fix, all earlier tests were
   replayed to make sure nothing had broken.
7. **Evidence capture**: screenshots of the final build for the report.

The assembler listing (`ML /Fl`) was used as a design document: it gives the
exact offset and size of every procedure and variable, which is the source of the
memory and size tables in this chapter.

---

## Chapter Four: Implementation and Testing

### 4.1 Tools and environment

| Item | Value |
|---|---|
| Host machine | Windows PC (64-bit) |
| Simulator | DOSBox 0.74-3 |
| Assembler | Microsoft MASM 6.11, `ML.EXE` |
| Linker | Microsoft Segmented Executable Linker 5.31.009 |
| Build scripts | `BUILD.BAT`, `TESTS\RUNALL.BAT` |
| Run scripts | `RUN.BAT`, `RUN-CALC.BAT`, `RUN-TESTS.BAT` |
| Language | 8086 assembly, `.MODEL SMALL`, 16-bit DOS |
| Output mode | 80x25 text, `INT 10h` / `INT 21h` |
| Test evidence | `TESTS\T1.OUT` ... `TESTS\T7.OUT` |

The assembler identifies itself as Microsoft MASM 6.11 and the linker prints
`Version 5.31.009` in `SRC\BUILD.LOG`. Only 8086 instructions are used: there
are no 80186/286/386 additions such as `PUSHA`, `ENTER`, `SHL` with an immediate
count above 1, or 32-bit registers.

### 4.2 Build process

`BUILD.BAT` mounts the project directory inside DOSBox, adds the MASM `BIN`
directory to `PATH`, assembles and links both programs, and copies the
executables to `BIN`:

```bat
ML /c /Fl MENU.ASM
LINK MENU.OBJ;
ML /c /Fl CALC.ASM
LINK CALC.OBJ;
COPY MENU.EXE ..\BIN
COPY CALC.EXE ..\BIN
```

The resulting files are `BIN\MENU.EXE` (4 132 bytes) and `BIN\CALC.EXE`
(1 925 bytes). The link step prints no warnings and no unresolved symbols. The
full transcript is kept in `SRC\BUILD.LOG`, and the listings `SRC\MENU.LST` and
`SRC\CALC.LST` are the evidence for the segment sizes quoted in Chapter Three.

### 4.3 Code explanation

**Menu validation.** `READ_CHOICE` reads a whole line and requires its length to
be exactly one before any comparison. This rejects a blank line and a two-digit
entry such as `12` without a special case for each.

```asm
MENU_SHOW:
    SHOW MENUTXT
    CALL READ_CHOICE            ; AL = character, CF = 1 if not one character
    JC   MENU_BAD               ; empty line or "12" -> invalid
    MOV  BL, AL                 ; DOS 09h may overwrite AL
    CMP  BL, '1'
    JE   DO_CALC
    ...
    CMP  BL, '6'
    JE   DO_EXIT
MENU_BAD:
    CALL CLRSCR
    SHOW TITLE1
    SHOW MSG_INVALID
    JMP  MENU_SHOW
```

**Number validation.** The routine combines the digit check, the `MUL` overflow
check and the `ADD` carry check. Each failure jumps to the same exit, which sets
`CF` and leaves `AX` undefined so that a caller cannot accidentally use a
partially converted value.

```asm
    MOV  CL, [INBUF+1]
    XOR  CH, CH
    JCXZ RN_BAD                 ; empty line
    CMP  CX, 5
    JA   RN_BAD                 ; 6+ digits cannot fit in 16 bits
    ...
RN_LOOP:
    MOV  AL, [SI]
    CMP  AL, '0'
    JB   RN_BAD
    CMP  AL, '9'
    JA   RN_BAD
    SUB  AL, '0'
    XOR  AH, AH
    MOV  BP, AX                 ; digit value
    MOV  AX, DX
    MUL  BX                     ; DX:AX = value * 10
    OR   DX, DX
    JNZ  RN_BAD                 ; overflow past 65535
    ADD  AX, BP
    JC   RN_BAD                 ; overflow when adding the digit
    INC  SI
    LOOP RN_LOOP
```

**The `SHOW` macro.** Printing is a macro rather than a procedure because it is
used on almost every screen. It must preserve `AX` and `DX`: DOS function `09h`
returns `AL = 24h` and needs `DX` for the string address.

```asm
SHOW MACRO text
    PUSH AX
    PUSH DX
    LEA  DX, text
    MOV  AH, 09h
    INT  21h
    POP  DX
    POP  AX
ENDM
```

Without the two `PUSH`/`POP` pairs, `100 + 25` printed `2429` instead of `125`;
this is recorded as a real defect in section 4.7.

**Factorial with `LOOP`.** `CX` is the counter. `JCXZ` handles `0!` before the
loop, because `LOOP` with `CX = 0` would run 65 536 times.

```asm
    MOV  CX, AX                 ; CX = N
    MOV  AX, 1                  ; accumulator
    JCXZ FACT_DONE              ; 0! = 1, skip the loop
FACT_LOOP:
    MUL  CX                     ; AX = AX * CX
    LOOP FACT_LOOP              ; CX = CX - 1, repeat while CX <> 0
FACT_DONE:
```

**Nested loops in the table.** `CX` counts ten rows and `BX` holds the row
number. `PRINT_NUM` preserves both registers, so the loop state survives the
call.

```asm
    MOV  CX, 10                 ; ten rows
    MOV  BX, 1                  ; row number
TAB_LOOP:
    MOV  AX, NUM1
    MUL  BX
    MOV  PROD, AX
    ...
    INC  BX
    LOOP TAB_LOOP
```

**Prime test.** Even numbers are rejected immediately; the loop then tries only
odd divisors while `divisor x divisor <= N`. `MUL` computes the square and `DIV`
computes the remainder. `BX` is kept as the divisor and copied to `DIVISOR` when
a factor is found, so the program can name it.

```asm
PRM_CHECK:
    MOV  AX, BX
    MUL  BX                     ; DX:AX = divisor * divisor
    CMP  AX, NUM1               ; compare with N (DX is zero here)
    JA   PRM_YES                ; passed the square root -> prime
    MOV  AX, NUM1
    XOR  DX, DX
    DIV  BX
    OR   DX, DX
    JZ   PRM_FOUND              ; remainder 0 -> composite
    ADD  BX, 2
    JMP  PRM_CHECK
```

**Negative subtraction.** `SUB` sets `CF` on a borrow. The program prints the
sign itself rather than using two's complement output.

```asm
    MOV  AX, NUM1
    SUB  AX, NUM2
    JNC  CALC_SUB_POS           ; no borrow -> num1 >= num2
    MOV  AX, NUM2               ; negative: print '-' then size
    SUB  AX, NUM1
    MOV  RESULT, AX
    SHOW MSG_NEG
    MOV  AX, RESULT
    CALL PRINT_NUM
```

**Exit.** The only path out of the main loop is option 6, which prints a
farewell and calls DOS terminate. No `RET` is used, so the program cannot fall
through into another procedure.

```asm
    SHOW MSG_BYE
    MOV  AX, 4C00h
    INT  21h
```

The complete commented listings are in `SRC\MENU.ASM` (about 700 lines) and
`SRC\CALC.ASM` (about 360 lines).

### 4.4 Execution traces

**Factorial, N = 4.** The loop body executes four times and leaves `AX = 24`.

| Step | `CX` before | `AX` after `MUL CX` | `CX` after `LOOP` |
|---|---|---|---|
| 1 | 4 | 4 | 3 |
| 2 | 3 | 12 | 2 |
| 3 | 2 | 24 | 1 |
| 4 | 1 | 24 | 0 (exit) |

For N = 8 the same loop produces 40 320, and N = 9 is rejected before the loop
because 9! would not fit in 16 bits.

**Prime test, N = 97.** The square-root bound stops the loop at 11.

| Divisor `BX` | `BX x BX` | `97 / BX` remainder | Decision |
|---|---|---|---|
| 3 | 9 | 1 | continue |
| 5 | 25 | 2 | continue |
| 7 | 49 | 6 | continue |
| 9 | 81 | 7 | continue |
| 11 | 121 | - | 121 > 97, so 97 is prime |

For N = 100 the routine exits at the even-number test with `DIVISOR = 2`. For
N = 65 535 it finds the factor 3 on the first pass and prints
`(divisible by 3)`.

**Menu comparison, `CMP BL,'6'`.** With `BL = '3'`, the subtraction `33h - 36h`
borrows, so `CF = 1`, `ZF = 0` and `SF = 1`. `JE` is not taken; the dispatcher
continues to the next test. With `BL = '6'` the result is zero, `ZF = 1`, and
`JE DO_EXIT` is taken. This is the exact mechanism behind every menu decision.

### 4.5 Test method

- 39 test cases, grouped in seven input scripts (`TESTS\T1_MENU.TXT` ...
  `TESTS\T7.TXT`).
- Input is redirected into the program: `MENU < T2_CALC.TXT > T2.OUT`.
- Output is captured to a file, so results are evidence rather than memory.
- Tests cover normal operations, boundary values, invalid menu input, invalid
  numbers, division by zero and overflow.
- `RUN-TESTS.BAT` replays all of them; `TESTS\RUNALL.BAT` does the same inside
  DOSBox.
- The input files use CR-only line endings, matching what DOS function `0Ah`
  receives from redirected input.

### 4.6 Test results

| Area | Cases | Passed |
|---|---|---|
| Menu validation and exit | 5 | 5 |
| Calculator (+ - x /, errors) | 8 | 8 |
| Factorial | 5 | 5 |
| Sum 1..N | 5 | 5 |
| Multiplication table | 4 | 4 |
| Prime checker | 5 | 5 |
| Stand-alone calculator | 7 | 7 |
| **Total** | **39** | **39** |

Boundary coverage:

| Boundary | Tested by | Behaviour |
|---|---|---|
| 0 | T3.2, T4.3 | `0! = 1`; sum 0 rejected |
| 1 | T4.2, T6.5 | sum 1 = 1; prime input 1 rejected |
| 2 | T6.3 | smallest prime accepted |
| 8 | T3.3, T3.4 | largest factorial accepted, 9 rejected |
| 20 | T5.2, T5.3 | largest table accepted, 21 rejected |
| 255 | T2.3, T4.1 | `255 x 255 = 65025`; sum 255 = 32640 |
| 256 | T4.4 | rejected by the chosen sum limit |
| 65535 | T2.6, T6.4 | accepted as input; multiply overflow detected |
| Empty line | T1.2 | rejected |
| Non-digit text | T2.8, T3.5, T4.5, T7.7 | rejected |
| Multi-character menu entry | T1.3 | rejected |
| Divide by zero | T2.5, T7.5 | controlled error message |

The complete 39-case table with the expected and actual text for every case is in
Appendix C and in `DOCS\TEST-CASES.md`. Sample captured output:

```text
  Select operation (1-5): 1

  Enter first number  (0-65535): 100

  Enter second number (0-65535): 25
  Result = 125

  Press Enter to continue...

  Select operation (1-5): 2

  Enter first number  (0-65535): 50

  Enter second number (0-65535): 80

  Result = -30
```

### 4.7 Defects found and fixed during testing

| Defect | Cause | Fix |
|---|---|---|
| `100 + 25` printed `2429` | `INT 21h / AH = 09h` returns `AL = 24h`, overwriting the low byte of the result in `AX` | `SHOW` macro now saves and restores `AX` and `DX` |
| Table heading printed a stale value | `SHOW` changed `AX` before `PRINT_NUM` | reload `AX` from `NUM1` before printing |
| Prompt and result on the same line | DOS function `0Ah` echoes only CR | `READ_LINE` prints CR/LF after reading |
| Duplicate symbol `CALC_MENU` | a data label and a code label had the same name | renamed the data label to `CALC_MENUTXT` and the code label to `CALC_LOOP` |
| `TITLE` assembler error | `TITLE` is a MASM directive in `CALC.ASM` | renamed the data label to `APP_TITLE` |

These faults show why the full test matrix was necessary: the arithmetic looked
correct in the source, but the output was wrong because of a register side
effect, and two names collided with assembler reserved words. After each fix all
earlier tests were replayed; the final run is 39/39.

### 4.8 Screenshots from the running programs

All screenshots were captured from DOSBox 0.74-3 while the built executables were
running; they are stored in `DOCS\screenshots`.

![Figure 4.1 - Calculator sub-menu inside the suite](DOCS/screenshots/02-calculator-menu.png)

![Figure 4.2 - 100 + 25 = 125 after the SHOW macro fix](DOCS/screenshots/03-addition.png)

![Figure 4.3 - 5! = 120 computed with LOOP](DOCS/screenshots/04-factorial.png)

![Figure 4.4 - Multiplication table for 7 using nested loops](DOCS/screenshots/05-table.png)

![Figure 4.5 - 97 is reported as a prime number](DOCS/screenshots/06-prime.png)

![Figure 4.6 - Menu validation: option 9 is rejected](DOCS/screenshots/07-invalid-choice.png)

![Figure 4.7 - Clean exit back to the DOS prompt](DOCS/screenshots/08-goodbye.png)

![Figure 4.8 - Stand-alone calculator CALC.EXE](DOCS/screenshots/09-calc-menu.png)

![Figure 4.9 - 100 / 7 gives quotient 14 and remainder 2](DOCS/screenshots/10-division.png)

### 4.9 Discussion

The results support the objectives. Every operation produced the expected value
for normal and boundary inputs, and every error path produced a controlled
message rather than a crash. The factorial and table screenshots show `LOOP` and
nested loops working with real counters. The prime screenshot shows an algorithm
with a non-trivial termination condition (the square-root bound). The calculator
screenshots show that flags are interpreted correctly: a borrow produces a
negative result, and an overflowing product is refused instead of printed as a
wrapped value.

The tests also have limits. They are scripted rather than random, so they do not
prove the absence of every defect. DOSBox is not a cycle-accurate model of an
8086, so the tests say nothing about timing. The program was not run on physical
hardware. These limits are stated honestly in Chapter Five, and the evidence is
kept in files so that another person can replay it.

---

## Chapter Five: Conclusion and Recommendations

### 5.1 Summary of achievements

The project meets its objectives. It implements a complete menu-driven 8086
application with validated input, correct decisions using `CMP` and conditional
jumps, repeated work using `LOOP` and nested loops, and real algorithms
(factorial, series sum, multiplication table, prime testing, decimal
conversion). A second stand-alone calculator demonstrates the same techniques in
a smaller program. Both programs assemble and link without errors, and all 39
recorded test cases pass.

The project also produced the evidence required by the brief: a problem
statement and measurable objectives, labelled diagrams, two flowcharts, register
and memory examples, fully commented source code, a table of 39 test cases with
expected and actual results, ten screenshots from the running programs, and an
explicit statement that the work is a software simulation.

### 5.2 Limitations

- Numbers are unsigned 16-bit; the calculator cannot accept a negative operand
  directly (a negative result can still be produced by subtraction).
- Multiplication reports overflow above 65535 instead of showing a 32-bit
  result.
- Factorial is limited to 8, and the sum to 255, so the answer always fits in
  16 bits.
- The interface is text-only and English-language.
- There is no file storage; results are not saved between runs.
- Testing is scripted and executed in DOSBox; it is not a hardware test and not
  an exhaustive proof of correctness.
- The prime test is trial division; it is correct but not the fastest method for
  large inputs.

### 5.3 Lessons learned

1. **Flags are the interface between arithmetic and control flow.** A branch is
   only as correct as the instruction that set the flags before it.
2. **Register side effects are real.** The `SHOW` defect changed a correct
   calculation into a wrong answer; preserving registers is not decoration.
3. **`LOOP` with `CX = 0` is a trap.** The `JCXZ` guard is essential.
4. **`DIV` needs a clean `DX`.** Clearing the high word prevents a divide error
   that is hard to diagnose from the source alone.
5. **Validation must be designed, not added afterwards.** The length check,
   digit check and overflow checks form one routine that every feature reuses.
6. **Evidence beats memory.** Captured output files and screenshots made it
   possible to prove what the program actually did.

### 5.4 Recommendations and future work

- Use 32-bit arithmetic (`DX:AX` results) and print up to 10 digits.
- Add signed input with a leading `-` and signed output.
- Add more utilities (GCD, LCM, base conversion, number reversal, Fibonacci).
- Add an array-based option (sorting or statistics) to demonstrate indexed
  addressing and `ES`.
- Add colour and sound through BIOS interrupts for a more polished interface.
- Port the same logic to a `.COM` build to compare the two memory models.
- Run the test suite on a physical 8086 board or a cycle-accurate emulator to
  compare behaviour and timing.
- Add randomised input testing to complement the scripted cases.

---

## References

1. Intel Corporation. "Intel 8086 Family User's Manual." Santa Clara, CA:
   Intel Corporation, 1979.
2. Microsoft Corporation. "Microsoft MASM 6.11 Programmer's Guide." Redmond,
   WA: Microsoft Corporation, 1992.
3. Microsoft Corporation. "Microsoft MASM 6.11 Reference." Redmond, WA:
   Microsoft Corporation, 1992.
4. DOSBox Team. "DOSBox 0.74-3 User Manual." 2019.
   https://www.dosbox.com/wiki/ (accessed December 2026).
5. Brown, R. "Ralf Brown's Interrupt List (RBIL)."
   http://www.ctyme.com/rbrown.htm (accessed December 2026).
6. Abel, P. "IBM PC Assembly Language and Programming." 5th ed. Upper Saddle
   River, NJ: Prentice Hall, 2001.
7. Course lecture notes and laboratory sheets, "Microprocessor Systems and
   Assembly Language," 2026.

---

## Appendix A: Building and running

### A.1 With the supplied batch files

```bat
BUILD.BAT        :: assemble + link both programs, copy EXEs to BIN
RUN.BAT          :: run MENU.EXE
RUN-CALC.BAT     :: run CALC.EXE
RUN-TESTS.BAT    :: replay all seven test scripts
```

### A.2 Manually inside DOSBox

```text
mount c "D:\ASSMPLEY APP"
c:
cd \SRC
set PATH=..\TOOLS\MASM611\BIN
ML /c MENU.ASM
LINK MENU.OBJ;
MENU.EXE
```

For the calculator, replace `MENU` with `CALC`.

### A.3 Toolchain

- DOSBox 0.74-3
- Microsoft MASM 6.11: `ML.EXE`, `LINK.EXE`, `DOSXNT.EXE` and support DLLs in
  `TOOLS\MASM611\BIN`
- Microsoft Segmented Executable Linker 5.31.009 (supplied with MASM 6.11)

---

## Appendix B: File map

| File | Contents |
|---|---|
| `SRC\MENU.ASM` | complete commented source of the suite |
| `SRC\CALC.ASM` | complete commented source of the calculator |
| `SRC\MENU.LST`, `SRC\CALC.LST` | assembler listings with offsets and sizes |
| `SRC\BUILD.LOG` | last build transcript |
| `BIN\MENU.EXE`, `BIN\CALC.EXE` | runnable programs |
| `TESTS\T1_MENU.TXT` ... `TESTS\T7.TXT` | input scripts |
| `TESTS\T1.OUT` ... `TESTS\T7.OUT` | captured outputs |
| `TESTS\RUNALL.BAT` | runs every test inside DOSBox |
| `DOCS\FLOWCHART.md` | Mermaid and text flowcharts |
| `DOCS\flowchart-main.svg` | vector main flowchart |
| `DOCS\flowchart-main.png` | printable main flowchart (Figure 3.3) |
| `DOCS\flowchart-readnum.svg`, `.png` | validation flowchart (Figure 3.4) |
| `DOCS\architecture.svg`, `.png` | system architecture (Figure 3.1) |
| `DOCS\memory-map.svg`, `.png` | memory design (Figure 3.2) |
| `DOCS\registers.svg`, `.png` | programmer's model (Figure 2.1) |
| `DOCS\flags.svg`, `.png` | FLAGS register (Figure 2.2) |
| `DOCS\screenshots\` | ten DOSBox screenshots (Figures 3.5 and 4.1-4.9) |
| `DOCS\TEST-CASES.md` | 39 test cases with expected/actual results |
| `REPORT.docx` | this report in Word format |
| `REPORT.pdf` | this report as a printable PDF |
| `README.md` | quick-start guide |

---

## Appendix C: Full test-case table

Every row was taken from the captured output files. `MENU` means `MENU.EXE`;
`CALC` means `CALC.EXE`.

| ID | Program | Input | Expected | Actual | Result |
|---|---|---|---|---|---|
| T1.1 | MENU | `9` | invalid choice, menu again | "Invalid choice!"; menu redisplayed | PASS |
| T1.2 | MENU | blank line | invalid choice | "Invalid choice!"; menu redisplayed | PASS |
| T1.3 | MENU | `12` | rejected (two characters) | "Invalid choice!"; menu redisplayed | PASS |
| T1.4 | MENU | `X` | rejected (not a menu digit) | "Invalid choice!"; menu redisplayed | PASS |
| T1.5 | MENU | `6` | farewell and terminate | "Thank you for using the 8086 suite. Goodbye!" | PASS |
| T2.1 | MENU | `100 + 25` | 125 | `Result = 125` | PASS |
| T2.2 | MENU | `50 - 80` | -30 | `Result = -30` | PASS |
| T2.3 | MENU | `255 x 255` | 65025 | `Result = 65025` | PASS |
| T2.4 | MENU | `7 / 2` | q 3, r 1 | `Quotient = 3`, `Remainder = 1` | PASS |
| T2.5 | MENU | `5 / 0` | error, no crash | "Error: division by zero is not allowed." | PASS |
| T2.6 | MENU | `65535 x 2` | overflow error | "Error: the result does not fit in 16 bits." | PASS |
| T2.7 | MENU | operation `9` | invalid option | "Invalid option! Enter a number from 1 to 5." | PASS |
| T2.8 | MENU | operand `12x` | invalid number | "Invalid number! Use digits only (0-65535)." | PASS |
| T3.1 | MENU | `5` | 120 | `N! = 120` | PASS |
| T3.2 | MENU | `0` | 1 (loop skipped) | `N! = 1` | PASS |
| T3.3 | MENU | `8` | 40320 | `N! = 40320` | PASS |
| T3.4 | MENU | `9` | range error | "Out of range! N must be from 0 to 8." | PASS |
| T3.5 | MENU | `abc` | invalid number | "Invalid number! Use digits only (0-65535)." | PASS |
| T4.1 | MENU | `255` | 32640 | `Sum = 32640` | PASS |
| T4.2 | MENU | `1` | 1 | `Sum = 1` | PASS |
| T4.3 | MENU | `0` | range error | "Out of range! N must be from 1 to 255." | PASS |
| T4.4 | MENU | `256` | range error | "Out of range! N must be from 1 to 255." | PASS |
| T4.5 | MENU | `12a` | invalid number | "Invalid number! Use digits only (0-65535)." | PASS |
| T5.1 | MENU | `7` | rows 7x1 to 7x10 | ten correct rows, last `7 x 10 = 70` | PASS |
| T5.2 | MENU | `20` | rows 20x1 to 20x10 | ten correct rows, last `20 x 10 = 200` | PASS |
| T5.3 | MENU | `21` | range error | "Out of range! N must be from 1 to 20." | PASS |
| T5.4 | MENU | `0` | range error | "Out of range! N must be from 1 to 20." | PASS |
| T6.1 | MENU | `97` | prime | `97 is a PRIME number.` | PASS |
| T6.2 | MENU | `100` | not prime | `100 is NOT a prime number.` | PASS |
| T6.3 | MENU | `2` | prime (special case) | `2 is a PRIME number.` | PASS |
| T6.4 | MENU | `65535` | not prime, divisor 3 | `65535 is NOT a prime number.` + `(divisible by 3)` | PASS |
| T6.5 | MENU | `1` | range error | "N must be 2 or greater." | PASS |
| T7.1 | CALC | `12 + 30` | 42 | `Result = 42` | PASS |
| T7.2 | CALC | `10 - 25` | -15 | `Result = -15` | PASS |
| T7.3 | CALC | `255 x 255` | 65025 | `Result = 65025` | PASS |
| T7.4 | CALC | `100 / 7` | q 14, r 2 | `Quotient = 14`, `Remainder = 2` | PASS |
| T7.5 | CALC | `9 / 0` | error | "Error: division by zero is not allowed." | PASS |
| T7.6 | CALC | operation `7` | invalid option | "Invalid option! Enter a number from 1 to 5." | PASS |
| T7.7 | CALC | operand `abc` | invalid number | "Invalid number! Use digits only (0-65535)." | PASS |

---

## Appendix D: Presentation plan

The presentation is planned for 13 minutes with 2 minutes of questions. Each
member presents the part they built and can answer questions on the whole
project, because everyone took part in the design review and the final test run.

| Time | Slide | Content | Speaker |
|---|---|---|---|
| 0:00-1:00 | 1 | Title, group, course and roles | Salmo |
| 1:00-2:30 | 2-3 | Background, problem statement, objectives | Salmo |
| 2:30-4:30 | 4-5 | 8086 registers, flags, `CMP`/`Jcc`, `LOOP` | Ahmed |
| 4:30-7:00 | 6-8 | Architecture, flowchart, memory and register design | Shadia |
| 7:00-9:30 | 9-11 | Live demonstration: menu, factorial, table, prime | Istahil |
| 9:30-11:00 | 12-13 | Test method, 39/39 results, defects found | Abdullahi |
| 11:00-12:30 | 14 | Limitations, conclusion, future work | Salmo |
| 12:30-15:00 | - | Questions and defence | All members |

Demonstration checklist:

1. Start `MENU.EXE` and show the menu.
2. Choose 2, enter 5, show `N! = 120` (the `LOOP` trace).
3. Choose 4, enter 7, show the ten rows (nested loops).
4. Choose 5, enter 97, show the prime result.
5. Choose 9, show the invalid-choice message (validation).
6. Choose 6, show the clean exit to the DOS prompt.
7. Run `CALC.EXE` and show `100 / 7` giving quotient 14 and remainder 2.

Presentation rules followed: concise bullets, readable diagrams, no source code
read line by line, one complete worked example (the factorial trace), and an
honest statement of what was implemented versus what was proposed.

---

## Appendix E: Answers to viva questions

### E.1 Why should signed and unsigned conditional jumps not be confused?

They test different flags.

| Unsigned (magnitudes) | Tests | Signed (two's complement) | Tests |
|---|---|---|---|
| `JA` / `JNBE` | CF = 0 and ZF = 0 | `JG` / `JNLE` | SF = OF and ZF = 0 |
| `JAE` / `JNB` / `JNC` | CF = 0 | `JGE` / `JNL` | SF = OF |
| `JB` / `JNAE` / `JC` | CF = 1 | `JL` / `JNGE` | SF <> OF |
| `JBE` / `JNA` | CF = 1 or ZF = 1 | `JLE` / `JNG` | SF <> OF or ZF = 1 |

Example: the byte `FFh` is 255 unsigned but -1 signed. Compared with 0, `JA`
is taken (255 is above 0) while `JL` is taken (-1 is less than 0). Using `JA`
on signed data, or `JG` on addresses and counts, gives wrong branches. In this
project every quantity is a magnitude, so unsigned jumps are used; subtraction
uses `JNC`/`JC` because `SUB` sets `CF` on a borrow.

### E.2 What does `LOOP` do to CX?

`LOOP label` performs two actions: it decrements `CX` by 1, and if `CX` is not
zero it jumps to the label. It does not change any flags. The counter must be
loaded before the loop. A common bug is entering `LOOP` with `CX = 0`: the first
decrement makes it `FFFFh`, so the loop runs 65 536 times instead of zero. This
project tests `JCXZ` before the factorial loop so that `0!` returns 1
immediately.

### E.3 How can an infinite loop arise in an assembly program?

Typical causes:

1. A jump whose target is the jump itself (`HERE: JMP HERE`).
2. A backward conditional jump whose condition never becomes false because the
   counter or flag-setting value is never updated.
3. Using `LOOP` with the wrong register, or reloading `CX` inside the loop.
4. A menu loop with no exit option, or an exit that is unreachable because of a
   wrong comparison.
5. Reading input but not changing the state that the loop tests.

This program avoids them by offering a reachable option 6 that executes
`INT 21h / AH = 4Ch`, by decrementing `CX` only through `LOOP`, by returning to
`MENU_LOOP` explicitly after every option, and by validating input so that an
unexpected value cannot skip the exit test.

### E.4 What is the difference between `CMP` and `SUB`?

`CMP a,b` performs `a - b`, sets the flags exactly as `SUB` would, but does not
store the result. It is used when only the decision matters. `SUB` is used when
the difference itself is needed, as in the subtraction option.

### E.5 Why clear DX before DIV?

`DIV r16` divides the 32-bit value `DX:AX` by the operand. If `DX` still holds
an old value, the quotient may exceed 65535 and the CPU raises a divide error
(interrupt 0). The project executes `XOR DX, DX` before every `DIV`.

### E.6 Why check DX after MUL?

`MUL r16` puts the 32-bit product in `DX:AX`. The program prints only 16 bits,
so `DX` must be zero; otherwise the true product is larger than 65535 and the
program reports "result does not fit in 16 bits" instead of printing a wrapped
value.

### E.7 What does INT 21h / AH = 09h need, and what does it return?

It needs `DX` = offset of a string terminated by `'$'`, and prints that string.
It returns `AL = 24h` (the `'$'` character) in MS-DOS, which is why the `SHOW`
macro preserves `AX`. It does not print a newline; the program prints `13,10`
itself.

### E.8 Why is the input buffer DB 8, 0, 8 DUP(0)?

DOS function `0Ah` expects: first byte = maximum characters (7 here), second
byte = actual length (filled by DOS), followed by the characters and a final
carriage return. A maximum of 7 is enough for five digits and still allows the
program to detect "too long" input.

### E.9 What does @DATA mean?

`@DATA` is an assembler-generated constant holding the segment address of the
program's data group. `MOV AX, @DATA` / `MOV DS, AX` makes `DS` point at the
data so that labels such as `MENUTXT` can be addressed. It must be done at the
start of the program because DOS does not set `DS` for an `.EXE` file.

### E.10 Why are registers preserved in PRINT_NUM?

`PRINT_NUM` uses `AX`, `BX`, `CX` and `DX` for division and digit counting. The
table loop keeps its row number in `BX` and its row count in `CX`; without
`PUSH`/`POP` the loop would be corrupted. Saving and restoring registers is the
standard way to make a subroutine safe to call from anywhere.

### E.11 What is the difference between an .EXE and a .COM program?

A `.COM` file is a single segment of at most 64 KB, loaded at offset `100h`, with
code, data and stack in the same segment. An `.EXE` file has a header and
separate segments for code, data and stack, and can be larger. This project
builds `.EXE` files with `LINK` because `.MODEL SMALL` gives separate code and
data segments.
