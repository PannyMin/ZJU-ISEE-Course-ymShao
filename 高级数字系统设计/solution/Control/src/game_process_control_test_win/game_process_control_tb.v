`timescale 1ns / 1ps

module game_process_control_tb;

    // 输入信号
    reg clk;
    reg reset;
    reg esc;
    reg up;
    reg down;
    reg left;
    reg right;
    reg enter;

    // 输出信号
    wire [2:0] X;
    wire [2:0] Y;
    wire [24:0] light;
    wire [2:0] stage;
    wire win;

    // 实例化待测设计 (DUT)
    game_process_control uut (
        .clk(clk),
        .reset(reset),
        .esc(esc),
        .up(up),
        .down(down),
        .left(left),
        .right(right),
        .enter(enter),
        .X(X),
        .Y(Y),
        .light(light),
        .stage(stage),
        .win(win)
    );

    
    // 时钟生成 (25MHz 工作时钟，周期40ns)
    
    initial begin
        clk = 0;
        forever #20 clk = ~clk;
    end

    
    // 模拟按键脉冲的任务 (Task)
    // 产生一个时钟周期宽度的高电平脉冲
    
    task press_key;
        input [2:0] key_code; // 0:up, 1:down, 2:left, 3:right, 4:enter, 5:esc
        begin
            case (key_code)
                3'd0: up = 1;
                3'd1: down = 1;
                3'd2: left = 1;
                3'd3: right = 1;
                3'd4: enter = 1;
                3'd5: esc = 1;
            endcase
            
            #40; // 保持一个时钟周期的高电平
            
            up = 0; down = 0; left = 0; right = 0; enter = 0; esc = 0;
            
            #200; // 等待状态机处理完毕并回到 WAIT 状态
        end
    endtask

    task skip_one_level;
        begin
            // 强行把系统里的 25 盏灯全部熄灭
            force uut.light = 25'd0; 
            #100;
            
            // 释放强制绑定，把控制权交还给状态机
            release uut.light;       
            #200; // 等待状态机识别到全 0，自动跳入 PAUSE 暂停状态
            
            // 模拟玩家按下 Enter 键，进入下一关
            press_key(4);            
            #400; // 等待下一关的灯阵列加载完毕
        end
    endtask

    
    // 测试激励主流程
    
    initial begin
        // 初始化输入
        reset = 0; esc = 0; 
        up = 0; down = 0; left = 0; right = 0; enter = 0;

        // 施加系统全局复位
        #100;
        reset = 1;
        #40;
        reset = 0;

        // 等待复位及初始状态加载完成 (此时应处于 Level 0)

        #200;
        //跳过0，1，2，3，4关
        $display("Hacking system... Skipping levels...");
        skip_one_level();
        skip_one_level();
        skip_one_level();
        skip_one_level();
	    skip_one_level();

        // 模拟 Level 0 通关操作
        // Level 0 攻略：单击编号为 12 的灯 (即 X=2, Y=2)
        press_key(3); // 按 Right -> 光标移至 X=1, Y=0
        press_key(3); // 按 Right -> 光标移至 X=2, Y=0
        press_key(1); // 按 Down  -> 光标移至 X=2, Y=1
        press_key(1); // 按 Down  -> 光标移至 X=2, Y=2

        // 此时光标对准了编号12，按下 Enter 键改变灯的状态
        press_key(4); // 按 Enter

        // 观察状态机：灯全灭后，自动跳转到 PAUSE 状态等待进入下一关
        #400;

        // 按 Enter 键确认进入下一关 (Level 1)
        press_key(4);
        
        // 等待 Level 1 的初始灯阵列加载完成
        #400;
        
        // 结束仿真
        $stop;
    end

endmodule