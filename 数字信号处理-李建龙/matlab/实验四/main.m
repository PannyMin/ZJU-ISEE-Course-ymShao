clear all; close all; clc;

%% 2.1 设计两个FIR低通滤波器，截止频率 wc = 0.5π
wc = 0.5 * pi;  % 截止频率
N = 31;         % 窗长
n = 0:N-1;
tao = (N-1)/2;  

% 理想低通滤波器的冲激响应
hd = sin(wc * (n - tao)) ./ (pi * (n - tao));
hd(tao + 1) = wc / pi;  % 处理n=tao时的不定式

% 矩形窗
w_rect = rectwin(N)';
h1 = hd .* w_rect;

% 显示h1(n)的抽样值
fprintf('h1(n) 矩形窗滤波器系数 \n');
for i = 1:N
    fprintf('h1(%d) = %.6f\n', i-1, h1(i));
end

% 画出h1(n)
figure('Name', '2.1 两个FIR滤波器的设计');
subplot(3,2,1);
stem(n, h1, 'filled');
title('h_1(n) - 矩形窗 (N=31)');
xlabel('n'); ylabel('h_1(n)');
grid on;

% 计算并画出频率响应 |H1(k)|
H1 = fft(h1, 512);
freq1 = (0:511) * 2 * pi / 512;
subplot(3,2,2);
plot(freq1/pi, 20*log(abs(H1)), 'LineWidth', 1.5);
title('|H_1(k)| - 矩形窗频率响应');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;
xlim([0 2]);

% 汉明窗设计
w_hamming = hamming(N)';
h2 = hd .* w_hamming;

% 显示h2(n)的抽样值
fprintf('h2(n) 汉明窗滤波器系数 \n');
for i = 1:N
    fprintf('h2(%d) = %.6f\n', i-1, h2(i));
end

% 画出h2(n)
subplot(3,2,3);
stem(n, h2, 'filled');
title('h_2(n) - 汉明窗 (N=31)');
xlabel('n'); ylabel('h_2(n)');
grid on;

% 计算并画出频率响应 |H2(k)|
H2 = fft(h2, 512);
subplot(3,2,4);
plot(freq1/pi, 20*log(abs(H2)), 'LineWidth', 1.5);
title('|H_2(k)| - 汉明窗频率响应');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;
xlim([0 2]);

% 比较h1(n)与h2(n)
subplot(3,2,5);
stem(n, h1, 'b', 'filled'); hold on;
stem(n, h2, 'r', 'filled');
legend('矩形窗 h_1(n)', '汉明窗 h_2(n)');
title('h_1(n) 与 h_2(n) 比较');
xlabel('n'); ylabel('幅度');
grid on;

% 比较|H1(k)|与|H2(k)|
subplot(3,2,6);
plot(freq1/pi, 20*log(abs(H1)), 'b', 'LineWidth', 1.5); hold on;
plot(freq1/pi, 20*log(abs(H2)), 'r', 'LineWidth', 1.5);
legend('矩形窗 |H_1(k)|', '汉明窗 |H_2(k)|');
title('|H_1(k)|与|H_2(k)|比较');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;
xlim([0 2]);

%% 2.2 产生随机信号序列x(n)
x = rand(1, 200) - 0.5;  % 均匀分布[-0.5, 0.5]

figure('Name', '2.2 随机信号x(n)');
subplot(2,1,1);
plot(x);
title('随机信号 x(n)');
xlabel('n'); ylabel('x(n)');
grid on;

% 计算并显示幅度谱|X(k)|
X = fft(x);
freq_x = (0:length(X)-1) * 2 * pi / length(X);
subplot(2,1,2);
plot(freq_x/pi, 20*log(abs(X)), 'LineWidth', 1.5);
title('|X(k)| - 输入信号幅度谱');
xlabel('\omega/\pi'); ylabel('|X(k)|/dB');
grid on;

%% 2.3 滤波
% 用第一个滤波器(矩形窗)滤波
y1 = conv(x, h1, 'same'); %时域卷积
Y1 = fft(y1);

figure('Name', '2.3 滤波效果');
subplot(2,2,1);
plot(freq_x/pi, 20*log(abs(X)), 'b', 'LineWidth', 1.5);
title('滤波前 |X(k)|');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;

subplot(2,2,2);
plot(freq_x/pi, 20*log(abs(Y1)), 'r', 'LineWidth', 1.5);
title('矩形窗滤波后 |Y_1(k)|');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;


% 用第二个滤波器(汉明窗)滤波
y2 = conv(x, h2, 'same');
Y2 = fft(y2);

subplot(2,2,3);
plot(freq_x/pi, 20*log(abs(Y2)), 'g', 'LineWidth', 1.5);
title('汉明窗滤波后 |Y_2(k)|');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;

% 比较|Y1(k)|与|Y2(k)|
subplot(2,2,4);
plot(freq_x/pi, 20*log(abs(Y1)), 'r', 'LineWidth', 1.5); hold on;
plot(freq_x/pi, 20*log(abs(Y2)), 'g', 'LineWidth', 1.5);
legend('矩形窗 |Y_1(k)|', '汉明窗 |Y_2(k)|');
title('两种滤波器输出比较');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;

%% 2.4 设计第三个滤波器，窗长N=127，矩形窗
N3 = 127;
n3 = 0:N3-1;
alpha3 = (N3-1)/2;

% 理想低通滤波器
hd3 = sin(wc * (n3 - alpha3)) ./ (pi * (n3 - alpha3));
hd3(alpha3 + 1) = wc / pi;

% 矩形窗
w_rect3 = rectwin(N3)';
h3 = hd3 .* w_rect3;

% 滤波
y3 = conv(x, h3, 'same');
Y3 = fft(y3);

% 窗长N=127的滤波输出频谱
figure('Name', '2.4 窗长不同的滤波器滤波效果');
subplot(2,1,1);
plot(freq_x/pi, 20*log(abs(Y3)), 'r', 'LineWidth', 1.5);
title('N=127的矩形窗滤波后 |Y_3(k)|');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;

%窗长N=31的矩形窗与窗长N=127的矩形窗滤波效果比较
subplot(2,1,2);
plot(freq_x/pi, 20*log(abs(Y1)), 'r', 'LineWidth', 1.5); hold on;
plot(freq_x/pi, 20*log(abs(Y3)), 'b', 'LineWidth', 1.5);
legend('N=31 |Y_1(k)|', 'N=127 |Y_3(k)|');
title('不同窗长滤波效果比较');
xlabel('\omega/\pi'); ylabel('幅度/dB');
grid on;


%% 2.5 设计FIR带通滤波器处理音频文件
% 读取音频文件
[audio, fs] = audioread('05-03-noisy.wav');

% 设计参数
f1 = 160;      % 通带下限 Hz
f2 = 1500;     % 通带上限 Hz
df = 150;      % 过渡带宽 Hz

% 归一化频率
w1 = 2 * pi * f1 / fs;
w2 = 2 * pi * f2 / fs;
dw = 2 * pi * df / fs;

% 计算窗长，带通滤波器N奇偶都可以
N_bp_rect = ceil(1.8*pi / dw);
N_bp_hann = ceil(6.2*pi / dw);

% 矩形窗带通滤波器
n_rect = 0:N_bp_rect-1;
tao_rect = (N_bp_rect-1)/2;

% 理想带通滤波器
hd_bp_rect = (sin(w2*(n_rect-tao_rect)) - sin(w1*(n_rect-tao_rect))) ./ (pi*(n_rect-tao_rect));
% hd_bp_rect(tao_rect+1) = (w2-w1)/pi;这里由于计算得到的tao_hann不是整数，所以不用处理n=tao时的不定式
w_rect_bp = rectwin(N_bp_rect)';
h_bp_rect = hd_bp_rect .* w_rect_bp;

% 汉宁窗带通滤波器
n_hann = 0:N_bp_hann-1;
tao_hann = (N_bp_hann-1)/2;

hd_bp_hann = (sin(w2*(n_hann-tao_hann)) - sin(w1*(n_hann-tao_hann))) ./ (pi*(n_hann-tao_hann));
hd_bp_hann(tao_hann+1) = (w2-w1)/pi; %处理n=tao时的不定式

w_hann_bp = hann(N_bp_hann)';
h_bp_hann = hd_bp_hann .* w_hann_bp;

% 滤波
audio_filt_rect = filter(h_bp_rect, 1, audio);
audio_filt_hann = filter(h_bp_hann, 1, audio);

% 绘图
figure('Name', '2.5 音频带通滤波');

% 原始信号
subplot(3,2,1);
t = (0:length(audio)-1) / fs;
plot(t, audio);
title('原始音频信号');
xlabel('时间 (s)'); ylabel('幅度');
grid on;

% 原始信号频谱
subplot(3,2,2);
Audio = fft(audio);
f_audio = (0:length(Audio)-1) * fs / length(Audio);
plot(f_audio(1:floor(end/2)), 20*log(abs(Audio(1:floor(end/2)))));
title('原始音频频谱');
xlabel('频率 (Hz)'); ylabel('幅度/dB');
grid on;

% 矩形窗滤波后信号
subplot(3,2,3);
plot(t, audio_filt_rect);
title('矩形窗滤波后信号');
xlabel('时间 (s)'); ylabel('幅度');
grid on;

% 矩形窗滤波后频谱
subplot(3,2,4);
Audio_rect = fft(audio_filt_rect);
plot(f_audio(1:floor(end/2)), 20*log(abs(Audio_rect(1:floor(end/2)))));
title('矩形窗滤波后频谱');
xlabel('频率 (Hz)'); ylabel('幅度/dB');
grid on;

% 汉宁窗滤波后信号
subplot(3,2,5);
plot(t, audio_filt_hann);
title('汉宁窗滤波后信号');
xlabel('时间 (s)'); ylabel('幅度');
grid on;

% 汉宁窗滤波后频谱
subplot(3,2,6);
Audio_hann = fft(audio_filt_hann);
plot(f_audio(1:floor(end/2)), 20*log(abs(Audio_hann(1:floor(end/2)))));
title('汉宁窗滤波后频谱');
xlabel('频率 (Hz)'); ylabel('幅度/dB');
grid on;

% 保存滤波后的音频
audiowrite('filtered_rect.wav', audio_filt_rect, fs);
audiowrite('filtered_hann.wav', audio_filt_hann, fs);



