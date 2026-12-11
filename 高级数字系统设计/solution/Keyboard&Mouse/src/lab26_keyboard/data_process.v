//======================================================================
// data_process.v
// 实验22 —— 数据处理模块:把并行扫描码翻译成按键信息
// 输出:ASCII 码、扩展码标志、断码标志、Shift 按下标志
// 状态机见图6.81
//======================================================================
module data_process (
    input            clk,
    input            reset,
    input      [7:0] scan_code,        // 来自 ps2_interface 的扫描码
    input            scan_code_ready,  // 扫描码有效标志
    input            read,             // 应用模块已取走按键信息(高有效)
    output reg       extended,         // 扩展码标志
    output reg       released,         // 断码标志(该键为"释放")
    output reg       shift_key_on,     // 上档键(Shift)按下标志
    output     [7:0] ascii,            // ASCII 码(非ASCII键为 8'hFF)
    output           data_ready        // 按键信息有效标志
);

    //------------------------------------------------------------------
    // ASCII 查找表(组合 ROM):扫描码 -> ASCII;非ASCII键输出 8'hFF
    //------------------------------------------------------------------
    ascii_rom u_rom (.shift_key_on(shift_key_on), .scan_code(scan_code), .ascii(ascii));

    // Shift 键:左 Shift=12h,右 Shift=59h
    wire is_shift = (scan_code == 8'h12) || (scan_code == 8'h59);

    //------------------------------------------------------------------
    // 状态定义(图6.81)
    //------------------------------------------------------------------
    localparam S_RESET    = 3'd0,  // 上电/Shift断码:清所有标志
               S_WAIT     = 3'd1,  // 等待扫描码输入并判断类型
               S_EXTENDED = 3'd2,  // 收到 E0:置扩展码标志
               S_RELEASED = 3'd3,  // 收到 F0:置断码标志
               S_SHIFTON  = 3'd4,  // Shift 通码:置上档键标志
               S_DATAOUT  = 3'd5,  // 普通通码:输出按键信息,等应用读取
               S_SIGNCLR  = 3'd6;  // 应用读取后清扩展/断码标志
    reg [2:0] state, next_state;

    // 组合控制信号
    reg clr;          // 清 extended / released
    reg shift_key_r;  // 清 shift_key_on
    reg extended_s;   // 置 extended
    reg released_s;   // 置 released
    reg shift_key_s;  // 置 shift_key_on

    assign data_ready = (state == S_DATAOUT);

    //---------------- 状态寄存器 ----------------
    always @(posedge clk)
        if (reset) state <= S_RESET;
        else       state <= next_state;

    //---------------- 次态与控制信号(组合) ----------------
    always @(*) begin
        next_state  = state;
        clr         = 1'b0;
        shift_key_r = 1'b0;
        extended_s  = 1'b0;
        released_s  = 1'b0;
        shift_key_s = 1'b0;
        case (state)
            S_RESET: begin
                clr = 1'b1; shift_key_r = 1'b1;   // 清全部标志
                next_state = S_WAIT;
            end
            S_WAIT: begin
                if (scan_code_ready) begin
                    if (scan_code == 8'hE0)         // 扩展码
                        next_state = S_EXTENDED;
                    else if (scan_code == 8'hF0)    // 断码前缀
                        next_state = S_RELEASED;
                    else if (is_shift) begin        // Shift 键
                        if (released) next_state = S_RESET;   // Shift 断码:清标志
                        else          next_state = S_SHIFTON; // Shift 通码
                    end
                    else                            // 普通通码
                        next_state = S_DATAOUT;
                end
            end
            S_EXTENDED: begin extended_s  = 1'b1; next_state = S_WAIT; end
            S_RELEASED: begin released_s  = 1'b1; next_state = S_WAIT; end
            S_SHIFTON : begin shift_key_s = 1'b1; next_state = S_WAIT; end
            S_DATAOUT : begin
                if (read) next_state = S_SIGNCLR;   // 应用读取后再清标志
            end
            S_SIGNCLR : begin clr = 1'b1; next_state = S_WAIT; end
            default: next_state = S_RESET;
        endcase
    end

    //---------------- 标志寄存器(带置位/清除) ----------------
    always @(posedge clk) begin
        if (reset) begin
            extended     <= 1'b0;
            released     <= 1'b0;
            shift_key_on <= 1'b0;
        end else begin
            if (extended_s)  extended     <= 1'b1; else if (clr)         extended     <= 1'b0;
            if (released_s)  released     <= 1'b1; else if (clr)         released     <= 1'b0;
            if (shift_key_s) shift_key_on <= 1'b1; else if (shift_key_r) shift_key_on <= 1'b0;
        end
    end

endmodule
