% 公式: X(k) = sum(x(n)*exp(-j*2*pi*k*n/N)), n=0:N-1, k=0:N-1
function X = myDFT(x)
    N = length(x);              % 序列长度
    X = zeros(1, N);            % 初始化频域序列
    for k = 0:N-1               % 频率索引
        for n = 0:N-1           % 时间索引
            % DFT核心计算公式
            X(k+1) = X(k+1) + x(n+1) * exp(-1j*2*pi*k*n/N);
        end
    end
end

%% 绘图辅助函数 - 在每个点上标注数值
function plotWithValues(n, y, plotTitle, xLabel, yLabel)
    stem(n, y, 'filled', 'LineWidth', 1.5);
    title(plotTitle, 'FontSize', 10, 'FontWeight', 'bold');
    xlabel(xLabel, 'FontSize', 9);
    ylabel(yLabel, 'FontSize', 9);
    grid on;
    
    % 在每个点上标注数值
    for i = 1:length(n)
        if abs(y(i)) > 1e-10  % 只标注非零值（避免显示很小的数）
            text(n(i), y(i), sprintf('%.2f', y(i)), ...
                'VerticalAlignment', 'bottom', ...
                'HorizontalAlignment', 'center', ...
                'FontSize', 7, 'Color', 'red');
        end
    end
end


%% ========== 2-1-1: 实指数序列 ==========
% x(n) = a^n, 0 <= n <= length-1

% ---------- 参数1: a=0.9, length=20 ----------
clear; close all; clc;
a = 0.9;                        % 指数底数
len = 20;                       % 序列长度
n = 0:len-1;                    % 时间索引
x1 = a.^n;                      % 生成实指数序列
X1 = myDFT(x1);                 % 计算DFT
k = 0:len-1;                    % 频率索引

figure('Name', '实指数序列: a=0.9, length=20', 'Position', [100, 100, 1200, 600]);

% 时域 - 实部
subplot(2,4,1);
plotWithValues(n, real(x1), '时域-实部', 'n', 'Re[x(n)]');

% 时域 - 虚部
subplot(2,4,2);
plotWithValues(n, imag(x1), '时域-虚部', 'n', 'Im[x(n)]');

% 时域 - 模
subplot(2,4,3);
plotWithValues(n, abs(x1), '时域-模', 'n', '|x(n)|');

% 时域 - 相角
subplot(2,4,4);
plotWithValues(n, angle(x1), '时域-相角', 'n', '∠x(n) (rad)');

% 频域 - 幅度谱
subplot(2,4,5);
plotWithValues(k, abs(X1), '幅度谱', 'k', '|X(k)|');

% 频域 - 实部
subplot(2,4,6);
plotWithValues(k, real(X1), '频谱实部', 'k', 'Re[X(k)]');

% 频域 - 虚部
subplot(2,4,7);
plotWithValues(k, imag(X1), '频谱虚部', 'k', 'Im[X(k)]');

% 显示关键参数
subplot(2,4,8);
axis off;
text(0.1, 0.9, '参数:', 'FontSize', 11, 'FontWeight', 'bold');
text(0.1, 0.75, sprintf('a = %.1f', a), 'FontSize', 10);
text(0.1, 0.6, sprintf('N = %d', len), 'FontSize', 10);
text(0.1, 0.4, '关键值:', 'FontSize', 11, 'FontWeight', 'bold');
text(0.1, 0.27, sprintf('X(0) = %.4f+j%.4f', real(X1(1)), imag(X1(1))), 'FontSize', 9);
text(0.1, 0.14, sprintf('X(1) = %.4f+j%.4f', real(X1(2)), imag(X1(2))), 'FontSize', 9);
text(0.1, 0.01, sprintf('X(N-1) = %.4f+j%.4f', real(X1(len)), imag(X1(len))), 'FontSize', 9);
