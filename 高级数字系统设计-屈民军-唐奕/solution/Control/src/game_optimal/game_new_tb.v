`timescale 1ns / 1ps

module game_process_control_tb;


    // 激励信号定义 (Inputs to DUT)

    reg clk;
    reg reset;
    reg esc;
    reg up;
    reg down;
    reg left;
    reg right;
    reg enter;
    reg hint_key;


    // 观测信号定义 (Outputs from DUT)

    wire [2:0] X;
    wire [2:0] Y;
    wire [24:0] light;
    wire [3:0] stage;
    wire win;
    wire [1:0] game_mode;
    wire [1:0] menu_cursor;
    
    // 提示功能相关信号
    wire [24:0] hint_mask;
    wire [4:0]  hint_presses;
    wire        hint_valid;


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
        .hint_key(hint_key),
        .X(X),
        .Y(Y),
        .light(light),
        .stage(stage),
        .win(win),
        .game_mode(game_mode),
        .menu_cursor(menu_cursor),
        .hint_mask(hint_mask),
        .hint_presses(hint_presses),
        .hint_valid(hint_valid)
    );


    // 时钟生成 (25MHz 工作时钟，周期 40ns)

    initial begin
        clk = 0;
        forever #20 clk = ~clk; // 每20ns翻转一次，周期40ns
    end


    // 模拟按键脉冲的自动化任务 (Task)

    task press_key;
        input [2:0] key_code; 
        begin
            case (key_code)
                3'd0: up = 1;
                3'd1: down = 1;
                3'd2: left = 1;
                3'd3: right = 1;
                3'd4: enter = 1;
                3'd5: esc = 1;
                3'd6: hint_key = 1;
            endcase
            
            #40; // 保持 1 个时钟周期的高电平脉冲
            
            // 清零所有按键
            up = 0; down = 0; left = 0; right = 0; enter = 0; esc = 0; hint_key = 0;
            
            #200; // 等待状态机响应并稳定回到 WAIT 或相应状态
        end
    endtask


    // 测试激励主流程

    initial begin
        // 初始化所有输入信号
        reset = 0; esc = 0; hint_key = 0;
        up = 0; down = 0; left = 0; right = 0; enter = 0;

        // 1. 系统全局复位
        #100;
        reset = 1;
        #40;
        reset = 0;
        #80; // 等待系统进入 S_MENU 状态
        $display("\n[状态] 系统复位完成，当前处于主菜单。验证菜单上下选择：");

        // 测试主菜单光标切换逻辑
        press_key(1); // 按 Down -> 光标应切换到肉鸽模式 (menu_cursor = 2)
        press_key(0); // 按 Up   -> 光标应切回经典模式 (menu_cursor = 1)
        
        // 进入【经典模式】
        $display("\n[状态] 选择经典模式，按下回车进入游戏：");
        press_key(4); // 按 Enter -> 进入经典模式 Level 0
        #200;

        // 测试【提示功能】（在 Level 0 关卡中途）
        $display("\n[状态] 当前处于 Level 0，按下H键开启解算器提示：");
        press_key(6); // 按 Hint 键 -> 开启提示状态 (hint_toggle = 1)
        #40;
        $display(">> 此时解算矩阵 hint_mask = %b ", hint_mask);

        // 5. 模拟经典模式 Level 0 通关操作
        // Level 0 攻略：单击屏幕中央编号为 12 的灯 (即 X=2, Y=2)
        $display("\n[状态] 移动光标至中心点 (2,2) 并按下回车翻灯：");
        press_key(3); 
        press_key(3); 
        press_key(1); 
        press_key(1); 
        press_key(4); // 按 Enter

        #400; // 留在 PAUSE 状态观察

        // 6. 确认进入下一关 (Level 1)
        $display("\n[状态] 当前关卡已全灭，按下回车跳转至 Level 1：");
        press_key(4); // 按 Enter -> 触发 StageUp 递增，加载 Level 1 的 ROM 阵列
        #400;

        // 7. 测试游戏途中【ESC 游戏复位】
        $display("\n[状态] 模拟在 Level 1 游戏中按下 ESC 键退出：");
        press_key(5); // 按 Esc -> 状态机回到 S_RESET 并立刻转入 S_MENU 菜单页
        #200;

        // 8. 进入【肉鸽模式】并验证【逆向生成功能】
        $display("\n[状态] 重新回到菜单，向下选择肉鸽模式并进入：");
        press_key(1); // 按 Down  -> 光标指向肉鸽模式 (menu_cursor = 2)
        press_key(4); // 按 Enter -> 正式启动肉鸽模式 (game_mode = 2)


        
        $display(">> 正在通过 S_CHECK 验证状态...");
        #2000; // 给出 2000ns（50个时钟周期）的充足观察时间
        
        if (uut.current_state == 4'd2) begin // S_WAIT = 4'd2
            $display("[成功] 状态机已顺利跳出 S_CHECK，成功切入游戏等待状态 S_WAIT！");
            $display(">> 逆向随机生成的有解初始盘面为 light = %b", light);
        end else begin
            $display("[失败] 状态机未能正常进入游戏，当前状态编码为: %d", uut.current_state);
        end

        // 验证肉鸽模式下的提示系统
        $display("\n[状态] 在肉鸽模式随机盘面下，按下H键开启提示：");
        press_key(6); // 按 Hint 键
        #40;
        if (hint_valid) begin
            $display("[成功] 逆向生成的矩阵已被成功解算！");
            $display(">> 达成最优解所需最少步数: %d 步", hint_presses);
            $display(">> 最优按键点阵 hint_mask = %b", hint_mask);
        end else begin
            $display("[失败] 提示未生效或解算器认为该盘面无解（检查逆向矩阵组合逻辑是否有误）");
        end

        // 结束仿真
        #400;
        $display("\n======= 仿真结束 =======");
        $stop;
    end

endmodule