//======================================================================
// dcm.v
// 实验22 —— 时钟管理:100MHz -> 25MHz(供 PS2 接口与 VGA 共用)
//
// 说明:这里用最简单的 4 分频(100/4=25MHz)便于仿真和快速上手。
//   实际上板建议改用 Vivado 的 Clocking Wizard IP(MMCM/PLL),
//   把分频后的时钟经 BUFG 全局时钟网络驱动,时序更可靠。替换方法:
//     clk_wiz_0 u_clk (.clk_in1(clk_in), .clk_out1(clk_out), .reset(reset));
//======================================================================
module dcm (
    input  clk_in,    // 100MHz
    input  reset,
    output clk_out    // 25MHz
);
    reg [1:0] cnt = 2'd0;
    always @(posedge clk_in) begin
        if (reset) cnt <= 2'd0;
        else       cnt <= cnt + 1'b1;
    end
    assign clk_out = cnt[1];   // 每 2 个输入时钟翻转一次 -> 25MHz,占空比50%
endmodule
