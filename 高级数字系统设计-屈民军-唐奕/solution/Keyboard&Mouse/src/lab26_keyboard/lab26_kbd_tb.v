`timescale 1ns / 1ps
//======================================================================
// lab26_kbd_tb.v
// 实验26 键盘子系统测试:例化顶层 lab26_kbd_top,自带 PS2 帧发生器
// 依次发送 W/A/S/D/Enter/Esc、一个方向键(↑=E0,75)、以及一次释放(F0,1D)
// 观察 6 个控制脉冲和 LED 锁存结果
//======================================================================
module lab26_kbd_tb;

    localparam CLK100_PERIOD = 10;    // 100MHz
    localparam PS2_HALF      = 1000;  // PS2 半位周期(远小于看门狗60us)

    reg        clk100 = 1'b0;
    reg        reset  = 1'b1;
    reg        ps2_clk_r  = 1'b1;
    reg        ps2_data_r = 1'b1;
    wire [7:0] led;

    lab26_kbd_top uut (
        .clk100MHz(clk100),
        .reset(reset),
        .ps2_clk(ps2_clk_r),
        .ps2_data(ps2_data_r),
        .led(led)
    );

    always #(CLK100_PERIOD/2) clk100 = ~clk100;

    // 发送 1 位:数据在时钟高电平准备好,主机在下降沿采样
    task send_bit(input b);
    begin
        ps2_data_r = b;
        #(PS2_HALF);
        ps2_clk_r = 1'b0;   // 下降沿采样
        #(PS2_HALF);
        ps2_clk_r = 1'b1;
    end
    endtask

    // 发送 1 字节:起始(0)+8数据(低位在前)+奇校验+停止(1)
    task send_byte(input [7:0] data);
        integer i; reg parity;
    begin
        parity = ~(^data);
        send_bit(1'b0);
        for (i = 0; i < 8; i = i + 1) send_bit(data[i]);
        send_bit(parity);
        send_bit(1'b1);
        ps2_clk_r = 1'b1; ps2_data_r = 1'b1;
        #(PS2_HALF*6);
    end
    endtask

    // 监视 6 个控制脉冲(探测顶层内部信号)
    always @(posedge uut.sys_clk) begin
        if (uut.up)    $display("[%0t] pulse: UP     led=%b", $time, led);
        if (uut.down)  $display("[%0t] pulse: DOWN   led=%b", $time, led);
        if (uut.left)  $display("[%0t] pulse: LEFT   led=%b", $time, led);
        if (uut.right) $display("[%0t] pulse: RIGHT  led=%b", $time, led);
        if (uut.enter) $display("[%0t] pulse: ENTER  led=%b", $time, led);
        if (uut.esc)   $display("[%0t] pulse: ESC    led=%b", $time, led);
    end

    initial begin
        reset = 1'b1;
        #(CLK100_PERIOD*40);
        reset = 1'b0;
        #(CLK100_PERIOD*40);

        $display("==== 发送 W(1D) 期望 UP ====");
        send_byte(8'h1D);
        $display("==== 发送 A(1C) 期望 LEFT ====");
        send_byte(8'h1C);
        $display("==== 发送 S(1B) 期望 DOWN ====");
        send_byte(8'h1B);
        $display("==== 发送 D(23) 期望 RIGHT ====");
        send_byte(8'h23);
        $display("==== 发送 Enter(5A) 期望 ENTER ====");
        send_byte(8'h5A);
        $display("==== 发送 方向键 UP(E0,75) 期望 UP ====");
        send_byte(8'hE0);
        send_byte(8'h75);
        $display("==== 发送 Esc(76) 期望 ESC ====");
        send_byte(8'h76);
        $display("==== 释放 W(F0,1D) 期望:无脉冲 ====");
        send_byte(8'hF0);
        send_byte(8'h1D);

        #(PS2_HALF*20);
        $display("==== 仿真结束, 最终 led=%b ====", led);
        $finish;
    end

endmodule
