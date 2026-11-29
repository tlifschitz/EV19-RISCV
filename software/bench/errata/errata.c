/* Confirms on hardware the instruction bugs found by reading the 2019 RTL.
 *
 * The instructions under test are hand-encoded (.word) so the LHU workaround
 * applied to the rest of the benchmark code does not touch them. Each test
 * prints its name first: if the core stalls, the last line says where.
 */
#include <stdint.h>
#include "ev19_bench.h"

static volatile uint32_t word = 0x80017FFEu;   /* halves: 0x7FFE (low), 0x8001 (high) */

/* The 2018 assembler has no .insn, so the instructions under test are hand
 * encoded with fixed registers: rd = t0 (x5), rs1 = t1 (x6), rs2 = t2 (x7). */
#define RUN(word_, a_, b_) ({                                                \
    register uint32_t rd_ __asm__("t0");                                    \
    register uint32_t r1_ __asm__("t1") = (uint32_t)(a_);                   \
    register uint32_t r2_ __asm__("t2") = (uint32_t)(b_);                   \
    __asm__ volatile(".word " #word_                                        \
                     : "=r"(rd_) : "r"(r1_), "r"(r2_) : "memory");          \
    rd_; })

#define LH0(p)      RUN(0x00031283, p, 0)   /* lh  t0, 0(t1) */
#define LH2(p)      RUN(0x00231283, p, 0)   /* lh  t0, 2(t1) */
#define LHU0(p)     RUN(0x00035283, p, 0)   /* lhu t0, 0(t1) */
#define LHU2(p)     RUN(0x00235283, p, 0)   /* lhu t0, 2(t1) */
#define LBU1(p)     RUN(0x00134283, p, 0)   /* lbu t0, 1(t1) */
#define MULH(a, b)   RUN(0x027312B3, a, b)  /* mulh   t0, t1, t2 */
#define MULHSU(a, b) RUN(0x027322B3, a, b)  /* mulhsu t0, t1, t2 */
#define MULHU(a, b)  RUN(0x027332B3, a, b)  /* mulhu  t0, t1, t2 */

static int fails;

static void check(const char *name, uint32_t got, uint32_t expected)
{
    int ok = got == expected;
    fails += !ok;
    ev19_printf("  %-36s got %08x  expected %08x  %s\n", name, got, expected, ok ? "ok" : "WRONG");
}

int main(void)
{
    ev19_printf("\n==== EV19 errata check (2026) ====\n");
    ev19_printf("memory word at %08x = %08x\n", (uint32_t)&word, word);

    ev19_printf("\nLoads (on-chip RAM)\n");
    ev19_printf("  testing LBU +1 ...\n");  check("LBU  +1", LBU1(&word), 0x7F);
    ev19_printf("  testing LH  +0 ...\n");  check("LH   +0", LH0(&word), 0x00007FFE);
    ev19_printf("  testing LH  +2 ...\n");  check("LH   +2", LH2(&word), 0xFFFF8001);
    ev19_printf("  testing LHU +0 ...\n");  check("LHU  +0 (aligned to a word)", LHU0(&word), 0x00007FFE);

    ev19_printf("\nMultiply high\n");
    check("MULH   (1, 0x80000000)", MULH(1, 0x80000000u), 0xFFFFFFFF);
    check("MULHU  (1, 0x80000000)", MULHU(1, 0x80000000u), 0x00000000);
    check("MULHSU (1, 0x80000000)", MULHSU(1, 0x80000000u), 0x00000000);
    check("MULHSU (-1, 2)", MULHSU(0xFFFFFFFFu, 2), 0xFFFFFFFF);

    ev19_printf("\nLast test, may stall the core:\n");
    ev19_printf("  testing LHU +2 (not word aligned) ...\n");
    check("LHU  +2", LHU2(&word), 0x00008001);

    ev19_printf("\n%d failure(s)\n==== done ====\n", fails);
    for (;;) {}
}
