t=0:0.001:2;
y=t.^5; %x(t)
y1=1/6+(5/7)*(t-0.5)+(25/14)*(t.^2-t+1/6)+(25/9)*(t.^3-1.5*t.^2+0.6*t-1/20); %x(t)的正交分解
figure;
plot(t,y,'r','LineWidth', 1);
hold on;
plot(t,y1,'b','LineWidth', 1);
legend('x(t)', 'x(t)的正交分解', 'Location', 'Best');
xlabel('t');ylabel('y');ylim([-5,40]);xlim([-0.5,2.5]);
title("x(t)和x(t)的正交分解对比");
grid on;