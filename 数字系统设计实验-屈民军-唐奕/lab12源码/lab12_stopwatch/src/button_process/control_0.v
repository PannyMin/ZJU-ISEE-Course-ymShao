module control_0(clk,in,reset,timer_clr,timer_done,out);
	output reg timer_clr,out;
	input timer_done,clk,in,reset;
	parameter LOW=0,WAIT_HIGH=1,HIGH=2,WAIT_LOW=3;//状态编码
	reg [1:0] state,nextstate;
	//D寄存器
	always @(posedge clk)if(reset)state=LOW; else state=nextstate;
	//下一状态和输出电路
	always @(*)begin
		timer_clr=1;out=0;
		case(state)
			LOW: begin timer_clr=1;out=0; 
					begin if(in)nextstate=WAIT_HIGH; else nextstate=LOW; end
				end
			WAIT_HIGH: begin timer_clr=0;out=1;  
					begin if(timer_done)nextstate=HIGH; else nextstate=WAIT_HIGH; end
				end
			HIGH: begin timer_clr=1; out=1;
					begin if(in)nextstate=HIGH; else nextstate=WAIT_LOW; end
				end
			WAIT_LOW:begin timer_clr=0;out=1; 			
					begin if(timer_done)nextstate=LOW; else nextstate=WAIT_LOW; end
				end
			default:nextstate=LOW;
		endcase
	end
endmodule