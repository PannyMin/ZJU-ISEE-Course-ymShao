module counter_bcd(q,co,clk,en,r);
	parameter qMaxValue=8'h59;//计数器最大值，计数器的模即qMaxValue+1，默认为60进制
	output [7:0] q;
	output [7:0] q;
	output co;
	input r,clk,en;
	//进位
	assign co=(q==qMaxValue)&en;
	//个位
	wire co1;
	counter_n #(.counter_bits(4),.n(10))
	counter1(.clk(clk),.r(co||r),.en(en),.q(q[3:0]),.co(co1));
	//十位
	counter_n #(.counter_bits(4),.n(10))
	counter2(.clk(clk),.r(co||r),.en(co1),.q(q[7:4]),.co());
endmodule