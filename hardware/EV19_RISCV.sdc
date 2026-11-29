# Timing constraints for the EV19 SoC on the DE0-Nano. Added in 2026: the 2019
# project had none, so 50 MHz was validated on hardware but never by static
# timing analysis.

# 50 MHz board oscillator
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]

# JTAG (USB-Blaster), unrelated to the system clocks
create_clock -name altera_reserved_tck -period 33.333 [get_ports {altera_reserved_tck}]
set_clock_groups -asynchronous -group [get_clocks {altera_reserved_tck}]

# PLL outputs: system clock, SDRAM clock (phase shifted) and 25 MHz VGA pixel clock
derive_pll_clocks
derive_clock_uncertainty

# Not constrained: board I/O delays (SDRAM, ADC, VGA, PS/2). Only the paths
# inside the FPGA are analysed.
