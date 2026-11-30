# Firmware images built in 2019

`ROM.mif`, `RAM.mif` and `EV19_RISCV.map` as produced on 2019-07-26 by the team's Eclipse
project (GNU MCU Eclipse RISC-V GCC 8.1.0-2-20181019). They were copied unchanged from the
original project archive in 2026, so this repository's history has no earlier record of
them. The map records the original build paths and compiler location.

Origin in the archive: `Quartus Projects/13 - EV19_RISCV (integrado en Platform Designer)/
software/Eclipse Workspace/EV19_RISCV/Debug/`.

| File | Modified (archive) | SHA-256 |
|---|---|---|
| `ROM.mif` | 2019-07-26 11:41:00 | `c5a7e73fda876bdf14d1f3cb5fcd104a153b90ca790d00fc771aebf57cbfbaaa` |
| `RAM.mif` | 2019-07-26 11:41:00 | `035ce0a53037f2090080151e4c7a90eaa3a99037b8d4f067d05b9b159d402d3e` |
| `EV19_RISCV.map` | 2019-07-26 11:40:58 | `e277ce9c5717fcd536be0dbe24d17bd68c534dba593c1194b6cdc4ef9786658a` |

`make -C software check-2019` rebuilds the firmware from `software/src` with the same
compiler and checks that both images match these word for word (the 2019 images declare a
larger `DEPTH`; the contents are identical).
