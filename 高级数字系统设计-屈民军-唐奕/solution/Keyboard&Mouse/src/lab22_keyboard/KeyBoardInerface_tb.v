`timescale 1ns/1ps
module ps2_keyboard_tb;
	parameter dely=40;
	parameter FileLength=11*5;
	// Inputs
	reg clk;
   reg reset;
   reg ps2_clk;
   reg ps2_data;
	// Outputs
	wire [7:0] scan_code_out;
	wire [7:0] ascii_code;
	
	// Instantiate the Unit Under Test (UUT)
	  wire scan_code_ready; 
	  wire parity_error;
	  ps2_interface   Ps2If(
    .clk(clk),//25mhz
    .reset(reset),
    .ps2_clk(ps2_clk),
    .ps2_data(ps2_data),
    .scan_code_ready(scan_code_ready),       // rx_read_o
    .scan_code(scan_code_out),
    .parity_error(parity_error) );
    wire extended,released,shift_key_on;
     data_process DataProcess(
      .clk(clk),
      .reset(reset),
      .scan_code(scan_code_out),
      .scan_code_ready(scan_code_ready),
      .read(1'b1),             // rx_read_ack_i
      .extended(extended),
      .released(released),
      .shift_key_on(shift_key_on),
      .ascii(ascii_code),
      .data_ready(data_ready) );
    reg scan_data_in[0:FileLength-1];   
    initial begin
      clk=1;
      forever #(dely/2) clk=~clk;
    end
    
  integer i,j;
  initial begin
		// Initialize Inputs
		$readmemb("ScanDataInFile.txt", scan_data_in);		   
		reset=0;
		ps2_data=1;
		ps2_clk=1;
		#(dely*20) reset=1;
		#(dely*2)  reset=0;
		i=0;
		j=0;
		for(j=0;j<(FileLength)/11;j=j+1)
		begin
		   ps2_data=scan_data_in[i];		   
		   #(dely*2)  ps2_clk=0;
		   repeat(11*2)
		   begin
		      #(dely*8) ps2_clk=~ps2_clk;
		      if(ps2_clk==1)
		      begin
		         i=i+1;
		         ps2_data=scan_data_in[i];		         	          
		      end
		   end
		   
		   $display("scan_code_out is %h,ascii_code is %h",
		         scan_code_out,ascii_code);
	      
	      ps2_data=1;
	      ps2_clk=1;
	      #(dely*24);
	  	 end                  		
		$stop;
	end	
endmodule

