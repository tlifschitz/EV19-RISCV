/* riscv-arch-test images for EV19: code in the 20 KiB ROM, test data and
 * signature in the 4 KiB RAM, last two RAM words reserved for runner.S. */
OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY
{
    ROM (rx) : ORIGIN = 0x00000000, LENGTH = 20K
    RAM (rw) : ORIGIN = 0x02000000, LENGTH = 4K - 8
}

SECTIONS
{
    .text : {
        KEEP(*(.text.runner))
        *(.text.init)
        *(.text*)
    } > ROM
    .data : {
        *(.rodata*)
        *(.data*)
        *(.sdata*)
    } > RAM
    .bss : { *(.bss*) *(.sbss*) *(COMMON) } > RAM
    /DISCARD/ : { *(.comment) *(.riscv.attributes) }
}
