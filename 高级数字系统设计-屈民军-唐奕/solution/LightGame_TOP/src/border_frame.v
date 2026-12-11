module border_frame(
    input  [9:0] PosX,
    input  [8:0] PosY,
    output [7:0] red,
    output [7:0] green,
    output [7:0] blue,
    output       InBorder
);
    parameter BORDER_W = 10'd6;
    parameter SCR_W    = 10'd640;
    parameter SCR_H    = 9'd480;

    localparam [10:0] PERIM = 2*(SCR_W + SCR_H) - 4*BORDER_W; // 内圈周长近似值,用于归一化

    // ---------------- 是否落在边框内 ----------------
    wire top_edge    = (PosY < BORDER_W);
    wire bottom_edge = (PosY >= SCR_H - BORDER_W);
    wire left_edge   = (PosX < BORDER_W);
    wire right_edge  = (PosX >= SCR_W - BORDER_W);
    assign InBorder = top_edge || bottom_edge || left_edge || right_edge;

    // ---------------- 把边框拉直成一维坐标(顺时针) ----------------
    // 段1: 上边,从左到右,x: 0 -> SCR_W-1          长度 SCR_W
    // 段2: 右边,从上到下,y: 0 -> SCR_H-1          长度 SCR_H
    // 段3: 下边,从右到左,x: SCR_W-1 -> 0           长度 SCR_W
    // 段4: 左边,从下到上,y: SCR_H-1 -> 0           长度 SCR_H
    reg [10:0] perim_pos;
    always @(*) begin
        if (top_edge)
            perim_pos = PosX; // 段1
        else if (right_edge)
            perim_pos = SCR_W + PosY; // 段2
        else if (bottom_edge)
            perim_pos = SCR_W + SCR_H + (SCR_W - 1 - PosX); // 段3
        else // left_edge
            perim_pos = 2*SCR_W + SCR_H + (SCR_H - 1 - PosY); // 段4
    end

    localparam [10:0] TOTAL_LEN = 2*SCR_W + 2*SCR_H; // 一维序列总长度(用于归一化到0~255)

    // 归一化到 0~255: t = perim_pos * 256 / TOTAL_LEN,用移位近似(TOTAL_LEN=2240,取perim_pos>>3再截断到8位,约等于/2240*256≈*0.1143,8位右移是/8≈*0.125,近似够用)
    wire [10:0] t_raw = perim_pos >> 3;
    wire [7:0]  t = (t_raw > 255) ? 8'd255 : t_raw[7:0];

    // ---------------- 三色环形渐变: A -> B -> C -> A ----------------
    localparam [23:0] COLOR_A = 24'hFF2E88; // 品红
    localparam [23:0] COLOR_B = 24'h00E5FF; // 青色
    localparam [23:0] COLOR_C = 24'hFFD400; // 金黄

    function [7:0] lerp8;
        input [7:0] c0, c1, frac; // frac: 0~85 映射到 0~255
        reg signed [15:0] diff, prod;
        begin
            diff  = $signed({8'h00,c1}) - $signed({8'h00,c0});
            prod  = diff * $signed({8'h00,frac}) * 3; // frac(0~85)*3 -> 0~255
            lerp8 = c0 + (prod >>> 8);
        end
    endfunction

    wire [7:0] seg  = (t < 85) ? 8'd0 : (t < 170) ? 8'd1 : 8'd2;
    wire [7:0] frac = (t < 85) ? t : (t < 170) ? (t-85) : (t-170);

    wire [23:0] c_start = (seg==0) ? COLOR_A : (seg==1) ? COLOR_B : COLOR_C;
    wire [23:0] c_end   = (seg==0) ? COLOR_B : (seg==1) ? COLOR_C : COLOR_A;

    wire [7:0] out_r = lerp8(c_start[23:16], c_end[23:16], frac);
    wire [7:0] out_g = lerp8(c_start[15:8],  c_end[15:8],  frac);
    wire [7:0] out_b = lerp8(c_start[7:0],   c_end[7:0],   frac);

    assign red   = InBorder ? out_r : 8'h00;
    assign green = InBorder ? out_g : 8'h00;
    assign blue  = InBorder ? out_b : 8'h00;

endmodule