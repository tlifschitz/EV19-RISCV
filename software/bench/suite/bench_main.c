/* EV19 benchmark suite (2026).
 *
 * Runs on the unmodified 2019 hardware and prints cycle counts over the JTAG
 * UART. Run it twice, with DIP switch 4 OFF (branch predictor on) and ON (off),
 * and press KEY0 to restart the core after flipping the switch.
 *
 *  1. Pipeline micro-benchmarks: hand-written loops that isolate branches,
 *     calls, forwarding, loads, multiply and divide.
 *  2. Mandelbrot: the 2019 demo's own fixed-point renderer (Mandelbrot.c,
 *     included unchanged), timed over a full 640x480 frame.
 *  3. Dhrystone 2.2 (riscv-tests port).
 */
#include <stdint.h>
#include "ev19_bench.h"

#define N 100000u

/* ------------------------------------------------------------------------ */
/* Micro-benchmarks. Each runs N iterations of a loop written in assembly so */
/* the instruction mix is known exactly; `insns` is instructions/iteration.  */

static void loop_taken(uint32_t n)
{   /* a counted loop: one always-taken backward branch per iteration */
    __asm__ volatile("1: addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n));
}

static void loop_alternating(uint32_t n)
{   /* inner branch alternates taken / not taken (T N T N ...) */
    __asm__ volatile(
        "li t1,0\n"
        "1: xori t1,t1,1\n\t"
        "beqz t1,2f\n\t"
        "nop\n"
        "2: addi %0,%0,-1\n\t"
        "bnez %0,1b" : "+r"(n) : : "t1");
}

static void loop_random(uint32_t n)
{   /* inner branch follows a 16-bit Galois LFSR: taken ~50 %, unpredictable */
    __asm__ volatile(
        "li t1,0xACE1\n\t"
        "li t2,0xB400\n"
        "1: andi t3,t1,1\n\t"
        "srli t1,t1,1\n\t"
        "beqz t3,2f\n\t"
        "xor t1,t1,t2\n"
        "2: addi %0,%0,-1\n\t"
        "bnez %0,1b" : "+r"(n) : : "t1", "t2", "t3");
}

__asm__(".text\n.align 2\n.globl ev19_empty_fn\nev19_empty_fn:\n\tret\n");

static void loop_call(uint32_t n)
{   /* call + return of an empty function (jal / jalr) */
    __asm__ volatile(
        "1: jal ra, ev19_empty_fn\n\t"
        "addi %0,%0,-1\n\t"
        "bnez %0,1b" : "+r"(n) : : "ra");
}

#define X8(s) s s s s s s s s

static void loop_alu_dependent(uint32_t n)
{   /* 8 back-to-back dependent adds: exercises forwarding */
    __asm__ volatile(
        "li t1,0\n\t li t2,1\n"
        "1:" X8("add t1,t1,t2\n\t")
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n) : : "t1", "t2");
}

static void loop_alu_independent(uint32_t n)
{   /* 8 independent adds */
    __asm__ volatile(
        "li t2,1\n"
        "1: add t1,t1,t2\n\t add t3,t3,t2\n\t add t4,t4,t2\n\t add t5,t5,t2\n\t"
        "add t6,t6,t2\n\t add a1,a1,t2\n\t add a2,a2,t2\n\t add a3,a3,t2\n\t"
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n) : : "t1", "t2", "t3", "t4", "t5", "t6", "a1", "a2", "a3");
}

static void loop_load_use(uint32_t n, void *p)
{   /* pointer chase: each load's address is the previous load's result.
       *p must point to itself. Measures load-to-use latency. */
    __asm__ volatile(
        "1:" X8("lw %1,0(%1)\n\t")
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n), "+r"(p));
}

static void loop_load_independent(uint32_t n, void *p)
{   /* 8 loads from the same address, no dependency between them */
    __asm__ volatile(
        "1:" X8("lw t1,0(%1)\n\t")
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n) : "r"(p) : "t1");
}

static void loop_store(uint32_t n, void *p)
{   /* 8 stores */
    __asm__ volatile(
        "1:" X8("sw %0,0(%1)\n\t")
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n) : "r"(p) : "memory");
}

static void loop_mul(uint32_t n)
{   /* 8 dependent multiplies */
    __asm__ volatile(
        "li t1,3\n\t li t2,1\n"
        "1:" X8("mul t1,t1,t2\n\t")
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n) : : "t1", "t2");
}

static void loop_div(uint32_t n)
{   /* 8 dependent divides (multi-cycle divider) */
    __asm__ volatile(
        "li t1,1000000\n\t li t2,1\n"
        "1:" X8("div t1,t1,t2\n\t")
        "addi %0,%0,-1\n\t bnez %0,1b" : "+r"(n) : : "t1", "t2");
}

static void *ram_cell;                                   /* on-chip RAM */
#define SDRAM_CELL ((void *volatile *)0x04100000u)       /* SDRAM, clear of the frame buffers */

static void report(const char *name, uint64_t cycles, uint32_t insns)
{
    /* cycles per iteration and cycles per instruction, two decimals */
    uint32_t cpi100 = (uint32_t)(cycles * 100 / N);
    uint32_t cpinsn = (uint32_t)(cycles * 100 / ((uint64_t)N * insns));
    ev19_printf("  %-34s %4u.%02u   %2u   %u.%02u\n", name, cpi100 / 100, cpi100 % 100,
                insns, cpinsn / 100, cpinsn % 100);
}

#define MEASURE(name, insns, call) do { \
        ev19_cycles_start(); call; uint64_t c_ = ev19_cycles_stop(); \
        report(name, c_, insns); } while (0)

static void micro(void)
{
    ram_cell = &ram_cell;
    *SDRAM_CELL = (void *)SDRAM_CELL;

    ev19_printf("\n[1] Pipeline micro-benchmarks (%u iterations each)\n", N);
    ev19_printf("  %-34s %7s %4s %6s\n", "loop", "cyc/it", "ins", "CPI");
    MEASURE("counted loop (taken branch)",        2, loop_taken(N));
    MEASURE("alternating branch T/N",             5, loop_alternating(N)); /* avg 4.5 */
    MEASURE("random branch (LFSR)",               6, loop_random(N));      /* avg 5.5 */
    MEASURE("call + return",                      4, loop_call(N));
    MEASURE("8 dependent ALU ops",               10, loop_alu_dependent(N));
    MEASURE("8 independent ALU ops",             10, loop_alu_independent(N));
    MEASURE("8 dependent loads, on-chip RAM",    10, loop_load_use(N, ram_cell));
    MEASURE("8 independent loads, on-chip RAM",  10, loop_load_independent(N, ram_cell));
    MEASURE("8 stores, on-chip RAM",             10, loop_store(N, ram_cell));
    MEASURE("8 dependent loads, SDRAM",          10, loop_load_use(N, (void *)SDRAM_CELL));
    MEASURE("8 stores, SDRAM",                   10, loop_store(N, (void *)SDRAM_CELL));
    MEASURE("8 dependent MUL",                   10, loop_mul(N));
    MEASURE("8 dependent DIV",                   10, loop_div(N));
    ev19_printf("  (alternating and random loops execute 4.5 / 5.5 instructions per\n"
                "   iteration on average; CPI uses the rounded-up count)\n");
}

/* ------------------------------------------------------------------------ */
void mandelbrot_benchmark(void);   /* bench_mandelbrot.c */
int dhrystone_main(int, char **);  /* riscv-tests dhrystone_main.c, renamed */
extern long Begin_Time, End_Time, User_Time;

static void print_rate(const char *label, uint64_t num, uint64_t den)
{   /* prints num/den with three decimals */
    uint64_t v = num * 1000 / den;
    ev19_printf("%s%u.%03u\n", label, (uint32_t)(v / 1000), (uint32_t)(v % 1000));
}

static void dhrystone(void)
{
    ev19_printf("\n[3] Dhrystone 2.2 (riscv-tests port)\n");
    ev19_cycles_start();          /* free-running; read_csr(mcycle) samples it */
    dhrystone_main(0, 0);
    (void)ev19_cycles_stop();
    const uint32_t runs = 500; /* NUMBER_OF_RUNS in dhrystone.h */
    uint32_t cycles = (uint32_t)User_Time;
    ev19_printf("  %u runs in %u cycles, %u cycles/run\n", runs, cycles, cycles / runs);
    /* 1 DMIPS = 1757 Dhrystones/s (VAX 11/780). DMIPS/MHz = runs * 1e6 / (cycles * 1757) */
    print_rate("  DMIPS/MHz: ", (uint64_t)runs * 1000000u, (uint64_t)cycles * 1757u);
    print_rate("  DMIPS at 50 MHz: ", (uint64_t)runs * EV19_CLOCK_HZ, (uint64_t)cycles * 1757u);
}

int main(void)
{
    ev19_printf("\n==== EV19 benchmark suite (2026) ====\n");
    ev19_printf("Core clock 50 MHz. Branch predictor: DIP switch 4 OFF = on, ON = off.\n");
    micro();
    mandelbrot_benchmark();
    dhrystone();
    ev19_printf("\n==== done ====\n");
    for (;;) {}
}
