%% 基于 K-Means 的图像颜色量化 、

clear;
clc;
close all;

%% --- 参数设置 ---
image_filename = 'ikun.png';    % 输入图像文件名
K = 16;                          % 想要量化到的颜色数量 (聚类数)
max_iter = 66;                 % K-Means 的最大迭代次数,初始是66,应该尽量大,但计算负担也会变大

%% --- 数据加载与预处理 ---
fprintf('加载图像: %s\n', image_filename);
try
    original_image_uint8 = imread(image_filename);
catch
    error('无法读取图像文件。请确保 %s 在当前目录下，或者提供正确路径。', image_filename);
end

imshow(original_image_uint8);
title("I am IKUN", "FontSize", 20);

% 检查是否为彩色图像
if size(original_image_uint8, 3) ~= 3
    error('输入图像必须是彩色 RGB 图像。');
end

fprintf('图像预处理...\n');

% 将图像像素值从 uint8 (0-255) 转换为 double (0.0-1.0)
original_image_double = im2double(original_image_uint8); 

% 获取图像尺寸
[m, n, p] = size(original_image_double); % p 应该是 3 (RGB)
N = m * n; % 像素总数

% 将图像数据 reshape 为 N x 3 的矩阵 P
% P 的每一行代表一个像素的 RGB 向量。
P = reshape(original_image_double, N, p);
fprintf('图像尺寸: %d x %d (%d 像素)\n', m, n, N);

%% --- 编写并调用 K-Means 算法 ---
fprintf('运行 K-Means 算法 (K=%d)...\n', K);

% 随机初始化K个聚类中心：从N个数据点中不重复地选择K个点
rng(42); % 设置随机种子以便结果可重现
init_indices = randperm(N, K);
C = P(init_indices, :); % C 是 K x 3 的矩阵，存储K个聚类中心

% 初始化标签向量和损失历史
labels = zeros(N, 1);
loss_history = zeros(max_iter, 1);

% K-Means 主循环
for iter = 1:max_iter

    % 计算每个数据点到所有聚类中心的距离
    distances = zeros(N, K);
    for k = 1:K
        % 计算每个点到第k个聚类中心的欧氏距离平方
        diff_vec = P - C(k, :); % N x 3 矩阵
        distances(:, k) = sum(diff_vec.^2, 2); % N x 1 向量
    end
    
    % 将每个点分配到最近的聚类中心
    [min_dist, labels] = min(distances, [], 2);
    
    % 计算当前损失函数值
    loss_history(iter) = sum(min_dist);
    
    C_new = zeros(K, 3);
    for k = 1:K
        % 找到属于第k类的所有点
        cluster_points = P(labels == k, :);
        if ~isempty(cluster_points)
            % 计算该类所有点的均值作为新的聚类中心
            C_new(k, :) = mean(cluster_points, 1);
        else
            % 如果某个类为空，保持原聚类中心不变
            C_new(k, :) = C(k, :);
        end
    end
    
    % 检查收敛：如果聚类中心不再变化，则停止迭代
    if iter > 1 && norm(C_new - C, 'fro') < 1e-6 %收敛条件
        fprintf('算法在第 %d 次迭代时收敛。\n', iter);
        loss_history = loss_history(1:iter);
        break;
    end
    
    C = C_new;
    
    if mod(iter, 10) == 0
        fprintf('迭代 %d/%d, Loss = %.6f\n', iter, max_iter, loss_history(iter));
    end
end

fprintf('K-Means 算法完成。最终 Loss = %.6f\n', loss_history(end));


%% --- 图像重建 ---
fprintf('重建量化后的图像...\n');

% 创建量化后的数据矩阵：用对应的聚类中心颜色替换每个像素
P_quantized = zeros(N, 3);
for i = 1:N
    P_quantized(i, :) = C(labels(i), :);
end

% 将量化后的数据矩阵 reshape 回原始图像尺寸
quantized_image_double = reshape(P_quantized, m, n, p);

% 将 double 类型 (0.0-1.0) 的图像转换回 uint8 (0-255) 以便显示和保存
quantized_image_uint8 = im2uint8(quantized_image_double);

fprintf('图像重建完成。\n');

%% --- 显示结果与分析 ---
% 显示原始图像和量化后的图像
figure;
subplot(1, 2, 1);
imshow(original_image_uint8);
title('原始图像', 'FontSize', 14);

subplot(1, 2, 2);
imshow(quantized_image_uint8);
title(sprintf('量化后图像 (K=%d)', K), 'FontSize', 14);

% 绘制损失函数随迭代次数的变化曲线
figure;
idx = 10:10:200;
x=1:200; 
plot(x(idx), loss_history(idx), '-o', 'LineWidth', 1);
xlabel('迭代次数', 'FontSize', 12);
ylabel('Loss (组内距离平方和)', 'FontSize', 12);
title(sprintf('K=%d时Loss随迭代次数的变化', K), 'FontSize', 14);
grid on;

% 显示K个代表性颜色
figure;
for k = 1:K
    subplot(1, K, k);
    color_patch = ones(100, 100, 3);
    color_patch(:, :, 1) = C(k, 1);
    color_patch(:, :, 2) = C(k, 2);
    color_patch(:, :, 3) = C(k, 3);
    imshow(color_patch);
    title(sprintf('颜色 %d', k), 'FontSize', 12);
end
sgtitle(sprintf('K=%d个代表性颜色', K), 'FontSize', 14);




