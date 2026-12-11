% 参数设置
f = 0.5; % 方波频率
duty_cycle = 50; % 占空比
t_range = linspace(-4, 4, 10000); % 时间范围

% 定义函数 x(t)
x = @(t) square(2*pi*f*t, duty_cycle);

% 定义函数 h(t)
h = @(t) (t+(1-t).*(sign(t-1)+1)).*((sign(t)+1)-(sign(t-2)+1))*0.5;

% 可视化原始函数
figure;
subplot(2,1,1);
plot(t_range, arrayfun(x, t_range));
xlabel('t');
ylabel('x(t)');
title('x(t)信号波形');

subplot(2,1,2);
plot(t_range, arrayfun(h, t_range));
xlabel('t');
ylabel('h(t)');
title('h(t)信号波形');

% 定义卷积函数
conv_integral = @(tau, t) x(tau).*h(t-tau);

% 计算一系列点上的卷积结果
conv_result = arrayfun(@(t) integral(@(tau) conv_integral(tau, t), -4, 4), t_range);

% 绘制结果
figure;
plot(t_range, conv_result);
xlabel('t');
ylabel('x(t)*h(t)');
title('x(t)*h(t)波形');
grid on;