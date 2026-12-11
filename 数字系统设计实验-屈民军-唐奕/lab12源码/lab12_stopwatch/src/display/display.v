module display(clk,scan,d0,d1,d2,d3,a,b,c,d,e,f,g,pos);
	output a,b,c,d,e,f,g;
	output [3:0] pos;
	input clk,scan;
	input [3:0] d0,d1,d2,d3;
	
	//中间变量
	wire [2:0] sel;
	wire [3:0] din;
	//选择器实例
	mux_4to1 mux(.out(din),.d0(d0),.d1(d1),.d2(d2),.d3(d3),.addr(sel));
	//计数器实例
	counter_4 count(.en(scan),.q(sel),.clk(clk));
	//显示译码器实例
	decode4_7 decode4_7_inst(.a(a),.b(b),.c(c),.d(d),.e(e),.f(f),.g(g),.din(din));
	//2线-4线译码器实例
	edcoder_24 edcoder_24_inst(.in(sel),.out(pos));
endmodule	