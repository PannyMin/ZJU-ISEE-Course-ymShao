module counter_n(clk,r,en,q,co);
	parameter n=2; //参数n表示计数的模
	parameter counter_bits=1; //参数counter_bits表示计数的位数
	input clk,r,en;
	output co;
	output [counter_bits:1] q;
	reg [counter_bits:1] q=0;
	assign co=(q==(n-1))&& en; //进位
	always @(posedge clk)
		begin
		if(r)q=0; //复位
		else if(en)
			begin if(q==(n-1))q=0; else q=q+1;end //计数
		else q=q; //保持
		end
endmodule