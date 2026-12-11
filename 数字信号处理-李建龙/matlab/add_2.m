H = 0;
for k = 11:20
H= H + exp(-1i*20*w) .* (sin(41/2*(w-2*pi*k/41))./(41*sin((w-2*pi*k/41)/2)) ...
+sin(41/2*(w+2*pi*k/41))./(41*sin((w+2*pi*k/41)/2)));
end
H= H + 0.5*exp(-1i*20*w) .* (sin(41/2*(w-2*pi*10/41))./(41*sin((w-2*pi*10/41)/2)) ...
+sin(41/2*(w+2*pi*10/41))./(41*sin((w+2*pi*10/41)/2)));
figure;
plot(linspace(0, 1, 1000), 20*log10(abs(H)),'LineWidth',2);
title("加题3：FIR高通滤波器幅频响应(添加一点过渡带抽样0.5)", 'FontSize', 14);
xlabel('\omega /\times\pi rad');
ylabel('|H(e^{j\omega})|/dB');

