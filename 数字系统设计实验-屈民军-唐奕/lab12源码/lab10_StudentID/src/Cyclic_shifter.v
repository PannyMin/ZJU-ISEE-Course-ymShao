module Cyclic_shifter(ld,en,clk,q);
	input clk,en,ld;
	output [51:0] q;
	reg [51:0] q;
		always @(posedge clk)
		if (ld)q=52'haaa3230103893; //置数
		else if(en)q={q[47:0],q[51:48]}; //循环左移4位
		else q=q; //保持
endmodule