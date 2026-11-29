# EV19 RISC-V firmware build.
#
#   make            build build/ev19.elf + ROM.mif / RAM.mif
#   make program    load ROM.mif / RAM.mif into the running FPGA over JTAG
#                   (In-System Memory Content Editor; no FPGA recompile needed)
#   make clean
#
# Toolchain: run tools/setup-toolchain.sh once; it writes ../.toolchain/toolchain.mk
# which sets CROSS. Otherwise put riscv-none-embed-gcc (or set CROSS=...) on PATH.
#
# Compiler flags are the ones the 2019 Eclipse project used (GNU MCU Eclipse
# RISC-V plugin, Debug configuration), so the output matches the original build.

-include ../.toolchain/toolchain.mk
CROSS  ?= riscv-none-embed-
CC      = $(CROSS)gcc
SIZE    = $(CROSS)size
OBJDUMP = $(CROSS)objdump
PYTHON ?= $(shell command -v python3 2>/dev/null || command -v python)
QUARTUS_STP ?= quartus_stp

BUILD  := build
TARGET := $(BUILD)/ev19

# Same source folders the Eclipse project compiled, in the same link order
# (it affects where functions land in ROM; with this order the output is
# identical to the 2019 build).
SRC_DIRS := src/libmemory/src src/libfixmath src/HAL src
C_SRCS   := $(foreach d,$(SRC_DIRS),$(sort $(wildcard $(d)/*.c)))
S_SRCS   := $(wildcard src/*.S)
OBJS     := $(patsubst src/%,$(BUILD)/%,$(C_SRCS:.c=.o) $(S_SRCS:.S=.o))

INCLUDES := -Isrc/libfixmath -Isrc/libmemory/include -Isrc/libmemory/dependencies/lib/linkedlist

ARCH   := -march=rv32im -mabi=ilp32 -msmall-data-limit=8 -mstrict-align -mno-save-restore
COMMON := $(ARCH) -O3 -fmessage-length=0 -fsigned-char -ffunction-sections -fdata-sections -Wall
CFLAGS := $(COMMON) $(INCLUDES) -std=gnu11 -MMD -MP
# GCC 14 turned some old C warnings into errors. The 2019 sources rely on two
# implicit declarations; keep them as warnings (as in GCC 8) instead of editing
# the historical code.
ifeq ($(TOOLCHAIN_FLAVOUR),modern)
CFLAGS += -Wno-error=implicit-function-declaration -Wno-error=int-conversion \
          -Wno-error=incompatible-pointer-types
endif
ASFLAGS:= $(COMMON) -x assembler-with-cpp -MMD -MP
LDFLAGS:= $(COMMON) -T src/linkerScript.ld -nostartfiles -Xlinker --gc-sections \
          -Wl,-Map,$(TARGET).map --specs=nosys.specs

# On-chip memories of the SoC (hardware/EV19_SoC.qsys), in 32-bit words.
ROM_BASE  := 0x00000000
ROM_WORDS := 5120   # 20 KiB
RAM_BASE  := 0x02000000
RAM_WORDS := 1024   #  4 KiB

.PHONY: all program clean check-2019
all: $(BUILD)/ROM.mif $(BUILD)/RAM.mif $(TARGET).lst
	@$(SIZE) --format=berkeley $(TARGET).elf

$(BUILD)/%.o: src/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c -o $@ $<

$(BUILD)/%.o: src/%.S
	@mkdir -p $(dir $@)
	$(CC) $(ASFLAGS) -c -o $@ $<

$(TARGET).elf: $(OBJS) src/linkerScript.ld
	$(CC) $(LDFLAGS) -o $@ $(OBJS)

$(TARGET).lst: $(TARGET).elf
	$(OBJDUMP) --source --all-headers --demangle --disassemble --line-numbers $< > $@

# .text lives in ROM; .data/.rodata/.sdata live directly in RAM (they are not
# copied from ROM at boot), so each memory gets its own image.
$(BUILD)/ROM.mif: $(TARGET).elf
	$(PYTHON) ../tools/elf2mif.py $< $@ --sections .text --base $(ROM_BASE) --depth $(ROM_WORDS)

$(BUILD)/RAM.mif: $(TARGET).elf
	$(PYTHON) ../tools/elf2mif.py $< $@ --sections .data --base $(RAM_BASE) --depth $(RAM_WORDS)

# Reproducibility check: with the 2019 compiler the images must match the ones
# built on 2019-07-26 (docs/results/firmware-2019) word for word, and the
# firmware must not use the instructions that are broken in the core.
REF_2019 := ../docs/results/firmware-2019
BROKEN   := div|rem|mulhsu|lhu
check-2019: $(BUILD)/ROM.mif $(BUILD)/RAM.mif $(TARGET).lst
	@test "$(TOOLCHAIN_FLAVOUR)" = 2019 || { echo "check-2019 needs the 2019 compiler: tools/setup-toolchain.sh 2019" >&2; exit 1; }
	$(PYTHON) ../tools/mif_compare.py $(BUILD)/ROM.mif $(REF_2019)/ROM.mif
	$(PYTHON) ../tools/mif_compare.py $(BUILD)/RAM.mif $(REF_2019)/RAM.mif
	@n=$$(grep -cE '^ +[0-9a-f]+:\s+[0-9a-f]+\s+($(BROKEN))\s' $(TARGET).lst || true); 	  echo "instructions with known hardware bugs ($(BROKEN)): $$n"; test "$$n" = 0

program: $(BUILD)/ROM.mif $(BUILD)/RAM.mif
	cd $(BUILD) && $(QUARTUS_STP) -t ../../tools/program-memories.tcl

clean:
	rm -rf $(BUILD)

-include $(OBJS:.o=.d)
