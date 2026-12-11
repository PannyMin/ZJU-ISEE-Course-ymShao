module dog_control(
    input clk,              
    input reset,            
    input run,              
    output reg [2:0] ActionSel,   
    output reg [9:0] DogPos_x,    
    output wire [8:0] DogPos_y    
);

    assign DogPos_y = 9'd300;

    // 0.2秒定时器计数
    // 25MHz 时钟下，0.2秒需要计数：25,000,000 * 0.2 = 5,000,000 次
    // 2^23 = 8,388,608，因此需要23位宽的计数器
    reg [22:0] timer_cnt;
    wire timer_en = (timer_cnt == 23'd4_999_999);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            timer_cnt <= 23'd0;
        end else if (run) begin
            if (timer_en)
                timer_cnt <= 23'd0;
            else
                timer_cnt <= timer_cnt + 1'b1;
        end else begin
            timer_cnt <= 23'd0; 
        end
    end
	
   // 动画切换与坐标位移逻辑
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            //小狗处于复位状态，位置在最左边
            ActionSel <= 3'd0;
            DogPos_x  <= 10'd0;
        end else if (run) begin
            if (timer_en) begin
                // 动作画面切换：在0~4之间循环
                if (ActionSel >= 3'd4)
                    ActionSel <= 3'd0;
                else
                    ActionSel <= ActionSel + 1'b1;

                // 每0.2秒前进 10 个像素,若跑出显示屏右边界,则从左边重新出来
                if (DogPos_x >= 10'd640)
                    DogPos_x <= 10'd0;
                else
                    DogPos_x <= DogPos_x + 10'd10;
            end
        end else begin
            // run 为低电平时，处于暂停状态：ActionSel固定为3'd0，DogPos_x保持不变
            ActionSel <= 3'd0;
            DogPos_x  <= DogPos_x; 
        end
    end

endmodule