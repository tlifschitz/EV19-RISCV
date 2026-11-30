# Benchmarks, November 2026

Measured on a Terasic DE0-Nano (Cyclone IV EP4CE22F17C6) running the 2019 design at 50 MHz:
the bitstream built by `tools/build-hardware.sh` from this repository, without any change to
the hardware. Programs from `software/bench`, built with the 2019 compiler (GCC 8.1.0) and the
2019 firmware flags (`-O3 -march=rv32im`), loaded with `make -C software/bench program APP=...`.

Cycles are counted by the Intel Performance Counter core in the SoC (the EV19 core has no
CSRs, so no `rdcycle`). Output was captured from the JTAG UART with `nios2-terminal`; the
complete console log is [`console-2026-11-29.log`](console-2026-11-29.log), timestamps added
by the capture script.

## Runs in the log

The predictor is switched by DIP switch 4 (`SW[3]`), and the program cannot read it, so its
state is recorded here. The banner printed by these runs says "SW3 (up = on)"; that was a
guess made before the measurement and is wrong: the **OFF** position enables the predictor.
The banner text in `suite/bench_main.c` was corrected after these runs, so a rebuild from
the committed sources prints a different line there than the log shows.
In the first two suite runs switch 3 was moved by mistake, so both were made with the
predictor on (their results are identical, which is consistent).

| Time | Program | DIP switch 4 | Predictor |
|---|---|---|---|
| 19:00:12 | errata | OFF | on |
| 19:02:17 | suite | OFF | on |
| 19:04:14 | suite | OFF | on |
| 19:05:04 | coremark | OFF | on |
| 19:06:43 | coremark | ON | off |
| 19:07:42 | suite | ON | off |

## Summary

| Benchmark | Predictor on | Predictor off |
|---|---|---|
| CoreMark 1.0, 2K performance run, 600 iterations | 664,113,099 cycles: **0.903 CoreMark/MHz**, 45.2 at 50 MHz | 715,136,229 cycles: 0.839 CoreMark/MHz, 41.9 |
| Dhrystone 2.2, 500 runs | 1363 cycles/run: **0.417 DMIPS/MHz**, 20.9 DMIPS | 1428 cycles/run: 0.398 DMIPS/MHz, 19.9 DMIPS |
| Mandelbrot, 2019 renderer, 640×480, 64 iterations max | 927,445,998 cycles: **18.55 s**, 3019 cycles/pixel | 989,235,270 cycles: 19.78 s, 3220 cycles/pixel |

Both CoreMark runs report "Correct operation validated" (crcfinal `0xbd59`). All Dhrystone
self-checks match. The Mandelbrot frame checksum is the same with and without the
predictor (`8e0610bd`).

CoreMark here is not a certified EEMBC score: it runs from on-chip memory with the 2019
compiler flags and the LHU workaround described below; the reporting fields printed by
CoreMark are in the log.

## Pipeline micro-benchmarks

100,000 iterations of hand-written assembly loops (`software/bench/suite/bench_main.c`).
Cycles per loop iteration, loop overhead (`addi` + `bnez`) included.

| Loop | Instructions | Predictor on | Predictor off |
|---|---|---|---|
| counted loop: `addi`, `bnez` (taken) | 2 | 6.00 | 9.00 |
| alternating branch T, N, T, N | 4.5 avg | 15.00 | 18.00 |
| random branch (16-bit LFSR) | 5.5 avg | 17.99 | 21.00 |
| `jal` to an empty function + `ret` | 4 | 12.00 | 21.00 |
| 8 dependent `add` | 10 | 30.00 | 33.00 |
| 8 independent `add` | 10 | 30.00 | 33.00 |
| 8 dependent `lw`, on-chip RAM | 10 | 54.00 | 57.00 |
| 8 independent `lw`, on-chip RAM | 10 | 54.00 | 57.00 |
| 8 `sw`, on-chip RAM | 10 | 30.00 | 33.00 |
| 8 dependent `lw`, SDRAM | 10 | 199.4 | 202.8 |
| 8 `sw`, SDRAM | 10 | 147.2 | 147.3 |
| 8 dependent `mul` | 10 | 30.00 | 33.00 |
| 8 dependent `div` | 10 | 102.00 | 105.00 |

Reading the table:

- **3 cycles per instruction** is the floor for everything. Most likely cause: the
  instruction master is a non-pipelined Avalon master (`maximumPendingReadTransactions 0`,
  `EV19_Core_hw.tcl`), so Fetch has one read in flight at a time and the on-chip ROM answers
  every 3 cycles (inferred from the configuration and these numbers, not observed with
  SignalTap). Dependent and independent ALU sequences take the same time; at this rate
  consecutive instructions are three stages apart, so this does not show whether the
  forwarding paths work.
- **Branches.** Without the predictor every taken control transfer costs 3 cycles (one lost
  fetch): +3 for each loop, +9 for call/return (`jal`, `ret`, loop branch). With it, a loop
  branch is free; the random branch loses 1.5 cycles per iteration (mispredicted half of the
  time) and so does the alternating one (a 2-bit saturating counter cannot track T/N/T/N).
- **Loads and stores.** Each loop has 8 memory instructions plus `addi` and the loop branch
  (3 cycles each, the branch free with the predictor on), so per access: a load costs
  (54 − 6) / 8 = **6 cycles** from on-chip RAM and (199.4 − 6) / 8 ≈ **24** from SDRAM; a
  store 3 and ≈ 18. The CPI column of the log averages over the whole loop.
- **MUL** is single-cycle; **DIV** is the fixed-latency multi-cycle divider, about 12 cycles.

## Errata check

`software/bench/errata` executes the suspicious instructions, hand-encoded so the compiler
workaround does not touch them:

| Test | Result | Expected | |
|---|---|---|---|
| `LBU` +1, `LH` +0, `LH` +2 | correct | | ok |
| `LHU` +0 (word-aligned) | `80017ffe` | `00007ffe` | wrong: whole word returned |
| `MULH`, `MULHU` | correct | | ok |
| `MULHSU(1, 0x80000000)` | `ffffffff` | `00000000` | wrong: computed as signed × signed |
| `LHU` +2 (not word-aligned) | | `00008001` | **the core stalls** |

Cause, from the RTL: entry 14 (LHU) of `hardware/Bloques/Decode/ControlStore.vhd` uses
`MEM_SIZE_WORD`, and entry 39 (MULHSU) selects `ALU_MULH`. The 2019 firmware contains no
`LHU` and no `MULHSU`. The benchmarks are compiled through `software/bench/lhu_workaround.py`,
which rewrites each `lhu rd, off(rs)` as `lh rd, off(rs)` + `slli rd, rd, 16` +
`srli rd, rd, 16`; CoreMark needed it in 44 places.

## Timing analysis

`hardware/EV19_RISCV.sdc` (added in 2026) constrains the 50 MHz input clock and derives the
PLL clocks. Quartus Prime Lite 18.1 Timing Analyzer, system clock (`pll|clk[0]`, 50 MHz):

| Corner | Fmax | Setup slack at 50 MHz |
|---|---|---|
| Slow 1200 mV 85 °C | 37.07 MHz | −6.979 ns |
| Slow 1200 mV 0 °C | 41.23 MHz | |
| Fast 1200 mV 0 °C | | +4.491 ns |

The failing paths start at `ExPipelineReg|Rd_ME` / `DePipelineReg|Rs1_EX` (forwarding
comparison), go through the forwarding muxes and the address adder in Execute, and end in the
SDRAM controller's input FIFO across the Avalon interconnect, all in one cycle, because loads
and stores are issued from Execute. Full summaries: [`../quartus-2026/`](../quartus-2026/).
