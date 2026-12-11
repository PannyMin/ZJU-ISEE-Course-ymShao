module bg_layer(
    input [9:0] PosX, 
    input [8:0] PosY,
    input clk,
    output [7:0] red,
    output [7:0] green,
    output [7:0] blue,
    output reg RqFlag2         
);
    
    wire [13:0] addr;          // 14位地址线
    wire video_en_raw;             // 图像显示有效区域使能信号
	reg video_en_reg;
    assign video_en = ((PosY >= 9'd128 && PosY < 9'd384) && (PosX >= 10'd0 && PosX < 10'd640));
    
    always @(posedge clk) begin
		video_en_reg <= video_en_raw;
        if (PosY >= 9'd128 && PosY < 9'd384)
            RqFlag2 <= 1'b1;
        else
            RqFlag2 <= 1'b0;
    end

    // ROM 地址
	wire[9:0] DispX;
	wire[8:0] DispY;
	assign DispX=PosX;
	assign DispY=PosY-9'd128;
	assign addr={DispY[7:0],DispX[5:0]};//x取低6位等价于模64

	
    // ROM 实例 2^14*24
    wire [7:0] bg_red;
    wire [7:0] bg_green;
    wire [7:0] bg_blue;
    bgROM bgROM_inst (
        .a(addr),
        .clk(clk),
        .qspo({bg_red, bg_green, bg_blue}),
        .qspo_ce(1'b1)   
    );

    // 如果在有效区域则输出ROM 查到的颜色，否则输出黑色
    assign red   = video_en ? bg_red   : 8'h00;
    assign green = video_en ? bg_green : 8'h00;
    assign blue  = video_en ? bg_blue  : 8'h00;

endmodule