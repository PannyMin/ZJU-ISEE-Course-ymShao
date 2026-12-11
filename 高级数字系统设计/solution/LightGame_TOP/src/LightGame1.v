module LightGame1(
    input  clk,  // 100MHz 
    input  reset, 
	inout  ps2_clk,     // W17 (需上拉)
    inout  ps2_data,    // N13 (需上拉)
    output [2:0] TMDSp, TMDSn,  
    output TMDSp_clk, TMDSn_clk  
);

	//DCM实例
	 wire   pixel_clk,tmds_clk;   
	 DCM_PLL DCM_INST(  
	  .clk_in1(clk), //CLK100M IN   
	  .clk_out1(pixel_clk),//CLK25M_OUT   
	  .clk_out2(tmds_clk),//CLK250M_OUT   
	  .locked(),  
	  .reset(1'b0)  
	 );
		
	//行帧同步电路实例
	wire[9:0] PosX;
	wire[8:0] PosY;
	wire hSync,vSync,DE;
	syncGenarator sync_inst(  
		.pixel_clk(pixel_clk),  
		.reset(reset), 
		.PosX(PosX) , 
		.PosY(PosY) , 
		.hSync(hSync) ,
		.vSync(vSync) , 
		.DE(DE)
	);
	
    //================= 键盘链(只读 PS2)=================
    wire kb_up, kb_down, kb_left, kb_right, kb_enter, kb_esc, kb_hint;
    lab26_kbd_top kb_inst(
        .reset(reset),
        .ps2_clk(ps2_clk),     // 只读:连到 inout 网络仅采样
        .ps2_data(ps2_data),
        .sys_clk(pixel_clk),
        .up(kb_up),
        .down(kb_down),
        .left(kb_left),
        .right(kb_right),
        .enter(kb_enter),
        .esc(kb_esc),
        .hint(kb_hint)
    );

    //================= 鼠标链(双向 PS2)=================
    wire        mo_lb, mo_rb, mo_mb, mo_dr;
    wire [8:0]  mo_xi, mo_yi;
    ps2_mouse_interface mouse_inst(
        .clk(pixel_clk),
        .reset(reset),
        .ps2_clk(ps2_clk),     // 双向:鼠标链驱动/采样
        .ps2_data(ps2_data),
        .left_button(mo_lb),
        .right_button(mo_rb),
        .middle_button(mo_mb),
        .x_increment(mo_xi),
        .y_increment(mo_yi),
        .data_ready(mo_dr),
        .error_no_ack(),
        .dbg_state()
    );

    wire mc_up, mc_down, mc_left, mc_right, mc_enter, mc_hint, mc_esc;
    mouse_control #(.THRESHOLD(10'sd24)) mouse_ctrl(
        .clk(pixel_clk),
        .reset(reset),
        .data_ready(mo_dr),
        .x_increment(mo_xi),
        .y_increment(mo_yi),
        .left_button(mo_lb),
        .right_button(mo_rb),
        .middle_button(mo_mb),
        .up(mc_up),
        .down(mc_down),
        .left(mc_left),
        .right(mc_right),
        .enter(mc_enter),      // 左键 -> 翻转
        .hint(mc_hint),        // 右键 -> 提示(当前游戏未用,悬空)
        .esc(mc_esc)           // 中键 -> 复位
    );

    //================= 键盘 + 鼠标 OR 合并 =================
    wire up    = kb_up    | mc_up;
    wire down  = kb_down  | mc_down;
    wire left  = kb_left  | mc_left;
    wire right = kb_right | mc_right;
    wire enter = kb_enter | mc_enter;
    wire esc   = kb_esc   | mc_esc;
    wire hint  = kb_hint  | mc_hint; 

	
	//游戏进程控制
	wire [2:0] X;
	wire [2:0] Y;
	wire [24:0] light;
	wire [2:0] stage;
	wire win;
    wire [24:0] hint_mask;
    wire hint_valid;
    wire hint_presses;   // 可选，显示最少点击次数
	
	wire [1:0] game_mode; // 0:菜单, 1:经典, 2:肉鸽
    wire [1:0] menu_cursor; // 菜单页光标位置：1=经典，2=肉鸽
	
	game_process_control control_inst(
		.clk(pixel_clk),           // 系统工作时钟
		.reset(reset),         // 系统复位
		.esc(esc),           // 游戏复位键
		.up(up),            // 向上键
		.down(down),          // 向下键
		.left(left),          // 向左键
		.right(right),         // 向右键
		.enter(enter),         // 确认键 (翻转灯状态/进入下一关)
		.X(X),       // 光标X坐标
		.Y(Y),       // 光标Y坐标
		.light(light),  // 25盏灯的状态 (0表示亮, 1表示灭)
		.stage(stage),   // 当前关卡 (0~5)
		.win(win),            // 游戏通关标志
		
	    .game_mode(game_mode), // 0:菜单, 1:经典, 2:肉鸽	
	    .menu_cursor(menu_cursor), // 菜单页光标位置：1=经典，2=肉鸽	
		
	    .hint_key(hint),	
	    .hint_mask(hint_mask),	
	    .hint_valid(hint_valid),	
	    .hint_presses(hint_presses)   // 可选，显示最少点击次数	
		
);
	//显示电路
	wire [7:0] red,green,blue;
	display_top dis_top_inst(
		.PosX(PosX),   // 0~639
		.PosY(PosY),   // 0~479

		.X(X),      // 光标列坐标 0~4
		.Y(Y),      // 光标行坐标 0~4
        
        .clk(pixel_clk),
        
		.stage(stage),  // level
		.win(win),    // 是否通关
		.light(light), // light[n]=0表示灯亮(白)，=1表示灯灭(黑)

		.hint_mask(hint_mask),
		.hint_valid(hint_valid),
		.hint_presses(hint_presses),   // 可选，显示最少点击次数

		.game_mode(game_mode),   // 0:菜单, 1:经典, 2:肉鸽
		.menu_cursor(menu_cursor), // 菜单页光标位置：1=经典，2=肉鸽

		.red(red),
		.green(green),
		.blue(blue)
);

	
    //三通道公用的模10计数器
    reg [3:0] bit_q;
    wire EndData;
    assign EndData = (bit_q == 4'd9); // 当计数到 9 时，产生进位使能信号
    
    always @(posedge tmds_clk or posedge reset) begin
        if (reset) 
            bit_q <= 4'd0;
        else if (EndData) 
            bit_q <= 4'd0;
        else 
            bit_q <= bit_q + 1'b1;
    end
    
    //TMDS三通实例化道的
    wire TmdsRed, TmdsGreen, TmdsBlue;
    
    // 蓝色通道
    tmds tmds_blue_inst(
        .d(blue),
        .c0(hSync),
        .c1(vSync),
        .DE(DE),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .tmds_clk(tmds_clk),
        .EndData(EndData), // 接入公用进位信号
        .TMDS_chx(TmdsBlue)
    );

    // 绿色通道
    tmds tmds_green_inst(
        .d(green),
        .c0(1'b0),
        .c1(1'b0),
        .DE(DE),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .tmds_clk(tmds_clk),
        .EndData(EndData), // 接入公用进位信号
        .TMDS_chx(TmdsGreen)
    );

    // 红色通道
    tmds tmds_red_inst(
        .d(red),
        .c0(1'b0),
        .c1(1'b0),
        .DE(DE),
        .reset(reset),
        .pixel_clk(pixel_clk),
        .tmds_clk(tmds_clk),
        .EndData(EndData), // 接入公用进位信号
        .TMDS_chx(TmdsRed)
    );
	
	//HDMI 差分输出
	OBUFDS OBUFDS_red  (.I(TmdsRed), .O(TMDSp[2]), .OB(TMDSn[2]));  
	OBUFDS OBUFDS_green(.I(TmdsGreen), .O(TMDSp[1]), .OB(TMDSn[1]));  
	OBUFDS OBUFDS_blue (.I(TmdsBlue), .O(TMDSp[0]), .OB(TMDSn[0]));  
	OBUFDS OBUFDS_clk(.I(pixel_clk), .O(TMDSp_clk), .OB(TMDSn_clk));
endmodule	