module stopwatch(clk,ButtonIn,a,b,c,d,e,f,g,pos,dp,reset);
	parameter sim=0;
	input clk,reset,ButtonIn;
	output [3:0] pos;
	output a,b,c,d,e,f,g,dp;
	
	//分频模块实例
	wire pulse400Hz,pulse10Hz;
	counter_n #(.n(sim?2:250000),.counter_bits(sim?1:18))
	cou1(.clk(clk),.r(1'b0),.en(1'b1),.q(),.co(pulse400Hz));
	counter_n #(.n(sim?10:40),.counter_bits(sim?4:6))
	cou2(.clk(clk),.r(1'b0),.en(pulse400Hz),.q(),.co(pulse10Hz));
	
	//按键处理实例
	wire ButtonOut;
	button_process_unit #(.sim(sim))
	bpu_inst(.clk(clk),.reset(reset),.ButtonIn(ButtonIn),.ButtonOut(ButtonOut));
	
	//控制器实例
	wire count,clr;
	control control_inst(.clk(clk),.reset(reset),.in(ButtonOut),.clr(clr),.count(count));
	
	//计时模块实例
	wire [3:0] q0;
	wire [7:0] qs;
	wire [3:0] qm;
	timing timing_inst(.en(count&&pulse10Hz),.clk(clk),.r(clr),.q0(q0),.qs(qs),.qm(qm));
	
	//动态显示模块实例
	display display_inst(
	.clk(clk),
	.scan(pulse400Hz),
	.d0(q0),
	.d1(qs[3:0]),
	.d2(qs[7:4]),
	.d3(qm),
	.a(a),.b(b),.c(c),.d(d),.e(e),.f(f),.g(g),
	.pos(pos));
	assign dp=pos[1];
endmodule