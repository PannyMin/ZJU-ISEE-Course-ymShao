`timescale 1ns/1ps

module DynamicDisplay_tb;

    reg        clk;
    reg        reset;
    reg        run;       // 新增：动画控制信号
    
    wire[2:0]  TMDSp, TMDSn;
    wire       TMDSp_clk, TMDSn_clk;     

    // 100MHz 始终生成
    glbl glbl();
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // 提取内部的像素时钟用于同步采样
    wire pixel_clk;
    assign pixel_clk = DynamicDisplay_tb.uut.pixel_clk;
    
    // 例化动态显示顶层模块 (名称更新为 DynamicDisplay)
    DynamicDisplay uut (  
        .clk(clk),  
        .reset(reset), 
        .run(run),
        .TMDSp(TMDSp), 
        .TMDSn(TMDSn),  
        .TMDSp_clk(TMDSp_clk), 
        .TMDSn_clk(TMDSn_clk)  
    );

    // 复位与运行激励
    initial begin
        reset = 1;
        run = 0;
        repeat (5) @(posedge pixel_clk);
        reset = 0;         // 撤销复位
        
        repeat (2) @(posedge pixel_clk);
        run = 1;           // 开启小狗动画
    end

    // 保存 RGB 文件逻辑
    integer file_rgb;
    reg     vsync_dly;     // 用于检测场同步的变化
    reg     record_start;  // 录制使能标志
    
    initial begin
        file_rgb = $fopen("dog_display.rgb24", "wb");
        record_start = 0;
        vsync_dly = 0;
        
        if (file_rgb == 0) begin
            $display("Error: 无法创建 RGB 文件！");
            $stop;
        end
        
        while (1) begin
            @(posedge pixel_clk);
            
            // 缓存一拍场同步信号（假设 vSync 高电平有效，如果是低有效则取反）
            // 注：这里直接用顶层的 vSync 信号进行帧边界判定
            vsync_dly <= DynamicDisplay_tb.uut.vSync;
            
            // 1. 检测到场同步信号的上升沿（新一帧的开始），启动录制
            if ((DynamicDisplay_tb.uut.vSync == 1) && (vsync_dly == 0)) begin
                if (record_start == 0) begin
                    record_start = 1;
                    $display("---start---");
                end else begin
                    // 2. 第二次检测到场同步上升沿，说明这完整的一帧已经结束了
                    $display("---end---");
                    $fclose(file_rgb);
                    $stop;
                end
            end
            
            // 3. 在录制期间，若 DE（数据有效）为高，则写入像素数据
            if (record_start && (DynamicDisplay_tb.uut.DE == 1)) begin
                // 调整为标准的 R -> G -> B 顺序写入文件
                WRITE_BYTE(DynamicDisplay_tb.uut.red,   file_rgb);
                WRITE_BYTE(DynamicDisplay_tb.uut.green, file_rgb);
                WRITE_BYTE(DynamicDisplay_tb.uut.blue,  file_rgb);
            end
            
            // 打印行同步提示（可选，方便观察进度）
            if (DynamicDisplay_tb.uut.DE == 0 && record_start) begin
                // 可以根据需要通过 PosY 打印当前行数
                $display("Line: %d", DynamicDisplay_tb.uut.PosY);
            end
        end
    end
    
    // 写单字节任务
    task WRITE_BYTE;
        input [7:0] data;
        input integer file_ptr;
        begin
            $fwriteb(file_ptr, "%c", data); // 用 %c 直接写入二进制字节
        end
    endtask

endmodule