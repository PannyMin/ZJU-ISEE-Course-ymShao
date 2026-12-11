module control(clk,reset,in,clr,count);
	input clk,reset,in;
	output reg clr,count;
	parameter RESET=0,TIMING=1,STOP=2;//状态编码
	reg [1:0] state,nextstate;
	//D寄存器
	always @(posedge clk)if(reset)state=RESET; else state=nextstate;
	//下一状态和输出电路
	always @(*)begin
		clr=1;count=0;
		case(state)
			RESET: begin clr=1;count=0;
					begin if(in)nextstate=TIMING; else nextstate=RESET; end
				end
			TIMING: begin clr=0;count=1;  
					begin if(in)nextstate=STOP; else nextstate=TIMING; end
				end
			STOP: begin clr=0; count=0;
					begin if(in)nextstate=RESET; else nextstate=STOP; end
				end
			default:nextstate=RESET;
		endcase
	end
endmodule