# RISC-V architectural tests, November 2026

[riscv-arch-test](https://github.com/riscv-non-isa/riscv-arch-test) release 2.7.4 (commit
`96e3589`), RV32I and RV32M suites, run on the DE0-Nano with the unmodified 2019 hardware.
This release ships reference signatures, so no reference simulator is needed. Tests are
assembled with the 2019 compiler and compared word by word with
`riscv-test-suite/rv32i_m/*/references/*.reference_output`.

How it runs (`software/arch-test/`): each test is linked behind a small runner (`runner.S`)
and loaded over JTAG with the In-System Memory Content Editor; the core is not reset between
tests. When a test ends it raises a flag in RAM and returns to an idle loop; the host
(`run.tcl`, driven by `run.py`) then reads the signature straight from RAM and loads the next
test. One KEY0 press at the start is the only manual step.

```bash
cd software/arch-test
python run.py build     # fetches the pinned release and assembles the tests
python run.py idle      # loads the runner, then press KEY0 once
python run.py run       # runs everything, writes build/report.md
```

## Result: 35 of 39 runnable tests pass

Full table: [`report.md`](report.md); console output: [`run.log`](run.log).

| | Tests |
|---|---|
| Pass (35) | all RV32I tests that fit (ALU, shifts, compares, `lui`, `auipc`, `jalr`, aligned loads and stores, `fence`), `mul`, `mulh`, `mulhu`, `divu`, `remu` |
| Fail (3) | `div`, `rem`, `mulhsu` |
| Stall (1) | `lhu-align`: the core hangs on the first LHU at a non-word-aligned address |
| Not run (7) | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu`, `jal`: they need up to ~225 KB of code to test long branch offsets, the instruction ROM is 20 KiB and the instruction master can only fetch from it |

`fence` passes because the test only checks that execution continues: the core has no
caches or write buffers to order, but it does not decode FENCE either.

## The failures

**DIV and REM, signed (new in 2026).** They fail only when the dividend is negative: 78 of 89
cases with a negative dividend and positive divisor, 35 of 41 with both negative, and all
divisions of a negative number by zero.

| Case | RISC-V | EV19 |
|---|---|---|
| `div -5, 2` | −2 | −3 |
| `div -17, 65536` | 0 | −1 |
| `rem -257, 32` | −1 | 31 |
| `rem -17, -5` | −2 | 3 |
| `div -1431655766, 0` | −1 | 0 |

The signed divider is an Intel `LPM_DIVIDE` (`hardware/Bloques/IP/Divider_Pipe.vhd`, 10-stage
pipeline) generated with `LPM_REMAINDERPOSITIVE=TRUE` ("always return a positive
remainder"). That gives Euclidean division, with the remainder always ≥ 0 and the quotient
adjusted to match. RISC-V specifies truncation toward zero, with the remainder taking the
sign of the dividend. The unsigned divider is not affected.

**MULHSU** fails exactly when `rs2` has its top bit set (73 of 78 and 34 of 34 such cases):
it is computed as signed × signed, the same as MULH (control store entry 39 selects
`ALU_MULH`).

**LHU** is encoded with word size (control store entry 14): it returns the whole word when
the address is word-aligned and stalls the core otherwise (see also
`software/bench/errata`).

None of these instructions appears in the 2019 firmware. GCC emits signed `div`/`rem` for
C `/` and `%` on signed operands; the Mandelbrot demo uses fixed-point multiplies and shifts.
