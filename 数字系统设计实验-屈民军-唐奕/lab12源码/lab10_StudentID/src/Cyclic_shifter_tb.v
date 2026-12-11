`timescale 1ns / 1ps
module Cyclic_shifter_tb;
	//input
	reg ld;
	reg en;
	reg clk;
	
	//output
	wire [51:0] q;
	
	//Instantiate the Unit Under Test
	Cyclic_shifter uut(
		.ld(ld),
		.en(en),
		.clk(clk),
		.q(q)
	);
	//clk
    always #5 clk=~clk;
	
	//  ld
	initial begin
		clk = 0;
		ld = 0;
		#16  ld = 1;
		#10  ld = 0; 	end
	
	//  en
	initial begin
	    en = 0;
		#50 en=1;
		#100 $stop;
	end

endmodule
