%主函数
img = im2double(imread('cameraman_gt.png'));
noisy = im2double(imread('cameraman.bmp'));
noise = noisy - img;
figure;
subplot(1,3,1); imshow(img);    title('原始图像','FontSize', 14,'FontWeight', 'bold');
subplot(1,3,2); imshow(noisy);  title('含噪图像','FontSize', 14,'FontWeight', 'bold');
subplot(1,3,3); imshow(noise,[]);title('噪声分量','FontSize', 14,'FontWeight', 'bold');
%绘制频谱
figure;
subplot(1,3,1); show_dct_spectrum(img, '原图 DCT 频谱');
subplot(1,3,2); show_dct_spectrum(noisy, '含噪图 DCT 频谱');
subplot(1,3,3); show_dct_spectrum(noise, '噪声 DCT 频谱');

%显示图像的 2D-DCT 频谱，使用热度彩色图增强可视化
function show_dct_spectrum(img, title_str)
dct_img = dct2_custom(img);
% 对数增强以提升视觉效果
dct_vis = log1p(abs(dct_img));
% 显示彩色图像
imagesc(dct_vis);
axis image off;
colormap('turbo'); % 'turbo'为Matlab新版的颜色图，效果比较明显
colorbar;
title(title_str, 'FontSize', 12,'FontWeight', 'bold');
end

%dct函数定义：1D-DCT、2D-DCT、3D-DCT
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

%{
function Y = dct3_custom(X)
    Y = X;
    % 维度 1（沿 rows）
    for j = 1:size(X, 2)
        for k = 1:size(X, 3)
            Y(:, j, k) = dct1(X(:, j, k));
        end
    end
    % 维度 2（沿 columns）
    for i = 1:size(X, 1)
        for k = 1:size(X, 3)
            Y(i, :, k) = dct1(Y(i, :, k));
        end
    end
    % 维度 3（沿 depth）
    for i = 1:size(X, 1)
        for j = 1:size(X, 2)
            Y(i, j, :) = reshape(dct1(reshape(Y(i, j, :), [], 1)), [], 1);
        end
    end
end

function X = idct3_custom(Y)
    X = Y;
    % 维度 3（沿 depth）
    for i = 1:size(Y, 1)
        for j = 1:size(Y, 2)
            X(i, j, :) = reshape(idct1(reshape(X(i, j, :), [], 1)'), [], 1);
        end
    end
    % 维度 2
    for i = 1:size(Y, 1)
        for k = 1:size(Y, 3)
            X(i, :, k) = idct1(X(i, :, k));
        end
    end
    % 维度 1
    for j = 1:size(Y, 2)
        for k = 1:size(Y, 3)
            X(:, j, k) = idct1(X(:, j, k)')';
        end
    end
end
%}