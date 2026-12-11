`timescale 1ns / 1ps

module vga_sync_tb;

    // 输入
    reg pixel_clk;
    reg reset;

    // 输出
    wire hSync;
    wire vSync;
    wire DE;
    wire [9:0] x_pos;
    wire [9:0] y_pos;

    // 实例化 VGA 行帧同步电路
    vga_sync uut_vga (
        .pixel_clk(pixel_clk),
        .reset(reset),
        .hSync(hSync),
        .vSync(vSync),
        .DE(DE),
        .x_pos(x_pos),
        .y_pos(y_pos)
    );

    // 产生 25MHz 像素时钟 (周期 40ns)
    initial begin
        pixel_clk = 0;
        forever #20 pixel_clk = ~pixel_clk;
    end

    initial begin
        // 初始化
        reset = 1;
        #100;
        reset = 0;

        $display("VGA Sync Simulation Started...");

        // 仿真运行一段时间
        // 行周期 H_TOTAL = 800 个时钟周期，即 800 * 40ns = 32,000 ns (32us)
        // 运行约 100us，观察到完整的前 3 行扫描
        #20000000;

        $display("Simulation finished. Check waveforms for h_cnt and v_cnt rollover.");
        $stop;
    end

endmodule