## lab26_kbd.xdc —— 实验26 键盘子系统引脚约束(Nexys Video / Artix-7 XC7A200T)
## 时钟/复位/PS2 沿用实验22(表6.24);LED 扩展到 8 个用于显示按键结果。
## 注意:ps2_clk / ps2_data 必须加上拉(PULLUP true)。
## IOSTANDARD 若与你实验22能点亮的设置不同,请以实验22为准。

## 100MHz 主时钟
set_property -dict {PACKAGE_PIN R4  IOSTANDARD LVCMOS33} [get_ports clk100MHz]
create_clock -period 10.000 -name sys_clk_pin [get_ports clk100MHz]

## 复位(BTNC 中间按键,高有效)
set_property -dict {PACKAGE_PIN B22 IOSTANDARD LVCMOS33} [get_ports reset]

## LED[7:0]  显示最后一次按键(LED7=up LED6=down LED5=left LED4=right LED3=enter LED2=esc)
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN T15 IOSTANDARD LVCMOS33} [get_ports {led[1]}]
set_property -dict {PACKAGE_PIN T16 IOSTANDARD LVCMOS33} [get_ports {led[2]}]
set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports {led[3]}]
set_property -dict {PACKAGE_PIN V15 IOSTANDARD LVCMOS33} [get_ports {led[4]}]
set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports {led[5]}]
set_property -dict {PACKAGE_PIN W15 IOSTANDARD LVCMOS33} [get_ports {led[6]}]
set_property -dict {PACKAGE_PIN Y13 IOSTANDARD LVCMOS33} [get_ports {led[7]}]

## PS2 键盘接口(需上拉)
set_property -dict {PACKAGE_PIN W17 IOSTANDARD LVCMOS33 PULLUP true} [get_ports ps2_clk]
set_property -dict {PACKAGE_PIN N13 IOSTANDARD LVCMOS33 PULLUP true} [get_ports ps2_data]
