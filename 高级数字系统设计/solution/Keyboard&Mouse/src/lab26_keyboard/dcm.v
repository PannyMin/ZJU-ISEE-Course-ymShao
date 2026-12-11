`timescale 1ns / 1ps
//======================================================================
// dcm.v
// 实验22/26 —— 时钟管理:100MHz -> 25MHz(供 PS2 接口与 VGA 共用)
//
// 说明:用最简单的 4 分频(100/4=25MHz)便于仿真和快速上手。
//   * 时钟必须持续运行,不能用 reset 去冻结计数器,否则复位期间下游
//     没有时钟沿,各模块的同步复位 if(reset) 无法生效(寄存器停在 X)。
//   * 实际上板建议改用 Vivado 的 Clocking Wizard IP(MMCM/PLL),
//     把分频后的时钟经 BUFG 全局时钟网络驱动,时序更可靠。替换方法:
//        
//======================================================================
module dcm (
    input  clk_in,    // 100MHz
    input  reset,     // 保留端口(本简易实现不用它冻结时钟)
    output clk_out    // 25MHz
);
    clk_wiz_0 u_clk (.clk_in1(clk_in), .clk_out1(clk_out), .reset(reset));
endmodule
