module game_process_control(
    input wire clk,           // 系统工作时钟
    input wire reset,         // 系统复位
    input wire esc,           // 游戏复位键
    input wire up,            // 向上键
    input wire down,          // 向下键
    input wire left,          // 向左键
    input wire right,         // 向右键
    input wire enter,         // 确认键 (翻转灯状态/进入下一关)
    output reg [2:0] X,       // 光标X坐标
    output reg [2:0] Y,       // 光标Y坐标
    output reg [24:0] light,  // 25盏灯的状态 (0表示亮, 1表示灭)
    output reg [2:0] stage,   // 当前关卡 (0~5)
    output reg win            // 游戏通关标志
);

    // 内部控制信号定义
    reg LightInitEn;
    reg StageUp;
    reg LightEn;
    reg UpX, DownX;
    reg UpY, DownY;
    reg R;
    
    wire [24:0] light_initial; // 初始状态输出
    reg [24:0] list;           // 需要翻转的灯的掩码 (ChangePos输出)

    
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

    //状态机：次态组合逻辑与输出控制
    always @(*) begin
        // 默认输出信号初始化
        LightInitEn = 0; StageUp = 0; LightEn = 0; win = 0;
        UpX = 0; DownX = 0; UpY = 0; DownY = 0; R = 0;
        next_state = current_state;

        case (current_state)
            S_RESET: begin
                R = 1;
                next_state = S_LIGHT_INIT;
            end
            
            S_LIGHT_INIT: begin
                LightInitEn = 1; 
                LightEn = 1; 
                next_state = S_WAIT;
            end
            
            S_WAIT: begin
                if (light == 25'd0) begin
                    if (stage == 3'd5)
                        next_state = S_OVER;
                    else
                        next_state = S_PAUSE;
                end
                else if (up)    next_state = S_UP_KEY;
                else if (down)  next_state = S_DOWN_KEY;
                else if (left)  next_state = S_LEFT_KEY;
                else if (right) next_state = S_RIGHT_KEY;
                else if (enter) next_state = S_ENTER_KEY;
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
            
            default: next_state = S_RESET;
        endcase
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

    
    // 3位关卡计数器 (stage)
    
    always @(posedge clk) begin
        if (R)
            stage <= 3'd0;
        else if (StageUp)
            stage <= stage + 1'b1;
    end

    
    // LightInit 模块：关卡初始状态
    
    reg [24:0] light_init_reg;
    assign light_initial = light_init_reg;
    always @(*) begin
        case(stage)
            3'd0: light_init_reg = 25'b00000_00100_01110_00100_00000; // Level 0
            3'd1: light_init_reg = 25'b10001_01010_00000_01010_10001; // Level 1
            3'd2: light_init_reg = 25'b00011_00011_00000_11000_11000; // Level 2
            3'd3: light_init_reg = 25'b00000_01110_01110_01110_00000; // Level 3
            3'd4: light_init_reg = 25'b11111_11111_11111_11111_11111; // Level 4
            //3'd5: light_init_reg = 25'b00000_00100_01110_00100_00000; // Level 0
            3'd5: light_init_reg = 25'b00000_10100_01110_11011_00000; // Level 5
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
        if (LightInitEn)
            light <= light_initial;
        else if (LightEn)
            light <= light ^ list; // 异或操作实现翻转
    end

endmodule