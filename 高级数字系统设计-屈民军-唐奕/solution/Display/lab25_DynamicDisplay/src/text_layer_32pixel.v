//////////////////////
//需要根据汉字调整位宽和字库
//////////////////////
module text_layer(
	input [9:0] PosX, 
    input [8:0] PosY,
    input clk,
	output [7:0] red,
    output [7:0] green,
    output [7:0] blue,
    output reg RqFlag1  
);
	parameter X0=10'd276;//320-32*2
	parameter Y0=9'd64;
	wire [9:0] next_PosX;
	wire [8:0] next_PosY;
	wire [9:0] DispX;
	wire [8:0] DispY;
	wire [9:0] next_DispX;
	wire [8:0] next_DispY;
	
	assign next_PosX=PosX+1;
	assign next_PosY=PosY;
	assign DispX=PosX-X0;
	assign DispY=PosY-Y0;
	assign next_DispX=DispX+1;
	assign next_DispY=DispY;
	
	//当扫描坐标落在字符区,输出申请RqFlag1=1,字符区16*64(1*4),现在是32像素,32*128
	wire OutEn;
    assign OutEn = (PosY >= Y0 && PosY < Y0 + 32) && (PosX >= X0 && PosX < X0 + 128);
    always @(posedge clk) begin
        RqFlag1 <= OutEn; // 与 ROM 数据输出同步
    end
	
	reg [1:0] addr_h;
    wire [7:0] addr; // 根据字库 ROM 实际深度调整位数
	always @(*) begin
        if (next_DispX < 32)      addr_h = 2'd0; // 第1个字
        else if (next_DispX < 64) addr_h = 2'd1; // 第2个字
        else if (next_DispX < 96) addr_h = 2'd2; // 第3个字
        else                      addr_h = 2'd3; // 第4个字

    end
	assign addr = {addr_h, next_DispY[4:1], next_DispX[4]};
	
	//ROM实例
	wire [7:0] qspo;
	HzROM HzROM_inst(.clk(clk),.addr(addr), .dout(qspo));
	
    //数据选择器提取像素点
    wire [2:0] sel = DispX[3:1];
    wire pixel;
    
    //点阵数据标准格式高位在前，倒序提取
    assign pixel = qspo[3'd7 - sel]; 

    assign red   = (OutEn && pixel) ? 8'hFF : 8'h00;
    assign green = (OutEn && pixel) ? 8'hFF : 8'h00;
    assign blue  = (OutEn && pixel) ? 8'hFF : 8'h00;

	
endmodule
