`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    08:28:47 07/16/2013 
// Design Name: 
// Module Name:    timer 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module timer300MS(clk, start, out);
    parameter CounterBits=4;
	 parameter N=10;
	 input clk;
    input start;
    output out;
	 reg out;
 	 //
	 wire  TimerOver;
	 always @(posedge clk)
	    if (start) out=1;
		 else if(TimerOver) out=0;
	//
    reg [CounterBits-1:0] q=0;
	 assign TimerOver=(q==N-1);
	 always @(posedge clk)
	    if(start)q=0;
		 else q=q+1;
		 
 endmodule
