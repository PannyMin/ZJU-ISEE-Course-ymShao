module debouncer(clk,in,reset,out);
	parameter sim=0;
	output out;
	input clk,in,reset;
	//中间变量
	wire timer_clr;
	wire timer_done;
	wire pulse1kHz;
	//分频器实例
	counter_n #(.n(sim?32:10**5),.counter_bits(sim?5:17))
	div1(.clk(clk),.r(1'b0),.en(1'b1),.q(),.co(pulse1kHz));
	//定时器实例
	timer #(.n(9),.counter_bits(4))
	timer10ms(.clk(clk),.r(timer_clr),.en(pulse1kHz),.done(timer_done));
	//控制器实例
	control_0 con(.clk(clk),.in(in),.reset(reset),
	.timer_clr(timer_clr),.timer_done(timer_done),.out(out));
endmodule