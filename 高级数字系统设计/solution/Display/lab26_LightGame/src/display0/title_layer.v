module title_layer(
    input [9:0] PosX, 
    input [8:0] PosY,
    input clk,
    output [7:0] red,
    output [7:0] green,
    output [7:0] blue,
    output reg RqFlag1  
);
    parameter X0 = 10'd232;
    parameter Y0 = 9'd64;
    localparam CHAR_W  = 10'd32;   // 单字宽度
    localparam GAP_W   = 10'd16;   // 字间距
    localparam TOTAL_W = 4*CHAR_W + 3*GAP_W; // = 176

    wire [9:0] DispX      = PosX - X0;
    wire [8:0] DispY      = PosY - Y0;
    wire [9:0] next_DispX = DispX + 1;
    wire [8:0] next_DispY = DispY;

    wire OutEn = (PosY >= Y0 && PosY < Y0 + 32) &&
                 (PosX >= X0 && PosX < X0 + TOTAL_W);

    always @(posedge clk) begin
        RqFlag1 <= OutEn; // 与 ROM 数据输出同步
    end

    //-------------------------------------------------
    // 关键修复:把绝对坐标 x 解析成 {字号 addr_h, 字内局部坐标 local_x, 是否处于间隙 gap}
    //-------------------------------------------------
    function automatic [11:0] decode_x; // {addr_h(2), local_x(9), gap(1)}
        input [9:0] x;
        reg [1:0] ah;
        reg [8:0] lx;
        reg       gp;
        begin
            if      (x < 32)              begin ah=0; lx=x;      gp=0; end
            else if (x < 32+16)           begin ah=0; lx=0;      gp=1; end
            else if (x < 48+32)           begin ah=1; lx=x-48;   gp=0; end
            else if (x < 80+16)           begin ah=1; lx=0;      gp=1; end
            else if (x < 96+32)           begin ah=2; lx=x-96;   gp=0; end
            else if (x < 128+16)          begin ah=2; lx=0;      gp=1; end
            else if (x < 144+32)          begin ah=3; lx=x-144;  gp=0; end
            else                          begin ah=3; lx=0;      gp=1; end
            decode_x = {ah, lx, gp};
        end
    endfunction

    // 地址计算用 next_DispX(提前一拍给ROM)
    wire [11:0] dec_addr = decode_x(next_DispX);
    wire [1:0]  addr_h   = dec_addr[11:10];
    wire [8:0]  local_x_addr = dec_addr[9:1];

    wire [7:0] addr = {addr_h, next_DispY[4:1], local_x_addr[4]};

    // 取像素用当前 DispX(与ROM当拍输出对齐)
    wire [11:0] dec_pix = decode_x(DispX);
    wire [8:0]  local_x_pix = dec_pix[9:1];
    wire        in_gap      = dec_pix[0];

    //-------------------------------------------------
    // ROM实例
    //-------------------------------------------------
    wire [7:0] qspo;
    HzROM_Title Title_inst(.clk(clk), .addr(addr), .dout(qspo));

    // 用局部坐标取样,而不是绝对坐标!
    wire [2:0] sel = local_x_pix[3:1];
    wire pixel = qspo[3'd7 - sel];

    wire show_pixel = OutEn && pixel && !in_gap;

    assign red   = show_pixel ? 8'hFF : 8'h00;
    assign green = show_pixel ? 8'hFF : 8'h00;
    assign blue  = show_pixel ? 8'hFF : 8'h00;

endmodule