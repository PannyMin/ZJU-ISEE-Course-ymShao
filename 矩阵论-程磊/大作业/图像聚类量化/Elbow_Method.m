%% Elbow Method: 分析不同聚类数目K对Loss的影响
clear;
clc;
close all;

%% --- 参数设置 ---
image_filename = 'ikun.png';    % 输入图像文件名
K_range = 2:16;                 % 要测试的K值范围
max_iter = 100;                 % K-Means 的最大迭代次数
num_runs = 3;                   % 每个K值运行的次数（取最好结果）

%% --- 数据加载与预处理 ---
fprintf('加载图像: %s\n', image_filename);
try
    original_image_uint8 = imread(image_filename);
catch
    error('无法读取图像文件。请确保 %s 在当前目录下，或者提供正确路径。', image_filename);
end

% 检查是否为彩色图像
if size(original_image_uint8, 3) ~= 3
    error('输入图像必须是彩色 RGB 图像。');
end

% 将图像像素值从 uint8 (0-255) 转换为 double (0.0-1.0)
original_image_double = im2double(original_image_uint8); 

% 获取图像尺寸
[m, n, p] = size(original_image_double);
N = m * n; % 像素总数

% 将图像数据 reshape 为 N x 3 的矩阵 P
P = reshape(original_image_double, N, p);
fprintf('图像尺寸: %d x %d (%d 像素)\n', m, n, N);

%% --- 对不同K值运行K-Means ---
num_K = length(K_range);
final_loss = zeros(num_K, 1);
best_results = cell(num_K, 1); % 存储每个K的最佳结果

fprintf('\n开始Elbow Method分析\n');

for k_idx = 1:num_K
    K = K_range(k_idx);
    
    % 对每个K值运行多次，取最好的结果（因为K-Means对初始化敏感）
    best_loss = inf;
    
    for run = 1:num_runs
        % 随机初始化K个聚类中心
        rng(run * 100 + K); % 不同的随机种子
        init_indices = randperm(N, K);
        C = P(init_indices, :);
        
        labels = zeros(N, 1);
        
        % K-Means 主循环
        for iter = 1:max_iter

            distances = zeros(N, K);
            for k = 1:K
                diff_vec = P - C(k, :);
                distances(:, k) = sum(diff_vec.^2, 2);
            end
            
            [min_dist, labels] = min(distances, [], 2);
            current_loss = sum(min_dist);
            
            C_new = zeros(K, 3);
            for k = 1:K
                cluster_points = P(labels == k, :);
                if ~isempty(cluster_points)
                    C_new(k, :) = mean(cluster_points, 1);
                else
                    C_new(k, :) = C(k, :);
                end
            end
            
            % 检查收敛
            if iter > 1 && norm(C_new - C, 'fro') < 1e-6
                break;
            end
            
            C = C_new;
        end
        
        % 记录这次运行的最终loss
        if current_loss < best_loss
            best_loss = current_loss;
            best_results{k_idx}.C = C;
            best_results{k_idx}.labels = labels;
            best_results{k_idx}.loss = current_loss;
        end
    end
    
    final_loss(k_idx) = best_loss;
    fprintf('  K = %d, 最佳 Loss = %.6f\n', K, best_loss);
end


%% --- 绘制Elbow曲线 ---
figure('Position', [100, 100, 800, 600]);
plot(K_range, final_loss, '-o', 'LineWidth', 1);
xlabel('聚类数量 (K)', 'FontSize', 14);
ylabel('最终 WCSS 损失', 'FontSize', 14);
title('Elbow Method for K-Means Clustering', 'FontSize', 16);
grid on;
set(gca, 'FontSize', 12);


%% --- 选做：使用Kneedle算法自动寻找肘点 ---
% 方法1: 基于首尾连线的距离

% 归一化数据到[0,1]范围
K_norm = (K_range - K_range(1)) / (K_range(end) - K_range(1));
K_norm = K_norm(:); 
loss_norm = (final_loss - min(final_loss)) / (max(final_loss) - min(final_loss));
loss_norm = loss_norm(:); 

% 计算首尾连线
x1 = K_norm(1); 
y1 = loss_norm(1);
x2 = K_norm(end); 
y2 = loss_norm(end);

% 计算每个点到首尾连线的距离
distances_to_line = zeros(num_K, 1);
for i = 1:num_K
    x0 = K_norm(i);
    y0 = loss_norm(i);
    % 点到直线的距离公式
    distances_to_line(i) = abs((y2-y1)*x0 - (x2-x1)*y0 + x2*y1 - y2*x1) / ...
                          sqrt((y2-y1)^2 + (x2-x1)^2);
end

[~, elbow_idx_method1] = max(distances_to_line);
optimal_K_method1 = K_range(elbow_idx_method1);

% 方法2: 基于二阶差分（曲率）
if num_K >= 3
    % 计算一阶差分
    first_diff = diff(final_loss);
    % 计算二阶差分
    second_diff = diff(first_diff);
    % 找到二阶差分最大的点（曲率变化最大）
    [~, elbow_idx_method2] = max(abs(second_diff));
    optimal_K_method2 = K_range(elbow_idx_method2 + 1); % +1因为差分会减少一个元素
else
    elbow_idx_method2 = 1;
    optimal_K_method2 = K_range(1);
end

%% --- 在图上标注肘点 ---
hold on;
plot(optimal_K_method1, final_loss(elbow_idx_method1), 'ro', ...
     'MarkerSize', 12, 'LineWidth', 2, 'DisplayName', ...
     sprintf('肘点(方法1): K=%d', optimal_K_method1));
if num_K >= 3
    plot(optimal_K_method2, final_loss(elbow_idx_method2+1), 'gs', ...
         'MarkerSize', 12, 'LineWidth', 2, 'DisplayName', ...
         sprintf('肘点(方法2): K=%d', optimal_K_method2));
end
legend('Location', 'northeast', 'FontSize', 11);
hold off;

%% --- 输出分析结果 ---
fprintf('\n【Elbow Method 分析结果】\n');
fprintf('方法1 (Kneedle-距离法): 推荐 K = %d (Loss = %.6f)\n', ...
        optimal_K_method1, final_loss(elbow_idx_method1));
if num_K >= 3
    fprintf('方法2 (二阶差分法):     推荐 K = %d (Loss = %.6f)\n', ...
            optimal_K_method2, final_loss(elbow_idx_method2+1));
else
    fprintf('方法2 (二阶差分法):     K值数量不足，无法计算\n');
end

%% --- 展示推荐K值的量化效果 ---
figure('Position', [100, 100, 1200, 400]);

% 显示原始图像
subplot(1, 3, 1);
imshow(original_image_uint8);
title('原始图像', 'FontSize', 14);

% 显示方法1推荐的K值结果
subplot(1, 3, 2);
result1 = best_results{elbow_idx_method1};
P_quantized1 = zeros(N, 3);
for i = 1:N
    P_quantized1(i, :) = result1.C(result1.labels(i), :);
end
quantized_image1 = reshape(P_quantized1, m, n, p);
imshow(im2uint8(quantized_image1));
title(sprintf('方法1推荐: K=%d', optimal_K_method1), 'FontSize', 14);

% 显示方法2推荐的K值结果
if num_K >= 3
    subplot(1, 3, 3);
    result2 = best_results{elbow_idx_method2+1};
    P_quantized2 = zeros(N, 3);
    for i = 1:N
        P_quantized2(i, :) = result2.C(result2.labels(i), :);
    end
    quantized_image2 = reshape(P_quantized2, m, n, p);
    imshow(im2uint8(quantized_image2));
    title(sprintf('方法2推荐: K=%d', optimal_K_method2), 'FontSize', 14);
end

