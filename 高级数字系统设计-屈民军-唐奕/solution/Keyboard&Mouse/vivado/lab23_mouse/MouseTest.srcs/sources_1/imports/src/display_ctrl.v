//////////////////////////////////////////////////////////////////////////////////
// Company: zju
// Engineer: qmj
// Create Date:    19:01:58 8/11/2017 
// Module Name:    display_ctrl 
///////////////////////////////////////////////////////////////////////////////////
module display_ctrl(clk, reset, x_pos, y_pos, left_button, right_button, x_increment, y_increment, data_ready, red, blue, green);
    input clk;
    input reset;
    input [9:0] x_pos;
    input [8:0] y_pos;
    input left_button;
    input right_button;
    input [8:0] x_increment;
    input [8:0] y_increment;
    input data_ready;
    output [7:0] red;
    output [7:0] blue;
    output [7:0] green;
	 
	 reg [7:0] red;
     reg [7:0] blue;
     reg [7:0] green;
    
	 reg[9:0] arrow_x_pos;
	 reg[8:0] arrow_y_pos;
	 wire[10:0] sum_x;
	 wire[10:0] sum_y;
	 assign sum_x={1'b0,arrow_x_pos}+{x_increment[8],x_increment[8],x_increment};
	 assign sum_y={1'b0,arrow_y_pos}+{~y_increment[8],~y_increment[8],~y_increment}+1'b1;
//	 
	 always @(posedge clk)
	  if(reset) arrow_x_pos<=312;
	    else if(data_ready)
		        begin
				  if(sum_x[10:9]==2'b11) arrow_x_pos<=0;
				    else  if(sum_x>624) arrow_x_pos<=624;
						      else   arrow_x_pos<=sum_x;
					end			
//		
	 always @(posedge clk)
	  if(reset) arrow_y_pos<=284;
	    else if(data_ready)
		        begin
				  if(sum_y[10]==1'b1) arrow_y_pos<=0;
				    else   if(sum_y>464) arrow_y_pos<=464;
						 else   arrow_y_pos<=sum_y;
					end		
  //	输出�?个时钟周期宽度的left、right信号 
  reg left,right;
  always @(posedge clk)
    if (reset ||left || right) begin
		 left<=0;
		 right<=0;	end
	 else if(data_ready)  begin 
				left<=left_button;
				right<=right_button;	end			
  //	 显示鼠标
    wire[4:0] addr;
	wire[7:0] dout;
	wire[9:0] x_disp;
	wire[8:0] y_disp;
    assign 	x_disp=x_pos- arrow_x_pos	;			
	assign 	y_disp=y_pos- arrow_y_pos ;
   assign   addr={y_disp[3:0],x_disp[3]};
//	
	arrow_rom  arrow_rom(.addr(addr), .dout(dout));
	reg arrow_pixel;
	always @(*)
	  case(x_disp[2:0])
	   0:arrow_pixel=dout[7];
	   1:arrow_pixel=dout[6];
	   2:arrow_pixel=dout[5];
	   3:arrow_pixel=dout[4];	
	   4:arrow_pixel=dout[3];
	   5:arrow_pixel=dout[2];
	   6:arrow_pixel=dout[1];
	   default:arrow_pixel=dout[0];	
	 endcase
//	 
	   wire 	arrow_en;
	   assign   arrow_en=(x_pos>=arrow_x_pos) && (x_pos<(arrow_x_pos+16))
	               && (y_pos>=arrow_y_pos) && (y_pos<(arrow_y_pos+16));
//						
       
// 显示小方�?
	     //点击�?次消�?0.3�?
      wire LeftDisappear,RightDisappear;
      timer300MS #(.CounterBits(24),.N(7_500_000)) Left_Disappear(
	     .clk(clk), 
		 .start(left), 
		 .out(LeftDisappear));
	   timer300MS #(.CounterBits(24),.N(7_500_000)) Right_Disappear(
	     .clk(clk), 
		 .start(right), 
		 .out(RightDisappear));  
		   
       wire left_pixel,right_pixel;
		 assign  left_pixel =(x_pos[9:6]==4'd1) && (y_pos[8:6]==4'd1) && (~LeftDisappear);
		 assign  right_pixel=(x_pos[9:6]==4'd8) && (y_pos[8:6]==4'd1) && (~RightDisappear);
		 //合成
		always @(*)
		   if (arrow_en &&(~arrow_pixel))
			 begin 
				  red={8{~arrow_pixel}};
				  blue={8{~arrow_pixel}};
				  green={8{~arrow_pixel}};
				end 
			else 
			  begin 
				  red={8{left_pixel}};
				  blue=8'd0;
				  green={8{right_pixel}};
				end     

endmodule
