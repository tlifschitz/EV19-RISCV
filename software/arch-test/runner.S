/* Test runner stub, placed at the start of ROM in every test image.
 *
 * The host loads a test without resetting the core: while the previous test
 * sits in ev19_idle, it rewrites ROM and RAM over JTAG, then writes START to
 * the mailbox. ev19_idle is byte-identical in every image and at the same
 * address, so rewriting the ROM under it is harmless.
 *
 *   0x0200_0FF8  mailbox: host writes START, ev19_start clears it
 *   0x0200_0FFC  done:    RVMODEL_HALT writes 0xD0D0D0D0
 */
    .section .text.runner, "ax"
    .globl _start
_start:                         /* reset vector */
    j     ev19_start

    .globl ev19_idle
ev19_idle:
    lui   t0, 0x2001            /* t0 = 0x0200_1000 */
    li    t2, 0x57A27001        /* START */
1:  lw    t1, -8(t0)
    bne   t1, t2, 1b
    /* fall through */
ev19_start:
    lui   t0, 0x2001
    sw    zero, -8(t0)          /* clear mailbox */
    sw    zero, -4(t0)          /* clear done flag */
    j     rvtest_entry_point
