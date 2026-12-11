module DynamicDisplay(
    input  clk,  // 100MHz 
    input reset, 
	input run,
    output [2:0] TMDSp, TMDSn,  
    output TMDSp_clk, TMDSn_clk  
);

	//DCM实例
	 wire   pixel_clk,tmds_clk;   
	 DCM_PLL DCM_INST(  
	  .clk_in1(clk), //CLK100M IN   
	  .clk_out1(pixel_clk),//CLK25M_OUT   
	  .clk_out2(tmds_clk),//CLK250M_OUT   
	  .locked(),  
	  .reset(1'b0)  
	 );
		
	//行帧同步电路实例
	wire[9:0] PosX;
	wire[8:0] PosY;
	wire hSync,vSync,DE;
	syncGenarator sync_inst(  
		.pixel_clk(pixel_clk),  
		.reset(reset), 
		.PosX(PosX) , 
		.PosY(PosY) , 
		.hSync(hSync) ,
		.vSync(vSync) , 
		.DE(DE)
	);
	
	//动画控制实例
	wire [2:0] ActionSel;
	wire [9:0] DogPos_x;
	wire [8:0] DogPos_y;
	dog_control control_inst(
		.clk(pixel_clk),              
		.reset(reset),            
		.run(run),              
		.ActionSel(ActionSel),   
		.DogPos_x(DogPos_x),    
		.DogPos_y(DogPos_y)    
	);
		
	//背景层实例
	wire RqFlag2;
	wire [7:0] r2,g2,b2;
	bg_layer bg_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.clk(pixel_clk),
		.red(r2),
		.green(g2),
		.blue(b2),
		.RqFlag2(RqFlag2)         
	);
	
	//文本层实例
	wire RqFlag1;
	wire [7:0] r1,g1,b1;
	text_layer text_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.clk(pixel_clk),
		.red(r1),
		.green(g1),
		.blue(b1),
		.RqFlag1(RqFlag1)  
	);
	
	//小狗层实例
	wire RqFlag0;
	wire [7:0] r0,g0,b0;
	dog_layer dog_inst(
		.ActionSel(ActionSel),
		.DogPos_x(DogPos_x),
		.DogPos_y(DogPos_y),
		.PosX(PosX), 
		.PosY(PosY),
		.clk(pixel_clk),
		.red(r0),
		.green(g0),
		.blue(b0),
		.RqFlag0(RqFlag0) 
	);
	
	//图层选择实例
	wire [7:0] red,green,blue;
	Layer_Select select_inst(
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
	
	//三通道公用的模10计数器
	reg [3:0] bit_q;
    wire EndData;
    assign EndData = (bit_q == 4'd9); // 当计数到 9 时，产生进位使能信号
    
    always @(posedge tmds_clk or posedge reset) begin
        if (reset) 
            bit_q <= 4'd0;
        else if (EndData) 
            bit_q <= 4'd0;
        else 
            bit_q <= bit_q + 1'b1;
    end
	
	//TMDS三通道实例化
    wire TmdsRed, TmdsGreen, TmdsBlue;
    
    // 蓝色通道
    tmds tmds_blue_inst(
        .d(blue),
        .c0(hSync),
        .c1(vSync),
        .DE(DE),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .tmds_clk(tmds_clk),
        .EndData(EndData), // 接入公用进位信号
        .TMDS_chx(TmdsBlue)
    );

    // 绿色通道
    tmds tmds_green_inst(
        .d(green),
        .c0(1'b0),
        .c1(1'b0),
        .DE(DE),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .tmds_clk(tmds_clk),
        .EndData(EndData), // 接入公用进位信号
        .TMDS_chx(TmdsGreen)
    );

    // 红色通道
    tmds tmds_red_inst(
        .d(red),
        .c0(1'b0),
        .c1(1'b0),
        .DE(DE),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .tmds_clk(tmds_clk),
        .EndData(EndData), // 接入公用进位信号
        .TMDS_chx(TmdsRed)
    );
	
	//HDMI 差分输出
	OBUFDS OBUFDS_red  (.I(TmdsRed), .O(TMDSp[2]), .OB(TMDSn[2]));  
	OBUFDS OBUFDS_green(.I(TmdsGreen), .O(TMDSp[1]), .OB(TMDSn[1]));  
	OBUFDS OBUFDS_blue (.I(TmdsBlue), .O(TMDSp[0]), .OB(TMDSn[0]));  
	OBUFDS OBUFDS_clk(.I(pixel_clk), .O(TMDSp_clk), .OB(TMDSn_clk));
	
endmodule	