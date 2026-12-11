module lights_solver_optimal (
    input  wire        clk,          // 引入系统工作时钟
    input  wire        reset,        // 引入复位信号
    input  wire [24:0] light,        // 25盏灯的状态
    output reg  [24:0] solution,     // 最优解矩阵
    output reg  [4:0]  press_count,  // 最少按键步数
    output reg         valid         // 盘面是否有解
);

    // 状态机状态定义
    localparam S_IDLE = 1'b0;
    localparam S_CALC = 1'b1;

    reg        state;
    reg [24:0] light_old;            // 用于检测输入盘面是否发生改变
    reg [4:0]  pat;                  // 当前迭代的第一行模式 (0~31)
    
    // 轮询过程中的最优解暂存寄存器
    reg [24:0] best_solution;
    reg [4:0]  best_press_count;
    reg        best_valid;

    // 组合逻辑内部临时变量
    reg [4:0]  c0, c1, c2, c3, c4;
    reg [24:0] sol_tmp;
    reg [4:0]  cnt_tmp;
    reg        vld_tmp;
    integer    k;

    // ========================================================
    // 1. 核心单步推导：每个时钟周期只执行 32 种情况之中的 1 种
    // ========================================================
    always @(*) begin
        c0 = pat; // 当前周期的第一行点击模式

        // 推导第二行点击 (c1)
        c1[0] = light[0] ^ c0[0] ^ c0[1];
        c1[1] = light[1] ^ c0[1] ^ c0[0] ^ c0[2];
        c1[2] = light[2] ^ c0[2] ^ c0[1] ^ c0[3];
        c1[3] = light[3] ^ c0[3] ^ c0[2] ^ c0[4];
        c1[4] = light[4] ^ c0[4] ^ c0[3];

        // 推导第三行点击 (c2)
        c2[0] = light[5] ^ c1[0] ^ c0[0] ^ c1[1];
        c2[1] = light[6] ^ c1[1] ^ c0[1] ^ c1[0] ^ c1[2];
        c2[2] = light[7] ^ c1[2] ^ c0[2] ^ c1[1] ^ c1[3];
        c2[3] = light[8] ^ c1[3] ^ c0[3] ^ c1[2] ^ c1[4];
        c2[4] = light[9] ^ c1[4] ^ c0[4] ^ c1[3];

        // 推导第四行点击 (c3)
        c3[0] = light[10] ^ c2[0] ^ c1[0] ^ c2[1];
        c3[1] = light[11] ^ c2[1] ^ c1[1] ^ c2[0] ^ c2[2];
        c3[2] = light[12] ^ c2[2] ^ c1[2] ^ c2[1] ^ c2[3];
        c3[3] = light[13] ^ c2[3] ^ c1[3] ^ c2[2] ^ c2[4];
        c3[4] = light[14] ^ c2[4] ^ c1[4] ^ c2[3];

        // 推导第五行点击 (c4)
        c4[0] = light[15] ^ c3[0] ^ c2[0] ^ c3[1];
        c4[1] = light[16] ^ c3[1] ^ c2[1] ^ c3[0] ^ c3[2];
        c4[2] = light[17] ^ c3[2] ^ c2[2] ^ c3[1] ^ c3[3];
        c4[3] = light[18] ^ c3[3] ^ c2[3] ^ c3[2] ^ c3[4];
        c4[4] = light[19] ^ c3[4] ^ c2[4] ^ c3[3];

        // 检查最后一行是否全部成功熄灭
        vld_tmp = ~(light[20] ^ c4[0] ^ c3[0] ^ c4[1]) &
                  ~(light[21] ^ c4[1] ^ c3[1] ^ c4[0] ^ c4[2]) &
                  ~(light[22] ^ c4[2] ^ c3[2] ^ c4[1] ^ c4[3]) &
                  ~(light[23] ^ c4[3] ^ c3[3] ^ c4[2] ^ c4[4]) &
                  ~(light[24] ^ c4[4] ^ c3[4] ^ c4[3]);

        // 拼接成 25-bit 点击向量
        sol_tmp = { c4[4], c4[3], c4[2], c4[1], c4[0],
                    c3[4], c3[3], c3[2], c3[1], c3[0],
                    c2[4], c2[3], c2[2], c2[1], c2[0],
                    c1[4], c1[3], c1[2], c1[1], c1[0],
                    c0[4], c0[3], c0[2], c0[1], c0[0] };

        // 单周期计算当前解的点击步数 (仅展开一组 25-bit popcount，延时极低)
        cnt_tmp = 0;
        for (k = 0; k < 25; k = k + 1) begin
            if (sol_tmp[k]) cnt_tmp = cnt_tmp + 1;
        end
    end

    // ========================================================
    // 2. 状态机时序控制逻辑：分时异步轮询
    // ========================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state            <= S_IDLE;
            light_old        <= 25'b0;
            pat              <= 5'd0;
            best_valid       <= 1'b0;
            best_solution    <= 25'b0;
            best_press_count <= 5'd31;
            
            valid            <= 1'b0;
            solution         <= 25'b0;
            press_count      <= 5'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    // 当游戏盘面发生变化（如玩家按键或关卡切换）时，启动新一轮计算
                    if (light != light_old) begin
                        light_old        <= light;
                        pat              <= 5'd0;
                        best_valid       <= 1'b0;
                        best_solution    <= 25'b0;
                        best_press_count <= 5'd31;
                        state            <= S_CALC;
                    end
                end

                S_CALC: begin
                    // 评估当前周期的 pat 解是否更优
                    if (vld_tmp) begin
                        if (!best_valid || cnt_tmp < best_press_count) begin
                            best_valid       <= 1'b1;
                            best_solution    <= sol_tmp;
                            best_press_count <= cnt_tmp;
                        end
                    end

                    // 状态迭代控制
                    if (pat == 5'd31) begin
                        // 32 种情况全部遍历完毕，将最终的最优解锁存到输出引脚
                        valid       <= best_valid;
                        solution    <= best_solution;
                        press_count <= best_press_count;
                        state       <= S_IDLE; // 返回空闲状态，等待下一次盘面更新
                    end else begin
                        pat <= pat + 1'b1;     // 递增模式，进入下一个周期的计算
                    end
                end
                
                default: state <= S_IDLE;
            endcase
        end
    end

endmodule