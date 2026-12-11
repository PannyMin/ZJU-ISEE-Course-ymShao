`timescale 1ns / 1ps // 定义时间单位为 ns，精度为 ps

module syncGenerator_tb;

    // 变量声明
    reg pixel_clk;
    reg reset;

    wire [9:0] PosX;
    wire [8:0] PosY;
    wire hSync;
    wire vSync;
    wire DE;


    // 实例化被测模块 (DUT - Device Under Test)
    syncGenarator u_sync_gen (
        .pixel_clk(pixel_clk),
        .reset(reset),
        .PosX(PosX),
        .PosY(PosY),
        .hSync(hSync),
        .vSync(vSync),
        .DE(DE)
    );

    // 时钟生成 (模拟 25MHz 像素时钟)
    // 周期 = 1s / 25MHz = 40ns
    // 半周期 = 20ns
    initial begin
        pixel_clk = 0;
        forever #20 pixel_clk = ~pixel_clk; 
    end

    // 仿真
    initial begin
        // 初始化
        reset = 1; 
        
        #100; 
        
        // 释放复位
        reset = 0;

        #20000000; 

        // 结束仿真
        $stop; 
    end

endmodule