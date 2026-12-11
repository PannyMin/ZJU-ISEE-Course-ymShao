module button_process_test(clk,reset,ButtonIn,led);
	parameter sim=0;
	output led;
	input clk,reset,ButtonIn;
	//按键处理模块
	wire ButtonOut;
	button_process_unit #(.sim(sim))
	bpu(.clk(clk),.reset(reset),.ButtonIn(ButtonIn),.ButtonOut(ButtonOut));
	//附加测试电路
	reg led;
	always @(posedge clk)
		if (reset)led=1'b0;//复位
		else if(ButtonOut)led=~led;//状态反转
endmodule