module timing(en,clk,r,q0,qs,qm);
	input en,clk,r;
	output [3:0] q0;
	output [7:0] qs;
	output [3:0] qm;
	//中间变量
	wire co0,co1;
	//计数器实例
	counter_n #(.counter_bits(4),.n(10))
	c1(.clk(clk),.r(r),.en(en),.q(q0),.co(co0));
	counter_bcd #(.qMaxValue(8'h59))
	c2(.q(qs),.co(co1),.clk(clk),.en(co0),.r(r));
	counter_n #(.counter_bits(4),.n(10))
	c3(.clk(clk),.r(r),.en(co1),.q(qm),.co());
endmodule