/* CoreMark port for EV19 (2026): timing and seeds. */
#include "coremark.h"
#include "core_portme.h"

#if VALIDATION_RUN
volatile ee_s32 seed1_volatile = 0x3415;
volatile ee_s32 seed2_volatile = 0x3415;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PERFORMANCE_RUN
volatile ee_s32 seed1_volatile = 0x0;
volatile ee_s32 seed2_volatile = 0x0;
volatile ee_s32 seed3_volatile = 0x66;
#endif
#if PROFILE_RUN
volatile ee_s32 seed1_volatile = 0x8;
volatile ee_s32 seed2_volatile = 0x8;
volatile ee_s32 seed3_volatile = 0x8;
#endif
volatile ee_s32 seed4_volatile = ITERATIONS; /* 0: pick a count that runs > 10 s */
volatile ee_s32 seed5_volatile = 0;

ee_u32 default_num_contexts = 1;

static CORE_TICKS start_time_val, stop_time_val;

void start_time(void) { start_time_val = ev19_cycles_now(); }
void stop_time(void) { stop_time_val = ev19_cycles_now(); }
CORE_TICKS get_time(void) { return stop_time_val - start_time_val; }
secs_ret time_in_secs(CORE_TICKS ticks) { return ticks / EV19_CLOCK_HZ; }

void portable_init(core_portable *p, int *argc, char *argv[])
{
    (void)argc; (void)argv;
    if (sizeof(ee_ptr_int) != sizeof(ee_u8 *))
        ee_printf("ERROR! ee_ptr_int must hold a pointer\n");
    if (sizeof(ee_u32) != 4)
        ee_printf("ERROR! ee_u32 must be 32 bits\n");
    ev19_printf("\n==== CoreMark on EV19 (2026 port) ====\n"
                "Core clock 50 MHz. Branch predictor: DIP switch 4 OFF = on, ON = off.\n");
    /* Free-running 50 MHz counter for start_time/stop_time. */
    ev19_cycles_start();
    p->portable_id = 1;
}

void portable_fini(core_portable *p)
{
    CORE_TICKS t = get_time();
    ev19_printf("Exact: %u ticks at %u Hz\n", t, EV19_CLOCK_HZ);
    ev19_printf("==== done ====\n");
    p->portable_id = 0;
}
