% 实验二：DFT的应用-确定性信号谱分析
clear all;close all;clc;

% 自定义DFT函数
function X = myDFT(x)
    % 输入: x - 时域序列
    % 输出: X - 频域序列
    N = length(x);
    X = zeros(1, N);
    for k = 0:N-1
        for n = 0:N-1
            X(k+1) = X(k+1) + x(n+1) * exp(-1j*2*pi*k*n/N);
        end
    end
end

% 信号参数
f = 50; % 信号频率（Hz）
A = 1;  % 信号幅度

% 实验参数配置
params = [
    0.000625,  32;  % 第一组
    0.005,     32;  % 第二组
    0.0046875, 32;  % 第三组
    0.004,     32;  % 第四组
    0.0025,    16;  % 第五组
];

% 创建结果存储
fprintf('\n');
fprintf('DFT谱分析实验结果\n');
fprintf('信号频率 f = %d Hz\n', f);
fprintf('\n');

% 对每组参数进行分析
for group = 1:size(params, 1)
    T = params(group, 1);  % 抽样间隔
    N = params(group, 2);  % 截断长度
    
    fprintf('第%d组参数：T = %.7f 秒, N = %d\n', group, T, N);
    
    % 计算关键参数
    Fs = 1/T;                    % 抽样频率
    T_signal = 1/f;              % 信号周期
    samples_per_period = T_signal/T;  % 一个周期内的抽样点数
    observation_time = N*T;      % 观察时间
    num_periods = observation_time * f; % 观察区间内的周期数
    
    fprintf('  抽样频率 Fs = %.2f Hz\n', Fs);
    fprintf('  信号周期 = %.4f 秒\n', T_signal);
    fprintf('  一个周期对应 %.2f 个抽样点', samples_per_period);
    if mod(samples_per_period, 1) == 0
        fprintf(' (整数)\n');
    else
        fprintf(' (非整数)\n');
    end
    fprintf('  观察时间 = %.4f 秒，包含 %.2f 个信号周期', observation_time, num_periods);
    if mod(num_periods, 1) == 0
        fprintf(' (整数)\n');
    else
        fprintf(' (非整数)\n');
    end
    
    % 生成时域信号
    n = 0:N-1;
    t = n * T;
    x = A * sin(2*pi*f*t);
    
    % 使用自定义DFT
    X = myDFT(x);
    
    % 计算频谱参数
    mag = abs(X);           % 幅度谱
    phase = angle(X);       % 相位谱
    real_part = real(X);    % 实部
    imag_part = imag(X);    % 虚部
    freq = (0:N-1) * Fs/N;  % 频率轴
    
    % 找到幅度谱的第一个峰值
    [peak_val, peak_idx] = max(mag);
    peak_freq = freq(peak_idx);
    
    fprintf(' 幅度谱第一个峰: U = %.2f Hz, V = %.4f\n', peak_freq, peak_val);
    
    % 判断是否有频谱泄漏
    if mod(num_periods, 1) ~= 0
        fprintf(' 存在频谱泄漏（观察时间非整数周期）\n');
    else
        fprintf(' 无明显频谱泄漏\n');
    end
    
    % 判断是否有混叠
    if f > Fs/2
        fprintf('  存在混叠现象（信号频率 > Fs/2）\n');
    else
        fprintf('  无混叠现象\n');
    end
    
    fprintf('\n');
    
    % 绘图
    figure('Position', [100, 100, 1200, 800]);
    sgtitle(sprintf('第%d组: T=%.7f秒, N=%d', group, T, N), 'FontSize', 14, 'FontWeight', 'bold');
    
    % 时域信号
    subplot(3,2,1);
    stem(n, x, 'b', 'LineWidth', 1.5);
    grid on;
    xlabel('样本点 n');
    ylabel('幅度');
    title('时域信号序列');
    
    subplot(3,2,2);
    plot(t*1000, x, 'b-', 'LineWidth', 2);
    grid on;
    xlabel('时间 (ms)');
    ylabel('幅度');
    title('时域信号波形');
    
    % 幅度谱
    subplot(3,2,3);
    stem(freq, mag, 'r', 'LineWidth', 1.5);
    grid on;
    xlabel('频率 (Hz)');
    ylabel('幅度');
    title('幅度谱 |X(k)|');
    xlim([0 Fs]);
    
    % 幅度谱（前半部分放大）
    subplot(3,2,4);
    stem(freq(1:ceil(N/2)), mag(1:ceil(N/2)), 'r', 'LineWidth', 1.5);
    grid on;
    xlabel('频率 (Hz)');
    ylabel('幅度');
    title('幅度谱（0到Fs/2）');
    
    % 频谱实部
    subplot(3,2,5);
    stem(freq, real_part, 'g', 'LineWidth', 1.5);
    grid on;
    xlabel('频率 (Hz)');
    ylabel('实部');
    title('频谱实部 Re[X(k)]');
    xlim([0 Fs]);
    
    % 频谱虚部
    subplot(3,2,6);
    stem(freq, imag_part, 'm', 'LineWidth', 1.5);
    grid on;
    xlabel('频率 (Hz)');
    ylabel('虚部');
    title('频谱虚部 Im[X(k)]');
    xlim([0 Fs]);
end

