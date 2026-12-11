%% eigenfunction.m
%  量子谐振子：解析解与数值解波函数对比，以及解析验证正交归一化条件
%
%  自然单位：hbar = m = omega = 1，因此 xi = x
%
%  第(3)题：绘制 psi_0 ~ psi_3 解析解与数值解对比图
%  第(4)题：仅用解析波函数验证正交归一化条件

clear; clc; close all;

%% ===== 参数设置 =====
hbar  = 1;
m     = 1;
omega = 1;

% 空间网格
x_max = 6;
N     = 1000;                      % 网格点数
x     = linspace(-x_max, x_max, N)';
del_x = x(2) - x(1);              % 网格间距

%% ===== 第(3)题：构建 Hamiltonian 矩阵并求解本征值问题 =====

% 动能算符：三点有限差分格式
e  = ones(N,1);
D2 = spdiags([e, -2*e, e], -1:1, N, N) / del_x^2;
T  = -(hbar^2 / (2*m)) * D2;

% 势能算符：V = 0.5 * m * omega^2 * x^2（对角矩阵）
V_diag = 0.5 * m * omega^2 * (x.^2);
V = spdiags(V_diag, 0, N, N);

% Hamiltonian
H = T + V;

% 求解最低4个本征态（稀疏矩阵）
[phi, E_num] = eigs(H, 4, 'smallestreal');
E_num = diag(E_num);

% 按能量从小到大排序
[E_num, idx] = sort(E_num);
phi = phi(:, idx);

% 物理归一化：eigs 给出 l2 范数为1的向量，需除以 sqrt(del_x)
% 使得 sum |psi|^2 * del_x = 1
psi_num = phi / del_x^0.5;

%% ===== 第(3)题：解析波函数 =====
% xi = sqrt(m*omega/hbar)*x，自然单位下 xi = x
xi = x;
A  = (m*omega/(pi*hbar))^(1/4);   % 公共前因子 = pi^(-1/4) ≈ 0.7511

psi_anal = zeros(N, 4);
psi_anal(:,1) = A           * exp(-xi.^2/2);                        % psi_0
psi_anal(:,2) = A/sqrt(2)   * (2*xi)          .* exp(-xi.^2/2);     % psi_1
psi_anal(:,3) = A/sqrt(8)   * (4*xi.^2 - 2)   .* exp(-xi.^2/2);    % psi_2
psi_anal(:,4) = A/sqrt(48)  * (8*xi.^3 - 12*xi).* exp(-xi.^2/2);   % psi_3

%% ===== 第(3)题：修正数值解的相位符号 =====
% 本征求解器可能返回 psi 或 -psi，与解析解极值处符号对齐
for n = 1:4
    [~, i_max] = max(abs(psi_anal(:,n)));
    if sign(psi_num(i_max, n)) ~= sign(psi_anal(i_max, n))
        psi_num(:,n) = -psi_num(:,n);
    end
end

%% ===== 第(3)题：绘图 =====
labels = {'\psi_0', '\psi_1', '\psi_2', '\psi_3'};
colors = [0.12 0.47 0.71;   % 蓝
          0.84 0.15 0.16;   % 红
          0.17 0.63 0.17;   % 绿
          0.58 0.40 0.74];  % 紫

figure('Name','第(3)题：波函数对比', 'Position',[100 100 1100 850]);

for n = 1:4
    subplot(2, 2, n);
    hold on; box on; grid on;

    % 解析解（实线）
    plot(x, psi_anal(:,n), '-', 'Color', colors(n,:), ...
         'LineWidth', 2.0, 'DisplayName', [labels{n} ' 解析解']);

    % 数值解（虚线）
    plot(x, psi_num(:,n), '--k', 'LineWidth', 1.2, ...
         'DisplayName', [labels{n} ' 数值解']);

    E_exact = hbar*omega*(n - 0.5);
    title(sprintf('%s：E_{精确}=%.4f，E_{数值}=%.4f', ...
          labels{n}, E_exact, E_num(n)), 'FontSize', 11);
    xlabel('x');
    ylabel('\psi(x)');
    legend('Location', 'best', 'FontSize', 9);
    xlim([-x_max x_max]);
    set(gca, 'FontSize', 10);
end

sgtitle('第(3)题：量子谐振子解析波函数与数值波函数对比（\psi_0 \sim \psi_3）', ...
        'FontSize', 13, 'FontWeight', 'bold');
saveas(gcf,'量子谐振子解析波函数与数值波函数对比.png');

%% ===== 第(4)题：仅用解析波函数验证正交归一化条件 =====
% 计算重叠积分矩阵 S_mn = ∫ psi_m*(x) psi_n(x) dx
%                       ≈ sum_i psi_m(x_i) * psi_n(x_i) * del_x
S_anal = psi_anal' * psi_anal * del_x;

%% ===== 第(4)题：命令行输出结果 =====
fprintf('\n========== 第(4)题：正交归一化验证（解析解）==========\n\n');
fprintf('重叠积分矩阵 S_mn = integral psi_m* psi_n dx（理论值：单位矩阵）\n\n');
fprintf('         psi_0    psi_1    psi_2    psi_3\n');
for m_idx = 1:4
    fprintf('psi_%d  ', m_idx-1);
    for n_idx = 1:4
        fprintf('  %7.4f', S_anal(m_idx, n_idx));
    end
    fprintf('\n');
end
fprintf('\n对角元（归一化）：应为 1.0000\n');
fprintf('非对角元（正交性）：应为 0.0000\n\n');

%% ===== 第(4)题：热图——完整重叠矩阵 =====
figure('Name','第(4)题：正交归一化矩阵热图', 'Position',[200 200 540 480]);

imagesc(S_anal);
colormap("gray");
colorbar;
caxis([-0.1 1.1]);
axis square;
xticks(1:4); yticks(1:4);
xticklabels({'\psi_0','\psi_1','\psi_2','\psi_3'});
yticklabels({'\psi_0','\psi_1','\psi_2','\psi_3'});
xlabel('量子数 n');
ylabel('量子数 m');
title('第(4)题：解析解正交归一化矩阵  \langle\psi_m|\psi_n\rangle = \delta_{mn}', ...
      'FontSize', 11);

% 在每个格子标注数值
for m_idx = 1:4
    for n_idx = 1:4
        val = S_anal(m_idx, n_idx);
        col = 'white';
        if val > 0.5, col = 'black'; end
        text(n_idx, m_idx, sprintf('%.4f', val), ...
             'HorizontalAlignment','center','Color',col, ...
             'FontSize',10,'FontWeight','bold');
    end
end

saveas(gcf,'解析解正交归一化矩阵.png');
%% ===== 第(4)题：柱状图——非对角元（正交性检验）=====
figure('Name','第(4)题：正交性非对角元', 'Position',[300 300 800 400]);

pairs = {}; vals_od = [];
for m_idx = 1:4
    for n_idx = m_idx+1:4
        pairs{end+1} = sprintf('\\langle%s|%s\\rangle', ...
                               labels{m_idx}, labels{n_idx}); %#ok<AGROW>
        vals_od(end+1) = S_anal(m_idx, n_idx); %#ok<AGROW>
    end
end

bar(vals_od, 'FaceColor', [0.20 0.50 0.78]);
set(gca, 'XTickLabel', pairs, 'FontSize', 10, 'TickLabelInterpreter','tex');
ylabel('重叠积分数值');
title('第(4)题：解析解非对角重叠积分（正交性，理论值均应为 0）', 'FontSize', 12);
yline(0, 'r--', 'LineWidth', 1.5);
grid on; box on;
ylim([-0.005 0.005]);
saveas(gcf,'解析解非对角重叠积分.png');

%% ===== 第(4)题：柱状图——对角元（归一化检验）=====
figure('Name','第(4)题：归一化对角元', 'Position',[400 200 600 400]);

diag_vals = diag(S_anal)';
bar(diag_vals, 'FaceColor', [0.17 0.63 0.17]);
set(gca, 'XTickLabel', labels, 'FontSize', 11, 'TickLabelInterpreter','tex');
ylabel('归一化积分数值');
title('第(4)题：解析解对角归一化积分（理论值均应为 1）', 'FontSize', 12);
yline(1, 'r--', 'LineWidth', 1.5, 'DisplayName','理论值 = 1');
legend('Location','best');
grid on; box on;
ylim([0 1.2]);
saveas(gcf,'解析解对角归一化积分.png');


fprintf('所有图像已生成：\n');
fprintf('  第(3)题 - 图1：波函数解析解与数值解对比\n');
fprintf('  第(4)题 - 图2：重叠积分矩阵热图\n');
fprintf('          - 图3：非对角正交积分柱状图\n');
fprintf('          - 图4：对角归一化积分柱状图\n');