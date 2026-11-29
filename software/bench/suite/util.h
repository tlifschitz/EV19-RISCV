/* Shim that lets the riscv-tests dhrystone_main.c build unchanged on EV19.
 * It is included by that file after dhrystone.h. */
#ifndef EV19_DHRY_UTIL_H
#define EV19_DHRY_UTIL_H

#include <string.h>
#include "ev19_bench.h"

/* No CSRs on EV19: "mcycle" comes from the Performance Counter core, which the
   suite starts before calling Dhrystone. */
#define read_csr(reg) ((long)ev19_cycles_now())

static inline void setStats(int enable) { (void)enable; }

#define printf ev19_printf
#define debug_printf ev19_printf

#endif
