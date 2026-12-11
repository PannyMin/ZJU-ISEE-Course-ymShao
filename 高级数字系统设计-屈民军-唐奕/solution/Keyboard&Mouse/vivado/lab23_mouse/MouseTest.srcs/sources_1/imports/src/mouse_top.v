
module mouse_top(  
    input   clk,  // 100MHz 
    input   reset,
    output  error,	
    output [2:0] TMDSp, TMDSn,  
    output TMDSp_clk, TMDSn_clk ,
    inout ps2_clk,
    inout ps2_data 
);  
//DCM实例
 wire   sys_clk,tmds_clk;   
 DCM_PLL DCM_INST(  
  .clk_in1(clk), //CLK100M IN   
  .clk_out1(sys_clk),//CLK25M_OUT   
  .clk_out2(tmds_clk),//CLK250M_OUT   
  .locked(),  
  .reset(1'b0)  
 );  
// wire sys_clk=sys_clk;
//同步发生器实例
wire[9:0] PosX;
wire[8:0] PosY;
wire hSync,vSync,ActiveArea;
syncGenarator sync_inst(  
    .pixel_clk(sys_clk), // 
    .reset(reset), 
    .PosX(PosX) , 
    .PosY(PosY) , 
    .hSync(hSync) ,
    .vSync(vSync) , 
    .ActiveArea(ActiveArea));  
 

// ======================== ps2_mouse ===============================
wire[8:0] x_increment;
wire[8:0] y_increment;
wire data_ready,left_button,right_button;
 
 ps2_mouse_interface    ps2_mouse( 
  .clk(sys_clk),
  .reset(reset),
  .ps2_clk(ps2_clk),
  .ps2_data(ps2_data),
  .left_button(left_button),
  .right_button(right_button),
  .x_increment(x_increment),
  .y_increment(y_increment),
  .data_ready(data_ready),       // rx_read_o
  .error_no_ack(error)
  );

// ========================== disp_ctrl==================================
 
 wire[7:0] red,blue,green;
 display_ctrl   display_ctrl(
.clk(sys_clk	), 
.reset(reset), 
.x_pos(PosX			), 
.y_pos(PosY			), 
.left_button(left_button), 
.right_button(right_button), 
.x_increment(x_increment), 
.y_increment(y_increment), 
.data_ready(data_ready), 
.red(red), 
.blue(blue), 
.green(green));
 
//TMDS编码实例
wire TMDSch0,TMDSch1,TMDSch2;
 
 TMDSencode  TMDS_inst(  
    //时钟
	.tmds_clk(tmds_clk),  //  
    .pixel_clk(sys_clk), 
	//复位信号，高电平有效
	.reset(reset),
    //视频信号
    .red(red),
	.green(green),
	.blue(blue),
	.hSync(hSync),
	.vSync(vSync),
	.ActiveArea(ActiveArea),
	//TMDS通道输出数据
    .TMDSch0(TMDSch0),
	.TMDSch1(TMDSch1),
	.TMDSch2(TMDSch2)
); 
//HDMI 差分输出
OBUFDS OBUFDS_red  (.I(TMDSch2), .O(TMDSp[2]), .OB(TMDSn[2]));  
OBUFDS OBUFDS_green(.I(TMDSch1), .O(TMDSp[1]), .OB(TMDSn[1]));  
OBUFDS OBUFDS_blue (.I(TMDSch0), .O(TMDSp[0]), .OB(TMDSn[0]));  
OBUFDS OBUFDS_clk(.I(sys_clk), .O(TMDSp_clk), .OB(TMDSn_clk));   
	  
   
endmodule   
