%% FFT算法编程实验
% 学号: 3230103893
clear; clc; close all;

%% 1. 构造输入序列
% 用学号3230103893作为前10点，后面补6个零
student_id = [3, 2, 3, 0, 1, 0, 3, 8, 9, 3];
x = [student_id, zeros(1, 6)];

fprintf('输入序列 x:\n');
disp(x);

%% 2. 显示输入序列图形
figure('Position', [100, 100, 1200, 800]);

subplot(3, 2, 1);
stem(0:15, x, 'LineWidth', 1.5, 'MarkerSize', 8);
grid on;
title('输入序列 x[n] (学号: 3230103893)');
xlabel('n');
ylabel('x[n]');
xlim([-0.5, 15.5]);

%% 3. 基4-FFT计算
X_radix4 = radix4_fft(x);

fprintf('\n基4-FFT输出频谱序列 X (实部):\n');
disp(real(X_radix4));
fprintf('\n基4-FFT输出频谱序列 X (虚部):\n');
disp(imag(X_radix4));
fprintf('\n基4-FFT输出频谱序列 X (幅度):\n');
disp(abs (X_radix4));

%% 4. 显示基4-FFT频谱图形
subplot(3, 2, 2);
stem(0:15, abs(X_radix4), 'LineWidth', 1.5, 'MarkerSize', 8);
grid on;
title('基4-FFT频谱幅度 |X[k]|');
xlabel('k');
ylabel('|X[k]|');
xlim([-0.5, 15.5]);

% subplot(3, 2, 3);
% stem(0:15, real(X_radix4), 'LineWidth', 1.5, 'MarkerSize', 8);
% grid on;
% title('基4-FFT频谱实部 Re\{X[k]\}');
% xlabel('k');
% ylabel('Re\{X[k]\}');
% xlim([-0.5, 15.5]);
% 
% subplot(3, 2, 4);
% stem(0:15, imag(X_radix4), 'LineWidth', 1.5, 'MarkerSize', 8);
% grid on;
% title('基4-FFT频谱虚部 Im\{X[k]\}');
% xlabel('k');
% ylabel('Im\{X[k]\}');
% xlim([-0.5, 15.5]);

%% 5. 基2-FFT计算
X_radix2 = radix2_dit_fft(x);

fprintf('\n基2-FFT输出频谱序列 X (实部):\n');
disp(real(X_radix2));
fprintf('\n基2-FFT输出频谱序列 X (虚部):\n');
disp(imag(X_radix2));
fprintf('\n基2-FFT输出频谱序列 X (幅度):\n');
disp(abs(X_radix2));

%% 6. 显示基2-FFT频谱图形
subplot(3, 2, 5);
stem(0:15, abs(X_radix2), 'LineWidth', 1.5, 'MarkerSize', 8);
grid on;
title('基2-FFT频谱幅度 |X[k]|');
xlabel('k');
ylabel('|X[k]|');
xlim([-0.5, 15.5]);

subplot(3, 2, 3);
stem(0:15, real(X_radix2), 'LineWidth', 1.5, 'MarkerSize', 8);
grid on;
title('基2-FFT频谱实部 Re\{X[k]\}');
xlabel('k');
ylabel('Re\{X[k]\}');
xlim([-0.5, 15.5]);

subplot(3, 2, 4);
stem(0:15, imag(X_radix2), 'LineWidth', 1.5, 'MarkerSize', 8);
grid on;
title('基2-FFT频谱虚部 Im\{X[k]\}');
xlabel('k');
ylabel('Im\{X[k]\}');
xlim([-0.5, 15.5]);

%% 验证两种算法的一致性
error = max(abs(X_radix4 - X_radix2));
fprintf('\n基4-FFT与基2-FFT的最大误差: %.10e\n', error);

subplot(3, 2, 6);
stem(0:15, abs(X_radix4 - X_radix2), 'LineWidth', 1.5, 'MarkerSize', 8);
grid on;
title('基4-FFT与基2-FFT的误差');
xlabel('k');
ylabel('|误差|');
xlim([-0.5, 15.5]);




function X = radix4_fft(x)
% 基4-FFT算法实现（包含显式位序重排）
% 输入: x - 输入序列(长度必须是4的幂)
% 输出: X - FFT结果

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