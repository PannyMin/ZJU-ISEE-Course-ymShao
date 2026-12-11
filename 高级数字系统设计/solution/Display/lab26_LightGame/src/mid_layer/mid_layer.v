module mid_layer(
    input  wire [9:0] PosX, 
    input  wire [8:0] PosY,
    input  wire [24:0] light,   // light[n]=0表示灯亮(白)，=1表示灯灭(黑)
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output reg         RqFlag
);

    // ---------- 几何参数 ----------
    localparam SQ        = 48;   // 单个方灯边长
    localparam GAP        = 8;    // 灯与灯之间的间隔宽度
    localparam GRID       = 5;    // 5行5列
    localparam OUT_BD     = 8;   // 最外层边框厚度
    localparam PITCH      = SQ + GAP;               // 56
    localparam LAMP_AREA  = GRID*SQ + (GRID-1)*GAP;  // 5*48+4*8=272，纯灯格区域

    localparam TOTAL      = LAMP_AREA + 2*OUT_BD;    // 296，含外边框的总区域

    localparam X_START    = (640 - TOTAL)/2;   // 外边框起点X
    localparam Y_START    = (480 - TOTAL)/2;   // 外边框起点Y
    localparam X_IN_S     = X_START + OUT_BD;  // 灯格区起点X(边框内侧)
    localparam Y_IN_S     = Y_START + OUT_BD;  // 灯格区起点Y(边框内侧)

    // ---------- 颜色定义 ----------
    localparam [7:0] ON_R=8'd255,   ON_G=8'd190,   ON_B=8'd110;   // 灯亮 白色
    localparam [7:0] OFF_R=8'd0,    OFF_G=8'd0,    OFF_B=8'd0;    // 灯灭 黑色
    localparam [7:0] GAP_R=8'd60,  GAP_G=8'd60,  GAP_B=8'd60;  // 灯间隔 深灰色
    localparam [7:0] OUTBD_R=8'd60, OUTBD_G=8'd60,  OUTBD_B=8'd60; // 最外层边框 深灰色

    // ---------- 区域判断 ----------
    wire in_total = (PosX >= X_START) && (PosX < X_START + TOTAL) &&
                    (PosY >= Y_START) && (PosY < Y_START + TOTAL);

    wire in_lamp_area = (PosX >= X_IN_S) && (PosX < X_IN_S + LAMP_AREA) &&
                        (PosY >= Y_IN_S) && (PosY < Y_IN_S + LAMP_AREA);

    wire [9:0] local_x = PosX - X_IN_S;
    wire [8:0] local_y = PosY - Y_IN_S;

    wire [9:0] rem_x = local_x % PITCH;
    wire [8:0] rem_y = local_y % PITCH;

    wire is_gap = (rem_x >= SQ) || (rem_y >= SQ);   // 灯之间的间隔

    wire [2:0] col = local_x / PITCH;
    wire [2:0] row = local_y / PITCH;
    wire [4:0] idx = row * 5 + col;

    always @(*) begin
        if (in_lamp_area) begin
            RqFlag = 1'b1;
            if (is_gap) begin
                red = GAP_R; green = GAP_G; blue = GAP_B;
            end
            else begin
                if (light[idx] == 1'b0) begin
                    red = ON_R; green = ON_G; blue = ON_B;
                end else begin
                    red = OFF_R; green = OFF_G; blue = OFF_B;
                end
            end
        end
        else if (in_total) begin
            // 落在最外层边框范围内(灯格区之外、总区域之内)
            RqFlag = 1'b1;
            red = OUTBD_R; green = OUTBD_G; blue = OUTBD_B;
        end
        else begin
            RqFlag = 1'b0;   // 完全在区域外，交给底层显示
            red = 8'd0; green = 8'd0; blue = 8'd0;
        end
    end

endmodule