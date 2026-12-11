% 参数设置
% f = 0.25; % 方波频率
% duty_cycle = 50; % 占空比
t_range = linspace(-4, 4, 10000); % 时间范围

% 定义函数 x(t)
% x = @(t) 0.5*(square(2*pi*f*(t+1), duty_cycle)+1);
x = @(t) cos(2*t)+sin(2*t);

% 可视化
figure;
plot(t_range, arrayfun(x, t_range));
xlabel('t');
ylabel('x(t)');ylim([-2,2]);
title('x(t)原信号波形');
grid on;