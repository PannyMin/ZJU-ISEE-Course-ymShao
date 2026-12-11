module bottom_layer(
    input  wire [9:0] PosX,   // 0~639
    input  wire [8:0] PosY,   // 0~479
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue,
    output wire        RqFlag
);
    assign RqFlag = 1'b1;

    // ---------- 几何参数（不变）----------
    localparam CHK_W    = 64;
    localparam BORDER   = 48;
    localparam BOX_W    = 640 - 2*CHK_W;
    localparam BOX_H    = 480;
    localparam X_START  = CHK_W;
    localparam Y_START  = (480 - BOX_H)/2;

    localparam [7:0] BORDER_R=8'd0,   BORDER_G=8'd0,   BORDER_B=8'd0;
    localparam [7:0] BG_R=8'd160,     BG_G=8'd160,     BG_B=8'd160;

    // ---------- 区域判断（不变）----------
    wire in_chk_strip = (PosX < CHK_W) || (PosX >= 640 - CHK_W);
    wire in_box   = (PosX >= X_START) && (PosX < X_START + BOX_W) &&
                     (PosY >= Y_START) && (PosY < Y_START + BOX_H);
    wire in_border_ring = in_box &&
                     ((PosX < X_START + BORDER) || (PosX >= X_START + BOX_W - BORDER) ||
                      (PosY < Y_START + BORDER) || (PosY >= Y_START + BOX_H - BORDER));

    // ==================== 彩虹方格部分 ====================

    // ---- HSV(hue,255,255) -> RGB 六段折线法 ----
    function [23:0] hue2rgb;
        input [7:0] hue;
        reg [7:0] r,g,b;
        reg [7:0] local6;
        begin
            if (hue < 8'd43) begin
                local6 = hue * 8'd6;
                r = 8'd255; g = local6; b = 8'd0;
            end else if (hue < 8'd85) begin
                local6 = (hue - 8'd43) * 8'd6;
                r = 8'd255 - local6; g = 8'd255; b = 8'd0;
            end else if (hue < 8'd128) begin
                local6 = (hue - 8'd85) * 8'd6;
                r = 8'd0; g = 8'd255; b = local6;
            end else if (hue < 8'd170) begin
                local6 = (hue - 8'd128) * 8'd6;
                r = 8'd0; g = 8'd255 - local6; b = 8'd255;
            end else if (hue < 8'd213) begin
                local6 = (hue - 8'd170) * 8'd6;
                r = local6; g = 8'd0; b = 8'd255;
            end else begin
                local6 = (hue - 8'd213) * 8'd6;
                r = 8'd255; g = 8'd0; b = 8'd255 - local6;
            end
            hue2rgb = {r, g, b};
        end
    endfunction

    // ---- 计算当前像素所在的方格行列号（每格16像素）----
    wire [5:0] cell_row = PosY[8:4];              // 0~29 (480/16=30格)
    wire [1:0] cell_col_left  = PosX[5:4];         // 0~3  (64/16=4格)，左条带专用
    wire [1:0] cell_col_right_raw = PosX[5:4];     // 右条带原始列号(基于条带内局部坐标)

    // 左边条带：左上(0,0)->右下，对角索引 = 行号+列号
    wire [6:0] diag_idx_left = {1'b0, cell_row} + {5'b0, cell_col_left};

    // 右边条带：右上->左下，列方向镜像 (3 - 列号)
    wire [1:0] cell_col_right_mirror = 2'd3 - cell_col_right_raw;
    wire [6:0] diag_idx_right = {1'b0, cell_row} + {5'b0, cell_col_right_mirror};

    wire [6:0] diag_idx = (PosX < CHK_W) ? diag_idx_left : diag_idx_right;

    // 对角索引范围大约0~32，乘以固定系数映射到0~255色相范围，让彩虹循环若干圈
    // 系数越大，相邻格子色相跳变越快(彩虹圈数越多)；系数越小，过渡越柔和(圈数越少)
    localparam [7:0] HUE_STEP = 8'd8;   // 每格递增8色相值，32格约等于1整圈多一点
    wire [7:0] hue_val = diag_idx * HUE_STEP;

    wire [23:0] cell_rgb = hue2rgb(hue_val);

    // ==================== 输出合成 ====================
    always @(*) begin
        if (in_chk_strip) begin
            red   = cell_rgb[23:16];
            green = cell_rgb[15:8];
            blue  = cell_rgb[7:0];
        end
        else if (in_box && in_border_ring) begin
            red = BORDER_R; green = BORDER_G; blue = BORDER_B;
        end
        else begin
            red = BG_R; green = BG_G; blue = BG_B;
        end
    end
endmodule