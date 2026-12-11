module dog_layer(
	input [2:0] ActionSel,
	input [9:0] DogPos_x,
	input [8:0] DogPos_y,
	input [9:0] PosX, 
    input [8:0] PosY,
	input clk,
	output reg [7:0] red,
    output reg [7:0] green,
    output reg [7:0] blue,
    output reg RqFlag0 
);
	wire [9:0] next_PosX;
	wire [8:0] next_PosY;
	wire [9:0] DispX;
	wire [8:0] DispY;
	wire [9:0] next_DispX;
	wire [8:0] next_DispY;
	
	assign next_PosX=PosX+1;
	assign next_PosY=PosY;
	assign DispX=PosX-DogPos_x;
	assign DispY=PosY-DogPos_y;
	assign next_DispX=DispX+1;
	assign next_DispY=DispY;
	
	wire OutEn;
    assign OutEn = (next_PosY >= DogPos_y && next_PosY < DogPos_y + 64) 
	            && (next_PosX >= DogPos_x && next_PosX < DogPos_x + 64);
				
	reg OutEn_reg;
    always @(posedge clk) begin
        OutEn_reg <= OutEn;
    end
	
	wire [11:0] addr;
	assign addr={next_DispY[5:0],next_DispX[5:0]};
	

	// 5组独立的ROM输出线,每个2^12*24
    wire [23:0] rgb0, rgb1, rgb2, rgb3, rgb4;
    dog_Rom0 Rom0 (.clk(clk), .a(addr), .qspo(rgb0), .qspo_ce(1'b1));
    dog_Rom1 Rom1 (.clk(clk), .a(addr), .qspo(rgb1), .qspo_ce(1'b1));
    dog_Rom2 Rom2 (.clk(clk), .a(addr), .qspo(rgb2), .qspo_ce(1'b1));
    dog_Rom3 Rom3 (.clk(clk), .a(addr), .qspo(rgb3), .qspo_ce(1'b1));
    dog_Rom4 Rom4 (.clk(clk), .a(addr), .qspo(rgb4), .qspo_ce(1'b1));
	
	//根据ActionSel挑选出当前图片
    reg [23:0] current_dog_rgb;
    always @(*) begin
        case(ActionSel)
            3'd0:    current_dog_rgb = rgb0;
            3'd1:    current_dog_rgb = rgb1;
            3'd2:    current_dog_rgb = rgb2;
            3'd3:    current_dog_rgb = rgb3;
            3'd4:    current_dog_rgb = rgb4;
            default: current_dog_rgb = rgb0;
        endcase
    end
    
    // 拆分出红绿蓝
    wire [7:0] dog_red   = current_dog_rgb[23:16];
    wire [7:0] dog_green = current_dog_rgb[15:8];
    wire [7:0] dog_blue  = current_dog_rgb[7:0];
	
	// 判定当前读出的像素是否为透明色 24'hFFFFCC
    wire is_transparent = ({dog_red, dog_green, dog_blue} == 24'hFFFFCC);
    
	always @(posedge clk) begin
        if (OutEn_reg && !is_transparent) begin
            RqFlag0 <= 1'b1;
            red     <= dog_red;
            green   <= dog_green;
            blue    <= dog_blue;
        end else begin
            RqFlag0 <= 1'b0;
            red     <= 8'h00;
            green   <= 8'h00;
            blue    <= 8'h00;
        end
    end
	
endmodule