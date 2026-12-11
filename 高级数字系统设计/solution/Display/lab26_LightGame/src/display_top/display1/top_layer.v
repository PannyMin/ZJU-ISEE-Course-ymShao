module top_layer(
    input  wire [9:0] PosX, 
    input  wire [8:0] PosY,
    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4
    input  wire [2:0] stage,  // level
    input  wire       win,    // 是否通关
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output reg         RqFlag
);

//====================光标部分=============================

    // 几何参数：必须与mid_layer完全一致，否则光标会和灯格错位
    localparam SQ        = 48;   // 单个方灯边长
    localparam GAP        = 8;    // 灯间隔
    localparam GRID       = 5;    // 5行5列
    localparam OUT_BD     = 8;   // 最外层边框厚度
    localparam PITCH      = SQ + GAP;               // 56
    localparam LAMP_AREA  = GRID*SQ + (GRID-1)*GAP;  // 272
    localparam TOTAL      = LAMP_AREA + 2*OUT_BD;    // 296

    localparam BOX_X_START = (640 - TOTAL)/2;
    localparam BOX_Y_START = (480 - TOTAL)/2; //92
    localparam X_IN_S      = BOX_X_START + OUT_BD;   // 灯格区起点X
	localparam Y_IN_S      = BOX_Y_START + OUT_BD;   // 灯格区起点Y
	
    // 光标区域判断 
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


//====================文字部分=============================
    // ==========================================================
    // 2. 文字信息区：字符串"Level n"或"Win"
    // ==========================================================
    localparam CHAR_W  = 8;    // 字符原始宽度(像素)
    localparam CHAR_H  = 16;   // 字符原始高度(像素)
    localparam MAX_CHARS = 7;  // "Level 0"共7个字符(含空格)

    localparam TEXT_X0 = (640 - MAX_CHARS*CHAR_W)/2;      // 文字区水平居中
    localparam TEXT_Y0 = 62;         // 放在边框上方留白区垂直居中,48是黑色边框

    // ---------- 2.1 字符串内容确定：每个字符位置对应的字库地址 ----------
    // 字库zk.coe顺序: 0="0" 1="1" 2="2" 3="3" 4="4" 5="5" 6="L" 7="e" 8="v" 9="l" 10="W" 11="i" 12="n"
    localparam A_L=7'd6, A_W=7'd7, A_e=7'd8, A_i=7'd9, A_l=7'd10, A_n=7'd11, A_v=7'd12;
    localparam BLANK = 7'd15;   // 约定15为空白，字库中不存在，单独判断跳过

    reg [6:0] char_code [0:MAX_CHARS-1];  // 每个字符位置对应的字库地址
    reg [2:0] char_cnt;                    // 实际字符数(用于确定文字区宽度)

    always @(*) begin
        if (win) begin
            char_code[0]=A_W; char_code[1]=A_i; char_code[2]=A_n;
            char_code[3]=BLANK; char_code[4]=BLANK; char_code[5]=BLANK; char_code[6]=BLANK;
            char_cnt = 3;
        end else begin
            char_code[0]=A_L; char_code[1]=A_e; char_code[2]=A_v; char_code[3]=A_l;
            char_code[4]=BLANK;                       // 空格
            char_code[5]={4'b0000, stage};             // 数字0~5恰好对应字库地址0~5
            char_code[6]=BLANK;
            char_cnt = 6;
        end
    end

    // ---------- 2.2 判断当前像素是否落在文字区，及所属字符位置 ----------
    wire in_text_row = (PosY >= TEXT_Y0) && (PosY < TEXT_Y0 + CHAR_H);
    wire in_text_col = (PosX >= TEXT_X0) && (PosX < TEXT_X0 + char_cnt*CHAR_W);
    wire in_text = in_text_row && in_text_col;

    wire [9:0] text_local_x = PosX - TEXT_X0;      // 0 ~ (char_cnt*8-1)
    wire [3:0] y_disp       = PosY - TEXT_Y0;      // 字符内的行号 0~15，对应图6.91 y_disp[3:0]
    wire [2:0] char_pos     = text_local_x[9:3];    // text_local_x/8，第几个字符 0~6
    wire [2:0] x_disp       = text_local_x[2:0];    // text_local_x%8，字符内列号 0~7，对应图6.91 x_disp[2:0]

    wire [6:0] disp_ascii = char_code[char_pos];    // ROM地址产生电路的输出：确定字符编码
    wire       is_blank   = (disp_ascii == BLANK);

    // ---------- 2.3 字库ROM：addr = {disp_ascii[6:0], y_disp[3:0]} ----------
    wire [10:0] addr = {disp_ascii, y_disp};   // 7+4=11位地址
    wire [7:0]  d;                              // ROM输出的一行8个像素

    font_rom u_font_rom (
        .a   (addr),
        .spo (d)
    );

    // ---------- 2.4 8选1数据选择器：按x_disp[2:0]取出text_pixel ----------
    wire text_pixel = d[7 - x_disp];   // MSB(d[7])对应最左像素(x_disp=0)

    localparam [7:0] TXT_R=8'd255, TXT_G=8'd255, TXT_B=8'd255;   // 文字颜色 白色
	
	//输出
	    always @(*) begin
        if (is_cursor_ring) begin
            RqFlag = 1'b1;
            red = CUR_R; green = CUR_G; blue = CUR_B;
        end
        else if (in_text && !is_blank && text_pixel) begin
            RqFlag = 1'b1;
            red = TXT_R; green = TXT_G; blue = TXT_B;
        end
        else begin
            RqFlag = 1'b0;   // 透明，交给下层显示
            red = 8'd0; green = 8'd0; blue = 8'd0;
        end
    end

endmodule
