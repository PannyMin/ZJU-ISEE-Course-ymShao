`timescale 1ns / 1ps
//======================================================================
// kbd_decode.v
// 实验26 点灯游戏 —— 按键解码模块
// 把 data_process 的输出翻译成点灯游戏的 6 个控制脉冲(表6.29):
//   up/down/left/right : 光标移动    enter : 翻转灯    esc : 复位游戏
// 每个输出都是"按下那一次"产生的单周期(1个时钟)脉冲。
//
// 按键映射:
//   方向 = w/a/s/d(普通键) 或 ↑↓←→(扩展键, E0 前缀)
//     w=1D / ↑=E0,75   -> up        s=1B / ↓=E0,72 -> down
//     a=1C / ←=E0,6B   -> left       d=23 / →=E0,74 -> right
//   enter = Enter(5A)   esc = Esc(76)
//
// 关键点:
//   1) 只在"通码(按下)"时输出,released=1 的释放事件被忽略;
//   2) 方向键必须用 extended 限定,以区别于小键盘数字键(扫描码会撞);
//   3) 用 data_ready 的上升沿产生脉冲,因此无论上层把 read 接高电平,
//      还是由游戏控制器驱动 read(data_ready 持续多拍),都只出一个脉冲。
//======================================================================
module kbd_decode (
    input        clk,
    input        reset,
    input        data_ready,   // data_process 的按键有效标志
    input        released,     // 断码标志(1=该键为释放)
    input        extended,     // 扩展码标志(1=方向键等 E0 扩展键)
    input  [7:0] scan_code,    // 来自 ps2_interface 的扫描码
    output reg   up,
    output reg   down,
    output reg   left,
    output reg   right,
    output reg   enter,
    output reg   esc
);

    // data_ready 上升沿检测:保证每次按键只产生一个脉冲
    reg data_ready_d;
    always @(posedge clk)
        data_ready_d <= reset ? 1'b0 : data_ready;

    // press:检测到一次新的"通码(按下)"事件
    wire press = data_ready & ~data_ready_d & ~released;

    always @(posedge clk) begin
        if (reset) begin
            up <= 1'b0; down <= 1'b0; left <= 1'b0;
            right <= 1'b0; enter <= 1'b0; esc <= 1'b0;
        end else begin
            up    <= press & ( (~extended & (scan_code == 8'h1D))    // W
                             | ( extended & (scan_code == 8'h75)) ); // ↑
            down  <= press & ( (~extended & (scan_code == 8'h1B))    // S
                             | ( extended & (scan_code == 8'h72)) ); // ↓
            left  <= press & ( (~extended & (scan_code == 8'h1C))    // A
                             | ( extended & (scan_code == 8'h6B)) ); // ←
            right <= press & ( (~extended & (scan_code == 8'h23))    // D
                             | ( extended & (scan_code == 8'h74)) ); // →
            enter <= press &   (~extended & (scan_code == 8'h5A));   // Enter
            esc   <= press &   (~extended & (scan_code == 8'h76));   // Esc
        end
    end

endmodule
