`timescale 1ns/1ps
module tmds_tb;
	reg		   clk	;
	reg		   reset	;
	reg[7:0]  d;
	reg 	   DataEn,c0,c1	;
    wire[9:0]  q;	
	//clock
	initial 
	  begin
		 clk = 0;
		 forever #20 clk = ~clk;
	 end
    //
	TMDSEncode tmds( 
    	.clk(clk),  // 25MHz 
        .reset(reset),
		.DataEn(DataEn), 
		.d(d), 
		.c0(c0), 
		.c1(c1), 
		.q(q));
	
     initial 
     begin
	   reset = 1;DataEn=0;c0=0;c1=0;d=0;
	   #(61)  reset = 0;
              DataEn=1;
	   #(40)  if(q==10'h100) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
	          d=8'h0f;
	   #(40)  if(q==10'h3fa) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
	          d=8'h11;
	   #(40)  if(q==10'h10f) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
	          d=8'h55;
	   #(40)  if(q==10'h133) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
			  d=8'h73;
	   #(40)  if(q==10'h07b) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
			  d=8'ha0;
	   #(40)  if(q==10'h160) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
			  d=8'ha5;
	   #(40)  if(q==10'h163) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
			  d=8'hba;	   
	   #(40)  if(q==10'h2c3) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
			  d=8'hff; 
       #(40)  if(q==10'h200) $display("d=%h,q=%h;right", d, q);
	          else $display("d=%h,q=%h;error", d, q);
	          d=0;DataEn=0;
	   #(40)  if(q==10'h354) $display("c1=%b,c0=%b,q=%h;right", c1,c0,q);
	          else           $display("c1=%b,c0=%b,q=%h;error", c1,c0,q);
			  c0=1;c1=0;
	   #(40)  if(q==10'h0ab) $display("c1=%b,c0=%b,q=%h;right", c1,c0,q);
	          else           $display("c1=%b,c0=%b,q=%h;error", c1,c0,q);
			  c0=0;c1=1;
	   #(40)  if(q==10'h154) $display("c1=%b,c0=%b,q=%h;right", c1,c0,q);
	          else           $display("c1=%b,c0=%b,q=%h;error", c1,c0,q);
			  c0=1;c1=1;
	   #(40)  if(q==10'h2ab) $display("c1=%b,c0=%b,q=%h;right", c1,c0,q);
	          else           $display("c1=%b,c0=%b,q=%h;error", c1,c0,q);
       #(40)  $stop;
     end

	


endmodule
