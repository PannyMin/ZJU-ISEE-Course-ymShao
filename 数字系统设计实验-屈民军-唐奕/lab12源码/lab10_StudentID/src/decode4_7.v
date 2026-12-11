module decode4_7(a,b,c,d,e,f,g,din);
	output a,b,c,d,e,f,g;
	input [3:0] din;
	reg a,b,c,d,e,f,g;
	always @(*)
		begin
			case(din)
				0: {a,b,c,d,e,f,g}=7'b0000001;//低电平有效
				1: {a,b,c,d,e,f,g}=7'b1001111;
				2: {a,b,c,d,e,f,g}=7'b0010010;
				3: {a,b,c,d,e,f,g}=7'b0000110;
				4: {a,b,c,d,e,f,g}=7'b1001100;
				5: {a,b,c,d,e,f,g}=7'b0100100;
				6: {a,b,c,d,e,f,g}=7'b0100000;
				7: {a,b,c,d,e,f,g}=7'b0001111;
				8: {a,b,c,d,e,f,g}=7'b0000000;
				9: {a,b,c,d,e,f,g}=7'b0000100;
				default: {a,b,c,d,e,f,g}=7'b1111111;//超出范围时默认全灭
			endcase
		end
endmodule