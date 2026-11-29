/* Minimal printf (d i u x X c s %, flags '-' '0', width, 'l') on the JTAG UART.
 * newlib's printf does not fit next to the benchmarks in the 20 KiB ROM. */
#include <stdarg.h>
#include "ev19_bench.h"
#include "JTAG_UART.h"

void ev19_putc(char c)
{
    if (c == '\n')
        UART_WriteChar('\r');
    UART_WriteChar(c);
}

uint32_t ev19_cycles_now(void)
{
    /* The counter is started once in portable_init and read while running;
     * only the low word is used, so a run must stay under 2^32 cycles (85 s). */
    return EV19_PERF[0];
}

static void pad(int n, char c)
{
    while (n-- > 0)
        ev19_putc(c);
}

static void out_num(uint32_t v, unsigned base, int neg, int width, int zero, int left, int upper)
{
    char buf[12];
    int n = 0;
    const char *digits = upper ? "0123456789ABCDEF" : "0123456789abcdef";
    do {
        buf[n++] = digits[v % base];
        v /= base;
    } while (v);
    int len = n + neg;
    if (!left && !zero)
        pad(width - len, ' ');
    if (neg)
        ev19_putc('-');
    if (!left && zero)
        pad(width - len, '0');
    while (n)
        ev19_putc(buf[--n]);
    if (left)
        pad(width - len, ' ');
}

int ev19_printf(const char *fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);
    for (; *fmt; fmt++) {
        if (*fmt != '%') {
            ev19_putc(*fmt);
            continue;
        }
        int left = 0, zero = 0, width = 0;
        fmt++;
        for (;; fmt++) {
            if (*fmt == '-') left = 1;
            else if (*fmt == '0') zero = 1;
            else break;
        }
        while (*fmt >= '0' && *fmt <= '9')
            width = width * 10 + (*fmt++ - '0');
        while (*fmt == 'l')
            fmt++; /* long == int on RV32 */
        switch (*fmt) {
        case 'd': case 'i': {
            int32_t v = va_arg(ap, int32_t);
            out_num(v < 0 ? -(uint32_t)v : (uint32_t)v, 10, v < 0, width, zero, left, 0);
            break;
        }
        case 'u': out_num(va_arg(ap, uint32_t), 10, 0, width, zero, left, 0); break;
        case 'x': out_num(va_arg(ap, uint32_t), 16, 0, width, zero, left, 0); break;
        case 'X': out_num(va_arg(ap, uint32_t), 16, 0, width, zero, left, 1); break;
        case 'c': ev19_putc((char)va_arg(ap, int)); break;
        case 's': {
            const char *s = va_arg(ap, const char *);
            int len = 0;
            while (s[len]) len++;
            if (!left) pad(width - len, ' ');
            while (*s) ev19_putc(*s++);
            if (left) pad(width - len, ' ');
            break;
        }
        case '%': ev19_putc('%'); break;
        default: ev19_putc('%'); ev19_putc(*fmt); break;
        }
    }
    va_end(ap);
    return 0;
}
