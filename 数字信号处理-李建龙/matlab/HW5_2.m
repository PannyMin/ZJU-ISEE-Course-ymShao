% FIR线性相位低通滤波器设计
% 参数设置
N = 21;                 % 滤波器阶数
wc = 0.5 * pi;         % 截止频率 (rad)
M = (N - 1) / 2;       % 对称中心

% 使用矩形窗设计FIR滤波器
n = 0:N-1;
% 计算理想低通滤波器的冲激响应
hd = zeros(1, N);
for i = 1:N
    if n(i) == M
        hd(i) = wc / pi;
    else
        hd(i) = sin(wc * (n(i) - M)) / (pi * (n(i) - M));
    end
end

% 应用矩形窗
w_rect = rectwin(N)';
h = hd .* w_rect;

% 计算频率响应
[H, w] = freqz(h, 1, 512);
H_mag = abs(H);
H_mag_dB = 20 * log10(H_mag);

% 创建图形窗口
figure('Position', [100, 100, 1200, 500]);

% 子图1: 绘制冲激响应 h(n)
subplot(1, 2, 1);
stem(n, h, 'LineWidth', 1.5, 'MarkerSize', 6);
grid on;
xlabel('n', 'FontSize', 12);
ylabel('h(n)', 'FontSize', 12);
title('5.2：FIR滤波器冲激响应 h(n)', 'FontSize', 14);
xlim([-1, N]);

% 子图2: 绘制幅度响应（dB刻度）
subplot(1, 2, 2);
plot(w/pi, H_mag_dB, 'LineWidth', 2);
grid on;
xlabel('归一化频率 (×π rad/sample)', 'FontSize', 12);
ylabel('20log_{10}|H(e^{j\omega})| (dB)', 'FontSize', 12);
title('5.2：FIR滤波器幅频响应 |H(e^{j\omega})|', 'FontSize', 14);
xlim([0, 1]);
ylim([-80, 5]);


% 显示滤波器参数
fprintf('滤波器参数:\n');
fprintf('阶数 N = %d\n', N);
fprintf('截止频率 ωc = %.2fπ rad/sample\n', wc/pi);
fprintf('窗函数: 矩形窗\n');
fprintf('\n冲激响应 h(n):\n');
disp(h);