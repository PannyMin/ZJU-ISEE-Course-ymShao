module counter_4(en,q,clk);
	input en,clk;
	output [3:0] q;
	reg [3:0] q=0;
    always @(posedge clk) 
		if(en) 
			begin if(q==3)q=0 ; else q=q+1; end //计数
		else q=q; //保持		
endmodule
