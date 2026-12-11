% 基4-FFT算法实现
% 输入: x - 输入序列(长度必须是4的幂)
% 输出: X - FFT结果

function X = radix4_fft(x)

N = length(x);

% 检查N是否为4的幂
if mod(log(N)/log(4), 1) ~= 0
    error('序列长度必须是4的幂');
end

% 步骤1: 基4位序重排
x = bitrev_radix4(x);

% 步骤2: 迭代FFT计算
X = x;
num_stages = log(N)/log(4);  % 计算级数

for stage = 1:num_stages
    % 当前级的蝶形间距
    block_size = 4^stage;
    num_blocks = N / block_size;
    butterfly_size = block_size / 4;
    
    % 旋转因子
    WN = exp(-1j*2*pi/block_size);
    
    for block = 0:num_blocks-1
        for k = 0:butterfly_size-1
            % 计算4个输入的索引
            idx0 = block*block_size + k + 1;
            idx1 = idx0 + butterfly_size;
            idx2 = idx1 + butterfly_size;
            idx3 = idx2 + butterfly_size;
            
            % 读取输入
            t0 = X(idx0);
            t1 = X(idx1) * WN^k;
            t2 = X(idx2) * WN^(2*k);
            t3 = X(idx3) * WN^(3*k);
            
            % 基4蝶形运算
            X(idx0) = t0 + t1 + t2 + t3;
            X(idx1) = t0 - 1j*t1 - t2 + 1j*t3;
            X(idx2) = t0 - t1 + t2 - t3;
            X(idx3) = t0 + 1j*t1 - t2 - 1j*t3;
        end
    end
end

end

function y = bitrev_radix4(x)
% 基4位序重排函数
% 将自然顺序转换为基4倒位序
N = length(x);
y = zeros(1, N);

% 计算需要的基4位数
num_digits = log(N) / log(4);

for i = 0:N-1
    % 将索引转换为基4表示，然后反转
    rev_idx = 0;
    temp = i;
    
    for d = 0:num_digits-1
        digit = mod(temp, 4);  % 取最低位（基4）
        rev_idx = rev_idx * 4 + digit;  % 反转后的索引
        temp = floor(temp / 4);  % 移除最低位
    end
    
    y(rev_idx+1) = x(i+1);  % MATLAB索引从1开始
end

end