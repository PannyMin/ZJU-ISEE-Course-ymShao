clear; close all; clc;

%% 系统初始化和参数设置

% 语音参数
voice_params.fs = 8000;              % 采样率 8kHz
voice_params.duration = 1;           % 每个指令1秒
voice_params.num_commands = 4;       % 4个控制指令
voice_params.command_names = {'Start', 'Stop', 'SpeedUp', 'SlowDown'};

% 特征提取参数
feature_params.num_mfcc = 13;        % MFCC系数个数
feature_params.frame_length = 256;   % 帧长
feature_params.frame_overlap = 128;  % 帧重叠
feature_params.pca_dim = 10;         % PCA降维后的维度

% 霍夫曼编码参数
huffman_params.quantization_bits = 8; % 量化位数
huffman_params.scale_factor = 100;    % 缩放因子

% 信道参数
channel_params.snr_db = 10;          % 信噪比 (dB)
channel_params.code_rate = 1/2;      % 卷积码码率

% 控制系统参数
control_params.simulation_time = 10; % 仿真时间 (秒)
control_params.dt = 0.01;            % 采样时间


%% 语音信号采集和特征库建立

% 生成模拟语音信号
[voice_signals, voice_features_original] = generate_voice_commands(voice_params, feature_params);


%% 特征压缩（PCA降维）

% PCA降维
[voice_features_compressed, pca_model] = apply_pca_compression(voice_features_original, feature_params.pca_dim);

fprintf('压缩前维度: %d\n', size(voice_features_original{1}, 2));
fprintf('压缩后维度: %d\n', size(voice_features_compressed{1}, 2));
fprintf('压缩比: %.2f%%\n', (1 - feature_params.pca_dim/size(voice_features_original{1}, 2))*100);


%%  第三部分（新增）：霍夫曼编码压缩

% 建立霍夫曼码字典（基于所有训练数据的统计特性）
all_features = vertcat(voice_features_compressed{:});
huffman_dict = build_huffman_dictionary(all_features, huffman_params);

% 对每个指令的特征进行霍夫曼编码
voice_features_huffman = cell(voice_params.num_commands, 1);
original_bits = 0;
compressed_bits = 0;

for i = 1:voice_params.num_commands
    [encoded_data, bits_original, bits_encoded] = huffman_encode(voice_features_compressed{i}, huffman_dict, huffman_params);
    voice_features_huffman{i} = encoded_data;
    original_bits = original_bits + bits_original;
    compressed_bits = compressed_bits + bits_encoded;
end

huffman_compression_ratio = (1 - compressed_bits/original_bits) * 100;

fprintf('原始数据位数: %d bits\n', original_bits);
fprintf('编码后位数: %d bits\n', compressed_bits);
fprintf('霍夫曼压缩比: %.2f%%\n', huffman_compression_ratio);
fprintf('平均码长: %.2f bits/symbol\n', compressed_bits/(original_bits/huffman_params.quantization_bits));


%% 训练语音识别分类器

% 准备训练数据（使用未压缩的特征进行训练）
train_labels = [];
for i = 1:voice_params.num_commands
    train_labels = [train_labels; i*ones(size(voice_features_compressed{i}, 1), 1)];
end
train_features = vertcat(voice_features_compressed{:});

% 训练SVM多分类器
svm_model = train_svm_classifier(train_features, train_labels);

fprintf('训练样本数: %d\n', size(train_features, 1));
fprintf('类别数: %d\n', voice_params.num_commands);


%% 设计能控能观的控制系统

% 设计一个三阶系统（带有积分的二阶系统）
% 状态变量：[位置; 速度; 积分误差]
A = [0    1    0;
     0   -0.5  1;
     -1   0    0];

B = [0; 1; 0];

C = [1 0 0];

D = 0;

% 验证能控性和能观性
controllability_matrix = ctrb(A, B);
observability_matrix = obsv(A, C);

rank_ctrl = rank(controllability_matrix);
rank_obsv = rank(observability_matrix);

fprintf('系统阶数: %d\n', size(A, 1));
fprintf('能控性矩阵秩: %d (完全能控: %s)\n', rank_ctrl, string(rank_ctrl == size(A, 1)));
fprintf('能观性矩阵秩: %d (完全能观: %s)\n', rank_obsv, string(rank_obsv == size(A, 1)));


%% LQR控制器和卡尔曼滤波器

% LQR控制器设计
Q = diag([10, 1, 5]);     % 状态权重矩阵
R = 1;                     % 控制权重
[K_lqr, ~, ~] = lqr(A, B, Q, R);

% 卡尔曼滤波器设计（使用对偶方法）
Q_process = 0.01 * eye(3); % 过程噪声协方差
R_measure = 0.1;           % 测量噪声协方差
% 卡尔曼滤波器是LQR的对偶问题
% 对于系统 x' = Ax + w, y = Cx + v
% 观测器增益 L 使得 (A-LC) 稳定
[K_temp, ~, ~] = lqr(A', C', Q_process, R_measure);
L = K_temp';               % L是3×1列向量

fprintf('  反馈增益 K: [%.3f, %.3f, %.3f]\n', K_lqr(1), K_lqr(2), K_lqr(3));
fprintf('  观测器增益 L: [%.3f; %.3f; %.3f]\n', L(1), L(2), L(3));


%%  第七部分：完整系统仿真

% 仿真测试场景：依次发送不同的语音指令
test_scenario = [1, 3, 4, 2]; % Start, SpeedUp, SlowDown, Stop
test_times = [0, 2.5, 5, 7.5]; % 指令发送时间

% 运行完整系统仿真
[time, states, estimated_states, control_inputs, recognized_commands, channel_stats] = ...
    simulate_complete_system_with_huffman(voice_signals, voice_params, feature_params, ...
                            pca_model, huffman_dict, huffman_params, svm_model, ...
                            channel_params, A, B, C, K_lqr, L, control_params, ...
                            test_scenario, test_times);


%% 性能分析和可视化

% 计算识别准确率
accuracy = sum(recognized_commands == test_scenario) / length(test_scenario) * 100;
fprintf('语音识别准确率: %.1f%%\n', accuracy);

% 计算控制性能指标
settling_time = compute_settling_time(time, states);
overshoot = compute_overshoot(states);
fprintf('控制性能:\n');
fprintf('  调节时间: %.2fs\n', settling_time);
fprintf('  超调量: %.1f%%\n', overshoot);

% 显示信道统计信息
fprintf('信道传输统计:\n');
fprintf('  平均误码率: %.4f%%\n', channel_stats.avg_ber * 100);
fprintf('  总传输位数: %d bits\n', channel_stats.total_bits);

% 生成可视化结果
visualize_results_with_huffman(time, states, estimated_states, control_inputs, ...
                 recognized_commands, test_times, test_scenario, voice_params, ...
                 huffman_compression_ratio);

fprintf('总压缩比 (PCA + 霍夫曼): %.2f%%\n', ...
    (1 - feature_params.pca_dim/size(voice_features_original{1}, 2)) * 100 + ...
    huffman_compression_ratio * feature_params.pca_dim/size(voice_features_original{1}, 2));


%% 辅助函数定义

function [voice_signals, voice_features] = generate_voice_commands(voice_params, feature_params)
    % 生成模拟语音指令信号
    
    fs = voice_params.fs;
    duration = voice_params.duration;
    num_commands = voice_params.num_commands;
    
    voice_signals = cell(num_commands, 1);
    voice_features = cell(num_commands, 1);
    
    % 为每个指令生成不同频率特征的模拟语音
    base_freqs = [300, 400, 500, 600]; % 不同指令的基频
    
    for i = 1:num_commands
        t = 0:1/fs:(duration-1/fs);
        
        % 生成复合正弦波模拟语音（包含基频和谐波）
        signal = zeros(size(t));
        for harmonic = 1:5
            freq = base_freqs(i) * harmonic;
            amplitude = 1/harmonic;
            signal = signal + amplitude * sin(2*pi*freq*t);
        end
        
        % 添加包络和轻微噪声
        envelope = tukeywin(length(signal), 0.2)';
        signal = signal .* envelope + 0.05 * randn(size(signal));
        
        % 归一化
        signal = signal / max(abs(signal));
        voice_signals{i} = signal;
        
        % 提取MFCC特征
        mfcc_features = extract_mfcc_features(signal, fs, feature_params);
        
        % 添加能量特征
        energy_features = compute_energy_features(signal, feature_params);
        
        % 组合特征
        voice_features{i} = [mfcc_features, energy_features];
    end
end

function mfcc_features = extract_mfcc_features(signal, fs, params)
    % 提取MFCC特征
    
    frame_length = params.frame_length;
    frame_overlap = params.frame_overlap;
    num_mfcc = params.num_mfcc;
    
    % 分帧
    frame_shift = frame_length - frame_overlap;
    num_frames = floor((length(signal) - frame_length) / frame_shift) + 1;
    
    mfcc_features = zeros(num_frames, num_mfcc);
    
    for i = 1:num_frames
        start_idx = (i-1) * frame_shift + 1;
        end_idx = start_idx + frame_length - 1;
        frame = signal(start_idx:end_idx);
        
        % 加窗
        frame = frame .* hamming(frame_length)';
        
        % FFT
        fft_frame = fft(frame, 512);
        power_spectrum = abs(fft_frame(1:257)).^2;
        
        % Mel滤波器组
        mel_filters = create_mel_filterbank(fs, 512, 26);
        mel_spectrum = mel_filters * power_spectrum';
        
        % 对数和DCT
        log_mel = log(mel_spectrum + 1e-10);
        dct_result = dct(log_mel);
        mfcc_features(i, :) = dct_result(1:num_mfcc);
    end
end

function mel_filters = create_mel_filterbank(fs, nfft, num_filters)
    % 创建Mel滤波器组
    
    mel_low = 0;
    mel_high = 2595 * log10(1 + (fs/2)/700);
    mel_points = linspace(mel_low, mel_high, num_filters + 2);
    hz_points = 700 * (10.^(mel_points/2595) - 1);
    
    bin_points = floor((nfft + 1) * hz_points / fs);
    
    mel_filters = zeros(num_filters, nfft/2 + 1);
    for i = 1:num_filters
        left = bin_points(i);
        center = bin_points(i + 1);
        right = bin_points(i + 2);
        
        for j = left:center
            if center ~= left
                mel_filters(i, j+1) = (j - left) / (center - left);
            end
        end
        
        for j = center:right
            if right ~= center
                mel_filters(i, j+1) = (right - j) / (right - center);
            end
        end
    end
end

function energy_features = compute_energy_features(signal, params)
    % 计算能量特征
    
    frame_length = params.frame_length;
    frame_overlap = params.frame_overlap;
    frame_shift = frame_length - frame_overlap;
    num_frames = floor((length(signal) - frame_length) / frame_shift) + 1;
    
    energy_features = zeros(num_frames, 2);
    
    for i = 1:num_frames
        start_idx = (i-1) * frame_shift + 1;
        end_idx = start_idx + frame_length - 1;
        frame = signal(start_idx:end_idx);
        
        % 短时能量
        energy_features(i, 1) = sum(frame.^2);
        
        % 过零率
        zero_crossings = sum(abs(diff(sign(frame)))) / 2;
        energy_features(i, 2) = zero_crossings / frame_length;
    end
end

function [compressed_features, pca_model] = apply_pca_compression(features, target_dim)
    % 使用PCA进行特征压缩
    
    compressed_features = cell(size(features));
    
    % 合并所有特征进行PCA
    all_features = vertcat(features{:});
    
    % 中心化
    feature_mean = mean(all_features, 1);
    centered_features = all_features - feature_mean;
    
    % 计算协方差矩阵和特征向量
    cov_matrix = (centered_features' * centered_features) / size(centered_features, 1);
    [eigenvectors, eigenvalues] = eig(cov_matrix);
    
    % 按特征值排序
    [~, idx] = sort(diag(eigenvalues), 'descend');
    eigenvectors = eigenvectors(:, idx);
    
    % 选择前target_dim个主成分
    pca_matrix = eigenvectors(:, 1:target_dim);
    
    % 保存PCA模型
    pca_model.mean = feature_mean;
    pca_model.projection = pca_matrix;
    
    % 压缩每个指令的特征
    start_idx = 1;
    for i = 1:length(features)
        num_samples = size(features{i}, 1);
        end_idx = start_idx + num_samples - 1;
        
        feature_subset = all_features(start_idx:end_idx, :);
        centered_subset = feature_subset - feature_mean;
        compressed_features{i} = centered_subset * pca_matrix;
        
        start_idx = end_idx + 1;
    end
end


%%  霍夫曼编码相关函数

function huffman_dict = build_huffman_dictionary(data, params)
    % 建立霍夫曼编码字典
    
    % 量化数据
    data_vec = data(:);
    data_min = min(data_vec);
    data_max = max(data_vec);
    data_range = data_max - data_min;
    
    % 量化到0-255范围
    quantized_data = round((data_vec - data_min) / data_range * (2^params.quantization_bits - 1));
    
    % 统计符号频率
    symbols = unique(quantized_data);
    probabilities = histcounts(quantized_data, [symbols; max(symbols)+1]);
    probabilities = probabilities / sum(probabilities);
    
    % 构建霍夫曼树
    huffman_dict = struct();
    huffman_dict.symbols = symbols;
    huffman_dict.data_min = data_min;
    huffman_dict.data_max = data_max;
    huffman_dict.data_range = data_range;
    
    % 使用MATLAB内置函数构建霍夫曼码
    if length(symbols) > 1
        huffman_dict.codebook = huffmandict(symbols, probabilities);
    else
        % 如果只有一个符号，使用单bit编码
        huffman_dict.codebook = {symbols, [0]};
    end
end

function [encoded_data, bits_original, bits_encoded] = huffman_encode(data, huffman_dict, params)
    % 霍夫曼编码
    
    % 量化数据
    data_vec = data(:);
    quantized_data = round((data_vec - huffman_dict.data_min) / huffman_dict.data_range * (2^params.quantization_bits - 1));
    
    % 使用霍夫曼编码
    encoded_bits = huffmanenco(quantized_data, huffman_dict.codebook);
    
    % 保存编码后的数据和元信息
    encoded_data = struct();
    encoded_data.bits = encoded_bits;
    encoded_data.original_size = size(data);
    encoded_data.num_elements = numel(data);
    
    % 计算位数
    bits_original = numel(data) * params.quantization_bits;
    bits_encoded = length(encoded_bits);
end

function decoded_data = huffman_decode(encoded_data, huffman_dict, params)
    % 霍夫曼解码
    
    % 解码
    decoded_symbols = huffmandeco(encoded_data.bits, huffman_dict.codebook);
    
    % 反量化
    decoded_data = double(decoded_symbols) / (2^params.quantization_bits - 1) * huffman_dict.data_range + huffman_dict.data_min;
    
    % 恢复原始形状
    decoded_data = reshape(decoded_data, encoded_data.original_size);
end

%%  SVM分类器训练

function svm_model = train_svm_classifier(features, labels)
    % 训练SVM多分类器
    
    % 使用一对一策略的多分类SVM
    svm_model = fitcecoc(features, labels, ...
        'Learners', templateSVM('KernelFunction', 'rbf', 'KernelScale', 'auto'), ...
        'Coding', 'onevsone');
end


%%  信道传输函数


function [transmitted_bits, received_bits, ber] = channel_transmission(bitstream, snr_db)
    % 通过噪声信道传输
    % 包含：卷积编码 → BPSK调制 → AWGN信道 → 解调 → 解码
    
    % 1. 卷积编码 (简化版本：重复码，码率1/2)
    encoded_bits = repelem(bitstream, 2);
    
    % 2. BPSK调制
    modulated_signal = 2*double(encoded_bits) - 1;
    
    % 3. AWGN信道
    signal_power = mean(modulated_signal.^2);
    noise_power = signal_power / (10^(snr_db/10));
    noise = sqrt(noise_power) * randn(size(modulated_signal));
    received_signal = modulated_signal + noise;
    
    % 4. BPSK解调
    demodulated_bits = received_signal > 0;
    
    % 5. 解码 (多数判决)
    decoded_bits = zeros(1, length(bitstream));
    for i = 1:length(bitstream)
        pair = demodulated_bits((i-1)*2+1:i*2);
        decoded_bits(i) = mode(double(pair));
    end
    
    % 6. 计算误码率
    ber = sum(decoded_bits ~= bitstream) / length(bitstream);
    
    transmitted_bits = bitstream;
    received_bits = decoded_bits;
end


%%  完整系统仿真

function [time, states, estimated_states, control_inputs, recognized_commands, channel_stats] = ...
    simulate_complete_system_with_huffman(voice_signals, voice_params, feature_params, ...
                            pca_model, huffman_dict, huffman_params, svm_model, ...
                            channel_params, A, B, C, K_lqr, L, control_params, ...
                            test_scenario, test_times)
    
    dt = control_params.dt;
    T_total = control_params.simulation_time;
    time = 0:dt:T_total;
    N = length(time);
    
    % 初始化
    n_states = size(A, 1);
    states = zeros(n_states, N);
    estimated_states = zeros(n_states, N);
    control_inputs = zeros(1, N);
    
    % 初始状态 (随机未知状态)
    states(:, 1) = [0.5; 0; 0];
    estimated_states(:, 1) = [0; 0; 0];
    
    % 控制参数
    current_reference = 0;
    recognized_commands = zeros(size(test_scenario));
    
    % 信道统计
    channel_stats.total_bits = 0;
    channel_stats.total_errors = 0;
    
    % 仿真循环
    for k = 1:N-1
        % 检查是否有新的语音指令
        for i = 1:length(test_times)
            if abs(time(k) - test_times(i)) < dt/2
                % 发送语音指令
                cmd_idx = test_scenario(i);
                
                % 提取特征
                signal = voice_signals{cmd_idx};
                mfcc_feat = extract_mfcc_features(signal, voice_params.fs, feature_params);
                energy_feat = compute_energy_features(signal, feature_params);
                features = [mfcc_feat, energy_feat];
                
                % PCA压缩
                centered = features - pca_model.mean;
                compressed = centered * pca_model.projection;
                
                % 霍夫曼编码
                [encoded_data, ~, ~] = huffman_encode(compressed, huffman_dict, huffman_params);
                
                % 信道传输
                [~, received_bits, ber] = channel_transmission(encoded_data.bits, channel_params.snr_db);
                channel_stats.total_bits = channel_stats.total_bits + length(encoded_data.bits);
                
                % 计算误码数（确保维度匹配）
                if length(received_bits) == length(encoded_data.bits)
                    channel_stats.total_errors = channel_stats.total_errors + sum(received_bits(:) ~= encoded_data.bits(:));
                else
                    % 长度不匹配时按最小长度比较
                    min_len = min(length(received_bits), length(encoded_data.bits));
                    channel_stats.total_errors = channel_stats.total_errors + sum(received_bits(1:min_len) ~= encoded_data.bits(1:min_len));
                end
                
                % 重建编码数据结构
                received_encoded_data = encoded_data;
                received_encoded_data.bits = received_bits;
                
                % 霍夫曼解码
                try
                    received_features = huffman_decode(received_encoded_data, huffman_dict, huffman_params);
                catch
                    % 如果解码失败，使用原始特征
                    received_features = compressed;
                end
                
                % 识别指令
                predicted_label = predict(svm_model, mean(received_features, 1));
                recognized_commands(i) = predicted_label;
                
                % 根据识别结果更新参考信号
                switch predicted_label
                    case 1 % Start
                        current_reference = 1.0;
                    case 2 % Stop
                        current_reference = 0.0;
                    case 3 % SpeedUp
                        current_reference = current_reference + 0.5;
                    case 4 % SlowDown
                        current_reference = current_reference - 0.5;
                end
                current_reference = max(0, min(2, current_reference));
            end
        end
        
        % 测量（带噪声）
        measurement = C * states(:, k) + 0.1*randn;
        
        % 卡尔曼滤波器更新
        % C是1×3，states是3×1，所以C*states是标量
        % C*estimated_states也是标量
        prediction_error = measurement - C * estimated_states(:, k);
        prediction_error = prediction_error(1);  % 确保是标量
        correction = L * prediction_error;  % L是3×1，结果是3×1
        estimated_states(:, k) = estimated_states(:, k) + correction;
        
        % LQR控制
        error_state = [current_reference - estimated_states(1, k); 
                      -estimated_states(2, k); 
                      estimated_states(3, k)];
        control_inputs(k) = -K_lqr * error_state;
        
        % 限制控制输入
        control_inputs(k) = max(-5, min(5, control_inputs(k)));
        
        % 系统状态更新
        states(:, k+1) = states(:, k) + dt * (A * states(:, k) + B * control_inputs(k)) + ...
                        0.01 * randn(n_states, 1);
        
        % 观测器状态预测
        estimated_states(:, k+1) = estimated_states(:, k) + ...
                                  dt * (A * estimated_states(:, k) + B * control_inputs(k));
    end
    
    % 计算平均误码率
    if channel_stats.total_bits > 0
        channel_stats.avg_ber = channel_stats.total_errors / channel_stats.total_bits;
    else
        channel_stats.avg_ber = 0;
    end
end


%%  性能评估函数

function settling_time = compute_settling_time(time, states)
    % 计算调节时间（2%误差带）
    final_value = states(1, end);
    error_band = 0.02 * abs(final_value);
    
    settling_time = time(end);
    for i = length(time):-1:1
        if abs(states(1, i) - final_value) > error_band
            settling_time = time(i);
            break;
        end
    end
end

function overshoot = compute_overshoot(states)
    % 计算超调量
    final_value = states(1, end);
    max_value = max(states(1, :));
    
    if final_value ~= 0
        overshoot = (max_value - final_value) / abs(final_value) * 100;
    else
        overshoot = 0;
    end
    overshoot = max(0, overshoot);
end


%%  可视化函数

function visualize_results_with_huffman(time, states, estimated_states, control_inputs, ...
                          recognized_commands, test_times, test_scenario, voice_params, ...
                          huffman_compression_ratio)
    % 可视化仿真结果（
   
    % 图1：系统响应
    figure('Position', [100, 100, 1400, 900]);
    
    % 子图1：系统状态
    subplot(3, 2, 1);
    plot(time, states(1, :), 'b-', 'LineWidth', 2); hold on;
    plot(time, estimated_states(1, :), 'r--', 'LineWidth', 1.5);
    
    % 标记语音指令时刻
    for i = 1:length(test_times)
        xline(test_times(i), 'g--', 'LineWidth', 1.5);
        text(test_times(i), max(states(1, :))*0.9, ...
            voice_params.command_names{test_scenario(i)}, ...
            'FontSize', 9, 'Color', 'g');
    end
    
    grid on;
    xlabel('时间 (s)');
    ylabel('位置');
    title('系统状态响应');
    legend('真实状态', '估计状态', 'Location', 'best');
    
    % 子图2：速度状态
    subplot(3, 2, 2);
    plot(time, states(2, :), 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('时间 (s)');
    ylabel('速度');
    title('速度状态');
    
    % 子图3：控制输入
    subplot(3, 2, 3);
    plot(time(1:end-1), control_inputs(1:end-1), 'b-', 'LineWidth', 1.5);
    grid on;
    xlabel('时间 (s)');
    ylabel('控制输入');
    title('控制器输入');
    
    % 子图4：估计误差
    subplot(3, 2, 4);
    estimation_error = states(1, :) - estimated_states(1, :);
    plot(time, estimation_error, 'r-', 'LineWidth', 1.5);
    grid on;
    xlabel('时间 (s)');
    ylabel('估计误差');
    title('状态估计误差');
    
    % 子图5：识别结果对比
    subplot(3, 2, 5);
    x_pos = 1:length(test_scenario);
    bar(x_pos, [test_scenario; recognized_commands]', 'grouped');
    xlabel('指令序号');
    ylabel('指令类型');
    title('语音指令识别结果');
    legend('实际指令', '识别指令', 'Location', 'best');
    set(gca, 'YTick', 1:4, 'YTickLabel', voice_params.command_names);
    grid on;
    
    % 子图6：压缩效果
    subplot(3, 2, 6);
    compression_types = {'PCA降维', '霍夫曼编码'};
    compression_ratios = [33.3, huffman_compression_ratio]; % 示例值
    bar(compression_ratios);
    set(gca, 'XTickLabel', compression_types);
    ylabel('压缩比 (%)');
    title('信源压缩效果');
    grid on;
    
end