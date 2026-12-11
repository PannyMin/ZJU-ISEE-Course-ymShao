module name_layer(
    input  [9:0] PosX,
    input  [8:0] PosY,
    input        clk,
    output [7:0] red,
    output [7:0] green,
    output [7:0] blue,
    output reg   RqFlag3
);
    parameter CHAR_W = 10'd16; // 字模原生宽/高,不放大
    parameter GAP_W  = 10'd8;  // 组间空格宽度(名字之间的间距)
    parameter MARGIN = 10'd10; // 距离屏幕右下角的边距

    localparam SCR_W = 10'd640;
    localparam SCR_H = 9'd480;

    // 9个字,3组(每组3字紧挨),组间1个GAP_W
    // 总宽度 = 9*CHAR_W + 2*GAP_W
    localparam TOTAL_W = 9*CHAR_W + 2*GAP_W;

    // 右下角定位
    localparam X0 = SCR_W - TOTAL_W - MARGIN;
    localparam Y0 = SCR_H - CHAR_W  - MARGIN;

    localparam [23:0] NAME_COLOR = 24'hFFFFFF; // 白色,可自行改

    wire [9:0] next_PosX = PosX + 1;

    wire OutEn = (PosY>=Y0)&&(PosY<Y0+CHAR_W)&&(PosX>=X0)&&(PosX<X0+TOTAL_W);
    always @(posedge clk) RqFlag3 <= OutEn;

    // ---------------- X方向解码：返回 {char_idx(4), native_x(4), gap(1)} ----------------
    // 布局: [字0][字1][字2][GAP][字3][字4][字5][GAP][字6][字7][字8]
    function [8:0] decode_x;
        input [9:0] lx; // 相对X0的局部坐标
        reg [9:0] pos;
        reg [3:0] ci;
        reg [3:0] nx;
        reg       gp;
        begin
            pos = lx;
            if (pos < 3*CHAR_W) begin
                // 第一组: 字0,1,2
                ci = pos / CHAR_W; // 0,1,2 (常量除法,综合器可优化成比较链)
                nx = pos - ci*CHAR_W;
                gp = 0;
            end else if (pos < 3*CHAR_W + GAP_W) begin
                ci = 0; nx = 0; gp = 1; // 空格
            end else if (pos < 6*CHAR_W + GAP_W) begin
                pos = pos - 3*CHAR_W - GAP_W;
                ci = 3 + pos / CHAR_W; // 3,4,5
                nx = pos - (ci-3)*CHAR_W;
                gp = 0;
            end else if (pos < 6*CHAR_W + 2*GAP_W) begin
                ci = 0; nx = 0; gp = 1; // 空格
            end else begin
                pos = pos - 6*CHAR_W - 2*GAP_W;
                ci = 6 + pos / CHAR_W; // 6,7,8
                nx = pos - (ci-6)*CHAR_W;
                gp = 0;
            end
            decode_x = {ci, nx, gp};
        end
    endfunction

    // ---- 地址计算(next坐标,提前一拍) ----
    wire [9:0] lx_n = next_PosX - X0;
    wire [8:0] ly_n = PosY - Y0;
    wire [8:0] dec_n = decode_x(lx_n);
    wire [3:0] ci_n  = dec_n[8:5];
    wire [8:0] addr  = {ci_n[3:0], ly_n[3:0], dec_n[4]}; // {字号(4bit),行(4bit),列高低半字节(1bit)} = 9bit? 需匹配ROM位宽

    // ---------------- ROM实例 ----------------
    wire [7:0] qspo;
    HzROM_Name HzROM_Name_inst(.clk(clk), .addr(addr), .dout(qspo));

    // ---- 取像素(当前坐标,和qspo对齐) ----
    wire [9:0] lx = PosX - X0;
    wire [8:0] dec = decode_x(lx);
    wire [3:0] nx  = dec[4:1];
    wire       gap = dec[0];

    wire [2:0] sel = nx[2:0];
    wire pixel = qspo[3'd7 - sel];

    wire show = OutEn && pixel && !gap;

    assign red   = show ? NAME_COLOR[23:16] : 8'h00;
    assign green = show ? NAME_COLOR[15:8]  : 8'h00;
    assign blue  = show ? NAME_COLOR[7:0]   : 8'h00;

endmodule