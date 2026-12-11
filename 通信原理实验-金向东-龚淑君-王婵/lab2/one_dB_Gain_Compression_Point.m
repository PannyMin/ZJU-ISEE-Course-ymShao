%% 1dB 增益压缩点分析
% 根据测试数据绘制增益压缩曲线并求解1dB压缩点

clc; clear; close all;

%% 输入测试数据
Pin_dBm = [-25, -24, -23, -22, -21, -20, -19, -18, -17, -16, ...
           -15, -14, -13, -12, -11, -10,  -9,  -8,  -7,  -6];

Pout_dBm = [-34.12, -33.43, -32.47, -31.36, -30.62, -29.76, -28.65, -28.07, -27.49, -26.58, ...
            -25.91, -25.39, -24.79, -24.33, -23.89, -23.48, -23.24, -23.03, -22.82, -22.70];

Gain_dB  = [ -9.12,  -9.43,  -9.47,  -9.36,  -9.62,  -9.76,  -9.65, -10.07, -10.49, -10.58, ...
            -10.91, -11.39, -11.79, -12.33, -12.89, -13.48, -14.24, -15.03, -15.82, -16.70];

%% 确定小信号增益（线性区增益）
% 取前几个点（小信号区域）计算平均增益
linear_idx = 1:3;  % 取前5个低功率点作为线性区
G0 = mean(Gain_dB(linear_idx));
fprintf('小信号增益 G0 = %.4f dB\n', G0);

%% 计算1dB压缩点
% 1dB压缩定义：增益比小信号增益下降1dB时对应的输入/输出功率
G_1dB_threshold = G0 - 1;
fprintf('1dB压缩门限增益 = %.4f dB\n', G_1dB_threshold);

% 用插值找到精确的1dB压缩点
Pin_interp  = linspace(min(Pin_dBm), max(Pin_dBm), 10000);
Gain_interp = interp1(Pin_dBm, Gain_dB, Pin_interp, 'pchip');
Pout_interp = interp1(Pin_dBm, Pout_dBm, Pin_interp, 'pchip');

% 找增益刚好低于 G0-1 的点
idx_1dB = find(Gain_interp <= G_1dB_threshold, 1, 'first');

if ~isempty(idx_1dB)
    Pin_P1dB  = Pin_interp(idx_1dB);
    Pout_P1dB = Pout_interp(idx_1dB);
    Gain_P1dB = Gain_interp(idx_1dB);
    fprintf('\n========== 1dB 压缩点结果 ==========\n');
    fprintf('输入 P1dB  = %.2f dBm\n', Pin_P1dB);
    fprintf('输出 P1dB  = %.2f dBm\n', Pout_P1dB);
    fprintf('压缩点增益 = %.2f dB\n', Gain_P1dB);
    fprintf('=====================================\n');
else
    warning('在测试范围内未找到1dB压缩点，请增大输入功率范围。');
    Pin_P1dB = NaN; Pout_P1dB = NaN;
end

%% 生成理想线性输出（小信号增益延长线）
Pout_linear = Pin_dBm + G0;  % 线性区理想输出

%% ============ 绘图 ============
fig = figure('Position', [100, 100, 650, 500], 'Color', 'white');
hold on; grid on; box on;

% 线性延长线
plot(Pin_dBm, Pout_linear, '--', 'Color', [0.5 0.5 0.5], ...
    'LineWidth', 1.5, 'DisplayName', sprintf('线性增益延长线 (%.2f dB)', G0));

% 实测曲线
plot(Pin_dBm, Pout_dBm, 'b-o', 'LineWidth', 2, 'MarkerSize', 6, ...
    'MarkerFaceColor', 'b', 'DisplayName', '实测输出功率');

% 标注1dB压缩点
if ~isnan(Pin_P1dB)
    plot(Pin_P1dB, Pout_P1dB, 'rp', 'MarkerSize', 14, ...
        'MarkerFaceColor', 'r', 'DisplayName', ...
        sprintf('P_{1dB} (%.2f, %.2f) dBm', Pin_P1dB, Pout_P1dB));

    % 水平和竖直参考线
    xline(Pin_P1dB,  ':', 'Color', [0.8 0 0], 'LineWidth', 1.2);
    yline(Pout_P1dB, ':', 'Color', [0.8 0 0], 'LineWidth', 1.2);

    % 文字标注
    text(Pin_P1dB + 0.3, Pout_P1dB - 1.5, ...
        sprintf('  P_{1dB,in}=%.1f dBm\n  P_{1dB,out}=%.1f dBm', ...
        Pin_P1dB, Pout_P1dB), ...
        'Color', 'r', 'FontSize', 10, 'FontWeight', 'bold');
end

xlabel('输入功率 P_{in} (dBm)', 'FontSize', 12);
ylabel('输出功率 P_{out} (dBm)', 'FontSize', 12);
title('1dB 增益压缩点测试分析', 'FontSize', 13, 'FontWeight', 'bold');
legend('Location', 'northwest', 'FontSize', 9);
set(gca, 'FontSize', 11);

% 保存图片
saveas(fig, 'P1dB_result.png');
fprintf('\n图像已保存为 P1dB_result.png\n');