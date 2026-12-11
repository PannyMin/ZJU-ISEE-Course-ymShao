module menu_layer(
    input  [9:0] PosX,
    input  [8:0] PosY,
    input        clk,
    input  [1:0] mode,      // 1: "普通模式"被选中(放大)  2: "无尽模式"被选中(放大)
    output [7:0] red,
    output [7:0] green,
    output [7:0] blue,
    output reg   RqFlag2
);
    // ---------------- 可调参数(都是"中心点"坐标) ----------------
    parameter X0C     = 10'd320; // 两行共用的水平中心
    parameter ROW0_YC = 9'd150;  // "普通模式" 行的垂直中心
    parameter ROW1_YC = 9'd200;  // "无尽模式" 行的垂直中心
    parameter CHAR_W  = 10'd16;  // 字模原生宽/高(未放大)

    localparam [23:0] COLOR_SEL = 24'hFFDD00; // 选中: 黄色
    localparam [23:0] COLOR_NOR = 24'hFFFFFF; // 未选中: 灰色

    wire [9:0] next_PosX = PosX + 1;

    wire row0_big = (mode == 2'b01);
    wire row1_big = (mode == 2'b10);

    // ---- 根据 big 算出：字宽(=行高)、行总宽、左上角X、上边界Y ----
    function [9:0] item_span_f;
        input big;
        item_span_f = big ? (CHAR_W<<1) : CHAR_W;
    endfunction

    function [9:0] row_x0_f;
        input big;
        reg [9:0] tw;
        begin
            tw = 4 * item_span_f(big);
            row_x0_f = X0C - (tw>>1);
        end
    endfunction

    function [8:0] row_y0_f;
        input big;
        input [8:0] yc;
        row_y0_f = yc - (item_span_f(big)>>1);
    endfunction

    wire [9:0] row0_span = item_span_f(row0_big);
    wire [9:0] row1_span = item_span_f(row1_big);
    wire [9:0] row0_w = 4*row0_span;
    wire [9:0] row1_w = 4*row1_span;
    wire [9:0] row0_x0 = row_x0_f(row0_big);
    wire [9:0] row1_x0 = row_x0_f(row1_big);
    wire [8:0] row0_y0 = row_y0_f(row0_big, ROW0_YC);
    wire [8:0] row1_y0 = row_y0_f(row1_big, ROW1_YC);

    wire in_row0 = (PosY>=row0_y0)&&(PosY<row0_y0+row0_span)&&(PosX>=row0_x0)&&(PosX<row0_x0+row0_w);
    wire in_row1 = (PosY>=row1_y0)&&(PosY<row1_y0+row1_span)&&(PosX>=row1_x0)&&(PosX<row1_x0+row1_w);
    wire OutEn = in_row0 || in_row1;
    always @(posedge clk) RqFlag2 <= OutEn;

    // next_PosX 版本(给ROM地址提前一拍用)
    wire in_row0_n = (PosY>=row0_y0)&&(PosY<row0_y0+row0_span)&&(next_PosX>=row0_x0)&&(next_PosX<row0_x0+row0_w);
    wire in_row1_n = (PosY>=row1_y0)&&(PosY<row1_y0+row1_span)&&(next_PosX>=row1_x0)&&(next_PosX<row1_x0+row1_w);

    // ---------------- 每行4个字 -> 全局字库索引 ----------------
    function [2:0] char_idx_row0;
        input [1:0] pos;
        case (pos)
            2'd0: char_idx_row0 = 3'd0; // 普
            2'd1: char_idx_row0 = 3'd1; // 通
            2'd2: char_idx_row0 = 3'd4; // 模
            default: char_idx_row0 = 3'd5; // 式
        endcase
    endfunction
    function [2:0] char_idx_row1;
        input [1:0] pos;
        case (pos)
            2'd0: char_idx_row1 = 3'd2; // 无
            2'd1: char_idx_row1 = 3'd3; // 尽
            2'd2: char_idx_row1 = 3'd4; // 模
            default: char_idx_row1 = 3'd5; // 式
        endcase
    endfunction

    // ---------------- X方向解码：紧挨排列，无间距 ----------------
    // 返回 {char_pos(2), native_x(4)}
    function [5:0] decode_x;
        input [9:0] lx;      // 相对该行 x0 的局部坐标
        input       big;
        reg [9:0] span, off;
        reg [1:0] cp;
        begin
            span = item_span_f(big);
            if      (lx < span)     begin cp=0; off = lx; end
            else if (lx < (span<<1)) begin cp=1; off = lx - span; end
            else if (lx < span+(span<<1)) begin cp=2; off = lx - (span<<1); end
            else                     begin cp=3; off = lx - span - (span<<1); end
            decode_x = {cp, (big ? off[4:1] : off[3:0])};
        end
    endfunction

    // ---- 地址计算(next坐标,提前一拍) ----
    wire       big_n    = in_row0_n ? row0_big : row1_big;
    wire [9:0] rowX0_n  = in_row0_n ? row0_x0  : row1_x0;
    wire [8:0] rowY0_n  = in_row0_n ? row0_y0  : row1_y0;
    wire [9:0] lx_n     = next_PosX - rowX0_n;
    wire [8:0] ly_n     = PosY - rowY0_n;
    wire [3:0] native_y_n = big_n ? ly_n[4:1] : ly_n[3:0];

    wire [5:0] dec_n = decode_x(lx_n, big_n);
    wire [1:0] cp_n  = dec_n[5:4];
    wire [3:0] nx_n  = dec_n[3:0];

    wire [2:0] gidx_n = in_row0_n ? char_idx_row0(cp_n) : char_idx_row1(cp_n);
    wire [7:0] addr    = {gidx_n, native_y_n, nx_n[3]};

    // ---------------- ROM实例 ----------------
    wire [7:0] qspo;
    HzROM_Menu HzROM_Menu_inst(.clk(clk), .addr(addr), .dout(qspo));

    // ---- 取像素(当前坐标,和qspo对齐) ----
    wire       big    = in_row0 ? row0_big : row1_big;
    wire [9:0] rowX0  = in_row0 ? row0_x0  : row1_x0;
    wire [9:0] lx     = PosX - rowX0;
    wire [5:0] dec    = decode_x(lx, big);
    wire [3:0] nx     = dec[3:0];

    wire [2:0] sel = nx[2:0];
    wire pixel = qspo[3'd7 - sel];

    wire is_sel_row = (in_row0 && mode==2'b01) || (in_row1 && mode==2'b10);
    wire [23:0] cur_color = is_sel_row ? COLOR_SEL : COLOR_NOR;

    wire show = OutEn && pixel;

    assign red   = show ? cur_color[23:16] : 8'h00;
    assign green = show ? cur_color[15:8]  : 8'h00;
    assign blue  = show ? cur_color[7:0]   : 8'h00;

endmodule