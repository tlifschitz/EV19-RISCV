# hardware/

Quartus Prime Lite 18.1 project for the Cyclone IV E `EP4CE22F17C6` (DE0-Nano). Open
`EV19_RISCV.qpf`, or build from the command line with `tools/build-hardware.sh` (see the
[main README](../README.md#running-it-on-the-board)). File and folder names are the 2019
ones, partly in Spanish.

| Path | What it is |
|---|---|
| `EV19_RISCV.qpf` / `.qsf` | the project; top-level entity `TopLevel` (`Bloques/TopLevel.bdf`) |
| `EV19_RISCV.sdc` | timing constraints, added in 2026 |
| `EV19_SoC.qsys` | the Platform Designer system: core, memories, SDRAM, peripherals, video |
| `VGASubsystem.qsys` | video pipeline (pixel DMA, resampler, dual-clock FIFO, VGA controller) |
| `EV19_Core_hw.tcl` | the core packaged as a Platform Designer component (two Avalon-MM masters) |
| `MyGPIO_hw.tcl`, `FratalGenerator_hw.tcl` | the team's own Avalon components: the LED GPIO and the fractal generator (unfinished) |
| `PinAssignment_*.qsf` | pin assignments (DE0-Nano, EV19 board) |
| `*_Dual_Core.*` | an experimental two-core system, not built by default |
| `ip/` | the character-buffer system (out of the video path since July 2019) |
| `stp1.stp` | SignalTap configuration used for debugging in 2019 |
| `testbenches/`, `Como simular.doc` | the 2019 core testbench, its ModelSim scripts and the team's guide (Spanish); see [`testbenches/README.md`](testbenches/README.md) |
| `bdf2vhd.cmd` | regenerates `Bloques/VHDL(simulacion)/` from the block diagrams |

## Bloques/ — the core

One folder per pipeline stage. Most stages were drawn as Quartus block diagrams (`.bdf`),
with the logic inside written in VHDL; each `.bsf` is the symbol of a block.

| Folder / file | Contents |
|---|---|
| `TopLevel.bdf` | board top level: the SoC, clocks, reset, pins |
| `Core.bdf` | the five stages wired together, plus the forwarding & hazard unit |
| `PCGen/` | next-PC selection and the branch predictor: `BHT.vhd`, `BTB.vhd`, `FetchPrediction` |
| `Fetch/` | PC register, reset vector, IF/ID pipeline register |
| `Decode/` | `InstDecoder.vhd` (instruction → control-store index), `ControlStore.vhd` (45 control words), `RegisterFile.vhd`, `immGenerator.vhd`; the spreadsheet is the 2019 encoding table |
| `Execute/` | ALU, shifter, branch unit, `LongInstruction` (multi-cycle divider), byte enables |
| `Memory/`, `Writeback/` | load alignment and sign extension, write-back mux |
| `ForwardingHazardUnit.vhd` | forwarding, load-use and memory stalls, flushes |
| `EV19_Types.vhd`, `EV19_Constants.vhd`, `EV19_ISA.vhd` | shared packages (control-word fields, opcodes) |
| `IP/` | Quartus IP Catalog wrappers: adders, comparators, muxes, multipliers, dividers |
| `VHDL(simulacion)/` | VHDL exported from the `.bdf` diagrams by `bdf2vhd.cmd`; these are the files the project synthesises (and that ModelSim can simulate) |
| `FractalGenerator.vhd`, `MyGpio.vhd` | the custom Avalon components |

The core and these files are the 2019 design, unchanged: CI checks them against the
`v2020-public` tag.
