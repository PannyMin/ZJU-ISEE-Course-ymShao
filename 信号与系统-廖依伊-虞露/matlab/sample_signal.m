%Sa(t)=sint/t
t=-3*pi:0.001:3*pi;
x=sinc(t/pi);plot(t,x);
axis([-3*pi,3*pi,-1.5,1.5]);title('采样信号');
xlabel('t');ylabel('x(t)');