module display0(
	input  wire [9:0] PosX,   // 0~639
    input  wire [8:0] PosY,   // 0~479
    input  wire pixel_clk,
	input  wire [1:0] menu_cursor, // 菜单页光标位置：1=经典，2=肉鸽
	
	output  [7:0] red,
    output  [7:0] green,
    output  [7:0] blue

);
	
	//目录层实例
	wire RqFlag2;
	wire [7:0] r2,g2,b2;
	menu_layer menu_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.clk(pixel_clk),
		.mode(menu_cursor),
		.red(r2),
		.green(g2),
		.blue(b2),
		.RqFlag2(RqFlag2)         
	);
	
	//标题层实例
	wire RqFlag1;
	wire [7:0] r1,g1,b1;
	title_layer title_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.clk(pixel_clk),
		.red(r1),
		.green(g1),
		.blue(b1),
		.RqFlag1(RqFlag1)  
	);
	
	//边框层实例
	wire RqFlag0;
	wire [7:0] r0,g0,b0;
	border_frame border_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.red(r0),
		.green(g0),
		.blue(b0),
		.InBorder(RqFlag0) 
	);
	
	//名字层实例
	wire RqFlag3;
	wire [7:0] r3,g3,b3;
	name_layer name_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.clk(pixel_clk),
		.red(r3),
		.green(g3),
		.blue(b3),
		.RqFlag3(RqFlag3) 
	);
	
	//图层选择实例
	Layer_Select0 select0_inst(
		.RqFlag0(RqFlag0),
		.r0(r0),
		.g0(g0),
		.b0(b0),
		
		.RqFlag1(RqFlag1),
		.r1(r1),
		.g1(g1),
		.b1(b1),
		
		.RqFlag2(RqFlag2),
		.r2(r2),
		.g2(g2),
		.b2(b2),
		
		.RqFlag3(RqFlag3),
		.r3(r3),
		.g3(g3),
		.b3(b3),
		
		.red(red),
		.green(green),
		.blue(blue)
	);
	
endmodule	