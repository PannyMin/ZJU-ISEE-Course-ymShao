clc; clear; close all;

%% 参数定义
symbolRate = 100;               % 码元速率100bps
symbolPeriod = 1/symbolRate;    % 码元周期
carrierFreq = 20e3;              % 载波频率20kHz
sampleFreq = 10 * carrierFreq;  % 采样频率
rolloff = 0.3;                 % 滚降因子
snrSet = [-5 5];               % 信噪比集合-5dB,5dB

%% 原始比特序列 
bitSeq = [0 0 0 1 1 1 0 1 1 1 0 1 ];
bitNum = length(bitSeq);

samplesPerSym = sampleFreq * symbolPeriod;
timeAxis = (0:bitNum*samplesPerSym-1) / sampleFreq;

%% 基带信号生成 
polarBits = bitSeq * 2 - 1;
baseSignal = repelem(polarBits, samplesPerSym);

%%  升余弦成型 
rrcCoeff = rcosdesign(rolloff, 10, samplesPerSym, 'sqrt');
txBaseband = conv(baseSignal, rrcCoeff, 'same');

%% BPSK 调制 
localCarrier = cos(2*pi*carrierFreq*timeAxis);
txPassband = txBaseband .* localCarrier;

%% 接收与解调
for idx = 1:length(snrSet)

    % 加噪
    rxPassband{idx} = awgn(txPassband, snrSet(idx), 'measured');

    % 相干解调
    mixedSignal = rxPassband{idx} .* localCarrier;
    rxBaseband{idx} = conv(mixedSignal, rrcCoeff, 'same');

    % 码元积分
    decisionMetric{idx} = zeros(1, bitNum);
    for n = 1:bitNum
        segStart = (n-1)*samplesPerSym + 1;
        segEnd   = n*samplesPerSym;
        decisionMetric{idx}(n) = trapz(timeAxis(segStart:segEnd), rxBaseband{idx}(segStart:segEnd));
    end

    % 判决
    bitOut{idx} = decisionMetric{idx} > 0;

    % 计算误码率
    [~, bitErrorRate(idx)] = biterr(bitSeq, bitOut{idx});
    disp(['SNR = ', num2str(snrSet(idx)), ' dB，BER = ', num2str(bitErrorRate(idx))]);
end

%% 绘制波形
%% (a)(b) 发射端信号
figure('Name','(a)(b) 发射端信号');
subplot(2,1,1)
plot(timeAxis, txBaseband, 'LineWidth', 1.6);
grid on;
title('(a) 成型后的基带信号');
xlabel('t/s'); ylabel('幅值');

subplot(2,1,2)
plot(timeAxis, txPassband, 'LineWidth', 1.6);
grid on;
title('(b) BPSK 调制信号');
xlabel('t/s'); ylabel('幅值');
%% 绘制 (a)(b) 的频谱（功率谱密度）
figure('Name', '(a)(b) 信号频谱');

%(a)基带信号频谱
subplot(2,1,1);
[pxx_base, f_base] = pwelch(txBaseband, hamming(1024), 512, 2048, sampleFreq);
plot(f_base, 10*log10(pxx_base), 'LineWidth', 1.4);
grid on;
title('(a) 成型后基带信号的功率谱密度');
xlabel('频率 (Hz)'); ylabel('PSD (dB/Hz)');
xlim([-carrierFreq*2, carrierFreq*2]);  % 基带信号集中在低频

% (b)BPSK调制信号频谱
subplot(2,1,2);
[pxx_pass, f_pass] = pwelch(txPassband, hamming(1024), 512, 2048, sampleFreq);
plot(f_pass, 10*log10(pxx_pass), 'LineWidth', 1.4);
grid on;
title('(b) BPSK 调制信号的功率谱密度');
xlabel('频率 (Hz)'); ylabel('PSD (dB/Hz)');
xlim([0, carrierFreq*2]);  % 带通信号中心在 20 kHz

%% (c)(d)(e) 接收端信号（不同 SNR）
for idx = 1:length(snrSet)

    figure('Name','(c)(d)(e) 接收端信号');

    subplot(3,1,1)
    plot(timeAxis, rxPassband{idx}, 'LineWidth', 1.2);
    grid on;
    title(['(c) 含噪 BPSK 信号  SNR = ', num2str(snrSet(idx)), ' dB']);
    xlabel('t/s'); ylabel('幅值');

    subplot(3,1,2)
    stem(decisionMetric{idx}, 'filled','LineWidth',1.2);
    grid on;
    title('(d) 解调积分输出（判决变量）');
    xlabel('n'); 

    subplot(3,1,3)
    stem(bitOut{idx},'r','LineWidth',1.2);
    grid on;
    title(['(e) BPSK 解调结果  SNR = ', num2str(snrSet(idx)), ' dB']);
    xlabel('n'); 
end
