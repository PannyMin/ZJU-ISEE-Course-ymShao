transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

asim +access +r +m+dog_Rom4  -L xil_defaultlib -L dist_mem_gen_v8_0_17 -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.dog_Rom4 xil_defaultlib.glbl

do {dog_Rom4.udo}

run 1000ns

endsim

quit -force
