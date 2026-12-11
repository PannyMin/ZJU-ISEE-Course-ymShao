% FM 解调鉴频特性曲线
clc; clear; close all;

% 实验数据
freq = [10, 20, 30, 40, 50, 60, 70, 80];   % 频偏值 (kHz)
amp  = [17.04, 20.84, 25.00, 29.80, 34.80, 39.30, 43.20, 47.50]; % 幅度值 (mV)

% 线性拟合
p = polyfit(freq, amp, 1);   % 一次多项式拟合
freq_fit = linspace(5, 85, 200);
amp_fit  = polyval(p, freq_fit);

fprintf('线性拟合结果: y = %.4f * x + %.4f\n', p(1), p(2));
fprintf('鉴频灵敏度: %.4f mV/kHz\n', p(1));

% 相关系数
R = corrcoef(freq, amp);
fprintf('相关系数 R = %.6f\n', R(1,2));

% 绘图
figure('Name', 'FM鉴频特性曲线', 'NumberTitle', 'off');
plot(freq, amp, 'bo-', 'LineWidth', 1.8, 'MarkerSize', 8, ...
     'MarkerFaceColor', 'b', 'DisplayName', '实测数据');
hold on;
plot(freq_fit, amp_fit, 'r--', 'LineWidth', 1.5, 'DisplayName', ...
     sprintf('线性拟合: y=%.3fx+%.3f', p(1), p(2)));

% 标注数据点
for i = 1:length(freq)
    text(freq(i)+0.8, amp(i)+0.6, sprintf('%.2f', amp(i)), ...
         'FontSize', 9, 'Color', [0 0 0.6]);
end

xlabel('频偏值 (kHz)', 'FontSize', 13);
ylabel('解调输出幅度 (mV)', 'FontSize', 13);
title('FM 解调鉴频特性曲线', 'FontSize', 14);
legend('Location', 'northwest', 'FontSize', 11);
grid on;
xlim([5 85]); ylim([10 55]);
set(gca, 'XTick', 10:10:80, 'FontSize', 11);
saveas(gca, 'eigen.png');
hold off;