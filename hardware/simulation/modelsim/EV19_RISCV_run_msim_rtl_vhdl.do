transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux4x1Bit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/ShifterLogic.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/ShifterArith.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Plus4.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux16x32Bit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux8x1.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux3x32bit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux2x32bit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Comparator32u.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Comparator32.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Adder.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Execute/ALU_Logic.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Execute/ALU_ExtendBit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Decode/RegisterFile.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Decode/InstDecoder.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Decode/immGenerator.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Fetch/ResetPC.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Fetch/register32.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/EV19_Types.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux4x8bit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/IP/Mux2x16bit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Memory/MePipelineReg.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Execute/ExPipelineReg.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Decode/DePipelineReg.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/EV19_Constants.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Execute/ShiftBlock.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Execute/ByteEnableBlock.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Decode/ControlStore.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/ForwardingHazardUnit.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/EV19_ISA.vhd}
vcom -93 -work work {C:/Users/Tobias/Desktop/EV19_RISCV/Bloques/Fetch/InstructionROM_Sim.vhd}
vlib BusInterface
vmap BusInterface BusInterface

do "C:/Users/Tobias/Desktop/EV19_RISCV/simulation/modelsim/simulate.do"
