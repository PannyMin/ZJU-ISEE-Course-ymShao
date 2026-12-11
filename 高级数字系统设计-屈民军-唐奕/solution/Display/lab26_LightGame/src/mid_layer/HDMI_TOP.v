module HDMI_TOP(
    input  clk,  // 100MHz 
    input reset, 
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
	
	//bottom层实例
	wire [7:0] red,green,blue;
	wire [24:0] light;
	assign light = 25'b00000_00100_01110_00100_00000;
	mid_layer mid_inst(
		.PosX(PosX), 
		.PosY(PosY),
		.light(light),	
		.red(red),
		.green(green),
		.blue(blue),
		.RqFlag()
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
    
    //TMDS三通实例化道的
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