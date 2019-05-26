onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /coretestbench/simulationEnded
add wave -noupdate /coretestbench/reset
add wave -noupdate -expand -group Fetch /coretestbench/uut/b2v_Fetch/Clk
add wave -noupdate -expand -group Fetch -radix hexadecimal /coretestbench/uut/b2v_Fetch/DoBranch
add wave -noupdate -expand -group Fetch -radix hexadecimal /coretestbench/uut/b2v_Fetch/Stall
add wave -noupdate -expand -group Fetch -radix hexadecimal /coretestbench/uut/b2v_Fetch/Reset
add wave -noupdate -expand -group Fetch -radix hexadecimal /coretestbench/uut/b2v_Fetch/Flush
add wave -noupdate -expand -group Fetch -radix decimal /coretestbench/uut/b2v_Fetch/BranchTarget
add wave -noupdate -expand -group Fetch -radix hexadecimal -childformat {{/coretestbench/uut/b2v_Fetch/Instruction(31) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(30) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(29) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(28) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(27) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(26) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(25) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(24) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(23) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(22) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(21) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(20) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(19) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(18) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(17) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(16) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(15) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(14) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(13) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(12) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(11) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(10) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(9) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(8) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(7) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(6) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(5) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(4) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(3) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(2) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(1) -radix hexadecimal} {/coretestbench/uut/b2v_Fetch/Instruction(0) -radix hexadecimal}} -subitemconfig {/coretestbench/uut/b2v_Fetch/Instruction(31) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(30) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(29) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(28) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(27) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(26) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(25) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(24) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(23) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(22) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(21) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(20) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(19) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(18) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(17) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(16) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(15) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(14) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(13) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(12) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(11) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(10) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(9) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(8) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(7) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(6) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(5) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(4) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(3) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(2) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(1) {-height 15 -radix hexadecimal} /coretestbench/uut/b2v_Fetch/Instruction(0) {-height 15 -radix hexadecimal}} /coretestbench/uut/b2v_Fetch/Instruction
add wave -noupdate -expand -group Fetch -radix decimal -childformat {{/coretestbench/uut/b2v_Fetch/PC(31) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(30) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(29) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(28) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(27) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(26) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(25) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(24) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(23) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(22) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(21) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(20) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(19) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(18) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(17) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(16) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(15) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(14) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(13) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(12) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(11) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(10) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(9) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(8) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(7) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(6) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(5) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(4) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(3) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(2) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(1) -radix decimal} {/coretestbench/uut/b2v_Fetch/PC(0) -radix decimal}} -subitemconfig {/coretestbench/uut/b2v_Fetch/PC(31) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(30) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(29) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(28) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(27) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(26) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(25) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(24) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(23) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(22) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(21) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(20) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(19) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(18) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(17) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(16) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(15) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(14) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(13) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(12) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(11) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(10) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(9) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(8) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(7) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(6) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(5) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(4) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(3) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(2) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(1) {-height 15 -radix decimal} /coretestbench/uut/b2v_Fetch/PC(0) {-height 15 -radix decimal}} /coretestbench/uut/b2v_Fetch/PC
add wave -noupdate -expand -group Fetch -radix decimal /coretestbench/uut/b2v_Fetch/nextPC
add wave -noupdate -expand -group Fetch -radix hexadecimal /coretestbench/uut/b2v_Fetch/b2v_inst1/ROM
add wave -noupdate -expand -group Decode /coretestbench/uut/b2v_Decode/clk
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/flush
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/stall
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/RegWrite_WB
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs1_DE
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs2_DE
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rd_DE
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/InstD
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/PC_DE
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/Rd_WB
add wave -noupdate -expand -group Decode -radix hexadecimal /coretestbench/uut/b2v_Decode/Result_WB
add wave -noupdate -expand -group Decode -radix hexadecimal -childformat {{/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(0) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(1) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(2) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(3) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(4) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(5) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(6) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(7) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(8) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(9) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(10) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(11) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(12) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(13) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(14) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(15) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(16) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(17) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(18) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(19) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(20) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(21) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(22) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(23) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(24) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(25) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(26) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(27) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(28) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(29) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(30) -radix hexadecimal} {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(31) -radix hexadecimal}} -subitemconfig {/coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(0) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(1) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(2) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(3) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(4) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(5) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(6) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(7) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(8) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(9) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(10) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(11) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(12) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(13) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(14) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(15) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(16) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(17) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(18) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(19) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(20) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(21) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(22) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(23) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(24) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(25) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(26) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(27) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(28) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(29) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(30) {-radix hexadecimal} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers(31) {-radix hexadecimal}} /coretestbench/uut/b2v_Decode/b2v_RegisterFile/line__26/registers
add wave -noupdate -expand -group Decode -group Decoder -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DecodeInst/instruction
add wave -noupdate -expand -group Decode -group Decoder -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DecodeInst/index
add wave -noupdate -expand -group Decode -group Decoder -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DecodeInst/invalidInstruction
add wave -noupdate -expand -group Decode -group Decoder -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DecodeInst/opCode
add wave -noupdate -expand -group Decode -group Decoder -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DecodeInst/func3
add wave -noupdate -expand -group Decode -group Decoder -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DecodeInst/func7
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/intAddr
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/controlWord
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/store
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/bubble
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/RegWrite
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/WbSource
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/MemSize
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/MemOp
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/AluOp
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/AluSourceA
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/AluSourceB
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/BranchType
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/CompareType
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/controlWord
add wave -noupdate -expand -group Decode -group Store -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_ControlStore/store
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/A1
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/A2
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/WE
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/WD3
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/A3
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/CLK
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/RD1
add wave -noupdate -expand -group Decode -group Registers -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_RegisterFile/RD2
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/RegWrite_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/RegWrite_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/WbSource_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/WbSource_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/MemSize_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/MemSize_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/MemOp_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/MemOp_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/AluOp_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/AluOp_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/AluSrcA_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/AluSrcA_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/AluSrcB_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/AluSrcB_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/BranchType_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/BranchType_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/CompareType_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/CompareType_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs1Data_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs1Data_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs2Data_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs2Data_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Immediate_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Immediate_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs1_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs1_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs2_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rs2_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rd_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/Rd_EX
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/PC_DE
add wave -noupdate -expand -group Decode -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Decode/b2v_DeEx/PC_EX
add wave -noupdate -group Execute /coretestbench/uut/b2v_Execute/clk
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/reset
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/flush
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/stall
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/RegWrite_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/WbSource_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/AluSrcA_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/AluSrcB_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/AluOp_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/BranchType_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/CmpType_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/ForwardA
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/ForwardB
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Imm_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/MemOp_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/MemSize_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/PC_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Rd_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Result_WB
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Rs1_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Rs2_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Rs1Data_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/Rs2Data_EX
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/doBranch
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/BranchTarget
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/dMemReadReq
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/dMemWriteReq
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/missalignFlag
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/AluRes
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/AluSrcA
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/AluSrcB
add wave -noupdate -group Execute -radix hexadecimal /coretestbench/uut/b2v_Execute/MemOp
add wave -noupdate -group Execute -group Alu -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_Alu/A
add wave -noupdate -group Execute -group Alu -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_Alu/ALU_Ctrl
add wave -noupdate -group Execute -group Alu -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_Alu/B
add wave -noupdate -group Execute -group Alu -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_Alu/RES
add wave -noupdate -group Execute -group AluSrcA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxA/data0x
add wave -noupdate -group Execute -group AluSrcA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxA/data1x
add wave -noupdate -group Execute -group AluSrcA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxA/sel
add wave -noupdate -group Execute -group AluSrcA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxA/result
add wave -noupdate -group Execute -group AluSrcB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxB/data0x
add wave -noupdate -group Execute -group AluSrcB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxB/data1x
add wave -noupdate -group Execute -group AluSrcB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxB/sel
add wave -noupdate -group Execute -group AluSrcB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_AluSrcMuxB/result
add wave -noupdate -group Execute -group ForwardA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxA/data0x
add wave -noupdate -group Execute -group ForwardA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxA/data1x
add wave -noupdate -group Execute -group ForwardA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxA/data2x
add wave -noupdate -group Execute -group ForwardA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxA/sel
add wave -noupdate -group Execute -group ForwardA -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxA/result
add wave -noupdate -group Execute -group ForwardB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxB/data0x
add wave -noupdate -group Execute -group ForwardB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxB/data1x
add wave -noupdate -group Execute -group ForwardB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxB/data2x
add wave -noupdate -group Execute -group ForwardB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxB/sel
add wave -noupdate -group Execute -group ForwardB -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ForwardingMuxB/result
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/storeDataIn
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/dMemAddress
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/storeDataOut
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/memOp
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/memSize
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/missalignFlag
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/mem_op
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/mem_size
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/byte
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/half
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/word
add wave -noupdate -group Execute -group ShiftBlock -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ShiftStoreData/adress_offset
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/clk
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/reset
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/flush
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/stall
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/RegWrite_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/WbSource_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/MemSize_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/MemOp_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/RegWrite_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/WbSource_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/MemSize_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/MemOp_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/AluRes_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/Rd_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/Rs1_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/Rs2_EX
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/AluRes_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/Rd_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/Rs1_ME
add wave -noupdate -group Execute -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Execute/b2v_ExPipelineReg/Rs2_ME
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/clk
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/reset
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/flush
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/stall
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/RegWrite_ME
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/WbSource_ME
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/AluRes_ME
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/dMemReadData
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/MemOp_ME
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/MemSize_ME
add wave -noupdate -group Memory -radix hexadecimal /coretestbench/uut/b2v_Memory/Rd_ME
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/dMemOffset
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/dMemReadData
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/MemOp
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/MemSize
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/MemDataM
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/byte
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/extension
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/half
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/MemData
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/sel
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/sign
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/signed
add wave -noupdate -group Memory -group LoadBlock -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_LoadBlock/word
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/RegWrite_ME
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/WbSource_ME
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/AluRes_ME
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/MemData_ME
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/Rd_ME
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/RegWrite_WB
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/WbSource_WB
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/AluRes_WB
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/MemData_WB
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/Rd_WB
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/clk
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/reset
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/flush
add wave -noupdate -group Memory -group PipelineRegister -radix hexadecimal /coretestbench/uut/b2v_Memory/b2v_inst1/stall
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/RegWrite_WB
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/WbSrc_WB
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/AluRes_WB
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/MemData_WB
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/Rd_WB
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/RegWrite
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/Rd
add wave -noupdate -group Writeback -radix hexadecimal /coretestbench/uut/b2v_Writeback/Result
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/ForwardA
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/ForwardB
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallFE
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallDE
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallEX
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallME
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/FlushF
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/FlushD
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/FlushE
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/Rs1_EX
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/Rs2_EX
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/Rs1_DE
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/Rs2_DE
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/EX_Rd
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/Rd_ME
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/Rd_WB
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/RegWrite_ME
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/RegWrite_WB
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/MemOp_EX
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/MemOp_ME
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/dMemAck
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallFE_int
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallDE_int
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallEX_int
add wave -noupdate -group HazardUnit -radix hexadecimal /coretestbench/uut/b2v_ForwardingHazardUnit/StallME_int
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemReadData
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemAck
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemAddress
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemByteEnable
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemReadReq
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemWriteReq
add wave -noupdate -group MemoryInterface -radix hexadecimal /coretestbench/dMemWriteData
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {24169 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 402
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {157500 ps}
