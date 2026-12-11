vlib questa_lib/work
vlib questa_lib/msim

vlib questa_lib/msim/dist_mem_gen_v8_0_17
vlib questa_lib/msim/xil_defaultlib

vmap dist_mem_gen_v8_0_17 questa_lib/msim/dist_mem_gen_v8_0_17
vmap xil_defaultlib questa_lib/msim/xil_defaultlib

vlog -work dist_mem_gen_v8_0_17  -incr -mfcu  "+incdir+C:/Xilinx/2025.2/Vivado/data/rsb/busdef" \
"../../../ipstatic/simulation/dist_mem_gen_v8_0.v" \

vlog -work xil_defaultlib  -incr -mfcu  "+incdir+C:/Xilinx/2025.2/Vivado/data/rsb/busdef" \
"../../../../DynamicDisplay.gen/sources_1/ip/dog_Rom0/sim/dog_Rom0.v" \


vlog -work xil_defaultlib \
"glbl.v"

