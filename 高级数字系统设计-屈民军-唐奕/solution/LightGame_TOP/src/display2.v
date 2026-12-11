module display2(
	input  wire [9:0] PosX,   // 0~639
    input  wire [8:0] PosY,   // 0~479
    input  wire [2:0] X,      // 光标列坐标 0~4
    input  wire [2:0] Y,      // 光标行坐标 0~4
    input  wire [24:0] light,   // light[n]=0表示灯亮(白)，=1表示灯灭(黑)
    input  wire clk,
	input  wire [24:0] hint_mask,
    input  wire         hint_valid,
    input  wire [4:0]  hint_presses,   // 可选，显示最少点击次数
    output wire [7:0] red,
    output wire  [7:0] green,
    output wire  [7:0] blue

);

	//bottom实例
	wire [7:0] r2,g2,b2;
	wire RqFlag2;
	bottom_layer bottom1_inst(
		.PosX(PosX),   
		.PosY(PosY),   
		.red(r2),
		.green(g2),
		.blue(b2),
		.RqFlag(RqFlag2)
);

	//mid实例
	wire [7:0] r1,g1,b1;
	wire RqFlag1;
	mid_layer mid1_inst(
		.PosX(PosX),   
		.PosY(PosY), 		
		.light(light),  
		.red(r1),
		.green(g1),
		.blue(b1),
		.RqFlag(RqFlag1)
);

	//top实例
	wire [7:0] r0,g0,b0;
	wire RqFlag0;
	top_layer1 top1_inst(
		.PosX(PosX),   
		.PosY(PosY),
		.X(X),
		.Y(Y),
        .hint_mask(hint_mask),
        .hint_valid(1'b1),
        .hint_presses(hint_presses),
        .clk(clk),
		.red(r0),
		.green(g0),
		.blue(b0),
		.RqFlag(RqFlag0)
	);

	//图层选择实例
	Layer_Select1 select2_inst(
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
		
		.red(red),
		.green(green),
		.blue(blue)
	);
	
endmodule