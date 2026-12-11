module bottom_layer(
    input  wire [9:0] PosX,   // 0~639
    input  wire [8:0] PosY,   // 0~479
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output wire        RqFlag
);

    // 底层任何像素都要输出颜色，优先级最低，RqFlag恒为1
    assign RqFlag = 1'b1;

    // ---------- 几何参数 ----------
    localparam CHK_W    = 64;   // 左右棋盘格竖带宽度
    localparam BORDER   = 48;   // 边框厚度
    localparam BOX_W    = 640 - 2*CHK_W; // 边框方框宽度 = 512
    localparam BOX_H    = 480;           // 边框方框高度，自定
    localparam X_START  = CHK_W;              // 方框起点X，紧贴棋盘格竖带
    localparam Y_START  = (480 - BOX_H)/2;    // 方框起点Y，垂直居中

    // ---------- 颜色定义 ----------
    localparam [7:0] CHK_R0=8'd0,  CHK_G0=8'd0,  CHK_B0=8'd0;   // 棋盘格 暗色
    localparam [7:0] CHK_R1=8'd255,  CHK_G1=8'd255,  CHK_B1=8'd255;   // 棋盘格 亮色（灰白噪点感可用中间灰）
    localparam [7:0] BORDER_R=8'd0,   BORDER_G=8'd0,   BORDER_B=8'd0;     // 边框 黑色
    localparam [7:0] BG_R=8'd160,     BG_G=8'd160,     BG_B=8'd160;       // 背景/内部背景 统一浅灰

    // ---------- 区域判断 ----------
    wire in_chk_strip = (PosX < CHK_W) || (PosX >= 640 - CHK_W);

    wire in_box   = (PosX >= X_START) && (PosX < X_START + BOX_W) &&
                     (PosY >= Y_START) && (PosY < Y_START + BOX_H);
    wire in_border_ring = in_box &&
                     ((PosX < X_START + BORDER) || (PosX >= X_START + BOX_W - BORDER) ||
                      (PosY < Y_START + BORDER) || (PosY >= Y_START + BOX_H - BORDER));

    always @(*) begin
        if (in_chk_strip) begin
            // 左右棋盘格竖带：16像素为一格，32像素为一周期
            if ((PosX[4] ^ PosY[4]) == 1'b0) begin
                red = CHK_R1; green = CHK_G1; blue = CHK_B1;
            end else begin
                red = CHK_R0; green = CHK_G0; blue = CHK_B0;
            end
        end
        else if (in_box && in_border_ring) begin
            // 黑色边框
            red = BORDER_R; green = BORDER_G; blue = BORDER_B;
        end
        else begin
            // 方框内部 + 方框外(棋盘格以内)的所有区域，统一浅灰背景
            red = BG_R; green = BG_G; blue = BG_B;
        end
    end

endmodule