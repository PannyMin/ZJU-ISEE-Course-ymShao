module button_process_unit(clk,reset,ButtonIn,ButtonOut);
	parameter sim=0;
	output ButtonOut;
	input ButtonIn,clk,reset;
	//中间变量
	wire synch_out;
	wire debouncer_out;
	//同步器实例
	synchronizer synch(.clk(clk),.asynch_in(ButtonIn),.synch_out(synch_out));
	//防颤电路实例
	debouncer #(.sim(sim))
	debouncer_inst(.clk(clk),.in(synch_out),.reset(reset),.out(debouncer_out));
	//脉宽变换电路实例
	pulse_width_converter pwc(.in(debouncer_out),.clk(clk),.out(ButtonOut));
endmodule