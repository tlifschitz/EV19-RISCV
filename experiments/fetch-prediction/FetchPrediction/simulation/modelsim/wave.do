onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/Clock
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/execUpdate
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/reset
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/stall
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/execState
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/targetPC
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/prediction
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/nextPC
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/nextState
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/MuxSel
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/UpdateBTB
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/update
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/clock
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/taken
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/reset
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/execState
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/execPC
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/fetchPC
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/take
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/nextStateOut
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/memory
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/nextState
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/readState
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/currPCState
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/nextPCState
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/colFetch
add wave -noupdate -group BHT -radix hexadecimal /fetchprediction_tb/uut/b2v_BHT/colExec
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/clk
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/reset
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/updateTarget
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/sourcePC
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/targetPC
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/nextPC
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/predictedPC
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/hit
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/targetMemory
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/tagMemory
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/valid
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/nextPC_line
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/sourcePC_line
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/nextPC_tag
add wave -noupdate -group BTB -radix hexadecimal /fetchprediction_tb/uut/b2v_BTB/sourcePC_tag
add wave -noupdate -group PCNEXT -radix hexadecimal /fetchprediction_tb/uut/b2v_pcNextMux/data0x
add wave -noupdate -group PCNEXT -radix hexadecimal /fetchprediction_tb/uut/b2v_pcNextMux/data1x
add wave -noupdate -group PCNEXT -radix hexadecimal /fetchprediction_tb/uut/b2v_pcNextMux/data2x
add wave -noupdate -group PCNEXT -radix hexadecimal /fetchprediction_tb/uut/b2v_pcNextMux/sel
add wave -noupdate -group PCNEXT -radix hexadecimal /fetchprediction_tb/uut/b2v_pcNextMux/result
add wave -noupdate -radix hexadecimal /fetchprediction_tb/execTaken
add wave -noupdate -radix hexadecimal /fetchprediction_tb/execUpdate
add wave -noupdate -radix hexadecimal /fetchprediction_tb/execState
add wave -noupdate -radix hexadecimal /fetchprediction_tb/execPC
add wave -noupdate -radix hexadecimal /fetchprediction_tb/decodePC
add wave -noupdate -radix hexadecimal /fetchprediction_tb/uut/execPC
add wave -noupdate -radix hexadecimal /fetchprediction_tb/decodeState
add wave -noupdate -radix hexadecimal /fetchprediction_tb/decodePred
add wave -noupdate -radix hexadecimal /fetchprediction_tb/execPred
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {101273 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 398
configure wave -valuecolwidth 40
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
WaveRestoreZoom {43629 ps} {126308 ps}
