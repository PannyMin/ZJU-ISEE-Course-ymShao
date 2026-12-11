t = -6:0.0001:6; %设置时间范围
w = pi/2; %设置频率

N_list=[10,100,1000]; %N个有限项
len=length(N_list);
for i=1:len
    N=N_list(i);
    x=0.75; %直流分量
    for k=1:N
        bk=sin(k*pi/2)/(k*pi); %傅里叶级数的系数
        ck=(2-(-1)^k-cos(k*pi/2))/(k*pi);
        x=x+bk*cos(w*k*t)+ck*sin(w*k*t);
    end
    figure;
    plot(t,x);xlabel('t');ylabel('x(t)');ylim([-0.5,2.5]);
    title("x(t)的傅里叶级数展开到"+ N +"个有限项");
    grid on;
    x=0;
end