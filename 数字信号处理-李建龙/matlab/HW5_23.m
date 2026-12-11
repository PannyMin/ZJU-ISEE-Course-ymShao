% b = [3,-2,3,0,-3,2,-3]; 
% a = [1,0,0,0,0,0,0]; 
% % 与分子多项式 b 的长度一样
% [z,p,k] = tf2zp(b,a); 
% % 传输函数转换为零极点形式
% sos = zp2sos(z,p,k) 
% %零极点转换为二次因式

h=[1 -1 0 0 1];
r = 0.9;
format short;
[C, B, A, rM] = dir2fs_r(h, r);
function [C, B, A, rM] = dir2fs_r(h, r)
M = length(h); H = fft(h, M);
magH = abs(H); phaH = angle(H)';

if (mod(M,2) == 0) %M为偶数
L = M/2-1;
A1 = [1, -r, 0; 1, r, 0];
C1=[real(H(1)),real(H(L+2))];
%M为奇数
else
L = (M-1)/2;
A1 = [1, -r, 0];
C1=[real(H(1))];
end

k = [1:L]';

B = zeros(L, 2); A = ones(L, 3);
A(1:L,2) =- 2*r*cos(2*pi*k/M);
A(1:L, 3) = r*r;
A = [A;A1];
B(1:L,1)=cos(phaH(2:L+1));
B(1:L,2) =- r*cos(phaH(2:L+1)-(2*pi*k/M));
C = [2*magH(2:L+1), C1]';

rM = r^M;

end