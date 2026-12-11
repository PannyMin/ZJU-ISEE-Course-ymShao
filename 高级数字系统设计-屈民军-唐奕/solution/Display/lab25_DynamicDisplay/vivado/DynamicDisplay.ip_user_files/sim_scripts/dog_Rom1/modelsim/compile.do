vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/dist_mem_gen_v8_0_17
vlib modelsim_lib/msim/xil_defaultlib

vmap dist_mem_gen_v8_0_17 modelsim_lib/msim/dist_mem_gen_v8_0_17
vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vlog -work dist_mem_gen_v8_0_17  -incr -mfcu  "+incdir+C:/Xilinx/2025.2/Vivado/data/rsb/busdef" \
"../../../ipstatic/simulation/dist_mem_gen_v8_0.v" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+C:/Xilinx/2025.2/Vivado/data/rsb/busdef" \
"../../../../DynamicDisplay.gen/sources_1/ip/dog_Rom1/sim/dog_Rom1.v" \


vlog -work xil_defaultlib \
"glbl.v"

