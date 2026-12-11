module game_process_control(
    input wire clk,           // 系统工作时钟
    input wire reset,         // 系统复位
    input wire esc,           // 游戏复位键
    input wire up,            // 向上键
    input wire down,          // 向下键
    input wire left,          // 向左键
    input wire right,         // 向右键
    input wire enter,         // 确认键 (翻转灯状态/进入下一关)
    input wire hint_key,         // 提示键
    output reg [2:0] X,       // 光标X坐标
    output reg [2:0] Y,       // 光标Y坐标
    output reg [24:0] light,  // 25盏灯的状态 (0表示亮, 1表示灭)
    output reg [3:0] stage,   // 当前关卡 (0~5)
    output reg win,            // 游戏通关标志
    output reg [1:0] game_mode, // 0:菜单, 1:经典, 2:肉鸽
    output reg [1:0] menu_cursor, // 菜单页光标位置：1=经典，2=肉鸽

    output wire [24:0] hint_mask,    // 当前盘面的最优解按键矩阵 (1表示该位置需要按下)
    output wire [4:0]  hint_presses, // 达成最优解所需的最少步数
    output wire        hint_valid        // 当前盘面是否存在有效解

);

    // 内部控制信号定义
    reg LightInitEn;
    reg StageUp;
    reg LightEn;
    reg UpX, DownX;
    reg UpY, DownY;
    reg R;

    reg MenuUp, MenuDown, ModeConfirm; 
    reg LfsrLoadEn;
    reg [5:0] check_cnt;   // S_CHECK参数
    
    wire [24:0] light_initial; // 初始状态输出
    reg [24:0] list;           // 需要翻转的灯的掩码 (ChangePos输出)

    wire [24:0] random_light;
    
    // 控制器 FSM 状态定义
    
    localparam S_RESET      = 4'd0;
    localparam S_LIGHT_INIT = 4'd1;
    localparam S_WAIT       = 4'd2;
    localparam S_PAUSE      = 4'd3;
    localparam S_OVER       = 4'd4;
    localparam S_NEXT       = 4'd5;
    localparam S_UP_KEY     = 4'd6;
    localparam S_DOWN_KEY   = 4'd7;
    localparam S_LEFT_KEY   = 4'd8;
    localparam S_RIGHT_KEY  = 4'd9;
    localparam S_ENTER_KEY  = 4'd10;
    localparam S_MENU       = 4'd11; // 菜单状态
    localparam S_HINT_KEY   = 4'd12;
    localparam S_CHECK      = 4'd13;

    reg [3:0] current_state, next_state;

    //状态机：状态转移同步时序逻辑
    always @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= S_RESET;
        else if (esc)
            current_state <= S_RESET;
        else
            current_state <= next_state;
    end

    // S_CHECK等待计数器
    always @(posedge clk or posedge reset) begin
        if (reset)                          check_cnt <= 6'd0;
        else if (current_state != S_CHECK)  check_cnt <= 6'd0;
        else if (check_cnt < 6'd63)         check_cnt <= check_cnt + 1'b1;
    end

    //状态机：次态组合逻辑与输出控制
    always @(*) begin
        // 默认输出信号初始化
        LightInitEn = 0; StageUp = 0; LightEn = 0; win = 0;
        UpX = 0; DownX = 0; UpY = 0; DownY = 0; R = 0;

        MenuUp = 0; MenuDown = 0; ModeConfirm = 0; LfsrLoadEn = 0;

        next_state = current_state;

        case (current_state)
            S_RESET: begin
                R = 1;
                next_state = S_MENU;
            end
            
            S_MENU: begin
                if (up)            MenuUp = 1;
                else if (down)      MenuDown = 1;
                else if (enter)      ModeConfirm = 1;
                
                if (enter)           next_state = S_LIGHT_INIT;
                else                 next_state = S_MENU;
            end
            
            S_LIGHT_INIT: begin
                if (game_mode == 2'd2) begin
                    LfsrLoadEn = 1;                     // 肉鸽：加载随机数
                // 跳过全0
                    if (random_light == 25'd0)
                        next_state = S_LIGHT_INIT;
                    else
                        next_state = S_CHECK;           // 加载后进入验证状态
                end else begin
                    LightInitEn = 1;                    // 经典：加载ROM
                    next_state = S_WAIT;                // 经典模式直接进入等待
                end
            end
            
            S_WAIT: begin
                if (light == 25'd0) begin
                    // 分模式判断胜利条件
                    if (game_mode == 2'd1) begin
                        // 经典模式
                        if (stage == 4'd5)
                            next_state = S_OVER;
                        else
                            next_state = S_PAUSE;
                    end else begin
                        // 肉鸽模式：没有尽头，直接生成下一关
                        next_state = S_NEXT;
                    end
                end
                else if (up)    next_state = S_UP_KEY;
                else if (down)  next_state = S_DOWN_KEY;
                else if (left)  next_state = S_LEFT_KEY;
                else if (right) next_state = S_RIGHT_KEY;
                else if (enter) next_state = S_ENTER_KEY;
                else if (hint_key) next_state = S_HINT_KEY;
            end
            
            S_PAUSE: begin
                if (enter) 
                    next_state = S_NEXT;
            end
            
            S_OVER: begin
                win = 1;
            end
            
            S_NEXT: begin
                StageUp = 1;
                next_state = S_LIGHT_INIT;
            end
            
            S_UP_KEY: begin
                DownY = 1; // 向上移动，Y坐标减小
                next_state = S_WAIT;
            end
            
            S_DOWN_KEY: begin
                UpY = 1;   // 向下移动，Y坐标增加
                next_state = S_WAIT;
            end
            
            S_LEFT_KEY: begin
                DownX = 1; // 向左移动，X坐标减小
                next_state = S_WAIT;
            end
            
            S_RIGHT_KEY: begin
                UpX = 1;   // 向右移动，X坐标增加
                next_state = S_WAIT;
            end
            
            S_ENTER_KEY: begin
                LightEn = 1;
                next_state = S_WAIT;
            end
            
            S_HINT_KEY: begin
                next_state = S_WAIT;
            end

            S_CHECK: begin
                // 检查求解器是否认为当前状态有解
                if (check_cnt < 6'd40)
                    next_state = S_CHECK; 
                else if (solver_valid)
                    next_state = S_WAIT;
                else
                    next_state = S_LIGHT_INIT;          // 无解则重新生成随机数
            end

            default: next_state = S_RESET;
        endcase
    end

    always @(posedge clk) begin
    if (R) begin
        game_mode <= 2'd0;
        menu_cursor <= 2'd1; // 默认停在经典模式
    end else if (ModeConfirm) begin
        // 确认后，将光标选中的值赋给 game_mode，正式开始游戏
        game_mode <= menu_cursor; 
    end else if (current_state == S_MENU) begin
        // 在菜单状态下，通过上下键实时改变光标位置
        if (MenuUp)       menu_cursor <= 2'd1;
        else if (MenuDown) menu_cursor <= 2'd2;
    end 
end
    
    // 模五加/减计数器
    
    always @(posedge clk) begin
        if (R) begin
            X <= 3'd0;
            Y <= 3'd0;
        end else begin
            // X 坐标循环移动 (0~4)
            if (UpX)   X <= (X == 3'd4) ? 3'd0 : X + 1'b1;
            if (DownX) X <= (X == 3'd0) ? 3'd4 : X - 1'b1;
            
            // Y 坐标循环移动 (0~4)
            if (UpY)   Y <= (Y == 3'd4) ? 3'd0 : Y + 1'b1;
            if (DownY) Y <= (Y == 3'd0) ? 3'd4 : Y - 1'b1;
        end
    end

    
    // 关卡计数器 (stage)
    
    always @(posedge clk) begin
        if (R)
            stage <= 4'd0;
        else if (ModeConfirm)
            stage <= 4'd0; // 从菜单进入游戏时，重置为第1关
        else if (StageUp)
            stage <= stage + 1'b1;
    end

    
    // LightInit 模块：关卡初始状态
    
    reg [24:0] light_init_reg;
    assign light_initial = light_init_reg;
    always @(*) begin
        case(stage)
            4'd0: light_init_reg = 25'b00000_00100_01110_00100_00000; // Level 0
            4'd1: light_init_reg = 25'b10001_01010_00000_01010_10001; // Level 1
            4'd2: light_init_reg = 25'b00011_00011_00000_11000_11000; // Level 2
            4'd3: light_init_reg = 25'b00000_01110_01110_01110_00000; // Level 3
            4'd4: light_init_reg = 25'b11111_11111_11111_11111_11111; // Level 4
            //3'd5: light_init_reg = 25'b00000_00100_01110_00100_00000; // Level 0
            4'd5: light_init_reg = 25'b00000_10100_01110_11011_00000; // Level 5
            default: light_init_reg = 25'b00000_00000_00000_00000_00000;
        endcase
    end

    
    // ChangePos 模块：生成需要翻转的灯的位置掩码
    // 位置公式：Index = Y * 5 + X
    
    always @(*) begin
        list = 25'b0;
        
        // 中心点
        list[Y * 5 + X] = 1'b1;
        
        // 上方 (Y > 0 时存在)
        if (Y > 0) list[(Y - 1) * 5 + X] = 1'b1;
        
        // 下方 (Y < 4 时存在)
        if (Y < 4) list[(Y + 1) * 5 + X] = 1'b1;
        
        // 左侧 (X > 0 时存在)
        if (X > 0) list[Y * 5 + (X - 1)] = 1'b1;
        
        // 右侧 (X < 4 时存在)
        if (X < 4) list[Y * 5 + (X + 1)] = 1'b1;
    end

    
    // Light 寄存器 (更新灯的状态)  
    
    always @(posedge clk) begin
        if(reset)
            light <= 25'b0;
        else if (LightInitEn)
            light <= light_initial;
        else if (LfsrLoadEn)          // 新增随机初始化分支
            light <= random_light;
        else if (LightEn)
            light <= light ^ list; // 异或操作实现翻转
    end

    reg [24:0] lfsr;
    reg [24:0] reverse_light_matrix;
    
    // 最终输出给游戏内核的随机灯阵
    assign random_light = reverse_light_matrix;

    // 标准 25位 LFSR 产生伪随机序列
    always @(posedge clk or posedge reset) begin
        if (reset) 
            lfsr <= 25'h1FFFFFF; // 初始种子，绝对不能为0
        else 
            // 采用 25 位 LFSR 的本原多项式: x^25 + x^3 + 1
            lfsr <= {lfsr[23:0], lfsr[24] ^ lfsr[2]}; 
    end

    // 核心逆向逻辑：将 lfsr 的每一位视作玩家在对应格子的“点击动作”
    integer r_i, r_j;
    always @(*) begin
        reverse_light_matrix = 25'b0;
        for (r_i = 0; r_i < 5; r_i = r_i + 1) begin
            for (r_j = 0; r_j < 5; r_j = r_j + 1) begin
                
                // 自身位置如果被点击，该位置取反
                reverse_light_matrix[r_i*5 + r_j] = lfsr[r_i*5 + r_j];
                
                // 叠加周围四个邻居的点击动作带来的翻转影响
                if (r_i > 0) reverse_light_matrix[r_i*5 + r_j] = reverse_light_matrix[r_i*5 + r_j] ^ lfsr[(r_i-1)*5 + r_j]; // 上邻居
                if (r_i < 4) reverse_light_matrix[r_i*5 + r_j] = reverse_light_matrix[r_i*5 + r_j] ^ lfsr[(r_i+1)*5 + r_j]; // 下邻居
                if (r_j > 0) reverse_light_matrix[r_i*5 + r_j] = reverse_light_matrix[r_i*5 + r_j] ^ lfsr[r_i*5 + (r_j-1)]; // 左邻居
                if (r_j < 4) reverse_light_matrix[r_i*5 + r_j] = reverse_light_matrix[r_i*5 + r_j] ^ lfsr[r_i*5 + (r_j+1)]; // 右邻居
                
            end
        end
    end

    reg hint_toggle;
    always @(posedge clk) begin
        if (R) begin
            hint_toggle <= 1'b0;
        end else if (current_state == S_HINT_KEY) begin
            hint_toggle <= ~hint_toggle; // 按下H键：在 0 和 1 之间翻转切换
        end else if (current_state == S_LIGHT_INIT || current_state == S_NEXT) begin
            hint_toggle <= 1'b0; // 进入新关卡或者初始化时，自动关闭提示
        end
    end
    wire [24:0] solver_solution;
    wire [4:0]  solver_press_count;
    wire        solver_valid;

    lights_solver_optimal u_lights_solver_optimal (
        .clk         (clk),                // 接入系统时钟
        .reset       (reset | R),
        .light       (light),              
        .solution    (solver_solution),      
        .press_count (solver_press_count),   
        .valid       (solver_valid)          
    );

    // 当 hint_toggle 为 1 时才对外展示提示信息，否则全部输出 0 隐藏
    assign hint_mask    = hint_toggle ? solver_solution : 25'b0;
    assign hint_presses = hint_toggle ? solver_press_count : 5'd0;
    assign hint_valid   = hint_toggle ? solver_valid : 1'b0;

endmodule