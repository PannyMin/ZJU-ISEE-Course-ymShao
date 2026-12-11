% 基2-FFT DIT(时域抽取)算法实现
% 输入: x - 输入序列(长度必须是2的幂)
% 输出: X - FFT结果

function X = radix2_dit_fft(x)

N = length(x);
% 检查N是否为2的幂
if mod(log2(N), 1) ~= 0
    error('序列长度必须是2的幂');
end

% 位反序排列
x = bitrevorder(x);

% FFT计算
X = x;
for stage = 1:log2(N)
    M = 2^stage;  % 当前DFT长度
    Wm = exp(-1j*2*pi/M);  % 旋转因子
    
    for k = 0:M:N-1
        W = 1;
        for j = 0:M/2-1
            t = W * X(k+j+M/2+1);
            u = X(k+j+1);
            X(k+j+1) = u + t;
            X(k+j+M/2+1) = u - t;
            W = W * Wm;
        end
    end
end

end

function y = bitrevorder(x)
% 位反序排列
N = length(x);
nbits = log2(N);
y = x;
for i = 0:N-1
    rev = bin2dec(fliplr(dec2bin(i, nbits)));
    if rev > i
        temp = y(i+1);
        y(i+1) = y(rev+1);
        y(rev+1) = temp;
    end
end
end