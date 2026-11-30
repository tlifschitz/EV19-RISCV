# testbenches/ — how the core was simulated in 2019

`CoreTestBench.vhd` is the team's 2019 testbench for the core alone. `modelsim-2019/`
holds the ModelSim scripts that ran it (`simulate.do`, `wave.do`), copied in 2026 from the
original archive (snapshot of 2019-06-23); they had been left out of the history with the
rest of `simulation/`. `../Como simular.doc` is the team's original guide, in Spanish; this
file is a translation and summary, plus what was found when running it again in 2026.

## The testbench

- Instantiates `Core` only (no SoC) and models both memories in VHDL: an instruction ROM
  that answers in the same cycle, and a data RAM that answers after 5 cycles, roughly like
  the SDRAM.
- The program is written into the testbench as hex words (`instructionROM`). The active one
  is a LED counter with a delay loop; a commented-out one computes primes ("compilado en C").
  On start the ROM is also dumped to `Bloques/imem/imem.mif`.
- Stops after 7 consecutive NOPs or 3000 fetched instructions, and logs every data-memory
  access to `memoryOperations.txt`.
- Nothing is checked automatically: results were verified by reading the waveforms.

## The 2019 flow (from *Como simular.doc*)

ModelSim cannot simulate Quartus block diagrams (`.bdf`), and Quartus does not accept the
same block both as `.bdf` and as `.vhd`. So:

1. `bdf2vhd.cmd` exports every `.bdf` to VHDL, into `Bloques/VHDL(simulacion)/`.
2. In ModelSim, `cd` to `hardware/simulation/modelsim` and run `do simulate.do`. It defines
   commands: `com` compiles everything, `sim` starts the simulation and opens the waves,
   `updateROM` recompiles only the testbench after changing the program, `updateBDF`
   re-exports the diagrams and recompiles, `signals` reopens the wave window, `h` lists them.
3. `wave.do` holds the curated set of signals per pipeline stage; saving the wave window
   (Ctrl+S) updates it.

## Running it today

The testbench matches the core **up to 2019-06-23** (commit `c0d9e4e`). For the final
delivery the core's memory ports changed from the team's own `Ack` handshake to Avalon
`WaitRequest` (Platform Designer integration), and the testbench was not updated, so it
does not compile against the current `Core.vhd`. To run it on the June core with the
ModelSim Starter Edition that ships with Quartus Prime Lite 18.1:

```bash
git worktree add ../ev19-2019-06-23 c0d9e4e
cd ../ev19-2019-06-23/hardware
mkdir -p simulation/modelsim Bloques/imem
cp <this repo>/hardware/testbenches/modelsim-2019/*.do simulation/modelsim/
cd simulation/modelsim
vsim -do simulate.do        # then: com, sim
```

Batch mode, without the wave window:
`vsim -c -do "do simulate.do; com; vsim -t 1ps -L altera -L lpm -L sgate -L altera_mf -L altera_lnsim -L cycloneive -L rtl_work -L work CoreTestbench; run 30 us; quit -f"`.

Verified in November 2026: it compiles and runs unchanged (ModelSim Starter is slow,
about 5 minutes for 30 µs of simulated time).

## What it shows

Over the first 3000 cycles, the June core fetched **one instruction per cycle**: 2957 of
2961 consecutive fetches are one cycle apart, including the taken branch of the delay loop
(`addi` + `bltu`, 2 cycles per iteration, so the predictor hides the branch). The only
longer gaps are the multi-cycle `rem` (11 cycles) and the stores to the 5-cycle data
memory (7 and 11).

On the board today the same kind of code runs at 3 cycles per instruction (see
[`docs/results/benchmarks-2026/`](../../docs/results/benchmarks-2026/)). The testbench's
instruction memory is ideal, so this does not say what the June core achieved on the FPGA,
but it shows the pipeline itself sustains one instruction per cycle; the 3-cycle fetch came
with the Avalon instruction master of the Platform Designer integration.
