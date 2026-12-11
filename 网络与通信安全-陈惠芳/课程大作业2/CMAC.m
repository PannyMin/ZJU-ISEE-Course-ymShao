%% 基于AES-128的CMAC 
clear; clc;

%% 定义S盒与轮常数
sbox = uint8([ ...
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76, ...
    0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0, ...
    0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15, ...
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75, ...
    0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84, ...
    0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf, ...
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8, ...
    0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2, ...
    0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73, ...
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb, ...
    0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79, ...
    0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08, ...
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a, ...
    0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e, ...
    0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf, ...
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16 ...
]);
rcon = uint8([0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1B, 0x36]);

%% 主密钥扩展为 128 位
key_str = '邵逸民';
key_bytes = unicode2native(key_str, 'UTF-8'); 
if length(key_bytes) < 16
    key_bytes(16) = 0; % 不足 16 字节（128位）在末尾补 0x00
else
    key_bytes = key_bytes(1:16);
end

hex_key = dec2hex(key_bytes, 2);
fprintf('主密钥 (Hex): %s\n', reshape(hex_key', 1, []));

%% 轮密钥扩展 
w = zeros(4, 44, 'uint8');
w(:, 1:4) = reshape(key_bytes, 4, 4);% 初始前4列
for i = 5:44
    temp = w(:, i-1);
    if mod(i-1, 4) == 0
        % RotWord: 字循环 (向左/向上错位移1字节)
        temp = circshift(temp, -1); 
        % SubWord: 字节代替
        for b = 1:4
            temp(b) = sbox(double(temp(b)) + 1); 
        end
        % 异或轮常数
        round_idx = (i-1)/4;
        temp(1) = bitxor(temp(1), rcon(round_idx));
    end
    w(:, i) = bitxor(w(:, i-4), temp);
end

%% 子密钥 K1、K2 生成 
% 首先用 AES-128 加密全零分组得到 L
state = zeros(4, 4, 'uint8'); % 全零状态输入

% AES-128 加密计算 L
state = bitxor(state, w(:, 1:4));
for r = 1:9
    state = sbox(double(state) + 1);
    for row = 2:4, state(row, :) = circshift(state(row, :), [0, -(row-1)]); end
    M_enc = uint8([2 3 1 1; 1 2 3 1; 1 1 2 3; 3 1 1 2]);
    new_state = zeros(4, 4, 'uint8');
    for r_m = 1:4
        for c_m = 1:4
            val = uint8(0);
            for k_m = 1:4
                va = M_enc(r_m, k_m); vb = state(k_m, c_m); vp = uint8(0);
                for bit = 1:8
                    if bitand(vb, uint8(1)), vp = bitxor(vp, va); end
                    hi_bit = bitand(va, uint8(128)); va = bitshift(va, 1);
                    if hi_bit, va = bitxor(va, uint8(27)); end
                    vb = bitshift(vb, -1);
                end
                val = bitxor(val, vp);
            end
            new_state(r_m, c_m) = val;
        end
    end
    state = new_state;
    state = bitxor(state, w(:, (r*4+1):(r*4+4)));
end
state = sbox(double(state) + 1);
for row = 2:4, state(row, :) = circshift(state(row, :), [0, -(row-1)]); end
state = bitxor(state, w(:, 41:44));
L = state(:)'; % 展平得到 16 字节行向量

% 计算 K1: 将 L 左移 1 位，若 L 的最高位为 1，则异或 0x87 常数
K1 = zeros(1, 16, 'uint8');
overflow = uint8(0);
for b = 16:-1:1
    next_overflow = bitshift(L(b), -7);
    K1(b) = bitshift(L(b), 1) + overflow;
    overflow = next_overflow;
end
if bitand(L(1), uint8(128))
    K1(16) = bitxor(K1(16), uint8(0x87));
end

% 计算 K2: 将 K1 左移 1 位，若 K1 的最高位为 1，则异或 0x87 常数
K2 = zeros(1, 16, 'uint8');
overflow = uint8(0);
for b = 16:-1:1
    next_overflow = bitshift(K1(b), -7);
    K2(b) = bitshift(K1(b), 1) + overflow;
    overflow = next_overflow;
end
if bitand(K1(1), uint8(128))
    K2(16) = bitxor(K2(16), uint8(0x87));
end

hex_k1 = dec2hex(K1, 2); hex_k2 = dec2hex(K2, 2);
fprintf('子密钥 K1 (Hex): %s\n', reshape(hex_k1', 1, []));
fprintf('子密钥 K2 (Hex): %s\n\n', reshape(hex_k2', 1, []));

%% 明文信息与分块
plaintext = ['The field of networks and communicationssecurity consists of measures to prevent, ', ...
             'detect, deter, and correct securityviolations that involve the information transmission and storage. ', ...
             'It is a broadstatement covering a host of possibilities. This project is finished by SHAOYIMIN.'];
msg_bytes = uint8(plaintext);
msg_len = length(msg_bytes);

block_size = 16;
num_blocks = ceil(msg_len / block_size);
if num_blocks == 0
    num_blocks = 1; % 空消息按 1 个分块处理
end

% 判断最后一个分组是否完全对齐（16字节）
is_complete = (mod(msg_len, block_size) == 0);

%% CMAC 计算,类似 CBC 认证模式
X = zeros(4, 4, 'uint8'); 

for i = 1:num_blocks
    % 提取当前分块数据
    if i == num_blocks
        if is_complete
            % (情况 A) 最后一个分组完整：提取并与子密钥 K1 异或
            M_last = msg_bytes((i-1)*16+1 : i*16);
            M_last = bitxor(M_last, K1);
        else
            % (情况 B) 最后一组不完整或消息为空：执行 10...0 填充并与 K2 异或
            start_idx = (i-1)*16+1;
            if start_idx <= msg_len
                avail_bytes = msg_bytes(start_idx : end);
            else
                avail_bytes = uint8([]);
            end
            % 填充规则：先接一个 0x80(即二进制10000000)，其余补 0x00 至 16 字节
            pad_bytes = [avail_bytes, uint8(0x80), zeros(1, 16 - length(avail_bytes) - 1, 'uint8')];
            M_last = bitxor(pad_bytes, K2);
        end
        M_i = reshape(M_last, 4, 4);
    else
        % 中间普通完整分组
        M_i = reshape(msg_bytes((i-1)*16+1 : i*16), 4, 4);
    end
    
    % 与前一轮加密结果异或
    state = bitxor(M_i, X);
    
    % AES-128 加密引擎 (每一轮的分组加密) 
    state = bitxor(state, w(:, 1:4));
    for r = 1:9
        state = sbox(double(state) + 1);
        for row = 2:4, state(row, :) = circshift(state(row, :), [0, -(row-1)]); end
        M_enc = uint8([2 3 1 1; 1 2 3 1; 1 1 2 3; 3 1 1 2]);
        new_state = zeros(4, 4, 'uint8');
        for r_m = 1:4
            for c_m = 1:4
                val = uint8(0);
                for k_m = 1:4
                    va = M_enc(r_m, k_m); vb = state(k_m, c_m); vp = uint8(0);
                    for bit = 1:8
                        if bitand(vb, uint8(1)), vp = bitxor(vp, va); end
                        hi_bit = bitand(va, uint8(128)); va = bitshift(va, 1);
                        if hi_bit, va = bitxor(va, uint8(27)); end
                        vb = bitshift(vb, -1);
                    end
                    val = bitxor(val, vp);
                end
                new_state(r_m, c_m) = val;
            end
        end
        state = new_state;
        state = bitxor(state, w(:, (r*4+1):(r*4+4)));
    end
    state = sbox(double(state) + 1);
    for row = 2:4, state(row, :) = circshift(state(row, :), [0, -(row-1)]); end
    state = bitxor(state, w(:, 41:44));
    
    X = state; % 将当前密文存入下轮作为反馈
end

%% 最终的 CMAC 标签 (Tag)
cmac_tag = X(:)'; % 最终加密块的 16 字节即为 MAC Tag
hex_tag = dec2hex(cmac_tag, 2);

fprintf('待认证消息长度: %d 字节\n', msg_len);
fprintf('是否对齐 16 字节: %s\n', num2str(is_complete));
fprintf('最终 CMAC 认证标签 (Tag):%s\n', reshape(hex_tag', 1, []));