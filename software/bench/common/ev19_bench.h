/* Support code for the 2026 benchmarks: cycle counting and console output.
 *
 * The EV19 core has no CSRs (no rdcycle), so cycles are counted by the Intel
 * Performance Counter core in the SoC (0x0100_5000), whose global counter runs
 * on the 50 MHz system clock. Output goes to the JTAG UART; keep a terminal
 * (nios2-terminal) connected, the UART blocks when its FIFO is full.
 */
#ifndef EV19_BENCH_H
#define EV19_BENCH_H

#include <stdint.h>

#define EV19_CLOCK_HZ 50000000u

/* Performance Counter core, global counter (section 0). */
#define EV19_PERF ((volatile uint32_t *)0x01005000u)

static inline void ev19_cycles_start(void)
{
    EV19_PERF[0] = 1; /* reset all counters (also stops them) */
    EV19_PERF[1] = 0; /* start the global counter */
}

static inline uint64_t ev19_cycles_stop(void)
{
    EV19_PERF[0] = 0; /* stop the global counter */
    return ((uint64_t)EV19_PERF[1] << 32) | EV19_PERF[0];
}

/* Free-running variant for code that wants timestamps (CoreMark port). */
uint32_t ev19_cycles_now(void);

int ev19_printf(const char *fmt, ...);
void ev19_putc(char c);

#endif
