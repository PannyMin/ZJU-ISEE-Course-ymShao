% 绘制两个滤波器的幅频特性
clear; clc; close all;

% 定义频率范围 (0 到 2π)
w = linspace(0, 2*pi, 1000);

% 计算 H1(w)
H1 = 2 * (4*cos(w/2) + 3*cos(3*w/2) + 2*cos(5*w/2) + cos(7*w/2));

% 计算 H2(w)
H2 = 2 * (cos(w/2) + 2*cos(3*w/2) + 3*cos(5*w/2) + 4*cos(7*w/2));

% 计算幅度(dB)
H1_dB = 20*log10(abs(H1));
H2_dB = 20*log10(abs(H2));

% 绘图
figure('Position', [100, 100, 1000, 600]);

% 绘制 H1(w)
subplot(2,1,1);
plot(w/pi, H1_dB, 'b-', 'LineWidth', 1.5);
grid on;
xlabel('频率 (\times\pi rad/sample)');
ylabel('幅度 (dB)');
title('H_1(w) 幅频特性');
xlim([0 2]);
set(gca, 'XTick', 0:0.25:2);

% 绘制 H2(w)
subplot(2,1,2);
plot(w/pi, H2_dB, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('频率 (\times\pi rad/sample)');
ylabel('幅度 (dB)');
title('H_2(w) 幅频特性');
xlim([0 2]);
set(gca, 'XTick', 0:0.25:2);

% 调整布局
sgtitle('滤波器幅频特性对比', 'FontSize', 14, 'FontWeight', 'bold');

% 可选：在同一张图上对比
figure('Position', [150, 150, 900, 500]);
plot(w/pi, H1_dB, 'b-', 'LineWidth', 1.5, 'DisplayName', 'H_1(w)');
hold on;
plot(w/pi, H2_dB, 'r-', 'LineWidth', 1.5, 'DisplayName', 'H_2(w)');
grid on;
xlabel('频率 (\times\pi rad/sample)');
ylabel('幅度 (dB)');
title('H_1(w) 和 H_2(w) 幅频特性对比');
legend('Location', 'best');
xlim([0 2]);
set(gca, 'XTick', 0:0.25:2);
hold off;