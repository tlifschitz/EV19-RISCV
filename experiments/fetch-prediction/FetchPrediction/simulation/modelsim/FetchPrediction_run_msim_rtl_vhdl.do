transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/FetchPrediction.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/BTB.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/ADD4.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/MuxBus.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/BHT.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/ResetConst.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/Mux3x32bit.vhd}
vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/GenPipelineReg.vhd}

vcom -93 -work work {C:/Users/Diego Juarez/Desktop/Itba/04_2C/Electronica V/TP RISC V/FetchPrediction/FetchPrediction/FetchPrediction_tb.vhd}

vsim -t 1ps -L altera -L lpm -L sgate -L altera_mf -L altera_lnsim -L cycloneive -L rtl_work -L work -voptargs="+acc"  FetchPrediction_tb

do wave.do
view structure
view signals
run -all
