%x(t)=Acos(w0t+phi)
A=1;w0=2*pi;phi=pi/6;t=0:0.001:8;
x2=A*cos(w0*t+phi);plot(t,x2);
axis([0,8,-1,1]);title('正弦信号');
xlabel('t');ylabel('x2(t)');