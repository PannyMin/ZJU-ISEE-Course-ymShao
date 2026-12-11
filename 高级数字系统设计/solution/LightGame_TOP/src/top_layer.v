module top_layer(
    input  wire [9:0] PosX, 
    input  wire [8:0] PosY,
    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4
    input  wire [2:0] stage,  // level
    input  wire       win,    // 是否通关
    input  wire       clk,    // ← 新增：驱动win图片ROM所需的时钟
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output reg         RqFlag
);

//====================光标部分（不变）=============================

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


//====================文字部分（不变）=============================

    localparam CHAR_W  = 8;
    localparam CHAR_H  = 16;
    localparam MAX_CHARS = 7;

    localparam TEXT_X0 = (640 - MAX_CHARS*CHAR_W)/2;
    localparam TEXT_Y0 = 62;

    localparam A_L=7'd6, A_W=7'd7, A_e=7'd8, A_i=7'd9, A_l=7'd10, A_n=7'd11, A_v=7'd12;
    localparam BLANK = 7'd15;

    reg [6:0] char_code [0:MAX_CHARS-1];
    reg [2:0] char_cnt;

    always @(*) begin
        if (win) begin
            char_code[0]=A_W; char_code[1]=A_i; char_code[2]=A_n;
            char_code[3]=BLANK; char_code[4]=BLANK; char_code[5]=BLANK; char_code[6]=BLANK;
            char_cnt = 3;
        end else begin
            char_code[0]=A_L; char_code[1]=A_e; char_code[2]=A_v; char_code[3]=A_e;char_code[4]=A_l;                        
            char_code[5]=BLANK;
			char_code[6]={4'b0000, stage};
            char_cnt = 7;
        end
    end

    wire in_text_row = (PosY >= TEXT_Y0) && (PosY < TEXT_Y0 + CHAR_H);
    wire in_text_col = (PosX >= TEXT_X0) && (PosX < TEXT_X0 + char_cnt*CHAR_W);
    wire in_text = in_text_row && in_text_col;

    wire [9:0] text_local_x = PosX - TEXT_X0;
    wire [3:0] y_disp       = PosY - TEXT_Y0;
    wire [2:0] char_pos     = text_local_x[9:3];
    wire [2:0] x_disp       = text_local_x[2:0];

    wire [6:0] disp_ascii = char_code[char_pos];
    wire       is_blank   = (disp_ascii == BLANK);

    wire [10:0] addr = {disp_ascii, y_disp};
    wire [7:0]  d;

    font_rom u_font_rom (
        .a   (addr),
        .spo (d)
    );

    wire text_pixel = d[7 - x_disp];

    localparam [7:0] TXT_R=8'd255, TXT_G=8'd255, TXT_B=8'd255;


//====================新增：通关图片部分=============================

    // 图片几何参数：160x140，屏幕居中
    localparam IMG_W = 160;
    localparam IMG_H = 140;
    localparam IMG_X_START = (640 - IMG_W) / 2;   // 240
    localparam IMG_Y_START = (480 - IMG_H) / 2;   // 170

    // 提前一拍坐标，用于对齐ROM的1拍读延迟（和dog_layer手法一致）
    wire [9:0] next_PosX = PosX + 1'b1;
    wire [8:0] next_PosY = PosY;

    wire [9:0] next_ImgDispX = next_PosX - IMG_X_START;
    wire [8:0] next_ImgDispY = next_PosY - IMG_Y_START;

    wire ImgOutEn = win &&
                    (next_PosX >= IMG_X_START) && (next_PosX < IMG_X_START + IMG_W) &&
                    (next_PosY >= IMG_Y_START) && (next_PosY < IMG_Y_START + IMG_H);

    reg ImgOutEn_reg;
    always @(posedge clk) begin
        ImgOutEn_reg <= ImgOutEn;
    end

    // 线性地址 addr = row*160 + col，深度22400，向上取整到15位(32768)交给IP核
    wire [14:0] img_addr = next_ImgDispY * IMG_W + next_ImgDispX[7:0];

    // ---- IP核ROM实例：需要用IP核向导生成，模块名/端口名请对照你实际生成的模块调整 ----
    wire [23:0] img_qspo;
    win_Rom u_win_rom (
        .clk     (clk),
        .a       (img_addr),
        .qspo    (img_qspo),
        .qspo_ce (1'b1)
    );

    wire [7:0] img_r = img_qspo[23:16];
    wire [7:0] img_g = img_qspo[15:8];
    wire [7:0] img_b = img_qspo[7:0];


//====================输出（在原有基础上新增最高优先级分支）=============================
	    always @(*) begin
        if (ImgOutEn_reg) begin
            // 通关图片：优先级最高，盖住光标和文字
            RqFlag = 1'b1;
            red = img_r; green = img_g; blue = img_b;
        end
        else if (is_cursor_ring) begin
            RqFlag = 1'b1;
            red = CUR_R; green = CUR_G; blue = CUR_B;
        end
        else if (in_text && !is_blank && text_pixel) begin
            RqFlag = 1'b1;
            red = TXT_R; green = TXT_G; blue = TXT_B;
        end
        else begin
            RqFlag = 1'b0;
            red = 8'd0; green = 8'd0; blue = 8'd0;
        end
    end

endmodule