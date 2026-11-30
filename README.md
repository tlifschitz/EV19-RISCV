# EV19 — a pipelined RISC-V soft core on an FPGA

[![CI](https://github.com/tlifschitz/EV19-RISCV/actions/workflows/ci.yml/badge.svg)](https://github.com/tlifschitz/EV19-RISCV/actions/workflows/ci.yml)

<p align="center">
  <img src="docs/images/mandelbrot-1.jpg" width="640" alt="Interactive Mandelbrot rendered by the EV19 core on a VGA monitor"/>
  <br/><em>The EV19 core rendering the Mandelbrot set in fixed point, on a DE0-Nano driving a VGA monitor (2019).</em>
</p>

EV19 is a 32-bit **RV32IM** processor designed from scratch by a team of seven students for
*22.15 Electrónica V* (computer architecture) at ITBA, Buenos Aires, in the first half of 2019.
It runs at **50 MHz** on an Intel Cyclone IV FPGA (Terasic DE0-Nano) inside a small
System-on-Chip with SDRAM, VGA video and the usual peripherals, and runs C programs
compiled with GCC.

**Highlights**

- A real ISA instead of the course's teaching architecture: RV32IM, a 5-stage pipeline with
  forwarding and a dynamic branch predictor, designed from scratch in one semester.
- Graded 11 out of 10, and awarded a prize at the ITBA electronics fair.
- Measured on the board in 2026: **0.90 CoreMark/MHz**, 0.42 DMIPS/MHz; the branch
  predictor adds 7.7 % on CoreMark.
- Official RISC-V architectural tests: **35 of 39** pass on the hardware, and each of the
  four failures is traced to its root cause in the RTL.
- Built in 2019, before AI coding assistants existed: every block was designed, simulated
  and debugged by hand, over many long nights.
- Reproducible: the 2019 firmware images rebuild **word for word** from source with the
  original compiler, checked in CI on every push; the FPGA image builds from the command line.

| | |
|---|---|
| ISA | RV32I base + M extension (multiply/divide) |
| Pipeline | classic 5 stages (IF, ID, EX, MEM, WB), forwarding + hazard unit |
| Branch prediction | dynamic 2-bit BHT + tagged branch target buffer |
| Control | decoder + 45-entry × 18-bit control store (one control word per instruction) |
| Clock | 50 MHz on the board; 37 MHz worst-case by static timing analysis (see [Measurements](#measurements-2026)) |
| FPGA | Cyclone IV E `EP4CE22F17C6`, ~10.3 k LEs (46 %) for the whole SoC |
| SoC | Platform Designer / Avalon: on-chip ROM + RAM, 32 MiB SDRAM, VGA 640×480, PS/2 keyboard, ADC, timer, performance counters, JTAG UART |
| Software | GCC 8.1 (2019) or GCC 14, bare-metal C, small HAL, fixed-point math |
| Hardware | custom PCBs (Altium) for the VGA DAC and board connections |

> **About this repository.** This is the original 2019 university project, revived in 2026.
> The design is untouched; the history was imported from the original archive so the
> evolution of the core (alpha → beta → … → final delivery) is visible, and the 2026 work
> only adds what is needed to rebuild and run it today. See [Project history](#project-history).

### My role

The course assignment was to implement a fictional microarchitecture
defined by the teaching staff; I proposed building a RISC-V core instead, because I thought
a real ISA would be far more enriching. RISC-V has since become very popular, which is a
large part of why I am proud of this project.
I led the team, split the work into blocks and read many papers along the way. The branch
predictor was my idea, after more reading on dynamic branch prediction.
In 2026 I revived the project: reproducible toolchain and builds, CI, bring-up on the board,
benchmarks, architectural tests, and this documentation.

---

## Architecture

<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/pipeline-dark.svg">
  <img src="docs/images/diagrams/pipeline-light.svg" width="900" alt="EV19 five-stage pipeline overview"/>
</picture>
<br/><sub>Overview redrawn in 2026 from the VHDL. The full 2019 datapath, with every signal, is in
<a href="docs/images/EV19%20RISC-V%20Microarchitecture.png">docs/images</a>.</sub>
</p>

- **Fetch** selects the next PC among PC+4, a predicted target, a redirect from Execute,
  a stall (hold) and reset. A small *cancel-fetch* state machine discards an in-flight
  instruction-memory request when a branch redirects the PC before memory has answered.
- **Decode** maps opcode/funct3/funct7 to an index 0–44 that addresses the **control store**;
  the 18-bit control word travels down the pipeline and drives every later stage.
  The register file and the immediate generator also live here.
- **Execute** computes every ALU result in parallel and selects one; resolves branches with
  its own comparators and adder; and issues data-memory requests one stage early (loads and
  stores leave from EX, not MEM), saving a cycle per access.
  The divider was first combinational and capped the clock at ~10 MHz; it was replaced by a
  fixed-latency multi-cycle divider that stalls the front of the pipeline.
- **Memory** aligns and sign/zero-extends loaded bytes and half-words.
- **Write-back** selects ALU result or memory data.
- **Hazard & forwarding unit**: forwards from MEM/WB, stalls on load-use, on data-memory
  latency (while the Avalon bus holds the request, e.g. for the SDRAM) and on long
  instructions, and flushes IF/ID on a mispredicted branch.

**Branch predictor.** A 2-bit branch history table (4 states, 4 PCs per line, untagged) plus a
tagged branch target buffer, both read in Fetch and updated from Execute. Conditional branches
update both; jumps only the BTB.

<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/branch-predictor-dark.svg">
  <img src="docs/images/diagrams/branch-predictor-light.svg" width="620" alt="Branch prediction unit"/>
</picture>
</p>

## System on Chip

<p align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/soc-dark.svg">
  <img src="docs/images/diagrams/soc-light.svg" width="860" alt="EV19 System on Chip"/>
</picture>
</p>

The core is packaged as a Platform Designer component (`hardware/EV19_Core_hw.tcl`) with
separate instruction and data Avalon-MM masters (Harvard: the instruction master only sees the
ROM). The video path is a chain of Intel University Program cores: a DMA reads the frame buffer
from SDRAM, the pixels are resampled and cross into the 25 MHz pixel clock, and a resistor-DAC
board (`pcb/`) turns the 4-bit-per-channel output into VGA levels. The 2019 delivery also
overlaid a character buffer on the image; it was taken out of the video path after the delivery.
The system file also lists a system ID, a PIO for the LEDs, and accelerometer, I²C, SPI,
RS-232 and PS/2-mouse cores, all disabled (`enabled="0"` in `EV19_SoC.qsys`), so they are
neither generated nor synthesised. The LEDs are driven by the team's own `MyGPIO` component.

| Address | Region |
|---|---|
| `0x0000_0000` | instruction ROM, 20 KiB (on-chip) |
| `0x0100_1000` | peripherals: LEDs, switches, buttons, PLL, ADC, timer, performance counters, PS/2 keyboard, JTAG UART |
| `0x0200_0000` | data RAM, 4 KiB (on-chip): `.data`, `.bss`, stack |
| `0x0300_A000` | video: pixel-buffer DMA control; `0x0300_B000` RGB resampler; `0x0300_C000` fractal generator (unfinished custom IP) |
| `0x0400_0000` | SDRAM, 32 MiB (frame buffers at `0x0500_0000`) |

Exact addresses are in `hardware/EV19_SoC.qsys`; the ones the firmware uses are defined in
[`software/src/HAL/EV19_Peripherals.h`](software/src/HAL/EV19_Peripherals.h).

---

## Repository layout

```
hardware/        Quartus Prime 18.1 project (VHDL + block diagrams, Platform Designer systems);
                 guide to the files in hardware/README.md
  testbenches/   the 2019 ModelSim testbench and scripts, and how to run them today
  Bloques/       the core, one folder per pipeline stage; VHDL(simulacion)/ holds the
                 VHDL versions of the block diagrams that are actually synthesised
software/
  src/           firmware: interactive Mandelbrot, oscilloscope, ASCII fluid simulation,
                 HAL, startup code and linker script; libfixmath and libmemory
                 (third-party, see NOTICE)
  asm-tests/     the first hand-assembled test programs (June 2019)
  matlab/        fixed-point Mandelbrot prototypes
  bench/         2026: CoreMark, Dhrystone, pipeline micro-benchmarks, errata checks
  arch-test/     2026: runs riscv-arch-test on the board over JTAG
  Makefile
tools/           toolchain installer, ELF→MIF converter, JTAG memory loader,
                 Python pipeline simulator (2019)
pcb/             Altium projects: VGA DAC adapter, pin bridge, BNC board
docs/            original report (Spanish), design notes, 2019 diagrams, photos;
                 diagrams/ generates the README diagrams
experiments/     2019 side projects: SDRAM/Avalon tests, VGA, predictor, ADC, bootloader draft
```

## Building the software

Works on **Windows (Git Bash)**, **Linux** and **macOS**. Nothing is installed system-wide:
the compiler goes into `.toolchain/` inside the repository.

```bash
git clone https://github.com/tlifschitz/EV19-RISCV.git && cd EV19-RISCV
tools/setup-toolchain.sh          # downloads the exact 2019 compiler (GCC 8.1.0-2-20181019)
source .toolchain/env.sh          # on Windows this also adds a portable GNU make
make -C software
```

Output in `software/build/`: `ev19.elf`, the disassembly `ev19.lst`, and the two memory
images `ROM.mif` (code) and `RAM.mif` (initialised data).

**Reproducibility check.** With the 2019 compiler, `ROM.mif` and `RAM.mif` come out
*identical, word for word,* to the images the team built on 2019-07-26. Those were copied
in 2026 from the original project archive into
[`docs/results/firmware-2019/`](docs/results/firmware-2019/) (origin and SHA-256 there).
`tools/elf2mif.py` replaces the lost `hex2mif.exe`. To check it yourself:
```bash
make -C software check-2019
```
CI runs this check on Linux and Windows on every push, together with the GCC 14 build
(Linux, macOS), the benchmark and architectural-test builds, and a check that the 2019
design files are unchanged since the last imported snapshot.

On Apple Silicon or ARM Linux, where the 2018 binaries do not run, use a current compiler:
`tools/setup-toolchain.sh modern` (xPack GCC 14.3). It builds and fits in memory, but the
code differs from 2019 and has not been tested on the board yet.

Requirements: `bash`, `curl`, `tar`/`unzip`, Python ≥ 3.6. On Windows, Git for Windows
provides all of them except Python.

## Running it on the board

Verified on a DE0-Nano in November 2026, with the bitstream and firmware built as described here.

1. Install **Quartus Prime Lite 18.1.0** (free) with Cyclone IV support, then the
   **Intel FPGA University Program IP 18.1** into the same folder (it provides the video,
   PS/2 and ADC cores), and the USB-Blaster driver
   (`<quartus>/drivers/usb-blaster`).
2. Build the FPGA image (about 7 minutes; the Platform Designer system is generated as part
   of the compile) and load it over JTAG:
   ```bash
   make -C software                  # the ROM/RAM images are baked into the bitstream
   tools/build-hardware.sh           # compile
   tools/build-hardware.sh program   # configure the FPGA (volatile)
   ```
   Close `nios2-terminal` before programming: it holds the JTAG cable.
   The GUI works too: open `hardware/EV19_RISCV.qpf` and compile. The 2026 build uses
   about 10.2 k LEs (46 %); reports in [`docs/results/`](docs/results/), next to the 2019 ones.
3. Talk to it over the JTAG UART:
   ```bash
   nios2-terminal                    # in <quartus>/bin64
   ```
   ```
   ------------- Interactive Mandelbrot -------------
   Computing
   ```
   The image goes to the VGA output; the console drives it:
   `w a s d` move / pan · `z` / `x` zoom in / out · `e`, move, `Enter` zoom into a region ·
   `r` reset view · `c` type coordinates.
4. Load a different program without recompiling the FPGA. The on-chip ROM and RAM are
   rewritten over JTAG with the In-System Memory Content Editor (a few seconds); press
   KEY0 afterwards to restart the core.
   ```bash
   make -C software program          # needs quartus_stp, also in <quartus>/bin64
   ```

| Board control | Function |
|---|---|
| KEY0 | system reset |
| DIP switch **4** (`SW[3]`) | branch predictor: **OFF position = predictor enabled**, ON = disabled (the switch pulls the line low when ON) |
| KEY1, DIP switches 1–3 (`SW[0..2]`) | general-purpose inputs (button and switch PIOs) |
| LED0–7 | general-purpose output (`0x0100_1000`); the Mandelbrot demo does not use it |

## Results (2019)

- Runs the RV32IM user-level instruction set and C code compiled with GCC, at 50 MHz.
- Demos: Fibonacci (iterative and recursive), interactive Mandelbrot in fixed point,
  ADC readings on the LEDs, a VGA oscilloscope, and an ASCII fluid simulation ported from
  Yusuke Endoh's IOCCC 2012 entry (see NOTICE).
- Graded **11 out of 10** by Prof. Andrés Rodríguez: full marks plus one bonus point
  toward the course's final average.
- Shown at the ITBA electronics fair (July 19–20, 2019), where it won a prize from Festo.

## Behind the scenes (2019)

Seven students, one semester, no AI assistants. The team's chat and the file timestamps in
the original archive tell the rest:

| | |
|---|---|
| **April 19** | RV32I chosen over RV32E ("la I es más estándar"); multiply and divide left for later |
| **April 20, 23:33** | a first prototype already adds two registers, and now runs pipelined. Santi: *"Ya es todo un micro 😭 crecen rápido"* (it's a whole micro now, they grow up so fast) |
| **May 23, 05:42** | first pipeline blocks and a simulation transcript, saved at dawn |
| **May 25, 23:00** | first version of *Como simular.doc*, the team's simulation guide |
| **May 26, 22:07** | first run on the FPGA |
| **May 28, 21:55** | first image on a VGA monitor. Seba: *"Habemus vga"* |
| **May 31, 02:41** | forwarding & hazard unit and the testbench, both saved after 2:30 am |
| **June 1, 17:34** | first program executed on the board: *"Anoten 1ro de junio como el día que nació"* (write down June 1st as the day it was born) |
| **June 3, 00:46 → 02:33** | the three PCBs saved in Altium, one after another |
| **June 4** | mid-term presentation, after a night that ended at 06:33 |
| **June 22 → 23** | a 7.5-hour ModelSim session, 18:54 to 02:26; the predictor is fixed, and at 01:04 Maxi: *"al div con pipeline le di 10 ciclos y va joya a 50mhz"* (gave the divider a 10-stage pipeline and it runs fine at 50 MHz) |
| **July 2, 03:14** | final report finished; the delivered bitstream had been compiled at 23:24 |
| **July 8, 01:18** | the Mandelbrot demo works on the board |
| **July 10, 05:47** | a `malloc` added for the ASCII fluid simulation, before sunrise; the fair poster finished at 02:25 |
| **July 19–20** | ITBA electronics fair: the core wins a Festo prize |

<p align="center">
  <img src="docs/images/first-vga-2019-05-28.jpg" width="420" alt="First VGA test pattern in the ITBA lab"/> <img src="docs/images/first-mandelbrot-2019-07-08.jpg" width="420" alt="First Mandelbrot rendered by the core"/>
  <br/><em>"Habemus vga": the first image on a monitor, May 28, 21:55 (left). The Mandelbrot working for the first time, July 8, 01:18 (right).</em>
</p>

<p align="center">
  <img src="docs/images/feria-itba-1.jpg" width="420"/> <img src="docs/images/mandelbrot-2.jpg" width="420"/>
  <br/><em>ITBA electronics fair, July 2019.</em>
</p>

The simulation guide answers its own FAQ with the team's humour intact ("¿Y si tengo que
modificar algo del proyecto se rompe todo? Depende que modifiques…"). It is still in
`hardware/`, next to the scripts it describes ([`hardware/testbenches/`](hardware/testbenches/)).

## Measurements (2026)

Measured on the DE0-Nano with the unmodified 2019 hardware, using the SoC's performance
counter (the core has no cycle CSR). Benchmarks, method and raw console logs:
[`docs/results/benchmarks-2026/`](docs/results/benchmarks-2026/); to rebuild and run them,
`make -C software/bench` and `make -C software/bench program APP=<suite|coremark|errata>`.

| Benchmark | Predictor on | Predictor off | Gain |
|---|---|---|---|
| CoreMark (2K performance run, validated) | **0.90 CoreMark/MHz** (45.2 at 50 MHz) | 0.84 /MHz | 7.7 % |
| Dhrystone 2.2 | **0.417 DMIPS/MHz** (20.9 DMIPS) | 0.398 /MHz | 4.8 % |
| Mandelbrot 640×480, 2019 renderer | **18.5 s** (3019 cycles/pixel) | 19.8 s | 6.7 % |

ISA conformance: riscv-arch-test 2.7.4, **35 of 39** runnable RV32I/RV32M tests pass; the
failures are `DIV`, `REM`, `MULHSU` and `LHU` (see [Known limitations](#known-limitations)).

What the numbers show:

- **CPI is 3, not 1.** Straight-line code, dependent or not, runs at 3 cycles per
  instruction. The most likely cause is the fetch: the instruction master is a
  non-pipelined Avalon master (`maximumPendingReadTransactions 0` in `EV19_Core_hw.tcl`), so
  Fetch issues one read, waits for it, then issues the next, and the on-chip ROM delivers
  one instruction every 3 cycles. (Inferred from the configuration and the measurements; not
  yet observed with SignalTap.) The pipeline itself does better: the team's 2019 testbench,
  run again on the June 2019 core, shows it fetching one instruction per cycle, taken
  branches included ([`hardware/testbenches/`](hardware/testbenches/)); the 3-cycle fetch
  arrived with the Platform Designer integration. Dependent and independent ALU sequences take the same time,
  but at this rate consecutive instructions are three stages apart, so the measurement
  cannot show whether the forwarding paths work.
  A load costs 6 cycles from on-chip RAM and ~24 from SDRAM; a store 3 and ~18.
- **The branch predictor works.** Without it every taken branch or jump costs 3 extra cycles
  (one lost fetch); with it a regular loop branch costs nothing, a 50 % random branch
  1.5 cycles on average, and an alternating T/N branch also 1.5 (a 2-bit counter cannot
  follow that pattern).
- **Timing.** With constraints added in 2026 (`hardware/EV19_RISCV.sdc`), static timing
  analysis gives 37.1 MHz for the system clock at the slow 85 °C corner (41.2 MHz at 0 °C)
  and meets 50 MHz only at the fast corner. The critical path runs from the EX/ME register
  through the forwarding comparators and muxes, the address adder and the Avalon interconnect
  into the SDRAM controller in a single cycle: the price of issuing loads and stores from
  Execute. 50 MHz works on the bench at room temperature, without guard band.

## Known limitations

Documented as found in 2026; the historical design is left unchanged.

- Not implemented: `FENCE`, `ECALL`, `EBREAK`, CSRs, interrupts and exceptions
  (listed as future work in the 2019 report). There is no illegal-instruction detection
  either: for an unknown opcode `InstDecoder.vhd` leaves the control-store index
  unassigned, Quartus infers a latch, and the instruction executes with the previous
  instruction's control word (this is also why the `fence` test passes).
- Instruction bugs, **confirmed on the board** with the official RISC-V architectural tests
  (riscv-arch-test 2.7.4: 35 of the 39 RV32I/RV32M tests that fit in on-chip memory pass,
  see [`docs/results/arch-test-2026/`](docs/results/arch-test-2026/)):
  - `DIV` / `REM` (signed) implement Euclidean division (remainder always ≥ 0) instead of
    truncation toward zero, so results differ when the dividend is negative (`-5 / 2` gives
    −3, `-257 % 32` gives 31, `-17 % -5` gives 3), and a negative number divided by zero
    gives 0 instead of −1. The signed `LPM_DIVIDE` was generated with "always return a
    positive remainder" (`LPM_REMAINDERPOSITIVE=TRUE`). `DIVU` / `REMU` are correct.
  - `LHU` is encoded in the control store with word size instead of half-word: it returns
    the whole word when the address is word-aligned and **stalls the core** when it is not.
  - `MULHSU` uses the signed×signed multiplier (returns what `MULH` would).

  None of them appears in the 2019 firmware. The 2026 benchmarks avoid them: `LHU` is
  rewritten by a build-time workaround, and their divisions have non-negative operands.
- The branch and `jal` architectural tests need up to ~225 KB of code and cannot run from
  the 20 KiB instruction ROM; branches are covered by the firmware, the benchmarks and the
  `jalr` test only.
- The BHT (`Bloques/PCGen/BHT.vhd`) is declared with 64 rows but indexed with 8 PC bits.
  Quartus implements it as a 64-word RAM and keeps the low 6 bits of the index (synthesis
  report, RAM summary), so the table aliases every 1 KiB of code; an RTL simulator stops
  on the out-of-range index instead. Affects prediction accuracy only.
- 50 MHz is above the worst-case Fmax (see [Measurements](#measurements-2026)).

## Looking back

What I would do differently, seen from 2026:

- **Verify from day one.** The official RISC-V test suites were available in 2019 and we
  never ran them. We simulated our own programs in ModelSim and read the waveforms, then
  ran the demos on the board, but nothing compared the results against the specification.
  Running the suites every time the core changed would have caught the `DIV`/`REM`,
  `MULHSU` and `LHU` bugs before the delivery, not seven years later.
- **Benchmark more thoroughly.** We judged the core by the demos running at 50 MHz. Measuring
  CPI, memory latency and the predictor's gain while designing would have shown where the
  cycles actually go: for example, that the instruction fetch most likely holds the core
  at 3 cycles per instruction.

## Project history

The git history replays the original project folders. Author dates are when the work was
done; every imported commit says so in its message. The imported commits carry my name
because I did the import; the work in them is the whole team's (see [Team](#team)).

| Date | Milestone |
|---|---|
| 2019-05-26 | *alpha*: first 5-stage pipeline, drawn as Quartus block diagrams; Python pipeline simulator |
| 2019-05 → 06 | *beta → dzeta*: hazards, memory interface, first assembly programs, VGA |
| 2019-06-06 | branch predictor integrated |
| 2019-06-23 | predictor working, multi-cycle divider, 50 MHz |
| 2019-07-02 | **final delivery**, tag [`v2019-delivery`](../../tree/v2019-delivery); report in `docs/report/` |
| 2019-07 | ITBA fair; interactive Mandelbrot, oscilloscope, custom IP |
| 2020-08 | first public write-up, tag [`v2020-public`](../../tree/v2020-public) |
| 2026 | revival: reproducible toolchain and build, documentation |

## Team

Designed and built in 2019 by
**Maximiliano Zitelli, Diego Juarez, Tobías Lifschitz, Santiago Ivulich, Sebastián Milhas,
Marcos Brito Devoto and Juan Ignacio Domínguez**,
supervised by Andrés Rodríguez and Pablo Wundes (ITBA, 22.15 Electrónica V).

Third-party code: [libfixmath](https://github.com/PetteriAimonen/libfixmath) (MIT) in
`software/src/libfixmath/`, and [libmemory](https://github.com/embeddedartistry/libmemory)
by Embedded Artistry (MIT), which provides `malloc`, in `software/src/libmemory/`.
`software/src/FluidASCII.c` is a port of Yusuke Endoh's "Most complex ASCII fluid"
(IOCCC 2012), via [davidedc's de-obfuscated version](https://github.com/davidedc/Ascii-fluid-simulation-deobfuscated).

## License

[MIT](LICENSE). Not covered: the third-party libraries above, Intel-generated IP wrappers
and Platform Designer output, which keep their own terms; see [NOTICE](NOTICE). CoreMark,
Dhrystone and riscv-arch-test are downloaded at build time under their own licenses.
