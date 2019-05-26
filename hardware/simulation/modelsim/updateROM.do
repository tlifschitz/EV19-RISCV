vcom -93 -work work {../../Bloques/Fetch/InstructionROM_Sim.vhd}
delete wave *
do wave.do
run -all
wave zoom full;
