# Program Flowcharts — Group 5

A printable version of the main flowchart is included as
**`DOCS/flowchart-main.svg`** (open it in a browser or insert it into Word).
The diagrams below are written in Mermaid and render automatically on GitHub,
GitLab and in VS Code with the Markdown Preview Mermaid extension.

---

## 1. Main program (`MENU.ASM`)

```mermaid
flowchart TD
    A([START]) --> B[Initialise DS]
    B --> C[Clear screen and show main menu]
    C --> D[/Read menu choice  READ_CHOICE/]
    D --> E{1 <= choice <= 6 ?}
    E -- No --> F[Show 'Invalid choice' message] --> C
    E -- Yes --> G{choice = 6 ?}
    G -- Yes --> H[Show farewell message] --> I([END])
    G -- No --> J{choice = 1 ?}
    J -- Yes --> K[Simple calculator] --> C
    J -- No --> L{choice = 2 ?}
    L -- Yes --> M[Factorial of N using LOOP] --> C
    L -- No --> N{choice = 3 ?}
    N -- Yes --> O[Sum 1..N using LOOP] --> C
    N -- No --> P{choice = 4 ?}
    P -- Yes --> Q[Multiplication table, nested loops] --> C
    P -- No --> R{choice = 5 ?}
    R -- Yes --> S[Prime number checker] --> C
    R -- No --> T[Defensive fallback: invalid choice] --> C
```

Text version:

```text
                +-----------+
                |   START   |
                +-----+-----+
                      v
              +---------------+
              | Initialise DS |
              +-------+-------+
                      v
        +-----------------------------+
   +--->| Clear screen, show menu     |
   |    +--------------+--------------+
   |                   v
   |    +-----------------------------+
   |    | Read menu choice (1 char)   |
   |    +--------------+--------------+
   |                   v
   |          /-----------------\
   |         / 1 <= choice <= 6 ? \--- No ---> [Invalid choice] --+
   |         \-------------------/                                 |
   |                   | Yes                                       |
   |                   v                                           |
   |          /-----------------\                                  |
   |         /   choice = 6 ?    \--- Yes --> [Farewell] --> END   |
   |         \-------------------/                                 |
   |                   | No                                        |
   |                   v                                           |
   |          /-----------------\                                  |
   |         /   choice = 1 ?    \--- Yes --> [Calculator] --------+
   |         \-------------------/                                 |
   |                   | No                                        |
   |          /-----------------\                                  |
   |         /   choice = 2 ?    \--- Yes --> [Factorial] ---------+
   |         \-------------------/                                 |
   |                   | No                                        |
   |          /-----------------\                                  |
   |         /   choice = 3 ?    \--- Yes --> [Sum 1..N] ----------+
   |         \-------------------/                                 |
   |                   | No                                        |
   |          /-----------------\                                  |
   |         /   choice = 4 ?    \--- Yes --> [Table] -------------+
   |         \-------------------/                                 |
   |                   | No                                        |
   |          /-----------------\                                  |
   |         /   choice = 5 ?    \--- Yes --> [Prime check] -------+
   |         \-------------------/                                 |
   |                   | No                                        |
   |          [Fallback: invalid choice] --------------------------+
   |                                                               |
   +-------------------------- after Press Enter ------------------+
```

Every option ends with `JMP MENU_LOOP` or `RET`; the option blocks are never
allowed to fall through into one another.

---

## 2. Calculator sub-program (`CALCULATOR` in `MENU.ASM`, and `CALC.ASM`)

```mermaid
flowchart TD
    A([Enter calculator]) --> B[Clear screen, show calculator menu]
    B --> C[/Read operation 1-5/]
    C --> D{1 <= op <= 5 ?}
    D -- No --> E[Show invalid option] --> B
    D -- Yes --> F{op = 5 ?}
    F -- Yes --> Z([Return to main menu])
    F -- No --> G[/Read first number/]
    G --> H{Valid 0-65535 ?}
    H -- No --> I[Show invalid number] --> W[Wait Enter] --> B
    H -- Yes --> J[/Read second number/]
    J --> K{Valid 0-65535 ?}
    K -- No --> I
    K -- Yes --> L{Which operation?}
    L -- "+" --> M[ADD, check carry]
    L -- "-" --> N[SUB, check borrow CF]
    L -- "*" --> O[MUL, check DX = 0]
    L -- "/" --> P{Divisor = 0 ?}
    P -- Yes --> Q[Divide-by-zero message] --> W
    P -- No --> R[DIV: quotient and remainder]
    M --> X{Overflow?}
    O --> Y{Overflow?}
    X -- Yes --> Q
    X -- No --> U[Print result]
    Y -- Yes --> Q
    Y -- No --> U
    N -- "no borrow" --> U
    N -- "borrow" --> V[Print minus sign and magnitude] --> U
    R --> U2[Print quotient and remainder] --> W
    U --> W
```

---

## 3. Input validation (`READ_NUM`)

This routine is the reason the program can trust every number it processes.

```mermaid
flowchart TD
    A([READ_NUM]) --> B[READ_LINE into INBUF]
    B --> C{Length = 0 ?}
    C -- Yes --> X([Return CF = 1])
    C -- No --> D{Length > 5 ?}
    D -- Yes --> X
    D -- No --> E[Value = 0, SI = first character]
    E --> F[/Take next character/]
    F --> G{Between '0' and '9' ?}
    G -- No --> X
    G -- Yes --> H[Digit = char - '0']
    H --> I[Value = Value * 10]
    I --> J{High word after MUL = 0 ?}
    J -- No --> X
    J -- Yes --> K[Value = Value + Digit]
    K --> L{Carry set ?}
    L -- Yes --> X
    L -- No --> M{More characters ?}
    M -- Yes --> F
    M -- No --> N([Return AX = Value, CF = 0])
```

Checks performed, in order:

1. empty line → reject;
2. more than five digits → reject (cannot fit 16 bits);
3. any character outside `'0'..'9'` → reject (this also rejects `-`, `+`, space);
4. `value × 10` must not set `DX` (i.e. must stay ≤ 65535);
5. adding the digit must not set `CF`.

Only after all five checks does the routine return with `CF = 0`.

---

## 4. Algorithms used

### 4.1 Factorial (`LOOP`)

```text
read N; if N > 8 -> reject
AX = 1
CX = N
if CX = 0 -> done            ; 0! = 1
repeat:
    AX = AX * CX
    CX = CX - 1
until CX = 0
print AX
```

### 4.2 Sum 1..N (`LOOP`)

```text
read N; if N < 1 or N > 255 -> reject
AX = 0
CX = N
repeat:
    AX = AX + CX
    CX = CX - 1
until CX = 0
print AX
```

### 4.3 Multiplication table (nested loops)

```text
read N; if N < 1 or N > 20 -> reject
CX = 10
BX = 1
repeat 10 times:
    PROD = N * BX
    print N, " x ", BX, " = ", PROD
    BX = BX + 1
    CX = CX - 1
until CX = 0
```

### 4.4 Prime test (trial division)

```text
read N; if N < 2 -> reject
if N = 2 -> prime
if N is even -> not prime
divisor = 3
while divisor * divisor <= N:
    if N mod divisor = 0 -> not prime (report divisor)
    divisor = divisor + 2
prime
```

### 4.5 Decimal output (`PRINT_NUM`)

```text
if AX = 0: print '0'; return
count = 0
repeat:
    DX:AX = AX / 10
    push remainder
    count = count + 1
until AX = 0
repeat count times:
    pop digit; print digit + '0'
```

The digits come out in reverse order, which is why they are pushed on the stack
and popped for printing.
