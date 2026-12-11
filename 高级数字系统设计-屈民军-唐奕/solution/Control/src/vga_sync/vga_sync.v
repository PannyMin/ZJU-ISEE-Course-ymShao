module vga_sync (
    input wire pixel_clk,   // 25MHz 像素时钟 
    input wire reset,       // 异步复位信号
    output wire hSync,      // 行同步信号
    output wire vSync,      // 场同步信号
    output wire DE,         // 数据有效使能信号 (Display Enable)
    output wire [9:0] x_pos,// 当前扫描的 X 坐标 (0~639)
    output wire [9:0] y_pos // 当前扫描的 Y 坐标 (0~479)
);

    // 640x480@60Hz
    // 行扫描参数 (以像素时钟周期为单位)
    localparam H_DISPLAY = 10'd640; // 有效显示区域
    localparam H_FRONT   = 10'd16;  // 前肩
    localparam H_SYNC    = 10'd96;  // 同步脉冲
    localparam H_BACK    = 10'd48;  // 后肩
    localparam H_TOTAL   = 10'd800; // 行扫描总周期

    // 场扫描参数 (以行为单位)
    localparam V_DISPLAY = 10'd480; // 有效显示区域
    localparam V_FRONT   = 10'd10;  // 前肩
    localparam V_SYNC    = 10'd2;   // 同步脉冲
    localparam V_BACK    = 10'd33;  // 后肩
    localparam V_TOTAL   = 10'd525; // 场扫描总周期

    reg [9:0] h_cnt; // 行计数器
    reg [9:0] v_cnt; // 场计数器

    // 行计数器逻辑
    always @(posedge pixel_clk or posedge reset) begin
        if (reset)
            h_cnt <= 10'd0;
        else if (h_cnt == H_TOTAL - 1'b1)
            h_cnt <= 10'd0;
        else
            h_cnt <= h_cnt + 1'b1;
    end

    // 场计数器逻辑
    always @(posedge pixel_clk or posedge reset) begin
        if (reset)
            v_cnt <= 10'd0;
        else if (h_cnt == H_TOTAL - 1'b1) begin // 每一行结束时，场计数器加 1
            if (v_cnt == V_TOTAL - 1'b1)
                v_cnt <= 10'd0;
            else
                v_cnt <= v_cnt + 1'b1;
        end
    end

    // 生成同步信号 (此处采用标准 VGA 的低电平有效同步脉冲)
    assign hSync = (h_cnt >= (H_DISPLAY + H_FRONT) && h_cnt < (H_DISPLAY + H_FRONT + H_SYNC)) ? 1'b0 : 1'b1;
    assign vSync = (v_cnt >= (V_DISPLAY + V_FRONT) && v_cnt < (V_DISPLAY + V_FRONT + V_SYNC)) ? 1'b0 : 1'b1;

    // 生成数据有效使能信号 DE (只有在显示区域内才为 1)
    assign DE = (h_cnt < H_DISPLAY) && (v_cnt < V_DISPLAY);

    // 输出当前有效坐标 (非显示区域坐标锁定为 0)
    assign x_pos = DE ? h_cnt : 10'd0;
    assign y_pos = DE ? v_cnt : 10'd0;

endmodule