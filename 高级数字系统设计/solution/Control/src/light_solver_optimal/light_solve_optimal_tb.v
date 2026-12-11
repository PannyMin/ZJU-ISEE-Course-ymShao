`timescale 1ns / 1ps

module tb_lights_solver_optimal;

    // 声明新增的时钟与复位信号
    reg         clk;
    reg         reset;
    
    reg  [24:0] light;
    wire [24:0] solution;
    wire [4:0]  press_count;
    wire        valid;

    // 例化接口UUT 模块
    lights_solver_optimal uut (
        .clk(clk),
        .reset(reset),
        .light(light),
        .solution(solution),
        .press_count(press_count),
        .valid(valid)
    );

    // 生成系统时钟
    always #5 clk = ~clk;

    // 模拟点击：返回新灯状态
    function [24:0] apply_click;
        input [24:0] l_in;
        input [24:0] click;
        integer i, j, idx;
        reg [24:0] new;
        begin
            new = l_in;
            for (i = 0; i < 5; i = i + 1) begin
                for (j = 0; j < 5; j = j + 1) begin
                    idx = i*5 + j;
                    if (click[idx]) begin
                        new[idx] = ~new[idx];
                        if (i > 0) new[(i-1)*5 + j] = ~new[(i-1)*5 + j];
                        if (i < 4) new[(i+1)*5 + j] = ~new[(i+1)*5 + j];
                        if (j > 0) new[i*5 + (j-1)] = ~new[i*5 + (j-1)];
                        if (j < 4) new[i*5 + (j+1)] = ~new[i*5 + (j+1)];
                    end
                end
            end
            apply_click = new;
        end
    endfunction

    // 4. 测试激励主体
    initial begin
        // 初始化时钟和复位
        clk = 0;
        reset = 1;
        light = 25'b0;
        #20;
        
        // 释放复位信号
        reset = 0;
        #10;

        // 全亮状态
        // 改变 light 的值会触发状态机启动计算
        light = 25'b00000_00000_00000_00000_00000;
        
        // 状态机内部需要迭代 32 次
        repeat(45) @(posedge clk);

        // 打印计算结果
        $display("======= Test Case 1 =======");
        $display("light    = %025b", light);
        $display("solution = %025b", solution);
        $display("presses  = %0d", press_count);
        $display("valid    = %b", valid);

        // 验证解的正确性
        if (valid) begin
            if (apply_click(light, solution) == 25'b0)
                $display("PASS: Solution is valid. (All lights off)");
            else
                $display("FAIL: Solution is invalid.");
        end else begin
            $display("FAIL: Solver reported NO VALID solution for this map.");
        end

        #50;
        
        // 测试另一个随机盘面
        $display("\n======= Test Case 2 =======");
        light = 25'b00011_00011_00000_11000_11000; // 第四关
        
        // 再次等待 45 个周期让状态机重新解算
        repeat(45) @(posedge clk);
        
        $display("light    = %025b", light);
        $display("solution = %025b", solution);
        $display("presses  = %0d", press_count);
        $display("valid    = %b", valid);

        if (valid) begin
            if (apply_click(light, solution) == 25'b0)
                $display("PASS: Solution is valid. (All lights off)");
            else
                $display("FAIL: Solution is invalid.");
        end else begin
            $display("NOTICE: This random map has no solution.");
        end

        #20;
        $finish;
    end
endmodule