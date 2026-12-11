module control_new(clk,reset,in,clr,count0,count1,sel);
	input clk,reset,in;
	output reg clr,count0,count1,sel;
	parameter RESET=0,TIMING=1,SAVE=2,STOP=3,SHOW=4;//状态编码
	reg [2:0] state,nextstate;
	//D寄存器
	always @(posedge clk)if(reset)state=RESET; else state=nextstate;
	//下一状态和输出电路
	always @(*)begin
		clr=1;count0=0;count1=0;sel=1;
		case(state)
			RESET: begin clr=1;count0=0;count1=0;sel=1;
					begin if(in)nextstate=TIMING; else nextstate=RESET; end
				end
			TIMING: begin clr=0;count0=1;count1=1;sel=1; 
					begin if(in)nextstate=SAVE; else nextstate=TIMING; end
				end
			SAVE: begin clr=0;count0=0;count1=1;sel=1;
					begin if(in)nextstate=STOP; else nextstate=SAVE; end
				end
			STOP: begin clr=0;count0=0;count1=0;sel=1;
					begin if(in)nextstate=SHOW; else nextstate=STOP; end
				end
			SHOW: begin clr=0;count0=0;count1=0;sel=0;
					begin if(in)nextstate=RESET; else nextstate=SHOW; end
				end
			default:nextstate=RESET;
		endcase
	end
endmodule