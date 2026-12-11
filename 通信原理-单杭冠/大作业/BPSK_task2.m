clc; clear; close all;

%% 参数定义
symbolRate = 100;               % 码元速率100bps
symbolPeriod = 1/symbolRate;    % 码元周期
carrierFreq = 20e3;              % 载波频率20kHz
sampleFreq = 10 * carrierFreq;  % 采样频率
rolloff = 0.3;                 % 滚降因子
snrSet = [-5 -5 0 5 10];       % 信噪比集合-10dB,-5dB,0dB,5dB,10dB

%% 文本 → ASCII → 二进制
txText = ['The book is suitable for electronic specialties of engineering school in Chinese general institutions ', ...
          'of higher learning as the textbook or reference for the junior and senior students and graduate students, ', ...
          'and can also be used as a reference book or a textbook in the advanced study classes for the engineering ', ...
          'and technical personnel engaged in communication engineering.'];
asciiVal = uint8(txText);                 % ASCII
bitMatrix = dec2bin(asciiVal,8) - '0';    % 每字符8位
bitSeq = reshape(bitMatrix.',1,[]);       % 串行化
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

    % 误码率计算 
    [errNum, ber] = biterr(bitSeq, bitOut{idx});
    
    % 二进制 → ASCII → 文本 
    bitOutTrim = bitOut{idx}(1:floor(length(bitOut{idx})/8)*8); % 保证8的整数倍
    rxMatrix = reshape(bitOutTrim,8,[]).';
    rxAscii = bin2dec(char(rxMatrix + '0'));
    rxText = char(rxAscii.');

    % 显示结果 
    disp(['SNR = ', num2str(snrSet(idx)), ' dB']);
    disp('解调输出文本：');
    disp(rxText);
    disp(['误码率 BER = ', num2str(ber), '   (错误比特数 = ', num2str(errNum), ')']);

end


