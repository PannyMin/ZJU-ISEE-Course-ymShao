n=[-5:5];delta=[n==0];
stem(n,delta,'filled','k');title('单位脉冲序列');
xlabel('n');ylabel('delta[n]');
