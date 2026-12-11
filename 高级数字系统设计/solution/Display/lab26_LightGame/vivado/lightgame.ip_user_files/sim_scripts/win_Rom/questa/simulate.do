onbreak {quit -f}
onerror {quit -f}

vsim  -lib xil_defaultlib win_Rom_opt

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure
view signals

do {win_Rom.udo}

run 1000ns

quit -force
