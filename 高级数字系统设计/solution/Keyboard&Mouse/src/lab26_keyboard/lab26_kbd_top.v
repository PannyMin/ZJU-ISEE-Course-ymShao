`timescale 1ns / 1ps
//======================================================================
// lab26_kbd_top.v
// 实验26 点灯游戏 —— 键盘子系统顶层(可下板验证)
//
// 数据链:PS2键盘 -> ps2_interface -> data_process -> kbd_decode
//         -> 6个控制脉冲 up/down/left/right/enter/esc
//
// 下板验证方式:用 8 个 LED 显示"最后一次按下的键"(one-hot 锁存),
//   LED7=up  LED6=down  LED5=left  LED4=right  LED3=enter  LED2=esc
//   LED1=parity_error(校验错误指示,可忽略)  LED0=保留
// 按 W/A/S/D 或 方向键 时对应方向 LED 点亮;按 Enter/Esc 点亮对应 LED。
// 由此可在硬件上确认键盘解码正确,再接入点灯游戏的进程控制模块。
//======================================================================
module lab26_kbd_top (
    input        clk100MHz,   // R4  100MHz 主时钟
    input        reset,       // B22 BTNC 复位(高有效)
    input        ps2_clk,     // W17 (需上拉)
    input        ps2_data,    // N13 (需上拉)
    output [7:0] led
);

    // ---- 时钟:100MHz -> 25MHz(上板请改用 Clocking Wizard,详见 dcm.v)----
    wire sys_clk;
    dcm u_dcm (.clk_in(clk100MHz), .reset(reset), .clk_out(sys_clk));

    // ---- PS2 接口:串行 -> 并行扫描码(复用实验22)----
    wire [7:0] scan_code;
    wire       scan_code_ready, parity_error;
    ps2_interface u_if (
        .clk(sys_clk), .reset(reset),
        .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .scan_code(scan_code),
        .scan_code_ready(scan_code_ready),
        .parity_error(parity_error)
    );

    // ---- 数据处理:扫描码 -> ASCII + 标志(复用实验22)----
    wire       extended, released, shift_key_on, data_ready;
    wire [7:0] ascii;
    data_process u_dp (
        .clk(sys_clk), .reset(reset),
        .scan_code(scan_code),
        .scan_code_ready(scan_code_ready),
        .read(1'b1),                 // 键盘测试:read 常接高电平
        .extended(extended),
        .released(released),
        .shift_key_on(shift_key_on),
        .ascii(ascii),
        .data_ready(data_ready)
    );

    // ---- 按键解码:-> 6 个游戏控制脉冲(实验26 新增)----
    wire up, down, left, right, enter, esc;
    kbd_decode u_dec (
        .clk(sys_clk), .reset(reset),
        .data_ready(data_ready),
        .released(released),
        .extended(extended),
        .scan_code(scan_code),
        .up(up), .down(down), .left(left), .right(right),
        .enter(enter), .esc(esc)
    );

    // ---- LED 显示:锁存最后一次按键(one-hot),便于肉眼验证 ----
    reg [7:2] keyreg;
    always @(posedge sys_clk) begin
        if (reset)      keyreg <= 6'b000000;
        else if (up)    keyreg <= 6'b100000;   // LED7
        else if (down)  keyreg <= 6'b010000;   // LED6
        else if (left)  keyreg <= 6'b001000;   // LED5
        else if (right) keyreg <= 6'b000100;   // LED4
        else if (enter) keyreg <= 6'b000010;   // LED3
        else if (esc)   keyreg <= 6'b000001;   // LED2 (也可用于清屏/复位游戏)
    end

    assign led[7:2] = keyreg;
    assign led[1]   = parity_error;   // 校验错误指示(可忽略)
    assign led[0]   = 1'b0;

endmodule
