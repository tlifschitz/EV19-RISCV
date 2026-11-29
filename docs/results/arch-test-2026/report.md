riscv-arch-test 2.7.4 on EV19: 35/46 passed

| Ext | Test | Result |
|---|---|---|
| RV32I | `add-01` | pass |
| RV32I | `addi-01` | pass |
| RV32I | `and-01` | pass |
| RV32I | `andi-01` | pass |
| RV32I | `auipc-01` | pass |
| RV32I | `beq-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `bge-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `bgeu-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `blt-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `bltu-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `bne-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `jal-01` | not run: does not fit in the on-chip ROM/RAM |
| RV32I | `jalr-01` | pass |
| RV32I | `lb-align-01` | pass |
| RV32I | `lbu-align-01` | pass |
| RV32I | `lh-align-01` | pass |
| RV32I | `lui-01` | pass |
| RV32I | `lw-align-01` | pass |
| RV32I | `or-01` | pass |
| RV32I | `ori-01` | pass |
| RV32I | `sb-align-01` | pass |
| RV32I | `sh-align-01` | pass |
| RV32I | `sll-01` | pass |
| RV32I | `slli-01` | pass |
| RV32I | `slt-01` | pass |
| RV32I | `slti-01` | pass |
| RV32I | `sltiu-01` | pass |
| RV32I | `sltu-01` | pass |
| RV32I | `sra-01` | pass |
| RV32I | `srai-01` | pass |
| RV32I | `srl-01` | pass |
| RV32I | `srli-01` | pass |
| RV32I | `sub-01` | pass |
| RV32I | `sw-align-01` | pass |
| RV32I | `xor-01` | pass |
| RV32I | `xori-01` | pass |
| RV32M | `div-01` | FAIL (117/592 words differ, first at 3: got ffffffff, expected 00000000) |
| RV32M | `divu-01` | pass |
| RV32M | `mul-01` | pass |
| RV32M | `mulh-01` | pass |
| RV32M | `mulhsu-01` | FAIL (107/648 words differ, first at 3: got ffffffff, expected 00000003) |
| RV32M | `mulhu-01` | pass |
| RV32M | `rem-01` | FAIL (113/588 words differ, first at 14: got 0000001f, expected ffffffff) |
| RV32M | `remu-01` | pass |
| RV32I | `fence-01` | pass |
| RV32I | `lhu-align-01` | **core stalled** (no completion within the timeout) |
