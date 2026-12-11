module TMDSEncode(reset,clk,DataEn,d,c0,c1,q);
    
    input reset;
    input clk;
    input DataEn, c0, c1;
    input[7:0] d;
    output reg[9:0] q;
    reg[8:0] q_m;
    reg signed [7:0] cnt;//符号数
    wire[3:0] num0d, num1d, num0q_m, num1q_m;

    //统计输入数据中0和1的个数
	assign num0d = {3'd0,1'b0 ~^ d[0]} + {3'd0,1'b0 ~^ d[1]} + {3'd0,1'b0 ~^ d[2]} + {3'd0,1'b0 ~^ d[3]} + {3'd0,1'b0 ~^ d[4]} + {3'd0,1'b0 ~^ d[5]} + {3'd0,1'b0 ~^ d[6]} + {3'd0,1'b0 ~^ d[7]};
	assign num1d = {3'd0,1'b1 ~^ d[0]} + {3'd0,1'b1 ~^ d[1]} + {3'd0,1'b1 ~^ d[2]} + {3'd0,1'b1 ~^ d[3]} + {3'd0,1'b1 ~^ d[4]} + {3'd0,1'b1 ~^ d[5]} + {3'd0,1'b1 ~^ d[6]} + {3'd0,1'b1 ~^ d[7]};
	assign num0q_m = {3'd0,1'b0 ~^ q_m[0]} + {3'd0,1'b0 ~^ q_m[1]} + {3'd0,1'b0 ~^ q_m[2]} + {3'd0,1'b0 ~^ q_m[3]} + {3'd0,1'b0 ~^ q_m[4]} + {3'd0,1'b0 ~^ q_m[5]} + {3'd0,1'b0 ~^ q_m[6]} + {3'd0,1'b0 ~^ q_m[7]};
	assign num1q_m = {3'd0,1'b1 ~^ q_m[0]} + {3'd0,1'b1 ~^ q_m[1]} + {3'd0,1'b1 ~^ q_m[2]} + {3'd0,1'b1 ~^ q_m[3]} + {3'd0,1'b1 ~^ q_m[4]} + {3'd0,1'b1 ~^ q_m[5]} + {3'd0,1'b1 ~^ q_m[6]} + {3'd0,1'b1 ~^ q_m[7]};
    
	//TMDS编码算法
    //第一阶段
    always @(*)
    begin
        //判断
        if((num1d > 8'h4) || ((num1d == 8'h4) && (d[0] == 1'b0)))
        begin
            //差分编码
            q_m[0] = d[0];
            q_m[1] = q_m[0] ~^ d[1];
            q_m[2] = q_m[1] ~^ d[2];
            q_m[3] = q_m[2] ~^ d[3];
            q_m[4] = q_m[3] ~^ d[4];
            q_m[5] = q_m[4] ~^ d[5];
            q_m[6] = q_m[5] ~^ d[6];
            q_m[7] = q_m[6] ~^ d[7];
            q_m[8] = 1'b0;
        end
        else
        begin
            //异或编码
            q_m[0] = d[0];
            q_m[1] = q_m[0] ^ d[1];
            q_m[2] = q_m[1] ^ d[2];
            q_m[3] = q_m[2] ^ d[3];
            q_m[4] = q_m[3] ^ d[4];
            q_m[5] = q_m[4] ^ d[5];
            q_m[6] = q_m[5] ^ d[6];
            q_m[7] = q_m[6] ^ d[7];
            q_m[8] = 1'b1;
        end
    end
    
    //第二阶段
	always @(posedge clk)
    begin
        if(reset)
        begin
            q <= 10'b1111111111;
            cnt <= 8'h00;
        end
        else 
            if(DataEn)
            begin
                if((cnt == 8'h00) || (num1q_m == num0q_m))
                begin
                    q[9] <= ~q_m[8];
                    q[8] <= q_m[8];
                    q[7:0] <= q_m[8] ? q_m[7:0] : ~q_m[7:0];
                    if(q_m[8] == 1'b0)
                        cnt <= cnt + (num0q_m - num1q_m);
                    else
                        cnt <= cnt + (num1q_m - num0q_m);
                end
                else 
                    if(((cnt[7] == 1'b0) && (num1q_m > num0q_m)) || ((cnt[7] == 1'b1) && (num0q_m > num1q_m)))//
                    begin
                        q[9] <= 1'b1;
                        q[8] <= q_m[8];
                        q[7:0] <= ~q_m[7:0];
                        cnt <= cnt + (q_m[8] << 1) + (num0q_m - num1q_m);
                    end
                    else
                    begin
                        q[9] <= 1'b0;
                        q[8] <= q_m[8];
                        q[7:0] <= q_m[7:0];
                        cnt <= cnt - (~q_m[8] << 1) + (num1q_m - num0q_m);
                    end
            end
            else
            begin
                if((c1 == 1'b0) && (c0 == 1'b0))
                    q <= 10'b1101010100;
                else if((c1 == 1'b0) && (c0 == 1'b1))
                    q <= 10'b0010101011;
                else if((c1 == 1'b1) && (c0 == 1'b0))
                    q <= 10'b0101010100;
                else
                    q <= 10'b1010101011;
            end
    end

endmodule