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
%% ========== 2-1-5: 双频复合序列 ==========
% x(n) = sin(2*pi*f1*n*T) + A*sin(2*pi*f2*n*T + phi)

% ---------- 参数1: phi=0度 ----------
clear; close all;

f1 = 1;                         % 第一个频率 (Hz)
f2 = 3;                         % 第二个频率 (Hz)
A = 0.5;                        % 第二个分量的相对振幅
phi = 180;                        % 第二个分量的初相位 (度)
T = 0.1;                        % 抽样间隔 (秒)
len = 10;                       % 序列长度
n = 0:len-1;                    % 时间索引
x1 = sin(2*pi*f1*n*T) + A*sin(2*pi*f2*n*T + deg2rad(phi));  % 生成双频序列
X1 = myDFT(x1);                 % 计算DFT
k = 0:len-1;                    % 频率索引

figure('Name', '双频序列: f1=1Hz, f2=3Hz, A=0.5, φ=0°', 'Position', [220, 220, 1200, 600]);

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
stem(n, angle(x1), 'filled', 'LineWidth', 1.5);
title('时域-相角', 'FontSize', 10, 'FontWeight', 'bold');
xlabel('n'); ylabel('∠x(n) (rad)'); grid on;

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
text(0.1, 0.99, '参数:', 'FontSize', 11, 'FontWeight', 'bold');
text(0.1, 0.89, sprintf('f₁ = %d Hz', f1), 'FontSize', 10);
text(0.1, 0.79, sprintf('f₂ = %d Hz', f2), 'FontSize', 10);
text(0.1, 0.69, sprintf('A = %.1f', A), 'FontSize', 10);
text(0.1, 0.59, sprintf('φ = %d°', phi), 'FontSize', 10);
text(0.1, 0.49, '反相叠加', 'FontSize', 10, 'Color', 'blue');
text(0.1, 0.39, sprintf('X(0)=%.2f+j%.2f', real(X1(1)), imag(X1(1))), 'FontSize', 10);
text(0.1, 0.29, sprintf('X(1)=%.2f+j%.2f', real(X1(2)), imag(X1(2))), 'FontSize', 10);
text(0.1, 0.19, sprintf('X(N-1)=%.2f+j%.2f', real(X1(len)), imag(X1(len))), 'FontSize', 10);
