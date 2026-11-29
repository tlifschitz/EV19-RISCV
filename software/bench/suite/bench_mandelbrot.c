/* Times the 2019 Mandelbrot renderer. Mandelbrot.c is included unchanged so
 * its static functions and parameters can be called directly. */
#include "../../src/Mandelbrot.c"
#include "ev19_bench.h"

void mandelbrot_benchmark(void)
{
    ev19_printf("\n[2] Mandelbrot, 2019 demo renderer (fix16, 640x480, default view)\n");
    defaultParameters();

    /* One row per call (same work as one full-screen call) so progress can be
       reported. false: compute every pixel; with true the demo mirrors the
       lower half across the real axis and adds a delay per copied pixel.
       Only the computation is timed, not the progress output. */
    uint64_t cycles = 0;
    for (int row = 0; row < SCREEN_HEIGHT; row++) {
        ev19_cycles_start();
        computeScreen(0, row, SCREEN_WIDTH, 1, false);
        cycles += ev19_cycles_stop();
        if (row % 32 == 31)
            ev19_printf("  row %3u  %u Mcycles\n", row + 1, (uint32_t)(cycles / 1000000));
    }

    /* Checksum of the frame so runs can be compared (same image either way). */
    /* Read as 32-bit words (two pixels each). */
    uint32_t sum = 0;
    for (int y = 0; y < SCREEN_HEIGHT; y++)
        for (int x = 0; x < SCREEN_WIDTH / 2; x++)
            sum = (sum << 1 | sum >> 31) ^ (uint32_t)PIXEL_BUFFER32[y][x];

    uint32_t ms = (uint32_t)(cycles / (EV19_CLOCK_HZ / 1000));
    uint32_t c_hi = (uint32_t)(cycles >> 32), c_lo = (uint32_t)cycles;
    ev19_printf("  cycles: %s%u (hi %u)\n", "", c_lo, c_hi);
    ev19_printf("  time:   %u ms\n", ms);
    ev19_printf("  cycles/pixel: %u\n", (uint32_t)(cycles / (SCREEN_WIDTH * SCREEN_HEIGHT)));
    ev19_printf("  frame checksum: %08x\n", sum);
}
