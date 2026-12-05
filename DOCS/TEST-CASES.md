# Test Cases and Results — Group 5

**Programs under test:** `BIN\MENU.EXE` (application suite) and `BIN\CALC.EXE`
(stand-alone calculator)
**Environment:** DOSBox 0.74-3, DOS 5+ compatibility, 80×25 text mode
**Assembler:** Microsoft MASM 6.11 (`ML.EXE` + `LINK.EXE`)
**Method:** each test is a scripted file of keystrokes fed through DOS input
redirection; the screen output is captured to a `.OUT` file. Every result below
was taken from those captured files, not from memory.

Reproduce everything with **`RUN-TESTS.BAT`** (or `TESTS\RUNALL.BAT` inside
DOSBox).

> Note: the input files use CR-only line endings, matching what DOS function
> `0Ah` expects from redirected input.

---

## 1. Summary

| Test file | Program | Area | Cases | Result |
|---|---|---|---|---|
| `T1_MENU.TXT` | `MENU.EXE` | menu validation, exit | 5 | PASS |
| `T2_CALC.TXT` | `MENU.EXE` | calculator and error paths | 8 | PASS |
| `T3_FACT.TXT` | `MENU.EXE` | factorial and range checks | 5 | PASS |
| `T4_SUM.TXT` | `MENU.EXE` | sum 1..N and range checks | 5 | PASS |
| `T5_TABLE.TXT` | `MENU.EXE` | multiplication table | 4 | PASS |
| `T6_PRIME.TXT` | `MENU.EXE` | prime algorithm | 5 | PASS |
| `T7.TXT` | `CALC.EXE` | stand-alone calculator | 7 | PASS |
| **Total** | | | **39** | **39 / 39** |

---

## 2. T1 — Main menu validation (`TESTS\T1.OUT`)

Input sequence: `9`, blank, `12`, `X`, `6`.

| ID | Input | Expected | Actual | Result |
|---|---|---|---|---|
| T1.1 | `9` | "Invalid choice!" then menu again | Invalid message; menu redisplayed | PASS |
| T1.2 | blank line | "Invalid choice!" (empty input) | Invalid message; menu redisplayed | PASS |
| T1.3 | `12` | rejected (two characters) | Invalid message; menu redisplayed | PASS |
| T1.4 | `X` | rejected (not a menu digit) | Invalid message; menu redisplayed | PASS |
| T1.5 | `6` | farewell message and terminate | "Thank you for using the 8086 suite. Goodbye!" | PASS |

Evidence:

```text
  Select option (1-6): 9

  Invalid choice! Enter a number from 1 to 6.

  1. Simple Calculator    (+ - * /)
  ...
  Select option (1-6): 6


  Thank you for using the 8086 suite. Goodbye!
```

The program never fell through to an option and never hung.

---

## 3. T2 — Calculator inside the suite (`TESTS\T2.OUT`)

| ID | Operation | Input | Expected | Actual | Result |
|---|---|---|---|---|---|
| T2.1 | addition | `100 + 25` | `125` | `Result = 125` | PASS |
| T2.2 | subtraction (negative) | `50 - 80` | `-30` | `Result = -30` | PASS |
| T2.3 | multiplication (max) | `255 × 255` | `65025` | `Result = 65025` | PASS |
| T2.4 | division | `7 / 2` | quotient 3, remainder 1 | `Quotient = 3`, `Remainder = 1` | PASS |
| T2.5 | divide by zero | `5 / 0` | error, no crash | "Error: division by zero is not allowed." | PASS |
| T2.6 | multiply overflow | `65535 × 2` | error, no wrap-around | "Error: the result does not fit in 16 bits." | PASS |
| T2.7 | invalid operation | `9` | invalid-option message | "Invalid option! Enter a number from 1 to 5." | PASS |
| T2.8 | invalid operand | `12x` | invalid-number message | "Invalid number! Use digits only (0-65535)." | PASS |

The negative result proves that the borrow flag (`CF`) after `SUB` is handled
correctly. The overflow test proves that `MUL`'s high word (`DX`) is checked
before printing. The divide-by-zero test proves the divisor is compared with 0
before `DIV`.

---

## 4. T3 — Factorial (`TESTS\T3.OUT`)

| ID | Input | Expected | Actual | Result |
|---|---|---|---|---|
| T3.1 | `5` | 120 | `N! = 120` | PASS |
| T3.2 | `0` | 1 (loop skipped) | `N! = 1` | PASS |
| T3.3 | `8` | 40320 (largest 16-bit factorial) | `N! = 40320` | PASS |
| T3.4 | `9` | out-of-range message | "Out of range! N must be from 0 to 8." | PASS |
| T3.5 | `abc` | invalid-number message | "Invalid number! Use digits only (0-65535)." | PASS |

This is the clearest `LOOP` demonstration: `MOV CX,N`, then `MUL CX` and
`LOOP` until `CX` reaches zero. `0!` is handled by `JCXZ` before the loop.

---

## 5. T4 — Sum of 1..N (`TESTS\T4.OUT`)

| ID | Input | Expected | Actual | Result |
|---|---|---|---|---|
| T4.1 | `255` | 32640 | `Sum = 32640` | PASS |
| T4.2 | `1` | 1 | `Sum = 1` | PASS |
| T4.3 | `0` | out-of-range message | "Out of range! N must be from 1 to 255." | PASS |
| T4.4 | `256` | out-of-range message | "Out of range! N must be from 1 to 255." | PASS |
| T4.5 | `12a` | invalid-number message | "Invalid number! Use digits only (0-65535)." | PASS |

The limit 255 keeps the largest sum (32640) inside 16 bits.

---

## 6. T5 — Multiplication table (`TESTS\T5.OUT`)

| ID | Input | Expected | Actual | Result |
|---|---|---|---|---|
| T5.1 | `7` | rows 7×1 … 7×10 | 10 correct rows, last `7 x 10 = 70` | PASS |
| T5.2 | `20` | rows 20×1 … 20×10 | 10 correct rows, last `20 x 10 = 200` | PASS |
| T5.3 | `21` | out-of-range message | "Out of range! N must be from 1 to 20." | PASS |
| T5.4 | `0` | out-of-range message | "Out of range! N must be from 1 to 20." | PASS |

Rows are produced by a nested loop: `CX` counts ten rows while `BX` holds the
row number, and `PRINT_NUM` preserves both registers.

Sample (`N = 7`):

```text
  Table for 7:

  7 x 1 = 7
  7 x 2 = 14
  7 x 3 = 21
  7 x 4 = 28
  7 x 5 = 35
  7 x 6 = 42
  7 x 7 = 49
  7 x 8 = 56
  7 x 9 = 63
  7 x 10 = 70
```

---

## 7. T6 — Prime checker (`TESTS\T6.OUT`)

| ID | Input | Expected | Actual | Result |
|---|---|---|---|---|
| T6.1 | `97` | prime | `97 is a PRIME number.` | PASS |
| T6.2 | `100` | not prime | `100 is NOT a prime number.` | PASS |
| T6.3 | `2` | prime (special case) | `2 is a PRIME number.` | PASS |
| T6.4 | `65535` | not prime (divisible by 3) | `65535 is NOT a prime number.` + `(divisible by 3)` | PASS |
| T6.5 | `1` | range message | "N must be 2 or greater." | PASS |

Sample:

```text
  Enter N (2-65535): 97

  97 is a PRIME number.
```

```text
  Enter N (2-65535): 100

  100 is NOT a prime number.

  (divisible by 3)
```

The algorithm tests only odd divisors while `divisor² ≤ N`, so 65535 finishes
quickly. `MUL` is used for the square and `DIV` for the remainder.

---

## 8. T7 — Stand-alone calculator (`TESTS\T7.OUT`)

| ID | Operation | Input | Expected | Actual | Result |
|---|---|---|---|---|---|
| T7.1 | addition | `12 + 30` | `42` | `Result = 42` | PASS |
| T7.2 | subtraction (negative) | `10 - 25` | `-15` | `Result = -15` | PASS |
| T7.3 | multiplication | `255 × 255` | `65025` | `Result = 65025` | PASS |
| T7.4 | division | `100 / 7` | q 14, r 2 | `Quotient = 14`, `Remainder = 2` | PASS |
| T7.5 | divide by zero | `9 / 0` | error | "Error: division by zero is not allowed." | PASS |
| T7.6 | invalid operation | `7` | invalid-option message | "Invalid option! Enter a number from 1 to 5." | PASS |
| T7.7 | invalid operand | `abc` | invalid-number message | "Invalid number! Use digits only (0-65535)." | PASS |

The calculator returned to its menu after every case and exited cleanly on 5.

---

## 9. Boundary and edge-case coverage

| Boundary | Tested by | Behaviour |
|---|---|---|
| 0 | T3.2, T4.3 | 0! = 1; sum 0 rejected |
| 1 | T4.2, T6.5 | sum 1 = 1; prime input 1 rejected |
| 2 | T6.3 | smallest prime accepted |
| 8 | T3.3, T3.4 | largest factorial accepted, 9 rejected |
| 20 | T5.2, T5.3 | largest table accepted, 21 rejected |
| 255 | T2.3, T4.1 | 255² = 65025; sum 255 = 32640 |
| 256 | T4.4 | rejected (sum would stay in range, but limit is by design) |
| 65535 | T2.6, T6.4 | accepted as input; overflow detected in multiply |
| Empty line | T1.2 | rejected |
| Non-digit text | T2.8, T3.5, T4.5, T7.7 | rejected |
| Multi-character menu entry | T1.3 | rejected |
| Divide by zero | T2.5, T7.5 | controlled error message |

---

## 10. Conclusion

All 39 planned test cases produced the expected result. The program:

- never printed an overflowed value;
- never executed a division by zero;
- never accepted a menu choice outside 1-6;
- always returned to a known menu after an error;
- exited cleanly through DOS function `4Ch`.
