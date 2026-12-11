## keyboard.xdc —— 实验22 引脚约束(Nexys Video / Artix-7,教材表6.24)
## 注意:ps2_clk 和 ps2_data 两个引脚必须加上拉电阻(PULLUP true)

## 100MHz 主时钟
set_property -dict {PACKAGE_PIN R4  IOSTANDARD LVCMOS33} [get_ports clk100MHz]
create_clock -period 10.000 -name sys_clk_pin [get_ports clk100MHz]

## 复位(中间按键)
set_property -dict {PACKAGE_PIN B22 IOSTANDARD LVCMOS33} [get_ports reset]

## LED 指示灯
set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports w_led]   ;## LED3
set_property -dict {PACKAGE_PIN T16 IOSTANDARD LVCMOS33} [get_ports a_led]   ;## LED2
set_property -dict {PACKAGE_PIN T15 IOSTANDARD LVCMOS33} [get_ports s_led]   ;## LED1
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS33} [get_ports d_led]   ;## LED0

## PS2 键盘接口(需上拉)
set_property -dict {PACKAGE_PIN W17 IOSTANDARD LVCMOS33 PULLUP true} [get_ports ps2_clk]
set_property -dict {PACKAGE_PIN N13 IOSTANDARD LVCMOS33 PULLUP true} [get_ports ps2_data]
