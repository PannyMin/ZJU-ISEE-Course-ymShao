module Layer_Select0(
	input RqFlag0,
	input [7:0] r0,
	input [7:0] g0,
	input [7:0] b0,
	
	input RqFlag1,
	input [7:0] r1,
	input [7:0] g1,
	input [7:0] b1,
	
	input RqFlag2,
	input [7:0] r2,
	input [7:0] g2,
	input [7:0] b2,
	
	input RqFlag3,
	input [7:0] r3,
	input [7:0] g3,
	input [7:0] b3,
	
    output reg [7:0] red,
	output reg [7:0] green,
	output reg [7:0] blue
);

	always @(*) begin
		if (RqFlag0) begin
			//最高优先级：如果扫描到了小狗身体（且非透明色），显示小狗的颜色
			red   = r0;
			green = g0;
			blue  = b0;
		end else if (RqFlag1) begin
			//第二优先级：如果这里没有小狗，但是有汉字的笔画，显示汉字（白色）
			red   = r1;
			green = g1;
			blue  = b1;
		end else if (RqFlag2) begin
			//最底层优先级：既没狗也没字，但是属于背景带，显示风景背景图
			red   = r2;
			green = g2;
			blue  = b2;
		end else if (RqFlag3) begin

			red   = r3;
			green = g3;
			blue  = b3;
		end else begin
			//三个图层都没有申请：显示黑底
			red   = 8'h00;
			green = 8'h00;
			blue  = 8'h00;
		end
	end

endmodule