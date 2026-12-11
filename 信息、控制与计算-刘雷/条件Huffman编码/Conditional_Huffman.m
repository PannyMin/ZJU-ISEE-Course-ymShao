function main()
    clc; clear; close all;
    space = 1:4;
    px1 = [1/2 1/4 1/8 1/8]; 
    P = [1/2 1/4 1/8 1/8; 1/4 1/8 1/8 1/2; 1/8 1/8 1/2 1/4; 1/8 1/2 1/4 1/8];
    n = 10; 
    %% generate a Markov chain x with length n based on p_x1 and P 
    x = Markov_chain(space, px1, P, n); 
    
    %% encode x using conditional Huffman coding, and output codeword cx, rate R, entropy rate Hx, stationary distribution z...
    [cx R, Hx, z] = Conditional_Huffman_Encoding(x, space, px1, P); 
    
    %% decode with cx using conditional Huffman decoding, and output decoded sequence x_dec
    x_dec = Conditional_Huffman_Decoding(cx, px1, P); 
    
    %% check that the decoding is correct 
    error = sum( abs(x_dec - x) );
    fprintf('序列长度: %d\n', n);
    fprintf('平稳分布: %s\n',num2str(z));
    fprintf('编码率: %.4f 比特/符号\n', R);
    fprintf('熵率: %.4f 比特/符号\n', Hx);
    fprintf('解码错误数: %d\n', error);
    fprintf('原始序列: %s\n', num2str(x));
    fprintf('编码比特流: ');
    for i = 1:length(cx)
        fprintf('%s ', num2str(cx{i},'%d'));
    end
    fprintf('\n');
    fprintf('解码序列: %s\n', num2str(x_dec));
end

%% Source generation function
function x = Markov_chain(space, px1, P, n)
% 可以利用累积分布函数来生成随机序列，例如本题中初始分布[1/2 1/4 1/8 1/8]，那么累积分布为[1/2 3/4 7/8 1]
% 利用rand()来生成[0,1]内随机数，假如生成1/4，那么落在[0,1/2]区间内，对应状态1，后面的随机数根据转移矩阵同理可得

x = zeros(1, n);  % 初始化序列
m = length(space);  % 状态空间大小

% 根据初始分布px1生成第一个符号
cumsum_px1 = cumsum(px1);  % 计算累积分布函数
r = rand();  % 生成0到1之间的随机数
for i = 1:m
    if r <= cumsum_px1(i)
        x(1) = space(i);  % 选择第一个状态
        break;
    end
end

% 使用转移矩阵生成剩余符号
for t = 2:n
    prev_state = x(t-1);  % 获取前一个状态
    prev_idx = find(space == prev_state);  % 找到前一状态的索引
    
    % 从前一状态获取转移概率
    trans_probs = P(prev_idx, :);  % 转移矩阵的对应行
    cumsum_probs = cumsum(trans_probs);  % 累积分布
    
    % 根据转移概率随机选择下一个状态
    r = rand();
    for i = 1:m
        if r <= cumsum_probs(i)
            x(t) = space(i);
            break;
        end
    end
end

end

%% Encoding process function
function[cx,R,Hx,z] = Conditional_Huffman_Encoding(x, space, px1, P) 

m = length(space);
n = length(x);

% 计算平稳分布
A = [P'-eye(m); ones(1,m)];
b = [zeros(m,1); 1];
z = A\b;
z = z';

% 对每一个状态构建码本，可以利用内置的霍夫曼编码字典huffmandict()快速地进行霍夫曼编码
codebooks = cell(m, 1);
for i = 1:m
    probs = P(:, i);
    symbols = space;
    [dict, ~] = huffmandict(symbols, probs);
    codebooks{i} = dict;
end

cx = cell(1, n);
total_bits = 0;
% 利用初始分布对第一个符号编码
[dict_init, ~] = huffmandict(space, px1);
idx = find(space == x(1));
cx{1} = dict_init{idx, 2};
total_bits = total_bits + length(cx{1});

% 在前一个符号的基础上利用对应码本对剩下符号编码
for t = 2:n
    prev_state = x(t-1);
    curr_state = x(t);
    
    prev_idx = find(space == prev_state);
    curr_idx = find(space == curr_state);
    code = codebooks{prev_idx}{curr_idx, 2};
    cx{t} = code;
    total_bits = total_bits + length(code);
end

% 计算码率
R = total_bits / n;

% 计算熵率
Hx = 0;
for i = 1:m
    H_cond = 0;
    for j = 1:m
        if P(i,j) > 0
            H_cond = H_cond - P(i,j) * log2(P(i,j));
        end
    end
    Hx = Hx + z(i) * H_cond;
end
    
end

%% Decoding process function
function [x_dec] = Conditional_Huffman_Decoding(cx, px1, P)

space = 1:size(P,1);  
m = length(space);  
n = length(cx);  

x_dec = zeros(1, n);  % 初始化解码序列

% 重建码本（与编码时相同）
codebooks = cell(m, 1);
for i = 1:m
    probs = P(i, :);
    [dict, ~] = huffmandict(space, probs);
    codebooks{i} = dict;
end

% 重建初始码本
[dict_init, ~] = huffmandict(space, px1);

% 解码第一个符号
code = cx{1};  % 获取第一个码字
for i = 1:m
    % 在初始码本中查找匹配的码字
    if isequal(dict_init{i,2}, code)
        x_dec(1) = space(i);  % 找到对应的符号
        break;
    end
end

% 解码剩余符号
for t = 2:n
    prev_state = x_dec(t-1);  % 已解码的前一个状态
    prev_idx = space == prev_state;  % 前一状态索引
    
    code = cx{t};  % 当前码字
    dict = codebooks{prev_idx};  % 选择对应的码本
    
    % 在码本中查找匹配的码字
    for i = 1:m
        if isequal(dict{i,2}, code)
            x_dec(t) = space(i);  % 找到对应的符号
            break;
        end
    end
end

end

























