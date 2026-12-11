% 6.9 研究下列传递函数
% H(z) = (1 - 0.4z^(-1)) / (1 - 0.19z^(-1) + 0.18z^(-2))

clear all;
close all;
clc;

% 定义传递函数的分子和分母系数
% 分子: 1 - 0.4z^(-1)
b1 = [1, -0.4];
b2 = [1, -0.375];

% 分母: 1 - 0.9z^(-1) + 0.18z^(-2)
a1 = [1, -0.9, 0.18];
a2 = [1, -0.875, 0.125];

% 计算频率响应 (0 到 2π)
w = linspace(0, 2*pi, 512);
H2 = freqz(b2, a2, w);
H1 = freqz(b1, a1, w);

% 绘制幅频特性
figure;
plot(w, abs(H1), 'b', 'LineWidth', 2);
hold on; 
plot(w, abs(H2), 'r', 'LineWidth', 2);
grid on;
xlabel('频率 \omega (rad)', 'FontSize', 12);
ylabel('|H(e^{j\omega})|', 'FontSize', 12);
title('系数量化前后对比H(z)的幅频特性', 'FontSize', 14, 'FontWeight', 'bold');
xlim([0, 2*pi]);
set(gca, 'XTick', 0:pi/4:2*pi);
set(gca, 'XTickLabel', {'0', '\pi/4', '\pi/2', '3\pi/4', '\pi', '5\pi/4', '3\pi/2', '7\pi/4', '2\pi'});

