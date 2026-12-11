module pulse_width_converter(in,clk,out);
	parameter n=1;
	input clk;
	input [n-1:0] in;
	output [n-1:0] out;
	reg [n-1:0] q;
	assign out=in && (~q);
	always @(posedge clk)
		q=in;
endmodule
