module display_top(
    input  wire [9:0] PosX,   // 0~639
    input  wire [8:0] PosY,   // 0~479

    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4

    input  wire [2:0] stage,  // level
    input  wire       win,    // 是否通关
    input  wire [24:0] light, // light[n]=0表示灯亮(白)，=1表示灯灭(黑)
    
    input  wire clk,

    input  wire [24:0] hint_mask,
    input  wire         hint_valid,
    input  wire [4:0]  hint_presses,   // 可选，显示最少点击次数

    input  wire [1:0] game_mode,   // 0:菜单, 1:经典, 2:肉鸽
    input  wire [1:0] menu_cursor, // 菜单页光标位置：1=经典，2=肉鸽

    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue
);

    wire [7:0] red0, green0, blue0;   // 菜单
    wire [7:0] red1, green1, blue1;   // 经典
    wire [7:0] red2, green2, blue2;   // 肉鸽

    //菜单实例
    display0 dis0_inst(
        .PosX(PosX),
        .PosY(PosY),
        .menu_cursor(menu_cursor),
        .pixel_clk(clk),
        .red(red0),
        .green(green0),
        .blue(blue0)
    );

    //经典实例
    display1 dis1_inst(
        .PosX(PosX),
        .PosY(PosY),
        .X(X),
        .Y(Y),
        .clk(clk),
        .stage(stage),
        .win(win),
        .light(light),
        .red(red1),
        .green(green1),
        .blue(blue1)
    );

    //肉鸽实例
    display2 dis2_inst(
        .PosX(PosX),
        .PosY(PosY),
        .X(X),
        .Y(Y),
        .clk(clk),
        .hint_mask(hint_mask),
        .hint_valid(hint_valid),
        .hint_presses(hint_presses),
        .light(light),
        .red(red2),
        .green(green2),
        .blue(blue2)
    );

    //根据game_mode选择输出
    always @(*) begin
        case (game_mode)
            2'd0: begin // 菜单
                red   = red0;
                green = green0;
                blue  = blue0;
            end
            2'd1: begin // 经典
                red   = red1;
                green = green1;
                blue  = blue1;
            end
            2'd2: begin // 肉鸽
                red   = red2;
                green = green2;
                blue  = blue2;
            end
            default: begin // 未定义模式，输出黑色兜底
                red   = 8'd0;
                green = 8'd0;
                blue  = 8'd0;
            end
        endcase
    end

endmodule