# EV19 benchmarks (2026). Each program is a pair of ROM/RAM images:
#
#   suite     pipeline micro-benchmarks, the 2019 Mandelbrot renderer, Dhrystone
#   coremark  EEMBC CoreMark
#   errata    checks the instruction bugs found in the RTL (LHU, MULHSU)
#
#   make                       fetch third-party sources (pinned) and build all
#   make program APP=suite     load one into the running FPGA, then press KEY0
#
# Compiler flags are the ones of the 2019 firmware (../Makefile).
#
# All C code here is compiled through lhu_workaround.py: the core's LHU is
# broken (see errata/), so every `lhu` becomes `lh` + zero-extension, and the
# link fails if one is left. The 2019 firmware contains no LHU.

-include ../../.toolchain/toolchain.mk
CROSS  ?= riscv-none-embed-
CC      = $(CROSS)gcc
SIZE    = $(CROSS)size
OBJDUMP = $(CROSS)objdump
PYTHON ?= $(shell command -v python3 2>/dev/null || command -v python)
QUARTUS_STP ?= quartus_stp

APP   ?= suite
BUILD := build
TP    := third_party
SRC   := ../src

ARCH   := -march=rv32im -mabi=ilp32 -msmall-data-limit=8 -mstrict-align -mno-save-restore
COMMON := $(ARCH) -O3 -fmessage-length=0 -fsigned-char -ffunction-sections -fdata-sections -fno-common
CFLAGS  = $(COMMON) -std=gnu11 -MMD -MP -Icommon -I$(SRC) -I$(SRC)/HAL -I$(SRC)/libfixmath
ifeq ($(TOOLCHAIN_FLAVOUR),modern)
CFLAGS += -Wno-error=implicit-function-declaration -Wno-error=int-conversion \
          -Wno-error=incompatible-pointer-types -Wno-error=implicit-int \
          -Wno-error=return-mismatch -Wno-error=declaration-missing-parameter-type
endif
LDFLAGS = $(COMMON) -nostartfiles -Xlinker --gc-sections --specs=nosys.specs

HAL_SRCS := $(SRC)/HAL/JTAG_UART.c
COMMON_SRCS := common/ev19_bench.c $(HAL_SRCS)

suite_SRCS := suite/bench_main.c suite/bench_mandelbrot.c \
              $(TP)/dhrystone/dhrystone.c $(TP)/dhrystone/dhrystone_main.c \
              $(SRC)/HAL/PixelBuffer.c $(SRC)/HAL/Timer.c \
              $(sort $(wildcard $(SRC)/libfixmath/*.c)) $(COMMON_SRCS)
suite_CFLAGS := -Isuite -I$(TP)/dhrystone
# dhrystone_main.c is used unchanged; its main() becomes dhrystone_main()
$(BUILD)/suite/obj/$(TP)/dhrystone/dhrystone_main.o: suite_CFLAGS += -Dmain=dhrystone_main

# Listed explicitly: a wildcard would be expanded before fetch-third-party.sh
# has downloaded the files, and the first build would link without them.
coremark_SRCS := $(addprefix $(TP)/coremark/,core_list_join.c core_main.c core_matrix.c \
                   core_state.c core_util.c) coremark/core_portme.c $(COMMON_SRCS)
coremark_CFLAGS := -Icoremark -I$(TP)/coremark -DITERATIONS=0 \
                   -DFLAGS_STR='"-O3 -march=rv32im, LHU workaround"'

errata_SRCS := errata/errata.c $(COMMON_SRCS)
errata_CFLAGS :=
errata_ALLOW_LHU := 1

APPS := suite coremark errata
.PHONY: all program clean
all: $(foreach a,$(APPS),$(BUILD)/$(a)/ROM.mif $(BUILD)/$(a)/RAM.mif)

$(TP)/.stamp: fetch-third-party.sh
	./fetch-third-party.sh

# C -> assembly -> LHU workaround -> object
define CC_RULE
	@mkdir -p $$(dir $$@)
	$$(CC) $$(CFLAGS) $$($(1)_CFLAGS) -S -o $$@.s $$<
	$$(PYTHON) lhu_workaround.py $$@.s $$@.fixed.s
	$$(CC) $$(COMMON) -c -o $$@ $$@.fixed.s
endef

# --- per-application rules ---------------------------------------------------
define APP_RULES
$(1)_OBJS := $$(patsubst %.c,$(BUILD)/$(1)/obj/%.o,$$(subst ../,,$$($(1)_SRCS))) $(BUILD)/$(1)/obj/startup.o

$(BUILD)/$(1)/obj/%.o: %.c $(TP)/.stamp lhu_workaround.py
$(call CC_RULE,$(1))

$(BUILD)/$(1)/obj/src/%.o: $(SRC)/%.c $(TP)/.stamp lhu_workaround.py
$(call CC_RULE,$(1))

$(BUILD)/$(1)/obj/startup.o: $(SRC)/startup.S
	@mkdir -p $$(dir $$@)
	$$(CC) $$(COMMON) -x assembler-with-cpp -c -o $$@ $$<

$(BUILD)/$(1)/$(1).elf: $$($(1)_OBJS) bench.ld
	$$(CC) $$(LDFLAGS) -T bench.ld -Wl,-Map,$(BUILD)/$(1)/$(1).map -o $$@ $$($(1)_OBJS)
	@$$(SIZE) --format=berkeley $$@
	@if [ -z "$$($(1)_ALLOW_LHU)" ] && $$(OBJDUMP) -d $$@ | grep -qE '[[:space:]]lhu[[:space:]]'; then \
	  echo "error: $$@ still contains LHU" >&2; rm -f $$@; exit 1; fi

$(BUILD)/$(1)/ROM.mif: $(BUILD)/$(1)/$(1).elf
	$$(PYTHON) ../../tools/elf2mif.py $$< $$@ --sections .text --base 0x00000000 --depth 5120
	$$(OBJDUMP) -d $$< > $(BUILD)/$(1)/$(1).lst

$(BUILD)/$(1)/RAM.mif: $(BUILD)/$(1)/$(1).elf
	$$(PYTHON) ../../tools/elf2mif.py $$< $$@ --sections .data --base 0x02000000 --depth 1024
endef
$(foreach a,$(APPS),$(eval $(call APP_RULES,$(a))))

program: $(BUILD)/$(APP)/ROM.mif $(BUILD)/$(APP)/RAM.mif
	cd $(BUILD)/$(APP) && $(QUARTUS_STP) -t ../../../../tools/program-memories.tcl

clean:
	rm -rf $(BUILD)

-include $(shell find $(BUILD) -name '*.d' 2>/dev/null)
