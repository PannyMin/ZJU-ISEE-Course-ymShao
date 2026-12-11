module top_layer1(
    input  wire [9:0] PosX, 
    input  wire [8:0] PosY,
    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4
    input  wire [24:0] hint_mask,
    input  wire         hint_valid,
    input  wire [4:0]  hint_presses,   // 暂未使用，可后续扩展显示数字
    input  wire         clk,   // ← 新增：驱动"按H键提示"汉字ROM所需的时钟
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output reg         RqFlag
);
//====================几何参数（与mid_layer保持一致，不变）=============================
    localparam SQ        = 48;
    localparam GAP        = 8;
    localparam GRID       = 5;
    localparam OUT_BD     = 8;
    localparam PITCH      = SQ + GAP;
    localparam LAMP_AREA  = GRID*SQ + (GRID-1)*GAP;
    localparam TOTAL      = LAMP_AREA + 2*OUT_BD;
    localparam BOX_X_START = (640 - TOTAL)/2;
    localparam BOX_Y_START = (480 - TOTAL)/2;
    localparam X_IN_S      = BOX_X_START + OUT_BD;
    localparam Y_IN_S      = BOX_Y_START + OUT_BD;

//====================光标部分（不变）=============================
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

//====================提示星形部分（不变）=============================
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

    wire [2:0] hint_row = hint_idx / 5;
    wire [2:0] hint_col = hint_idx % 5;

    wire [9:0] star_x0 = X_IN_S + hint_col * PITCH;
    wire [8:0] star_y0 = Y_IN_S + hint_row * PITCH;

    wire in_star_cell = hint_valid && hint_found &&
                         (PosX >= star_x0) && (PosX < star_x0 + SQ) &&
                         (PosY >= star_y0) && (PosY < star_y0 + SQ);

    wire [9:0] sx = PosX - star_x0;
    wire [8:0] sy = PosY - star_y0;

    localparam signed [6:0] SV0X=24, SV0Y=4;
    localparam signed [6:0] SV1X=29, SV1Y=18;
    localparam signed [6:0] SV2X=43, SV2Y=18;
    localparam signed [6:0] SV3X=32, SV3Y=26;
    localparam signed [6:0] SV4X=36, SV4Y=40;
    localparam signed [6:0] SV5X=24, SV5Y=32;
    localparam signed [6:0] SV6X=12, SV6Y=40;
    localparam signed [6:0] SV7X=16, SV7Y=26;
    localparam signed [6:0] SV8X=5,  SV8Y=18;
    localparam signed [6:0] SV9X=19, SV9Y=18;

    wire signed [10:0] psx = $signed({1'b0, sx});
    wire signed [10:0] psy = $signed({1'b0, sy});

    function automatic is_inside_edge;
        input signed [10:0] x1, y1, x2, y2, px, py;
        reg signed [21:0] cross;
        begin
            cross = (x2-x1)*(py-y1) - (y2-y1)*(px-x1);
            is_inside_edge = (cross >= 0);
        end
    endfunction

    wire pentagon_in = is_inside_edge(SV1X,SV1Y,SV3X,SV3Y,psx,psy) &&
                        is_inside_edge(SV3X,SV3Y,SV5X,SV5Y,psx,psy) &&
                        is_inside_edge(SV5X,SV5Y,SV7X,SV7Y,psx,psy) &&
                        is_inside_edge(SV7X,SV7Y,SV9X,SV9Y,psx,psy) &&
                        is_inside_edge(SV9X,SV9Y,SV1X,SV1Y,psx,psy);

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

//====================新增：'按H键提示' 文字部分=============================
    // 5个16x16汉字/字符点阵：按、H、键、提、示，每字32字节(16行 x 2字节/行)
    localparam HINT_CHAR_W   = 16;
    localparam HINT_CHAR_H   = 16;
    localparam HINT_CHAR_CNT = 5;

    // 位置：水平居中，垂直位置和top_layer里"Level n"文字一致(TEXT_Y0=62)
    localparam HINT_TEXT_X0 = (640 - HINT_CHAR_CNT*HINT_CHAR_W)/2;   // 280
    localparam HINT_TEXT_Y0 = 62;

    // 提前一拍坐标，用于对齐HzROM_Hint的1拍读延迟(和dog_layer/win_layer手法一致)
    wire [9:0] next_PosX_h = PosX + 1'b1;
    wire [8:0] next_PosY_h = PosY;

    wire next_in_hint_text = (next_PosX_h >= HINT_TEXT_X0) && (next_PosX_h < HINT_TEXT_X0 + HINT_CHAR_CNT*HINT_CHAR_W) &&
                              (next_PosY_h >= HINT_TEXT_Y0) && (next_PosY_h < HINT_TEXT_Y0 + HINT_CHAR_H);

    reg in_hint_text_reg;
    always @(posedge clk) begin
        in_hint_text_reg <= next_in_hint_text;
    end

    wire [6:0] next_local_x_h = next_PosX_h - HINT_TEXT_X0;   // 0~79
    wire [3:0] next_y_disp_h  = next_PosY_h - HINT_TEXT_Y0;   // 0~15
    wire [2:0] next_char_pos_h = next_local_x_h[6:4];          // 0~4
    wire [3:0] next_x_disp_h   = next_local_x_h[3:0];          // 0~15

    // addr = char_pos*32 + y_disp*2 + (x_disp>=8 ? 1 : 0)，范围0~159，需要8位地址
    wire [7:0] hint_text_addr = ({5'b0, next_char_pos_h} << 5) +
                                ({4'b0, next_y_disp_h} << 1) +
                                {7'b0, next_x_disp_h[3]};

    wire [7:0] hint_text_dout;
    HzROM_Hint u_hint_rom (
        .clk  (clk),
        .addr (hint_text_addr),   // 需要HzROM_Hint的addr端口改成[7:0]，见对话说明
        .dout (hint_text_dout)
    );

    // 位选择用"当前"像素的x_disp低3位(和dout到达的这一拍对齐)
    wire [6:0] cur_local_x_h   = PosX - HINT_TEXT_X0;
    wire [2:0] cur_x_disp_low_h = cur_local_x_h[2:0];
    wire hint_text_pixel = hint_text_dout[7 - cur_x_disp_low_h];

    wire is_hint_text = in_hint_text_reg && hint_text_pixel;

    localparam [7:0] HINT_TXT_R=8'd255, HINT_TXT_G=8'd255, HINT_TXT_B=8'd255;   // 白色文字

//====================输出合成（在原有基础上新增文字分支）=============================
    always @(*) begin
        red    = 8'd0;
        green  = 8'd0;
        blue   = 8'd0;
        RqFlag = 1'b0;

        // 提示星形
        if (is_hint_star) begin
            red    = STAR_R;
            green  = STAR_G;
            blue   = STAR_B;
            RqFlag = 1'b1;
        end

        // "按H键提示"文字
        if (is_hint_text) begin
            red    = HINT_TXT_R;
            green  = HINT_TXT_G;
            blue   = HINT_TXT_B;
            RqFlag = 1'b1;
        end

        // 光标环，优先级最高，覆盖前面两者
        if (is_cursor_ring) begin
            red    = CUR_R;
            green  = CUR_G;
            blue   = CUR_B;
            RqFlag = 1'b1;
        end
    end

endmodule