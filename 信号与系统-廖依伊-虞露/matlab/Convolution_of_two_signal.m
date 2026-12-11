% 参数设置
f = 0.55; % 方波频率 (Hz)
duty_cycle = 50; % 占空比 (%)

% 时间轴设置
Fs = 10000; % 采样率 (samples per second)
t_range = -4:1/Fs:4; % 时间范围

% 定义函数 x(t) - 方波信号
x = @(t) square(2*pi*f*t, duty_cycle);

% 定义函数 h(t)
h = @(t) (t+(1-t).*(sign(t-1)+1)).*((sign(t)+1)-(sign(t-2)+1))*0.5;

% 可视化原始函数 x(t)
figure;
subplot(2,1,1);
plot(t_range, arrayfun(x, t_range));
xlabel('t');
ylabel('x(t)');
title('Original Function x(t)');
grid on;

% 可视化原始函数 h(t)
subplot(2,1,2);
plot(t_range, arrayfun(h, t_range));
xlabel('t');
ylabel('h(t)');
title('Original Function h(t)');
grid on;

% 编写卷积函数
conv_integral = @(tau, t) x(tau).*h(t-tau);

% 计算一系列点上的卷积结果
conv_result = arrayfun(@(t) integral(@(tau) conv_integral(tau, t), min(t_range), max(t_range)), t_range);

% 绘制卷积结果
figure;
plot(t_range, conv_result);
xlabel('t');
ylabel('x(t)*h(t)');
title('x(t)*h(t)波形');
grid on;