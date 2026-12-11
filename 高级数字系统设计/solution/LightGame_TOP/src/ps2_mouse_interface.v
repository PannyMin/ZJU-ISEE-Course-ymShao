`timescale 1ns / 1ps
//======================================================================
// ps2_mouse_interface.v  —— 实验23 PS2 鼠标接口模块
//----------------------------------------------------------------------
// 与键盘最大的不同:主机要"主动发命令"给鼠标,所以 ps2_clk / ps2_data
// 是双向(inout),用三态门驱动(开漏:只拉低或释放为高阻,靠上拉变高)。
//
// 工作流程:
//   start -> hold_clk_l(拉低 ps2_clk 150us,请求发送)
//   -> transmit(发送数据报告允许命令 0xF4,共11位:起始+8数据+校验+停止)
//   -> 释放数据线,等鼠标应答位 -> wait_response(收应答字 0xFA)
//   -> receive_start -> gather(接收3字节位移数据包,33位)
//   -> verify(奇校验) -> data_output(输出按键与位移,data_ready 一个周期)
//   -> 回到 receive_start 循环接收;看门狗超时则回 receive_start
//
// 数据包:
//   Byte1 = {Yovf,Xovf,Ysign,Xsign,1,Mid,Right,Left}
//   Byte2 = X 位移(8位),  Byte3 = Y 位移(8位),  符号位在 Byte1
// 33位移位寄存器 q 中:
//   Byte1: q[0]起始 q[8:1]数据 q[9]校验 q[10]停止
//   Byte2: q[11]起始 q[19:12]数据 q[20]校验 q[21]停止
//   Byte3: q[22]起始 q[30:23]数据 q[31]校验 q[32]停止
//======================================================================
module ps2_mouse_interface (
    input              clk,           // 25MHz
    input              reset,         // 高有效
    inout              ps2_clk,       // PS2 鼠标时钟线(双向)
    inout              ps2_data,      // PS2 鼠标数据线(双向)
    output             left_button,   // 左键(高=按下)
    output             right_button,  // 右键(高=按下)
    output             middle_button, // 中键(高=按下)
    output      [8:0]  x_increment,   // X 方向位移(9位补码)
    output      [8:0]  y_increment,   // Y 方向位移(9位补码)
    output reg         data_ready,    // 一个周期高:完成一包接收
    output reg         error_no_ack,  // 应答错误
    output      [3:0]  dbg_state      // 调试:当前状态机状态编号
);

    //================= 三态双向端口 =================
    // 开漏:oe 有效且要送 0 时拉低,否则高阻(靠外部/仿真上拉变高)
    reg ps2_clk_low;    // =1 时把 ps2_clk 拉低
    reg ps2_data_oe;    // 数据线驱动使能(发送时)
    reg ps2_data_out;   // 发送的数据位
    // ps2_clk 始终开漏(只在 hold 期拉低);
    // ps2_data 发送时推挽(主机独占,0/1都主动驱动,不依赖上拉),
    //          非发送时释放为高阻(让鼠标驱动)。
    assign ps2_clk  = ps2_clk_low ? 1'b0 : 1'bz;
    assign ps2_data = ps2_data_oe ? ps2_data_out : 1'bz;

    //================= 输入同步 =================
    reg c1, c2, d1, d2;
    always @(posedge clk) begin
        c1 <= ps2_clk;  c2 <= c1;
        d1 <= ps2_data; d2 <= d1;
    end
    wire ps2_clk_s  = c2;
    wire ps2_data_s = d2;

    // ps2_clk 下沿检测(接收在下沿采样;发送在低电平期间更新数据)
    reg  clk_s_d;
    always @(posedge clk) clk_s_d <= ps2_clk_s;
    wire falling_edge = clk_s_d & ~ps2_clk_s;
    wire rising_edge  = ~clk_s_d & ps2_clk_s;

    //================= 33位移位寄存器=================
    reg  [32:0] q;
    reg         sr_load, sr_en;
    // 发送数据:{23'h7fffff, 校验0, 命令0xF4, 起始0} 低11位为要发的帧
    wire [32:0] load_val = {23'h7fffff, 1'b0, 8'hf4, 1'b0};
    always @(posedge clk) begin
        if (reset)        q <= 33'h1FFFFFFFF;
        else if (sr_load) q <= load_val;
        else if (sr_en)   q <= {ps2_data_s, q[32:1]};  // 右移:收→q[32]进;发→q[0]出
    end

    //================= 位计数器(带同步清零/使能)=================
    reg  [5:0] bit_cnt;
    reg        bit_reset;
    always @(posedge clk) begin
        if (reset || bit_reset) bit_cnt <= 6'd0;
        else if (sr_en)         bit_cnt <= bit_cnt + 1'b1;
    end

    //================= 看门狗定时器 =================
    // 发送时拉低 150us;接收时防帧不同步(看门狗超时回接收初始态)
    reg         timer_reset;
    reg  [15:0] timer;   // 加宽:真实鼠标 PS2 时钟慢(~10kHz),一位约80us
    localparam T150 = 16'd3750;    // 150us  @25MHz
    localparam T_WD = 16'd32500;   // 约1.3ms 看门狗(须大于一个位周期,防误判)
    always @(posedge clk) begin
        if (reset || timer_reset) timer <= 16'd0;
        else if (timer < T_WD)    timer <= timer + 1'b1;   // 到顶保持,不回绕
    end
    wire timer150us_done = (timer >= T150);
    wire timer400us_done = (timer >= T_WD);   // 名字沿用,实为看门狗超时

    //================= 校验=================
    // 除三字节奇校验外,再校验 Byte1 的 bit3(Always 1,位于 q[4])必须为1,
    // 用于排除插键盘时把扫描码误读成鼠标包的干扰。
    wire packet_good = (q[9]  == ~^q[8:1])   &&
                       (q[20] == ~^q[19:12]) &&
                       (q[31] == ~^q[30:23]) &&
                       (q[4]  == 1'b1);

    //================= 输出寄存(data_output 状态锁存)=================
    reg        lb, rb, mb;
    reg [8:0]  xi, yi;
    assign left_button  = lb;
    assign right_button = rb;
    assign middle_button= mb;
    assign x_increment  = xi;
    assign y_increment  = yi;

    //================= 控制器状态机=================
    localparam S_START        = 4'd0;
    localparam S_HOLD_CLK_L    = 4'd1;
    localparam S_TRANSMIT      = 4'd2;
    localparam S_WAIT_ACKBIT   = 4'd3;   // 等鼠标拉低数据线的应答位
    localparam S_WAIT_RESPONSE = 4'd4;   // 收应答字 0xFA(11位)
    localparam S_ERROR_ACK     = 4'd5;
    localparam S_RECEIVE_START = 4'd6;
    localparam S_GATHER        = 4'd7;   // 收3字节包(33位)
    localparam S_VERIFY        = 4'd8;
    localparam S_DATA_OUTPUT   = 4'd9;
    localparam S_ERROR_NO_ACK  = 4'd10;

    reg [3:0] state, next;
    assign dbg_state = state;   // 调试输出:暴露当前状态

    always @(posedge clk)
        if (reset) state <= S_START;
        else       state <= next;

    always @(*) begin
        // 默认
        next         = state;
        ps2_clk_low  = 1'b0;
        ps2_data_oe  = 1'b0;
        ps2_data_out = 1'b1;
        sr_load      = 1'b0;
        sr_en        = 1'b0;
        bit_reset    = 1'b0;
        timer_reset  = 1'b0;
        data_ready   = 1'b0;
        error_no_ack = (state == S_ERROR_NO_ACK) || (state == S_ERROR_ACK);

        case (state)
            S_START: begin
                timer_reset = 1'b1; bit_reset = 1'b1; sr_load = 1'b1;
                next = S_HOLD_CLK_L;
            end

            // 拉低时钟 150us,请求向鼠标发送
            S_HOLD_CLK_L: begin
                ps2_clk_low = 1'b1;
                if (timer150us_done) begin
                    bit_reset = 1'b1; timer_reset = 1'b1;
                    next = S_TRANSMIT;
                end
            end

            // 发送 11 位命令帧:释放时钟(鼠标产生时钟),下沿更新数据线
            S_TRANSMIT: begin
                ps2_data_oe  = 1'b1;
                ps2_data_out = q[0];          // 当前要发送的位
                if (falling_edge) begin
                    sr_en = 1'b1;             // 移出下一位,计数+1
                end
                if (bit_cnt == 6'd10) begin   // 起始位在RTS已预置,10个时钟发完余下10位
                    bit_reset = 1'b1;
                    next = S_WAIT_ACKBIT;
                end
            end

            // 等鼠标的应答位(鼠标在一个下沿把数据线拉低)
            S_WAIT_ACKBIT: begin
                if (falling_edge) begin
                    if (ps2_data_s == 1'b0) begin   // 应答位=0 正确
                        bit_reset = 1'b1; timer_reset = 1'b1;
                        next = S_WAIT_RESPONSE;
                    end else begin
                        next = S_ERROR_ACK;         // 应答位错
                    end
                end
            end

            // 接收应答字 0xFA(11位一帧)
            S_WAIT_RESPONSE: begin
                if (falling_edge) begin
                    sr_en = 1'b1; timer_reset = 1'b1;  // 每收一位喂看门狗(关键)
                end
                if (bit_cnt == 6'd11) begin
                    // 单字节移入33位寄存器,移完11位后数据落在 q[30:23]
                    if (q[30:23] == 8'hFA) begin
                        bit_reset = 1'b1; timer_reset = 1'b1;
                        next = S_RECEIVE_START;
                    end else begin
                        // 不是 0xFA(可能是上电自检 0xAA / 设备ID 0x00 等):
                        // 丢弃这一字节,清计数继续等下一个,不再报错
                        bit_reset = 1'b1; timer_reset = 1'b1;
                    end
                end
                // 只有鼠标彻底沉默超过看门狗时限,才认为握手失败
                if (timer400us_done) next = S_ERROR_NO_ACK;
            end

            S_ERROR_ACK:    next = S_START;     // 应答位错:自动回 start 重试

            S_RECEIVE_START: begin
                bit_reset = 1'b1; timer_reset = 1'b1;
                next = S_GATHER;
            end

            // 接收 3 字节数据包(33位)
            S_GATHER: begin
                if (falling_edge) begin
                    sr_en = 1'b1; timer_reset = 1'b1;  // 每收一位喂狗
                end
                if (bit_cnt == 6'd33)      next = S_VERIFY;
                else if (timer400us_done)  next = S_RECEIVE_START; // 帧不同步,重来
            end

            S_VERIFY: begin
                if (packet_good) next = S_DATA_OUTPUT;
                else             next = S_RECEIVE_START;  // 丢弃,重收
            end

            S_DATA_OUTPUT: begin
                data_ready = 1'b1;
                next = S_RECEIVE_START;
            end

            S_ERROR_NO_ACK: next = S_START;     // 应答字错/超时:自动回 start 重试

            default: next = S_START;
        endcase
    end

    // 在 verify 通过、进入 data_output 时锁存按键与位移
    always @(posedge clk) begin
        if (reset) begin
            lb <= 0; rb <= 0; mb <= 0; xi <= 9'd0; yi <= 9'd0;
        end else if (state == S_VERIFY && packet_good) begin
            lb <= q[1];                    // Left   = Byte1 bit0
            rb <= q[2];                    // Right  = Byte1 bit1
            mb <= q[3];                    // Middle = Byte1 bit2
            xi <= {q[5],  q[19:12]};       // {Xsign, X移动}
            yi <= {q[6],  q[30:23]};       // {Ysign, Y移动}
        end
    end

endmodule
