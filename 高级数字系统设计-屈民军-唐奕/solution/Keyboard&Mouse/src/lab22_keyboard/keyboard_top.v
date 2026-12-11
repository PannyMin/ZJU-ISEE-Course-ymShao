//======================================================================
// keyboard_top.v
// 实验22 —— 顶层测试模块
// 用 4 个 LED(w/a/s/d)显示最后一次按下的按键,其他 ASCII 键按下时全灭
//======================================================================
module keyboard_top (
    input      clk100MHz,   // R4  100MHz 主时钟
    input      reset,       // B22 中间按键
    input      ps2_clk,     // W17 (需上拉)
    input      ps2_data,    // N13 (需上拉)
    output reg w_led,       // U16 LED3
    output reg a_led,       // T16 LED2
    output reg s_led,       // T15 LED1
    output reg d_led        // T14 LED0
);

    // ---- 时钟:100MHz -> 25MHz ----
    wire sys_clk;
    dcm u_dcm (.clk_in(clk100MHz), .reset(reset), .clk_out(sys_clk));

    // ---- PS2 接口:串行 -> 并行扫描码 ----
    wire [7:0] scan_code;
    wire       scan_code_ready;
    wire       parity_error;
    ps2_interface u_if (
        .clk(sys_clk), .reset(reset),
        .ps2_clk(ps2_clk), .ps2_data(ps2_data),
        .scan_code(scan_code),
        .scan_code_ready(scan_code_ready),
        .parity_error(parity_error)
    );

    // ---- 数据处理:扫描码 -> ASCII + 标志 ----
    wire       extended, released, shift_key_on, data_ready;
    wire [7:0] ascii;
    data_process u_dp (
        .clk(sys_clk), .reset(reset),
        .scan_code(scan_code),
        .scan_code_ready(scan_code_ready),
        .read(1'b1),                 // 本模块与 data_process 同步,read 常接高电平
        .extended(extended),
        .released(released),
        .shift_key_on(shift_key_on),
        .ascii(ascii),
        .data_ready(data_ready)
    );

    // ---- 测试电路:带使能和清零的 D 寄存器驱动 LED(图6.82, 式6.36)----
    // key_on:一个 ASCII 键"按下"(非断码、非扩展/功能键)
    wire key_on = data_ready & ~released & ~ascii[7];
    wire w_on = (ascii == 8'h77) || (ascii == 8'h57); // w / W
    wire a_on = (ascii == 8'h61) || (ascii == 8'h41); // a / A
    wire s_on = (ascii == 8'h73) || (ascii == 8'h53); // s / S
    wire d_on = (ascii == 8'h64) || (ascii == 8'h44); // d / D

    always @(posedge sys_clk) begin
        if (reset) begin
            w_led <= 1'b0; a_led <= 1'b0; s_led <= 1'b0; d_led <= 1'b0;
        end else if (key_on) begin   // 只在按下 ASCII 键时刷新,显示"最后一次按键"
            w_led <= w_on;
            a_led <= a_on;
            s_led <= s_on;
            d_led <= d_on;
        end
    end

endmodule
