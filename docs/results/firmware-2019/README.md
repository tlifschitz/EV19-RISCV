# Firmware images built in 2019

`ROM.mif`, `RAM.mif` and `EV19_RISCV.map` as produced on 2019-07-26 by the team's Eclipse
project (GNU MCU Eclipse RISC-V GCC 8.1.0-2-20181019), copied unchanged from the original
project archive. The map records the original build paths and compiler location.

`make -C software check-2019` rebuilds the firmware from `software/src` with the same
compiler and checks that both images match these word for word (the 2019 images declare a
larger `DEPTH`; the contents are identical).
