module top_layer(
    input  wire [9:0] PosX, 
    input  wire [8:0] PosY,
    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4
    input  wire [2:0] stage,  // 暂时不用
    input  wire       win,    // 暂时不用
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output reg         RqFlag
);

    // ==========================================================
    // 几何参数：必须与mid_layer完全一致，否则光标会和灯格错位
    // ==========================================================
    localparam SQ        = 48;   // 单个方灯边长
    localparam GAP        = 8;    // 灯间隔
    localparam GRID       = 5;    // 5行5列
    localparam OUT_BD     = 8;   // 最外层边框厚度
    localparam PITCH      = SQ + GAP;               // 56
    localparam LAMP_AREA  = GRID*SQ + (GRID-1)*GAP;  // 272
    localparam TOTAL      = LAMP_AREA + 2*OUT_BD;    // 296

    localparam BOX_X_START = (640 - TOTAL)/2;
    localparam BOX_Y_START = (480 - TOTAL)/2;
    localparam X_IN_S      = BOX_X_START + OUT_BD;   // 灯格区起点X
    localparam Y_IN_S      = BOX_Y_START + OUT_BD;   // 灯格区起点Y

    // ==========================================================
    // 光标区域判断
    // ==========================================================
    localparam CUR_BD = 4;   // 光标边框线宽

    // 当前光标所在格子的左上角坐标
    wire [9:0] cur_x0 = X_IN_S + X * PITCH;
    wire [8:0] cur_y0 = Y_IN_S + Y * PITCH;

    // 像素是否落在光标所在的48x48格子范围内
    wire in_cursor_cell = (PosX >= cur_x0) && (PosX < cur_x0 + SQ) &&
                          (PosY >= cur_y0) && (PosY < cur_y0 + SQ);

    // 是否落在格子最外圈CUR_BD像素厚度上(画一个空心方框)
    wire [9:0] cx = PosX - cur_x0;
    wire [8:0] cy = PosY - cur_y0;
    wire is_cursor_ring = in_cursor_cell &&
                          ((cx < CUR_BD) || (cx >= SQ-CUR_BD) ||
                           (cy < CUR_BD) || (cy >= SQ-CUR_BD));

    localparam [7:0] CUR_R=8'd255, CUR_G=8'd0, CUR_B=8'd0;  // 光标颜色 红色

    // ==========================================================
    // 输出
    // ==========================================================
    always @(*) begin
        if (is_cursor_ring) begin
            RqFlag = 1'b1;
            red = CUR_R; green = CUR_G; blue = CUR_B;
        end
        else begin
            RqFlag = 1'b0;   // 其余像素透明，交给下层(mid_layer/bottom_layer)显示
            red = 8'd0; green = 8'd0; blue = 8'd0;
        end
    end

endmodule