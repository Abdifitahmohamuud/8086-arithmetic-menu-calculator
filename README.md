# 8086 Menu-Driven Application Suite

**Course project:** Development of a Menu-Driven 8086 Assembly Application Using
Conditional Branching, Looping, and Algorithmic Control

**Group 5**

| Member | Registration number |
|---|---|
| Salmo Mohamed Said | R/1921/17 |
| Shadia Abdikarim Ahmed | R/1925/17 |
| Istahil Abdirashid Sharif | R/1316/17 |
| Ahmed Dahir Hassan | R/1884/17 |
| Abdullahi Mahamud Ahmed | R/1880/17 |

---

## 1. What the project contains

Two complete, commented 8086 DOS programs:

| Program | Source | Executable | Purpose |
|---|---|---|---|
| **Application Suite** | `SRC\MENU.ASM` | `BIN\MENU.EXE` | Main deliverable: menu with calculator, factorial, sum, multiplication table, prime checker and a validated exit |
| **Calculator** | `SRC\CALC.ASM` | `BIN\CALC.EXE` | Stand-alone menu-driven calculator (also reachable from option 1 of the suite) |

Both programs are written for MASM 6.11, use only 8086 instructions and the
standard DOS/BIOS interrupts, and run in **DOSBox 0.74-3**.

### Features

- A menu that repeats until the user chooses **Exit**.
- A validated single-character menu choice (`1`-`6`; anything else is rejected).
- A validated number reader that rejects empty input, letters, signs, more than
  five digits and values above 65535.
- `CMP` + `JE / JNE / JB / JA / JAE / JBE / JC / JNC` used for every decision.
- `LOOP` used for factorial, the sum, the ten table rows and decimal output.
- Nested loops in the multiplication table.
- Algorithms: factorial, series sum, trial-division prime test, decimal
  conversion.
- Traps for divide-by-zero and 16-bit overflow.
- Signed subtraction result (prints `-` when the second number is larger).
- Division reports quotient **and** remainder.

---

## 2. Quick start (Windows)

> DOSBox 0.74-3 is expected at `C:\Program Files (x86)\DOSBox-0.74-3`.
> The batch files also search `%ProgramFiles(x86)%`.

1. **Build** – double-click **`BUILD.BAT`**.
   MASM assembles and links both programs inside DOSBox and copies the
   executables to `BIN\`.
2. **Run the suite** – double-click **`RUN.BAT`**, then type an option number
   and press **Enter**.
3. **Run the calculator** – double-click **`RUN-CALC.BAT`**.
4. **Replay the automated tests** – double-click **`RUN-TESTS.BAT`**.
   The captured results are written to `TESTS\T1.OUT` … `TESTS\T7.OUT`.
5. **Read / print the report** – open **`REPORT.docx`** in Word or
   **`REPORT.pdf`** in any PDF viewer. Both contain the complete report,
   the flowchart and ten DOSBox screenshots.

### Manual build inside DOSBox

```text
mount c "D:\ASSMPLEY APP"
c:
cd \SRC
set PATH=..\TOOLS\MASM611\BIN
ML /c MENU.ASM
LINK MENU.OBJ;
MENU.EXE
```

`ML /c CALC.ASM` and `LINK CALC.OBJ;` build the calculator the same way.
`MENU.LST` and `CALC.LST` are assembler listings produced by the build.

---

## 3. How to use the programs

### Application suite menu

```text
  1. Simple Calculator    (+ - * /)
  2. Factorial of N       (LOOP demo)
  3. Sum of 1..N          (counter demo)
  4. Multiplication Table (nested loops)
  5. Prime Number Checker (algorithm)
  6. Exit
  Select option (1-6):
```

Type **one** number and press Enter. After every result the program waits for
Enter so the answer can be read; the screen is then cleared for the next menu.

### Calculator

Choose `1`-`4`, then type the two operands. Operands are unsigned 16-bit
numbers (0-65535). The result is displayed with a sign when subtraction is
negative; division shows quotient and remainder.

### Input rules

| Input | Rule | Rejected example |
|---|---|---|
| Menu option | exactly one digit, in range | `12`, `x`, blank |
| Operand | digits only, 0-65535 | `-5`, `12x`, `70000`, blank |
| Factorial N | 0-8 | `9` |
| Sum N | 1-255 | `0`, `256` |
| Table N | 1-20 | `0`, `21` |
| Prime N | 2-65535 | `0`, `1` |
| Division | divisor must not be 0 | `7 / 0` |

---

## 4. Folder structure

```text
ASSMPLEY APP\
├─ BUILD.BAT              assemble + link both programs (DOSBox)
├─ RUN.BAT                run MENU.EXE
├─ RUN-CALC.BAT           run CALC.EXE
├─ RUN-TESTS.BAT          replay the automated tests
├─ README.md              this file
├─ REPORT.md              full project report (requirements, algorithm, tests, viva)
├─ REPORT.docx            the same report in Word format (screenshots included)
├─ REPORT.pdf             printable PDF of the report (screenshots included)
├─ BIN\
│  ├─ MENU.EXE            ready-to-run suite
│  └─ CALC.EXE            ready-to-run calculator
├─ SRC\
│  ├─ MENU.ASM            complete commented source (main application)
│  ├─ CALC.ASM            complete commented source (calculator)
│  ├─ MENU.LST, CALC.LST  assembler listings from the last build
│  └─ BUILD.LOG           last build log
├─ TESTS\
│  ├─ T1_MENU.TXT … T7.TXT  scripted keyboard input
│  ├─ T1.OUT … T7.OUT       captured program output
│  └─ RUNALL.BAT            replays every test inside DOSBox
├─ DOCS\
│  ├─ FLOWCHART.md        flowcharts (Mermaid + text)
│  ├─ TEST-CASES.md       detailed test case table and evidence
│  ├─ flowchart-main.svg  vector main-program flowchart
│  ├─ flowchart-main.png  printable main-program flowchart
│  └─ screenshots\        ten DOSBox screenshots used in the report
└─ TOOLS\MASM611\BIN\     ML.EXE, LINK.EXE and support files (MASM 6.11)
```

---

## 5. Demonstration script for the viva

1. Run `RUN.BAT`.
2. Choose **2**, enter `5` → `N! = 120` (shows `LOOP`).
3. Press Enter, choose **4**, enter `7` → ten table rows (shows nested loops).
4. Press Enter, choose **1**, choose **2**, enter `50` and `80` → `Result = -30`
   (shows `CMP`/borrow handling).
5. Choose **4**, enter `9` and `0` → division-by-zero message
   (shows validation).
6. Back (`5`), choose **9** → invalid-choice message (shows menu validation).
7. Choose **6** → clean exit.
8. Run `RUN-CALC.BAT` to show the stand-alone calculator.

---

## 6. Automated testing

`TESTS\RUNALL.BAT` runs both executables with redirected input, so results are
reproducible without typing:

```text
MENU < ..\TESTS\T2_CALC.TXT > ..\TESTS\T2.OUT
```

39 test cases are recorded in `DOCS\TEST-CASES.md`; all pass.
Preserved outputs include correct arithmetic, boundary values, overflow,
division by zero, and invalid menu/number input.

---

## 7. Troubleshooting

| Symptom | Fix |
|---|---|
| "DOSBox was not found" | Install DOSBox 0.74-3 or edit `DB=` in the `.BAT` file |
| Build log shows `L1093 object file not found` | An assembly error occurred; read the lines above it in `SRC\BUILD.LOG` |
| Window too small | Press **Alt+Enter** for full screen, or edit the generated DOSBox config |
| Program seems frozen | It is waiting for a line of input; type a number and press Enter |
| Wrong DOSBox path | Edit the `set "DB=..."` line in `BUILD.BAT`, `RUN.BAT`, `RUN-CALC.BAT`, `RUN-TESTS.BAT` |

---

## 8. Qoraal kooban (Somali)

- **BUILD.BAT** riix si code-ka loo dhiso (MASM 6.11 gudaha DOSBox).
- **RUN.BAT** riix si application-ka menu-ga ah u furmo.
- **RUN-CALC.BAT** riix si calculator-ka u furmo.
- Number-ka menu-ga ku qoran qor, kadib **Enter** riix.
- Jawaabta kadib **Enter** riix si aad menu-ga ugu noqoto.
- **6** waa bixitaanka; **RUN-TESTS.BAT** wuxuu dib u ciyaaraa tijaabooyinka.
"# 8086-arithmetic-menu-calculator" 
