# experiments/

Side projects from May–June 2019, kept as found. They were stepping stones towards the
final SoC and are not part of the build.

| Folder | Date | What it was for |
|---|---|---|
| `bus-interface-tests/` | 2019-05 | standalone Quartus project to learn the Avalon-MM bus and the SDRAM controller before connecting the core to them (`SDRAM_Test*.vhd`, a test top level, LED tests) |
| `fetch-prediction/` | 2019-06 | the branch predictor developed on its own, with ModelSim testbenches for the BHT, the BTB and the combined fetch-prediction block; it was then copied into `hardware/Bloques/PCGen/` |
| `vga/` | 2019-06 | first VGA output with the University Program video cores and a character buffer, the basis of `hardware/VGASubsystem.qsys` |
| `adc-demo/` | 2019-06 | C test that reads the DE0-Nano ADC and shows the value on the LEDs, written against the Intel University Program driver API |
| `bootloader-wip/` | 2019-06 | unfinished draft of a serial (RS-232) bootloader that would load programs into memory without recompiling the FPGA; never completed (in 2026 programs are loaded over JTAG instead, see `tools/program-memories.tcl`) |

The `output_files/*.summary` files are the Quartus reports of those projects as built in 2019.
