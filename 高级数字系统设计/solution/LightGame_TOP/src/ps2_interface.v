//======================================================================
// ps2_interface.v
// 实验22 —— PS2 键盘通信接口模块(串行扫描码 -> 并行扫描码)
// 内含 5 个部分:同步器 / 看门狗定时器 / 位计数器 / 移位寄存器 / 控制器FSM
// 时钟 clk = 25MHz
//======================================================================
module ps2_interface (
    input        clk,             // 25MHz 系统时钟
    input        reset,           // 高电平有效复位
    input        ps2_clk,         // 来自键盘的 PS2 时钟
    input        ps2_data,        // 来自键盘的 PS2 数据
    output [7:0] scan_code,       // 并行扫描码(式6.34)
    output       scan_code_ready, // 一帧接收完成标志(1个时钟周期的脉冲)
    output       parity_error     // 奇校验结果
);

    //------------------------------------------------------------------
    // 1. 同步器:两级 D 触发器,把异步的 ps2_clk / ps2_data 同步到系统时钟,防亚稳态
    //------------------------------------------------------------------
    reg ps2_clk_s1,  ps2_clk_s;
    reg ps2_data_s1, ps2_data_s;
    always @(posedge clk) begin
        ps2_clk_s1  <= ps2_clk;   ps2_clk_s  <= ps2_clk_s1;
        ps2_data_s1 <= ps2_data;  ps2_data_s <= ps2_data_s1;
    end

    // 控制器输出的控制信号(在下面的 FSM 里赋值)
    reg timer_reset;    // 复位看门狗(喂狗)
    reg counter_reset;  // 复位位计数器
    reg counter_en;     // 位计数器加1使能
    reg shift_en;       // 移位寄存器使能

    //------------------------------------------------------------------
    // 2. 看门狗定时器:保证帧同步。60us 超时;25MHz 下 60us = 1500 个时钟
    //    正常接收时每收 1 位就被 timer_reset 重置,永远倒不到超时;
    //    一旦 ps2_clk 卡住超过 60us,timer_done 置位 -> 控制器回初始态。
    //------------------------------------------------------------------
    localparam WD_TIMEOUT = 11'd1500;
    reg  [10:0] timer_cnt;
    wire        timer_done = (timer_cnt == WD_TIMEOUT);
    always @(posedge clk) begin
        if (reset || timer_reset)
            timer_cnt <= 11'd0;
        else if (!timer_done)
            timer_cnt <= timer_cnt + 1'b1;
    end

    //------------------------------------------------------------------
    // 3. 位计数器:统计已接收的位数。收满 11 位(bit_cnt==11)产生 co,
    //    co 在下一拍把自己清零,从而保证 co 脉宽恰为 1 个时钟周期。
    //    co 即一帧结束标志 scan_code_ready。
    //------------------------------------------------------------------
    reg  [3:0] bit_cnt;
    wire       co = (bit_cnt == 4'd11);
    always @(posedge clk) begin
        if (reset || counter_reset || co)  // co 自清零
            bit_cnt <= 4'd0;
        else if (counter_en)
            bit_cnt <= bit_cnt + 1'b1;
    end

    //------------------------------------------------------------------
    // 4. 移位寄存器:接收串行数据转并行。右移,新位进入最高位 q[10]。
    //    帧为 11 位:起始(先到) -> ... -> 停止(后到)。
    //    收完后:q[0]=起始位, q[8:1]=8位数据, q[9]=奇校验, q[10]=停止位。
    //------------------------------------------------------------------
    reg [10:0] q;
    always @(posedge clk) begin
        if (reset)
            q <= 11'd0;
        else if (shift_en)
            q <= {ps2_data_s, q[10:1]};
    end

    assign scan_code       = q[8:1];        // 式(6.34)
    // 教材写作 parity_error = ^q[9:1];奇校验下"正确"时该异或值为1。
    // 为使信号名与含义一致(高=校验错误),此处取反。若要严格对照教材可去掉 ~。
    assign parity_error    = ~(^q[9:1]);
    assign scan_code_ready = co;

    //------------------------------------------------------------------
    // 5. 控制器 FSM:采用键盘复位工作模式,只做"设备->主机"接收
    //------------------------------------------------------------------
    localparam START            = 3'd0,  // 初始化:清位计数器、喂狗
               PS2_CLK_H         = 3'd1,  // ps2_clk 高电平,等待下降沿
               FALL_EDGE_MARKER  = 3'd2,  // 下降沿:采样并移入 1 位
               PS2_CLK_L         = 3'd3,  // ps2_clk 低电平,等待上升沿
               RISE_EDGE_MARKER  = 3'd4;  // 上升沿:回到等待下一位
    reg [2:0] state, next_state;

    always @(posedge clk)
        if (reset) state <= START;
        else       state <= next_state;

    always @(*) begin
        // 默认值(避免锁存器)
        next_state    = state;
        timer_reset   = 1'b0;
        counter_reset = 1'b0;
        counter_en    = 1'b0;
        shift_en      = 1'b0;
        case (state)
            START: begin
                counter_reset = 1'b1;
                timer_reset   = 1'b1;
                next_state    = PS2_CLK_H;
            end
            PS2_CLK_H: begin
                if (timer_done)            next_state = START;            // 卡住->重来
                else if (ps2_clk_s == 1'b0) next_state = FALL_EDGE_MARKER; // 检测到下降沿
            end
            FALL_EDGE_MARKER: begin
                shift_en    = 1'b1;   // 在下降沿采样 ps2_data 并移入
                counter_en  = 1'b1;   // 位计数 +1
                timer_reset = 1'b1;   // 喂狗
                next_state  = PS2_CLK_L;
            end
            PS2_CLK_L: begin
                // 下面这句 timer_done 出口是相对教材图6.79的增强:防止时钟低电平
                // 期间设备卡死而永远等不到上升沿。若要严格对照教材,可删除此行。
                if (timer_done)            next_state = START;
                else if (ps2_clk_s == 1'b1) next_state = RISE_EDGE_MARKER; // 检测到上升沿
            end
            RISE_EDGE_MARKER: begin
                timer_reset = 1'b1;   // 喂狗(与图6.79一致,两个边沿标记态都喂狗)
                next_state  = PS2_CLK_H;
            end
            default: next_state = START;
        endcase
    end

endmodule
