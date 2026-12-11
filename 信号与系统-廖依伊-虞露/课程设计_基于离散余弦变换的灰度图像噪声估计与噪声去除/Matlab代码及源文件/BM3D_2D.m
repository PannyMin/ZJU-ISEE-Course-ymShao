%去噪测试
%{
noisy = im2double(imread('kodak23.bmp'));
sigma = 0.1859;
basic_est = bm3d_step1_dct2(noisy, sigma);
final_est = bm3d_step2_dct2(noisy, basic_est, sigma);

figure;
subplot(1,3,1); imshow(noisy); title('Noisy Image');
subplot(1,3,2); imshow(basic_est); title('BM3D Basic');
subplot(1,3,3); imshow(final_est); title('BM3D Final');
%}

%不同噪声强度下的去噪实验
img = im2double(imread('cameraman_gt.png'));
sigma = 0.5;
noisy = img + sigma * randn(size(img));

basic_est = bm3d_step1_dct2(noisy, sigma);
final_est = bm3d_step2_dct2(noisy, basic_est, sigma);


figure;
subplot(1,3,1); imshow(noisy); title("Noisy Image sigma="+ sigma);
subplot(1,3,2); imshow(basic_est); title('BM3D Basic');
subplot(1,3,3); imshow(final_est); title('BM3D Final');


psnr_val = psnr(final_est, img);
ssim_val = ssim(final_est, img);

fprintf('PSNR: %.2f dB\n', psnr_val);
fprintf('SSIM: %.4f\n', ssim_val);

% Step 1:基于 2D-DCT 的去噪
function basic_img = bm3d_step1_dct2(noisy, sigma)
block_size = 8;            
step = 4;                   
threshold = 2.7 * sigma;    
[M, N] = size(noisy);       

basic_img = zeros(M, N);    % 存放去噪结果
weight = zeros(M, N);       % 累计加权次数

for i = 1:step:M-block_size+1
    for j = 1:step:N-block_size+1
        % 提取8×8 块
        block = noisy(i:i+block_size-1, j:j+block_size-1);
        % 2D-DCT 变换
        dct_block = dct2_custom(block);
        dct_block(abs(dct_block) < threshold) = 0;
        recon_block = idct2_custom(dct_block);
        %将块叠加到图像上并计权
        basic_img(i:i+block_size-1, j:j+block_size-1) = ...
            basic_img(i:i+block_size-1, j:j+block_size-1) + recon_block;
        weight(i:i+block_size-1, j:j+block_size-1) = ...
            weight(i:i+block_size-1, j:j+block_size-1) + 1;
    end
end
%归一化
basic_img = basic_img ./ (weight + eps);% + eps 避免除以0
end

%Step 2：基于 2D-DCT 的 Wiener 滤波去噪
function final_img = bm3d_step2_dct2(noisy, basic, sigma)
block_size = 8;
step = 4;
[M, N] = size(noisy);

final_img = zeros(M, N);    % 输出图像
weight = zeros(M, N);       % 累加权值

for i = 1:step:M-block_size+1
    for j = 1:step:N-block_size+1
        % 提取当前块
        blk_noisy = noisy(i:i+block_size-1, j:j+block_size-1);
        blk_basic = basic(i:i+block_size-1, j:j+block_size-1);
        % 2D-DCT 变换
        dct_noisy = dct2_custom(blk_noisy);
        dct_basic = dct2_custom(blk_basic);
        % Wiener 滤波器
        wiener = (dct_basic.^2) ./ (dct_basic.^2 + sigma^2);
        dct_filtered = wiener .* dct_noisy;
        recon_block = idct2_custom(dct_filtered);
        % 聚合块并加权
        final_img(i:i+block_size-1, j:j+block_size-1) = ...
            final_img(i:i+block_size-1, j:j+block_size-1) + recon_block;
        weight(i:i+block_size-1, j:j+block_size-1) = ...
            weight(i:i+block_size-1, j:j+block_size-1) + 1;
    end
end
% 归一化处理
final_img = final_img ./ (weight + eps);
end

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

function x = idct1(y)
    N = length(y);
    x = zeros(1, N);
    for n = 0:N-1
        for k = 0:N-1
            alpha = sqrt(2/N); 
            if k == 0, alpha = sqrt(1/N); end
            x(n+1) = x(n+1) + alpha*y(k+1)*cos(pi*(2*n+1)*k/(2*N));
        end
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

function X = idct2_custom(Y)
    [M, N] = size(Y);
    X = zeros(M, N);
    % 列逆变换
    for j = 1:N
        X(:, j) = idct1(Y(:, j));
    end
    % 行逆变换
    for i = 1:M
        X(i, :) = idct1(X(i, :));
    end
end