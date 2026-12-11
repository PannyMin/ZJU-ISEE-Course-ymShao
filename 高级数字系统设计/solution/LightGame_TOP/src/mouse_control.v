`timescale 1ns / 1ps
//======================================================================
// mouse_control.v  —— 实验26 鼠标控制映射
//----------------------------------------------------------------------
// 把 ps2_mouse_interface 的输出翻译成点灯游戏的控制脉冲(与键盘同格式):
//   移动:累积位移 + 阈值。鼠标向某方向累计推过 THRESHOLD 像素,
//         就发一个方向脉冲(光标走一格),然后该方向累加清零。
//   按键:边沿触发,按一下只发一个脉冲。
//         左键 -> enter(翻转灯)  右键 -> hint(提示)  中键 -> esc(复位)
//
// 每个输出都是单周期(1个时钟)脉冲,可直接和键盘的脉冲 OR 合并。
//----------------------------------------------------------------------
// 说明:x_increment/y_increment 是 9 位补码(带符号),data_ready 有效时
//   表示这一拍带来一包新的位移量;两次 data_ready 之间累加。
//   PS2 鼠标 Y 向上为正,而屏幕/格子 Y 向下为正,这里对 Y 做了方向对齐:
//   鼠标上移(Y+)-> up,下移(Y-)-> down。X 右为正 -> right。
//======================================================================
module mouse_control #(
    parameter signed [9:0] THRESHOLD = 10'sd24   // 走一格所需累计位移(像素),可调手感
)(
    input               clk,
    input               reset,
    input               data_ready,     // 鼠标一包数据有效(单周期)
    input        [8:0]  x_increment,    // X 位移(9位补码,右为正)
    input        [8:0]  y_increment,    // Y 位移(9位补码,上为正)
    input               left_button,
    input               right_button,
    input               middle_button,
    output reg          up,
    output reg          down,
    output reg          left,
    output reg          right,
    output reg          enter,          // 左键 -> 翻转灯
    output reg          hint,           // 右键 -> 提示
    output reg          esc             // 中键 -> 复位
);

    // ---------- 位移累加器(带符号,足够容纳多次累积)----------
    reg signed [11:0] acc_x, acc_y;

    // 把 9 位补码位移符号扩展到 12 位
    wire signed [11:0] dx = {{3{x_increment[8]}}, x_increment};
    wire signed [11:0] dy = {{3{y_increment[8]}}, y_increment};

    always @(posedge clk) begin
        if (reset) begin
            acc_x <= 12'sd0; acc_y <= 12'sd0;
            up <= 0; down <= 0; left <= 0; right <= 0;
        end else begin
            // 默认脉冲拉低
            up <= 0; down <= 0; left <= 0; right <= 0;

            // 有新数据包时先把本次位移累加进来
            if (data_ready) begin
                acc_x <= acc_x + dx;
                acc_y <= acc_y + dy;
            end else begin
                // 无新数据时:检查累加值是否越过阈值,越过则发脉冲并回退一格
                if (acc_x >= THRESHOLD) begin
                    right <= 1'b1;
                    acc_x <= acc_x - THRESHOLD;
                end else if (acc_x <= -THRESHOLD) begin
                    left  <= 1'b1;
                    acc_x <= acc_x + THRESHOLD;
                end

                if (acc_y >= THRESHOLD) begin
                    up    <= 1'b1;              // 鼠标上移 -> 光标上移
                    acc_y <= acc_y - THRESHOLD;
                end else if (acc_y <= -THRESHOLD) begin
                    down  <= 1'b1;              // 鼠标下移 -> 光标下移
                    acc_y <= acc_y + THRESHOLD;
                end
            end
        end
    end

    // ---------- 按键边沿检测:按一下只发一个脉冲 ----------
    reg lb_d, rb_d, mb_d;
    always @(posedge clk) begin
        if (reset) begin
            lb_d <= 0; rb_d <= 0; mb_d <= 0;
            enter <= 0; hint <= 0; esc <= 0;
        end else begin
            lb_d <= left_button;
            rb_d <= right_button;
            mb_d <= middle_button;
            enter <= left_button   & ~lb_d;   // 左键上升沿
            hint  <= right_button  & ~rb_d;   // 右键上升沿
            esc   <= middle_button & ~mb_d;   // 中键上升沿
        end
    end

endmodule
