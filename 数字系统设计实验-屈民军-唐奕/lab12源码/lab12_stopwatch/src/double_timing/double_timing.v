module double_timing(clk,ButtonIn,a,b,c,d,e,f,g,pos,dp,reset);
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
	wire clr,count0,count1,sel;
	control_new control_inst(.clk(clk),.reset(reset),.in(ButtonOut),.clr(clr),
	.count0(count0),.count1(count1),.sel(sel));
	
	//计时模块实例
	wire [3:0] q00,q01;
	wire [7:0] qs0,qs1;
	wire [3:0] qm0,qm1;
	timing timing_inst0(.en(count0&&pulse10Hz),.clk(clk),.r(clr),.q0(q00),.qs(qs0),.qm(qm0));
	timing timing_inst1(.en(count1&&pulse10Hz),.clk(clk),.r(clr),.q0(q01),.qs(qs1),.qm(qm1));
	
	//动态显示模块实例
	wire [3:0] pos0;
	wire a0,b0,c0,d0,e0,f0,g0;
	display display_inst0(
	.clk(clk),
	.scan(pulse400Hz),
	.d0(q00),
	.d1(qs0[3:0]),
	.d2(qs0[7:4]),
	.d3(qm0),
	.a(a0),.b(b0),.c(c0),.d(d0),.e(e0),.f(f0),.g(g0),
	.pos(pos0));
	
	wire [3:0] pos1;
	wire a1,b1,c1,d1,e1,f1,g1;
	display display_inst1(
	.clk(clk),
	.scan(pulse400Hz),
	.d0(q01),
	.d1(qs1[3:0]),
	.d2(qs1[7:4]),
	.d3(qm1),
	.a(a1),.b(b1),.c(c1),.d(d1),.e(e1),.f(f1),.g(g1),
	.pos(pos1));

	//二选一选择器实例
	mux_2to1 mux_a(.out(a),.in0(a0),.in1(a1),.addr(sel));
	mux_2to1 mux_b(.out(b),.in0(b0),.in1(b1),.addr(sel));
	mux_2to1 mux_c(.out(c),.in0(c0),.in1(c1),.addr(sel));
	mux_2to1 mux_d(.out(d),.in0(d0),.in1(d1),.addr(sel));
	mux_2to1 mux_e(.out(e),.in0(e0),.in1(e1),.addr(sel));
	mux_2to1 mux_f(.out(f),.in0(f0),.in1(f1),.addr(sel));
	mux_2to1 mux_g(.out(g),.in0(g0),.in1(g1),.addr(sel));
	mux_2to1 #(.n(4)) mux_pos(.out(pos),.in0(pos0),.in1(pos1),.addr(sel));
	assign dp=pos[1];
endmodule