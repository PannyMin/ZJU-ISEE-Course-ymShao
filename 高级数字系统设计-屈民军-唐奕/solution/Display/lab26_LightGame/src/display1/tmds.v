module tmds(
    input [7:0] d,
    input       c0,
    input       c1,
    input       DE,
    input       reset,
    input       pixel_clk,
    input       tmds_clk,
    input       EndData,    // 从顶层输入的公用计数器进位信号
    output reg  TMDS_chx    // 串行输出
);
    // TMDS 编码实例
    wire [9:0] q;
    TMDSEncode TMDSEncode_inst(
        .reset(reset),
        .clk(pixel_clk),
        .DataEn(DE),
        .d(d),
        .c0(c0),
        .c1(c1),
        .q(q)
    );

    // 并入串出移位寄存器
    reg [9:0] qx;
	always @(posedge tmds_clk or posedge reset) begin
        if (reset) begin
            qx <= 10'd0;
        end else if (EndData) begin
            qx <= q;             // 此时加载完整 10 位
        end else begin
            qx <= {1'b0, qx[9:1]}; // 否则每时钟右移 1 位
        end
    end

    // 始终把 qx 的最低位通过差分打出去
    always @(posedge tmds_clk or posedge reset) begin
        if (reset)
            TMDS_chx <= 1'b0;
        else if (EndData)
            TMDS_chx <= q[0];    // 提前抓取并行的第 0 位
        else
            TMDS_chx <= qx[1];   // 串行抓取下一位
    end
    
endmodule