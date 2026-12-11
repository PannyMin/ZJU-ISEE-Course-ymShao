onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix binary /game_process_control_tb/clk
add wave -noupdate -radix binary /game_process_control_tb/reset
add wave -noupdate -radix binary /game_process_control_tb/esc
add wave -noupdate -radix binary /game_process_control_tb/up
add wave -noupdate -radix binary /game_process_control_tb/down
add wave -noupdate -radix binary /game_process_control_tb/left
add wave -noupdate -radix binary /game_process_control_tb/right
add wave -noupdate -radix binary /game_process_control_tb/enter
add wave -noupdate -radix binary /game_process_control_tb/X
add wave -noupdate -radix binary /game_process_control_tb/Y
add wave -noupdate -radix binary /game_process_control_tb/light
add wave -noupdate -radix binary /game_process_control_tb/stage
add wave -noupdate -radix binary /game_process_control_tb/win
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1051243 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 89
configure wave -valuecolwidth 165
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
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {2818644 ps}
