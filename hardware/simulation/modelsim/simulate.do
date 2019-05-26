transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {../../Bloques/VHDL(simulacion)/Core.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/Fetch.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/Decode.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/Execute.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/ExecuteALU.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/ExecuteBranch.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/Memory.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/LoadBlock.vhd}
vcom -93 -work work {../../Bloques/VHDL(simulacion)/Writeback.vhd}
vcom -93 -work work {../../Bloques/IP/Mux4x1Bit.vhd}
vcom -93 -work work {../../Bloques/IP/ShifterLogic.vhd}
vcom -93 -work work {../../Bloques/IP/ShifterArith.vhd}
vcom -93 -work work {../../Bloques/IP/Plus4.vhd}
vcom -93 -work work {../../Bloques/IP/Mux16x32Bit.vhd}
vcom -93 -work work {../../Bloques/IP/Mux8x1.vhd}
vcom -93 -work work {../../Bloques/IP/Mux3x32bit.vhd}
vcom -93 -work work {../../Bloques/IP/Mux2x32bit.vhd}
vcom -93 -work work {../../Bloques/IP/Comparator32u.vhd}
vcom -93 -work work {../../Bloques/IP/Comparator32.vhd}
vcom -93 -work work {../../Bloques/IP/Adder.vhd}
vcom -93 -work work {../../Bloques/Execute/ALU_Logic.vhd}
vcom -93 -work work {../../Bloques/Execute/ALU_ExtendBit.vhd}
vcom -93 -work work {../../Bloques/Decode/RegisterFile.vhd}
vcom -93 -work work {../../Bloques/Decode/InstDecoder.vhd}
vcom -93 -work work {../../Bloques/Decode/immGenerator.vhd}
vcom -93 -work work {../../Bloques/Fetch/ResetPC.vhd}
vcom -93 -work work {../../Bloques/Fetch/register32.vhd}
vcom -93 -work work {../../Bloques/EV19_Types.vhd}
vcom -93 -work work {../../Bloques/IP/Mux4x8bit.vhd}
vcom -93 -work work {../../Bloques/IP/Mux2x16bit.vhd}
vcom -93 -work work {../../Bloques/Memory/MePipelineReg.vhd}
vcom -93 -work work {../../Bloques/Execute/ExPipelineReg.vhd}
vcom -93 -work work {../../Bloques/Decode/DePipelineReg.vhd}
vcom -93 -work work {../../Bloques/EV19_Constants.vhd}
vcom -93 -work work {../../Bloques/Execute/ShiftBlock.vhd}
vcom -93 -work work {../../Bloques/Execute/ByteEnableBlock.vhd}
vcom -93 -work work {../../Bloques/Decode/ControlStore.vhd}
vcom -93 -work work {../../Bloques/ForwardingHazardUnit.vhd}
vcom -93 -work work {../../Bloques/EV19_ISA.vhd}
vcom -93 -work work {../../Bloques/Fetch/InstructionROM_Sim.vhd}

vcom -93 -work work {../../testbenches/CoreTestBench.vhd}

vsim -t 1ps -L altera -L lpm -L sgate -L altera_mf -L altera_lnsim -L cycloneive -L rtl_work -L work -voptargs="+acc"  CoreTestbench
delete wave *
do wave.do

run -all
wave zoom full;