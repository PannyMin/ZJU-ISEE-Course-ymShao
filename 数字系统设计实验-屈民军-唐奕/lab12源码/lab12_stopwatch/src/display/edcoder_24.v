module edcoder_24(in,out);
	output [3:0] out;
	input [1:0] in;
	reg [3:0] out;
	always @(*)
		begin
			case(in)
				0: out=4'b1110; //低电平有效
				1: out=4'b1101;
				2: out=4'b1011;
				3: out=4'b0111;
			endcase
		end
endmodule