w = linspace(0, pi, 1000);
N = 57; t = (N-1)/2; n= 0:N-1;
wl=51/160*pi; wh= 109/160*pi;
hd =(sin((n-t)*pi)+sin((n-t)*wl)-sin((n-t)*wh))./((n-t)*pi);
hd(t+1)=(pi+wl-wh)/pi;
wn=0.5-0.5*cos(n*pi/t);
h = wn .* hd;
H = 0;
for i = 0:N-1
H= H +h(i+1) .* exp(-1i*w*i);
end
figure('Position', [100, 100, 1200, 500]);
subplot(1, 2, 1);
stem(n, h, 'LineWidth', 1.5, 'MarkerSize', 6);
title("加题1：FIR带阻滤波器单位抽样响应", 'FontSize', 14);
xlabel('n');
ylabel('h(n)');
subplot(1, 2, 2);
plot(w/pi, 20*log10(abs(H)),"LineWidth",2);
title("加题1：FIR带阻滤波器幅频响应", 'FontSize', 14);
xlabel('\omega /\times\pi rad');
ylabel('H(e^{j\omega})/dB');

