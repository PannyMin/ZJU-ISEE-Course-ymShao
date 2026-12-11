%x(t)=Aexp(at)
A=1;a=-6;
t=0:0.001:10;
x1=A*exp(a*t);plot(t,x1);
axis([0,10,0,1]);title('指数信号')
xlabel('t');ylabel('x1(t)');
