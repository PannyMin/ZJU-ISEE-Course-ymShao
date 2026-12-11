`timescale 1ns / 1ps
//======================================================================
// lab26_kbd_top.v  —— 键盘接口和处理电路
// 封装:ps2_interface + data_process + kbd_decode
// 输入 PS2 键盘信号,输出 7 个单周期控制脉冲
//======================================================================
module lab26_kbd_top (
    input        reset,      // 高有效
    input        ps2_clk,
    input        ps2_data,
    input        sys_clk,        
    output       up,
    output       down,
    output       left,
    output       right,
    output       enter,
    output       esc,
    output       hint
);
    wire [7:0] scan_code, ascii;
    wire       scan_code_ready, parity_error;
    wire       extended, released, shift_key_on, data_ready;

    // ---- PS2 接口:串行 -> 并行扫描码----
    ps2_interface u_if (
        .clk(sys_clk), .reset(reset),
        .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .scan_code(scan_code), .scan_code_ready(scan_code_ready),
        .parity_error(parity_error)
    );

    // ---- 数据处理:扫描码 -> ASCII + 标志----
    data_process u_dp (
        .clk(sys_clk), .reset(reset),
        .scan_code(scan_code), .scan_code_ready(scan_code_ready),
        .read(1'b1),
        .extended(extended), .released(released),
        .shift_key_on(shift_key_on), .ascii(ascii), .data_ready(data_ready)
    );

    // ---- 按键解码: 7 个游戏控制脉冲----
    // wire up, down, left, right, enter, esc, hint;
    kbd_decode u_dec (
        .clk(sys_clk), .reset(reset),
        .data_ready(data_ready), .released(released),
        .extended(extended), .scan_code(scan_code),
        .up(up), .down(down), .left(left), .right(right),
        .enter(enter), .esc(esc), .hint(hint)
    );
endmodule
