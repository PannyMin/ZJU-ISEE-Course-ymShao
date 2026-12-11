module StudentID(reset,clk,a,b,c,d,e,f,g,pos,dp);
	parameter sim=0;
	output a,b,c,d,e,f,g,dp;
	output [3:0] pos;
	input reset,clk;
	//中间变量
	wire pulse400Hz;
	wire pulse2Hz;
	wire [51:0] id;
	//循环移位器实例
	Cyclic_shifter cyc(.ld(reset),.en(pulse2Hz),.clk(clk),.q(id[51:0]));
	//分频器实例
	counter_n #(.n(sim?4:250000),.counter_bits(sim?2:18))
	div1(.clk(clk),.r(1'b0),.en(1'b1),.q(),.co(pulse400Hz));
	counter_n #(.n(sim?16:200),.counter_bits(sim?4:8))
	div2(.clk(clk),.r(1'b0),.en(pulse400Hz),.q(),.co(pulse2Hz));
	//动态显示模块实例
	display dis(.clk(clk),.scan(pulse400Hz),.d0(id[39:36]),.d1(id[43:40]),.d2(id[47:44]),
	.d3(id[51:48]),.a(a),.b(b),.c(c),.d(d),.e(e),.f(f),.g(g),.pos(pos));
	//隐匿小数点
	assign dp=1'b1;
endmodule