%主函数
img = im2double(imread('kodak23_gt.tif'));
noisy_img = im2double(imread('kodak23.bmp'));
sigma_img = noise_estimation(img);
sigma_noisy = noise_estimation(noisy_img);
fprintf("估计原始图像噪声标准差: %.4f\n", sigma_img);
fprintf("估计含噪图像噪声标准差: %.4f\n", sigma_noisy);

% 噪声估计算法
function sigma = noise_estimation(noisy_img)
% 参数设置
block_size = 8;
threshold_freq = 11;  % 高频范围：i + j > threshold_freq
[M, N] = size(noisy_img);
% 分块
num_blocks = 0;
Vh_all = [];
for i = 1:block_size:M-block_size+1
    for j = 1:block_size:N-block_size+1
        block = noisy_img(i:i+block_size-1, j:j+block_size-1);
        dct_block = dct2_custom(block);  % 使用自定义函数 dct2_custom 做变换
        % 提取高频系数
        high_freq_coeffs = [];
        for u = 1:block_size
            for v = 1:block_size
                if (u + v) >= threshold_freq
                    high_freq_coeffs = [high_freq_coeffs, dct_block(u, v)];
                end
            end
        end
        % 记录高频方差
        Vh_all = [Vh_all, var(high_freq_coeffs)];
        num_blocks = num_blocks + 1;
    end
end
% 用中位数避免异常值干扰
sigma = sqrt(median(Vh_all));
end

%1D-DCT和2D-DCT
function y = dct1(x)
    N = length(x);
    y = zeros(1, N);
    for k = 0:N-1
        alpha = sqrt(2/N); 
        if k == 0, alpha = sqrt(1/N); end
        for n = 0:N-1
            y(k+1) = y(k+1) + x(n+1)*cos(pi*(2*n+1)*k/(2*N));
        end
        y(k+1) = alpha * y(k+1);
    end
end

function Y = dct2_custom(X)
    [M, N] = size(X);
    Y = zeros(M, N);
    % 行变换
    for i = 1:M
        Y(i, :) = dct1(X(i, :));
    end
    % 列变换
    for j = 1:N
        Y(:, j) = dct1(Y(:, j));
    end
end