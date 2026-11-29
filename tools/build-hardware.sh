#!/usr/bin/env bash
# Builds the FPGA image from the command line, without opening the GUI.
#
#   tools/build-hardware.sh            compile (Platform Designer generation included)
#   tools/build-hardware.sh program    also download the .sof to the DE0-Nano
#
# Needs Quartus Prime Lite 18.1 with Cyclone IV support and the Intel FPGA
# University Program IP 18.1 installed into the same folder. QUARTUS_ROOTDIR
# (or the default C:/intelFPGA_lite/18.1/quartus, /opt/intelFPGA_lite/...,
# ~/intelFPGA_lite/...) is used to find the tools.
#
# The on-chip ROM and RAM are initialised from hardware/ROM.mif and RAM.mif,
# copied from the firmware build (software/build). Run `make -C software` first;
# later programs can be loaded without recompiling (`make -C software program`).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HW="$ROOT/hardware"
REV=EV19_RISCV

find_quartus() {
  local c
  for c in "${QUARTUS_ROOTDIR:-}" /c/intelFPGA_lite/18.1/quartus \
           /opt/intelFPGA_lite/18.1/quartus "$HOME/intelFPGA_lite/18.1/quartus"; do
    [ -n "$c" ] && [ -d "$c" ] && { echo "$c"; return; }
  done
  echo "Quartus 18.1 not found; set QUARTUS_ROOTDIR" >&2; exit 1
}
Q="$(find_quartus)"
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) QBIN="$Q/bin64"; EXE=.exe ;; *) QBIN="$Q/bin"; EXE= ;; esac
QUARTUS_SH="$QBIN/quartus_sh$EXE"
QUARTUS_PGM="$QBIN/quartus_pgm$EXE"
"$QUARTUS_SH" --version | grep -q "18\.1" || echo "warning: not Quartus 18.1, results may differ" >&2

# 1. Memory initialisation files
for m in ROM RAM; do
  src="$ROOT/software/build/$m.mif"
  [ -f "$src" ] || { echo "$src missing: run 'make -C software' first" >&2; exit 1; }
  cp "$src" "$HW/$m.mif"
done

cd "$HW"
# 2. Full compilation. The project lists EV19_SoC.qsys, so Quartus generates the
#    Platform Designer system (and its VGASubsystem child) into db/ip by itself.
"$QUARTUS_SH" --flow compile "$REV" -c "$REV"

SOF="$HW/Output Files/$REV.sof"
echo
echo "FPGA image: $SOF"
grep -E "Total logic elements|Total memory bits|Total PLLs" "Output Files/$REV.fit.summary" || true

# 3. Optional: configure the FPGA over the USB-Blaster (volatile, lost on power-off)
if [ "${1:-}" = program ]; then
  "$QUARTUS_PGM" -m jtag -o "p;Output Files/$REV.sof@1"
fi
