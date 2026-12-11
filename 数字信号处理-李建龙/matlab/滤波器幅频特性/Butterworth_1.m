% Ap=1;
% As=20;
% wp=5000*2*pi;
% ws=8000*2*pi;
% fs=20000;
% [n,wn]=buttord(wp,ws,Ap,As,'s');
% [z,p,k]=buttap(n);
% [b,a]=zp2tf(z,p,k);
% [bt,at]=lp2lp(b,a,11013*pi);
% [bz,az]=impinvar(bt,at,fs);
% [h,w]=freqz(bz,az);
% figure();
% plot(w/pi,20*log10(abs(h)));
% grid on;
% title("加4.1 冲激响应不变法:巴特沃斯低通滤波器");
% xlabel("归一化频率/\times\pi rad/s");
% txt="|H(e^{j\omega})|/dB|";
% ylabel(txt);

% Ap=1;
% As=20;
% wp=40000;
% ws=123110;
% fs=20000;
% [n,wn]=buttord(wp,ws,Ap,As,'s');
% [z,p,k]=buttap(n);
% [b,a]=zp2tf(z,p,k);
% [bt,at]=lp2lp(b,a,50103);
% [bz,az]=bilinear(bt,at,fs);
% [h,w]=freqz(bz,az);
% figure();
% plot(w/pi,20*log10(abs(h)));
% grid on;
% title("加4.2 双线性变换法:巴特沃斯低通滤波器");
% xlabel("归一化频率/\times\pi rad/s");
% txt='|H(e^{j\omega})|/dB';
% ylabel(txt);

% Ap=1;
% As=20;
% wp=40000;
% ws=123110;
% fs=20000;
% [n,wn]=cheb1ord(wp,ws,Ap,As,'s');
% [z,p,k]=cheb1ap(n,Ap);
% [b,a]=zp2tf(z,p,k);
% [bt,at]=lp2lp(b,a,40000);
% [bz,az]=bilinear(bt,at,fs);
% [h,w]=freqz(bz,az);
% figure();
% plot(w/pi,20*log10(abs(h)));
% grid on;
% title("加4.3 双线性变换法:切比雪夫低通滤波器");
% xlabel('归一化频率/\times\pi rad/s');
% txt='|H(e^{j\omega})|/dB';
% ylabel(txt);

% % 数字高通滤波器设计
% % 指标：通带≥2kHz，波动1dB；阻带0~500Hz，衰减20dB；采样频率8kHz
% 
% clear all;
% close all;
% 
% % 设计参数
% fs = 8000;              % 采样频率 8 kHz
% fp = 2000;              % 通带边界频率 2 kHz
% fst = 500;              % 阻带边界频率 500 Hz
% Rp = 1;                 % 通带波动 1 dB
% As = 20;                % 阻带衰减 20 dB
% 
% % 归一化频率
% wp = 2*pi*fp/fs;        % 通带角频率
% wst = 2*pi*fst/fs;      % 阻带角频率
% 
% %% 方法1：巴特沃斯滤波器设计
% fprintf('==== 巴特沃斯滤波器 ====\n');
% 
% % 使用双线性变换前的模拟频率
% Wp_analog = 2*fs*tan(wp/2);
% Wst_analog = 2*fs*tan(wst/2);
% 
% % 计算滤波器阶数和截止频率
% [n_butter, Wn_butter] = buttord(Wp_analog, Wst_analog, Rp, As, 's');
% fprintf('巴特沃斯滤波器阶数: %d\n', n_butter);
% 
% % 设计模拟高通滤波器
% [b_analog_butter, a_analog_butter] = butter(n_butter, Wn_butter, 'high', 's');
% 
% % 双线性变换到数字域
% [b_butter, a_butter] = bilinear(b_analog_butter, a_analog_butter, fs);
% 
% % 计算频率响应
% [H_butter, w_butter] = freqz(b_butter, a_butter, 2048, fs);
% H_butter_dB = 20*log10(abs(H_butter));
% 
% %% 方法2：切比雪夫I型滤波器设计
% fprintf('\n==== 切比雪夫I型滤波器 ====\n');
% 
% % 计算滤波器阶数和截止频率
% [n_cheby, Wn_cheby] = cheb1ord(Wp_analog, Wst_analog, Rp, As, 's');
% fprintf('切比雪夫滤波器阶数: %d\n', n_cheby);
% 
% % 设计模拟高通滤波器
% [b_analog_cheby, a_analog_cheby] = cheby1(n_cheby, Rp, Wn_cheby, 'high', 's');
% 
% % 双线性变换到数字域
% [b_cheby, a_cheby] = bilinear(b_analog_cheby, a_analog_cheby, fs);
% 
% % 计算频率响应
% [H_cheby, w_cheby] = freqz(b_cheby, a_cheby, 2048, fs);
% H_cheby_dB = 20*log10(abs(H_cheby));
% 
% %% 绘图
% figure('Position', [100, 100, 1200, 800]);
% 
% % 巴特沃斯滤波器幅频响应
% subplot(2,2,1);
% plot(w_butter, H_butter_dB, 'b', 'LineWidth', 1.5);
% grid on;
% xlabel('频率 (Hz)');
% ylabel('幅度 (dB)');
% title('巴特沃斯:数字高通滤波器幅频响应');
% xlim([0 fs/2]);
% ylim([-60 5]);
% hold on;
% 
% % 切比雪夫滤波器幅频响应
% subplot(2,2,3);
% plot(w_cheby, H_cheby_dB, 'r', 'LineWidth', 1.5);
% grid on;
% xlabel('频率 (Hz)');
% ylabel('幅度 (dB)');
% title('切比雪夫I型：数字高通滤波器幅频响应');
% xlim([0 fs/2]);
% ylim([-60 5]);
% hold on;

% 数字带阻巴特沃斯滤波器设计
% 指标：通带≤50Hz和≥450Hz，波动3dB；阻带200~300Hz，衰减20dB；采样频率8kHz

clear all;
close all;

% 设计参数
fs = 8000;              % 采样频率 8 kHz
fp1 = 50;               % 通带下边界频率 50 Hz
fp2 = 450;              % 通带上边界频率 450 Hz
fst1 = 200;             % 阻带下边界频率 200 Hz
fst2 = 300;             % 阻带上边界频率 300 Hz
Rp = 3;                 % 通带波动 3 dB
As = 20;                % 阻带衰减 20 dB

% 归一化频率
wp1 = 2*pi*fp1/fs;      % 通带下角频率
wp2 = 2*pi*fp2/fs;      % 通带上角频率
wst1 = 2*pi*fst1/fs;    % 阻带下角频率
wst2 = 2*pi*fst2/fs;    % 阻带上角频率

%% 巴特沃斯带阻滤波器设计
fprintf('==== 巴特沃斯带阻滤波器 ====\n');

% 使用双线性变换前的模拟频率
Wp1_analog = 2*fs*tan(wp1/2);
Wp2_analog = 2*fs*tan(wp2/2);
Wst1_analog = 2*fs*tan(wst1/2);
Wst2_analog = 2*fs*tan(wst2/2);

% 计算滤波器阶数和截止频率
[n_butter, Wn_butter] = buttord([Wp1_analog Wp2_analog], [Wst1_analog Wst2_analog], Rp, As, 's');
fprintf('巴特沃斯滤波器阶数: %d\n', n_butter);
fprintf('截止频率: [%.2f, %.2f] rad/s\n', Wn_butter(1), Wn_butter(2));

% 设计模拟带阻滤波器
[b_analog, a_analog] = butter(n_butter, Wn_butter, 'stop', 's');

% 双线性变换到数字域
[b, a] = bilinear(b_analog, a_analog, fs);

% 计算频率响应
[H, w] = freqz(b, a, 4096, fs);
H_dB = 20*log10(abs(H));

%% 绘图
figure('Position', [100, 100, 1400, 900]);

% 子图1: 完整频率范围的幅频响应
subplot(2,2,1);
plot(w, H_dB, 'b', 'LineWidth', 2);
grid on;
xlabel('频率 (Hz)', 'FontSize', 12);
ylabel('幅度 (dB)', 'FontSize', 12);
title('巴特沃斯:数字带阻滤波器幅频响应', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0 fs/2]);
ylim([-50 5]);
hold on;








