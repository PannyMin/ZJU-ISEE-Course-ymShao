module VGAsignal(
    input  wire [9:0]PosX, 
    input  wire [8:0]PosY, 
    output reg [7:0]red,
	output reg [7:0]green,
	output reg [7:0]blue
);
	
	always @(*)
		begin
			if(PosX[6]==0&&PosY[6]==0 || PosX[6]==1&&PosY[6]==1) begin			
				red=8'd255;green=8'd255;blue=8'd255;
			end
			else begin
				red=8'd0;green=8'd0;blue=8'd0;
			end
		end  

endmodule 