module top_layer1(
    input  wire [9:0] PosX, 
    input  wire [8:0] PosY,
    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4
    input  wire [24:0] hint_mask,
    input  wire         hint_valid,
    input  wire [4:0]  hint_presses,   // 暂未使用，可后续扩展显示数字
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output reg         RqFlag
);
//====================几何参数（与mid_layer保持一致）=============================
    localparam SQ        = 48;
    localparam GAP        = 8;
    localparam GRID       = 5;
    localparam OUT_BD     = 8;
    localparam PITCH      = SQ + GAP;               // 56
    localparam LAMP_AREA  = GRID*SQ + (GRID-1)*GAP;  // 272
    localparam TOTAL      = LAMP_AREA + 2*OUT_BD;    // 296
    localparam BOX_X_START = (640 - TOTAL)/2;
    localparam BOX_Y_START = (480 - TOTAL)/2;
    localparam X_IN_S      = BOX_X_START + OUT_BD;
    localparam Y_IN_S      = BOX_Y_START + OUT_BD;

//====================光标部分=============================
    localparam CUR_BD = 4;
    wire [9:0] cur_x0 = X_IN_S + X * PITCH;
    wire [8:0] cur_y0 = Y_IN_S + Y * PITCH;
    wire in_cursor_cell = (PosX >= cur_x0) && (PosX < cur_x0 + SQ) &&
                          (PosY >= cur_y0) && (PosY < cur_y0 + SQ);
    wire [9:0] cx = PosX - cur_x0;
    wire [8:0] cy = PosY - cur_y0;
    wire is_cursor_ring = in_cursor_cell &&
                          ((cx < CUR_BD) || (cx >= SQ-CUR_BD) ||
                           (cy < CUR_BD) || (cy >= SQ-CUR_BD));
    localparam [7:0] CUR_R=8'd255, CUR_G=8'd0, CUR_B=8'd0;

//====================提示星形部分=============================
    // 1) 在hint_mask中找到最低位的1（行列最小的格子），组合逻辑优先编码器
    integer i;
    reg [4:0] hint_idx;
    reg       hint_found;
    always @(*) begin
        hint_idx   = 5'd0;
        hint_found = 1'b0;
        for (i = 0; i < 25; i = i + 1) begin
            if (!hint_found && hint_mask[i]) begin
                hint_idx   = i[4:0];
                hint_found = 1'b1;
            end
        end
    end

    // 2) 下标 -> 行列。假设 bit_index = row*5 + col，
    //    如果你的编码是 col*5 + row，把下面两行的 row/col 对调即可
    wire [2:0] hint_row = hint_idx / 5;
    wire [2:0] hint_col = hint_idx % 5;

    wire [9:0] star_x0 = X_IN_S + hint_col * PITCH;
    wire [8:0] star_y0 = Y_IN_S + hint_row * PITCH;

    wire in_star_cell = hint_valid && hint_found &&
                         (PosX >= star_x0) && (PosX < star_x0 + SQ) &&
                         (PosY >= star_y0) && (PosY < star_y0 + SQ);

    wire [9:0] sx = PosX - star_x0;
    wire [8:0] sy = PosY - star_y0;

//====================标准五角星（矢量顶点法）=============================
    // 10个顶点坐标：外顶点半径R=20，内顶点半径r=8（≈黄金比例0.382），
    // 中心(24,24)，在48x48格子内居中，顶点朝上
    localparam signed [6:0] SV0X=24, SV0Y=4;   // 外 顶点0(顶部)
    localparam signed [6:0] SV1X=29, SV1Y=18;  // 内
    localparam signed [6:0] SV2X=43, SV2Y=18;  // 外
    localparam signed [6:0] SV3X=32, SV3Y=26;  // 内
    localparam signed [6:0] SV4X=36, SV4Y=40;  // 外
    localparam signed [6:0] SV5X=24, SV5Y=32;  // 内
    localparam signed [6:0] SV6X=12, SV6Y=40;  // 外
    localparam signed [6:0] SV7X=16, SV7Y=26;  // 内
    localparam signed [6:0] SV8X=5,  SV8Y=18;  // 外
    localparam signed [6:0] SV9X=19, SV9Y=18;  // 内

    wire signed [10:0] psx = $signed({1'b0, sx});
    wire signed [10:0] psy = $signed({1'b0, sy});

    // 叉积测试：判断点(px,py)是否在有向边(x1,y1)->(x2,y2)的内侧(>=0)
    function automatic is_inside_edge;
        input signed [10:0] x1, y1, x2, y2, px, py;
        reg signed [21:0] cross;
        begin
            cross = (x2-x1)*(py-y1) - (y2-y1)*(px-x1);
            is_inside_edge = (cross >= 0);
        end
    endfunction

    // 中心五边形（内顶点 V1,V3,V5,V7,V9 依次连接）
    wire pentagon_in = is_inside_edge(SV1X,SV1Y,SV3X,SV3Y,psx,psy) &&
                        is_inside_edge(SV3X,SV3Y,SV5X,SV5Y,psx,psy) &&
                        is_inside_edge(SV5X,SV5Y,SV7X,SV7Y,psx,psy) &&
                        is_inside_edge(SV7X,SV7Y,SV9X,SV9Y,psx,psy) &&
                        is_inside_edge(SV9X,SV9Y,SV1X,SV1Y,psx,psy);

    // 5个尖角三角形（每个由相邻两个内顶点+中间的外顶点组成）
    wire tri0_in = is_inside_edge(SV9X,SV9Y,SV0X,SV0Y,psx,psy) &&
                   is_inside_edge(SV0X,SV0Y,SV1X,SV1Y,psx,psy) &&
                   is_inside_edge(SV1X,SV1Y,SV9X,SV9Y,psx,psy);
    wire tri1_in = is_inside_edge(SV1X,SV1Y,SV2X,SV2Y,psx,psy) &&
                   is_inside_edge(SV2X,SV2Y,SV3X,SV3Y,psx,psy) &&
                   is_inside_edge(SV3X,SV3Y,SV1X,SV1Y,psx,psy);
    wire tri2_in = is_inside_edge(SV3X,SV3Y,SV4X,SV4Y,psx,psy) &&
                   is_inside_edge(SV4X,SV4Y,SV5X,SV5Y,psx,psy) &&
                   is_inside_edge(SV5X,SV5Y,SV3X,SV3Y,psx,psy);
    wire tri3_in = is_inside_edge(SV5X,SV5Y,SV6X,SV6Y,psx,psy) &&
                   is_inside_edge(SV6X,SV6Y,SV7X,SV7Y,psx,psy) &&
                   is_inside_edge(SV7X,SV7Y,SV5X,SV5Y,psx,psy);
    wire tri4_in = is_inside_edge(SV7X,SV7Y,SV8X,SV8Y,psx,psy) &&
                   is_inside_edge(SV8X,SV8Y,SV9X,SV9Y,psx,psy) &&
                   is_inside_edge(SV9X,SV9Y,SV7X,SV7Y,psx,psy);

    wire is_hint_star = in_star_cell &&
                         (pentagon_in || tri0_in || tri1_in || tri2_in || tri3_in || tri4_in);

    localparam [7:0] STAR_R=8'd255, STAR_G=8'd0, STAR_B=8'd0;

//====================输出合成（光标与提示星形相互独立）=============================
    always @(*) begin
        // 默认背景（不点亮，交给下层）
        red    = 8'd0;
        green  = 8'd0;
        blue   = 8'd0;
        RqFlag = 1'b0;

        // 先画提示星形（如果有效）
        if (is_hint_star) begin
            red    = STAR_R;
            green  = STAR_G;
            blue   = STAR_B;
            RqFlag = 1'b1;
        end

        // 再画光标环，如果和星形像素重叠，光标环覆盖在最上层
        // （两者独立判断，只是在极少数重叠像素上需要一个先后顺序，避免颜色冲突）
        if (is_cursor_ring) begin
            red    = CUR_R;
            green  = CUR_G;
            blue   = CUR_B;
            RqFlag = 1'b1;
        end
    end

endmodule