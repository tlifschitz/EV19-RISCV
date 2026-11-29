/* riscv-arch-test target definition for EV19 (2026).
 *
 * No CSRs, traps or interrupts: tests run bare from on-chip ROM/RAM. The
 * signature is read back over JTAG (In-System Memory Content Editor) instead of
 * being printed, see run.py / run.tcl. RVMODEL_HALT flags completion in RAM and
 * returns to the idle loop in runner.S, which waits for the next test. */
#ifndef _EV19_MODEL_TEST_H
#define _EV19_MODEL_TEST_H

#define RVMODEL_DATA_SECTION

/* Last two words of the 4 KiB on-chip RAM: mailbox (host writes START) and
   done flag (test writes DONE). Keep in sync with runner.S and run.tcl. */
#define EV19_DONE_MAGIC 0xD0D0D0D0

#define RVMODEL_BOOT

#define RVMODEL_HALT                    \
    lui  t0, 0x2001;                    \
    li   t1, EV19_DONE_MAGIC;           \
    sw   t1, -4(t0);                    \
    la   t1, ev19_idle;                 \
    jr   t1;

#define RVMODEL_DATA_BEGIN              \
    .align 4;                           \
    .global begin_signature;            \
    begin_signature:

#define RVMODEL_DATA_END                \
    .align 4;                           \
    .global end_signature;              \
    end_signature:                      \
    RVMODEL_DATA_SECTION

#define RVMODEL_IO_INIT
#define RVMODEL_IO_WRITE_STR(_R, _STR)
#define RVMODEL_IO_CHECK()
#define RVMODEL_IO_ASSERT_GPR_EQ(_S, _R, _I)
#define RVMODEL_IO_ASSERT_SFPR_EQ(_F, _R, _I)
#define RVMODEL_IO_ASSERT_DFPR_EQ(_D, _R, _I)

#define RVMODEL_SET_MSW_INT
#define RVMODEL_CLEAR_MSW_INT
#define RVMODEL_CLEAR_MTIMER_INT
#define RVMODEL_CLEAR_MEXT_INT

#endif
