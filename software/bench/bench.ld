/* Linker script for the benchmarks: the 2019 memory map (src/linkerScript.ld)
 * plus one rule that moves Dhrystone's 10 KB Arr_2_Glob to SDRAM, since the
 * on-chip RAM is only 4 KiB. Dhrystone writes every element it reads, so the
 * SDRAM copy does not need to be zeroed. */
ENTRY(_start)

MEMORY
{
	ROM (rx)   : ORIGIN = 0x00000000, LENGTH = 20k
	RAM (rw)   : ORIGIN = 0x02000000, LENGTH = 4k
	SDRAM (rw) : ORIGIN = 0x04000000, LENGTH = 32M
}

SECTIONS
{
	/* Listed first so it claims Arr_2_Glob before the .bss rule below. */
	.extRAM 0x04200000 (NOLOAD) :
	{
		*(.extRAM*)
		*(.bss.Arr_2_Glob)
	} > SDRAM

	.text :
	{
		*(.init)
		*(.text*)
		__text_end = ALIGN(4);
	} > ROM

	.data :
	{
		__data_begin = .;
		*(.rodata*)
		*(.srodata*)
		*(.data*)
		*(.sdata*)
		__data_end = ALIGN(4);
	} > RAM

	.bss :
	{
		__bss_begin = .;
		*(.bss*)
		*(.sbss*)
		*(COMMON)
		__bss_end = ALIGN(4);
	} > RAM

	__stack_top = ORIGIN(RAM) + LENGTH(RAM);
	end = .;

	/DISCARD/ : { *(.comment) *(.eh_frame*) }
}
