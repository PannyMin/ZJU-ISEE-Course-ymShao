module synchronizer(clk,asynch_in,synch_out);
	output synch_out;
	input asynch_in,clk;
	wire q;
	dffre #(.n(1)) d1(.d(asynch_in),.en(1'b1),.r(1'b0),.clk(clk),.q(q));
	dffre #(.n(1)) d2(.d(q),.en(1'b1),.r(1'b0),.clk(clk),.q(synch_out));
endmodule