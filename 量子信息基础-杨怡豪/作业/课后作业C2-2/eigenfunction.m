%% eigenfunction.m

clear all

NN = 800;                                           % Number of points in the problem space.
hbar = 6.63e-34 / 2 / pi;                           % Reduced Plank's constant
melec = 9.1e-31;                                    % Mass of an electron
eV2J = 1.6e-19;                                     % Energy conversion factors
J2eV = 1 / eV2J;

del_x = 0.05e-9;                                    % The step size
dt = 0.5e-17;                                       % Time steps 
DX = del_x * 1e9;                                   % Step size in nm.
XX = (DX : DX : DX * NN);                           % Length in nm for plotting

chi0 = hbar ^ 2 / (2 * melec * del_x ^ 2);          % This is for the eigen calculation.

%-----Define the potential-------------------------------------------------
V = zeros(1,NN);
% V shaped potential
for n = 1 : NN
    %V(n) = eV2J*(.0005)*(abs(NN / 2 - n));         % Triangle potential
    V(n) = eV2J*(.0125)*(abs(NN / 2 - n)/20)^2;    % Parabolic potential
    %V(n) = eV2J*(.002)*(NN / 2 - n);               % With electric field
end
%--------------------------------------------------------------------------

% figure
% subplot(3,2,1);                                     % Plot the potential function
% plot(XX,J2eV * V * 1000,'k');
% set(gca,'fontsize',12);
% ylabel('V (meV)');
% xlabel('nm');
% Umax = max(J2eV*V);
% title('Potential');
% %axis([ DX (DX*NN) 0 Umax ]);
% 
% % ----- Eigenvalue calculation --------------------------------------------
% % Specify the Hamiltonian
% H = zeros(NN,NN);
% H(1,1) = 2 * chi0 + V(1);
% H(1,2) = -1 * chi0;
% for n = 2 : NN-1
%     H(n,n-1) = -1 * chi0;
%     H(n,n)  =  2 * chi0 + V(n);
%     H(n,n+1) = -1 * chi0;
% end
% H(NN,NN-1) = -1 * chi0;
% H(NN,NN) =  2 * chi0 + V(NN);
% 
% [phi,D] = eig(H);                                   % Put the eigenenergies in D and functions in phi
% %--------------------------------------------------------------------------
% 
% %Plot the eigenfunctions
% subplot(3,2,3);
% 
% plot(XX,phi(:,1),'k');                              % Plot the ground state
% TT = ylabel('f_1','FontName','Arial','fontsize',12);
% TT = text(5,0.04,sprintf('%7.4f meV',J2eV * D(1,1) * 1000));
% set(TT,'fontsize',12);
% set(gca,'fontsize',12);
% title('Eigen');
% subplot(3,2,4);
% 
% plot(XX,phi(:,2),'k');                              % Plot the first excited state
% TT = ylabel('f_2','FontName','Arial','fontsize',12);
% TT = text(5,.03,sprintf('%7.4f meV',J2eV * D(2,2) * 1000));
% set(TT,'fontsize',12);
% set(gca,'fontsize',12);
% subplot(3,2,5);
% 
% plot(XX,phi(:,3),'k');                              % Plot the second excited state
% TT = ylabel('f_3','FontName','Arial','fontsize',12);
% TT = text(5,.03,sprintf('%7.4f meV',J2eV * D(3,3) * 1000));
% set(TT,'fontsize',12);
% set(gca,'fontsize',12);
% xlabel('nm');
% subplot(3,2,6);
% 
% plot(XX,phi(:,4),'k');                              % Plot the third excited state
% TT = ylabel('f_4','FontName','Arial','fontsize',12);
% TT = text(5,.03,sprintf('%7.4f meV',J2eV * D(4,4) * 1000));
% set(TT,'fontsize',12);
% set(gca,'fontsize',12);
% xlabel('nm');
% 
% saveas(gcf,'eigen.png');

figure
subplot(3,2,1);                         % 左上：势能曲线
plot(XX, J2eV * V * 1000, 'k');
set(gca, 'fontsize', 12);
ylabel('V (meV)');
xlabel('nm');
title('Potential');

% ----- Eigenvalue calculation --------------------------------------------
H = zeros(NN,NN);
H(1,1) = 2 * chi0 + V(1);
H(1,2) = -1 * chi0;
for n = 2 : NN-1
    H(n,n-1) = -1 * chi0;
    H(n,n)   =  2 * chi0 + V(n);
    H(n,n+1) = -1 * chi0;
end
H(NN,NN-1) = -1 * chi0;
H(NN,NN)   =  2 * chi0 + V(NN);

[phi,D] = eig(H);
%--------------------------------------------------------------------------

% 计算相邻态能量差
E0 = J2eV * D(1,1) * 1000;
E1 = J2eV * D(2,2) * 1000;
E2 = J2eV * D(3,3) * 1000;
E3 = J2eV * D(4,4) * 1000;
dE_01 = E1 - E0;
dE_12 = E2 - E1;
dE_23 = E3 - E2;

subplot(3,2,2);                         % 右上：能量差标注
axis off;
text(0.1, 0.75, sprintf('\\DeltaE(E_0\\rightarrowE_1) = %.4f meV', dE_01), ...
    'fontsize', 11, 'Units', 'normalized');
text(0.1, 0.50, sprintf('\\DeltaE(E_1\\rightarrowE_2) = %.4f meV', dE_12), ...
    'fontsize', 11, 'Units', 'normalized');
text(0.1, 0.25, sprintf('\\DeltaE(E_2\\rightarrowE_3) = %.4f meV', dE_23), ...
    'fontsize', 11, 'Units', 'normalized');

subplot(3,2,3);
plot(XX, phi(:,1), 'k');
TT = ylabel('f_1', 'FontName', 'Arial', 'fontsize', 12);
TT = text(5, 0.04, sprintf('%7.4f meV', J2eV * D(1,1) * 1000));
set(TT, 'fontsize', 12);
set(gca, 'fontsize', 12);
title('Eigen');

subplot(3,2,4);
plot(XX, phi(:,2), 'k');
TT = ylabel('f_2', 'FontName', 'Arial', 'fontsize', 12);
TT = text(5, .03, sprintf('%7.4f meV', J2eV * D(2,2) * 1000));
set(TT, 'fontsize', 12);
set(gca, 'fontsize', 12);

subplot(3,2,5);
plot(XX, phi(:,3), 'k');
TT = ylabel('f_3', 'FontName', 'Arial', 'fontsize', 12);
TT = text(5, .03, sprintf('%7.4f meV', J2eV * D(3,3) * 1000));
set(TT, 'fontsize', 12);
set(gca, 'fontsize', 12);
xlabel('nm');

subplot(3,2,6);
plot(XX, phi(:,4), 'k');
TT = ylabel('f_4', 'FontName', 'Arial', 'fontsize', 12);
TT = text(5, .03, sprintf('%7.4f meV', J2eV * D(4,4) * 1000));
set(TT, 'fontsize', 12);
set(gca, 'fontsize', 12);
xlabel('nm');

saveas(gcf, 'eigen.png');

% %% ---- 前10个本征能量 vs 量子数 ----
% n_states = 10;
% L = NN * del_x;                          % 势阱宽度，单位 m
% 
% % 数值结果：从对角矩阵D取前10个本征能量
% E_num = zeros(1, n_states);
% for n = 1 : n_states
%     E_num(n) = J2eV * D(n,n) * 1000;    % 单位：meV
% end
% 
% % 解析结果：En = n²π²ℏ²/(2mL²)
% ns = 1 : n_states;
% E_ana = ns.^2 * pi^2 * hbar^2 / (2 * melec * L^2) * J2eV * 1000;  % meV
% 
% % 绘图
% figure
% plot(ns, E_num, 'bo-', 'MarkerSize', 8, 'LineWidth', 1.5);
% hold on
% plot(ns, E_ana, 'r^--', 'MarkerSize', 8, 'LineWidth', 1.5);
% xlabel('量子数 n', 'fontsize', 12);
% ylabel('本征能量 (meV)', 'fontsize', 12);
% title('40nm 无限深势阱前10个本征能量', 'fontsize', 13);
% legend('数值结果', '解析公式', 'fontsize', 11);
% grid on
% saveas(gcf, 'energy_vs_n.png');

% ========================================================
% 势阱宽度从5nm到100nm：基态/第一激发态能量及能量差
% ========================================================

% widths_nm = 5 : 5 : 100;
% n_widths  = length(widths_nm);
% 
% E0_list = zeros(1, n_widths);
% E1_list = zeros(1, n_widths);
% dE_list = zeros(1, n_widths);
% 
% for k = 1 : n_widths
%     NN_k  = round(widths_nm(k) * 1e-9 / del_x);   % del_x 沿用上面定义的 0.05e-9
%     V_k   = zeros(1, NN_k);                         % 无限深势阱：内部V=0
% 
%     chi0_k   = hbar^2 / (2 * melec * del_x^2);
%     H_k      = zeros(NN_k, NN_k);
%     H_k(1,1) = 2*chi0_k + V_k(1);
%     H_k(1,2) = -chi0_k;
%     for n = 2 : NN_k-1
%         H_k(n,n-1) = -chi0_k;
%         H_k(n,n)   =  2*chi0_k + V_k(n);
%         H_k(n,n+1) = -chi0_k;
%     end
%     H_k(NN_k,NN_k-1) = -chi0_k;
%     H_k(NN_k,NN_k)   =  2*chi0_k + V_k(NN_k);
% 
%     D_k = eig(H_k);       
%     E_k = sort(D_k); 
% 
%     E0_list(k) = J2eV * E_k(1) * 1000;
%     E1_list(k) = J2eV * E_k(2) * 1000;
%     dE_list(k) = E1_list(k) - E0_list(k);
% end
% 
% figure
% subplot(1,3,1)
% plot(widths_nm, E0_list, 'b-o', 'MarkerSize', 5, 'LineWidth', 1.5);
% xlabel('势阱宽度 (nm)', 'fontsize', 12);
% ylabel('能量 (meV)', 'fontsize', 12);
% title('基态能量 E_0', 'fontsize', 12);
% grid on
% 
% subplot(1,3,2)
% plot(widths_nm, E1_list, 'r-o', 'MarkerSize', 5, 'LineWidth', 1.5);
% xlabel('势阱宽度 (nm)', 'fontsize', 12);
% ylabel('能量 (meV)', 'fontsize', 12);
% title('第一激发态能量 E_1', 'fontsize', 12);
% grid on
% 
% subplot(1,3,3)
% plot(widths_nm, dE_list, 'g-o', 'MarkerSize', 5, 'LineWidth', 1.5);
% xlabel('势阱宽度 (nm)', 'fontsize', 12);
% ylabel('能量差 (meV)', 'fontsize', 12);
% title('能量差 \DeltaE = E_1 - E_0', 'fontsize', 12);
% grid on
% 
% saveas(gcf, 'width_dependence.png');

% % ========================================================
% % 三角势阱 40nm vs 80nm 定态波函数对比（斜率不变）
% % ========================================================
% 
% % ---- 40nm 三角势阱 ----
% NN_40 = 800;
% del_x_40 = 0.05e-9;
% DX_40 = del_x_40 * 1e9;
% XX_40 = (DX_40 : DX_40 : DX_40 * NN_40);
% 
% V_40 = zeros(1, NN_40);
% for n = 1 : NN_40
%     V_40(n) = eV2J * 0.0005 * abs(NN_40/2 - n);
% end
% 
% chi0_40 = hbar^2 / (2 * melec * del_x_40^2);
% H_40 = zeros(NN_40, NN_40);
% H_40(1,1) = 2*chi0_40 + V_40(1);
% H_40(1,2) = -chi0_40;
% for n = 2 : NN_40-1
%     H_40(n,n-1) = -chi0_40;
%     H_40(n,n)   =  2*chi0_40 + V_40(n);
%     H_40(n,n+1) = -chi0_40;
% end
% H_40(NN_40,NN_40-1) = -chi0_40;
% H_40(NN_40,NN_40)   =  2*chi0_40 + V_40(NN_40);
% [phi_40, D_40] = eig(H_40);
% 
% % ---- 80nm 三角势阱 ----
% NN_80 = 1600;
% del_x_80 = 0.05e-9;
% DX_80 = del_x_80 * 1e9;
% XX_80 = (DX_80 : DX_80 : DX_80 * NN_80);
% 
% V_80 = zeros(1, NN_80);
% for n = 1 : NN_80
%     V_80(n) = eV2J * 0.0005 * abs(NN_80/2 - n);
% end
% 
% chi0_80 = hbar^2 / (2 * melec * del_x_80^2);
% H_80 = zeros(NN_80, NN_80);
% H_80(1,1) = 2*chi0_80 + V_80(1);
% H_80(1,2) = -chi0_80;
% for n = 2 : NN_80-1
%     H_80(n,n-1) = -chi0_80;
%     H_80(n,n)   =  2*chi0_80 + V_80(n);
%     H_80(n,n+1) = -chi0_80;
% end
% H_80(NN_80,NN_80-1) = -chi0_80;
% H_80(NN_80,NN_80)   =  2*chi0_80 + V_80(NN_80);
% [phi_80, D_80] = eig(H_80);
% 
% % ---- 绘图：subplot(3,2,x) 布局，与原代码一致 ----
% figure
% 
% % 左上：势能曲线（画两个势阱的势能对比）
% subplot(3,2,1);
% plot(XX_40, J2eV * V_40 * 1000, 'b-', 'LineWidth', 1.5);
% hold on
% plot(XX_80, J2eV * V_80 * 1000, 'r--', 'LineWidth', 1.5);
% xlim([0, 80]);
% ylabel('V (meV)');
% xlabel('nm');
% title('Potential');
% legend('40nm', '80nm', 'fontsize', 9);
% set(gca, 'fontsize', 12);
% 
% % 右上：空白
% subplot(3,2,2);
% axis off;
% 
% % 下面四格：前四个波函数对比
% wave_labels = {'f_1', 'f_2', 'f_3', 'f_4'};
% subplots    = [3, 4, 5, 6];
% 
% for i = 1 : 4
%     subplot(3, 2, subplots(i));
%     plot(XX_40, phi_40(:,i), 'b-',  'LineWidth', 1.5);
%     hold on
%     plot(XX_80, phi_80(:,i), 'r--', 'LineWidth', 1.5);
%     xlim([0, 80]);
%     ylabel(wave_labels{i}, 'FontName', 'Arial', 'fontsize', 12);
%     % 标注两个势阱的本征能量
%     text(2, max(phi_40(:,i))*0.7, ...
%         sprintf('40nm: %.4f meV', J2eV * D_40(i,i) * 1000), ...
%         'fontsize', 8, 'Color', 'b');
%     text(2, min(phi_40(:,i))*0.7, ...
%         sprintf('80nm: %.4f meV', J2eV * D_80(i,i) * 1000), ...
%         'fontsize', 8, 'Color', 'r');
%     legend('40nm', '80nm', 'fontsize', 9);
%     set(gca, 'fontsize', 12);
%     if i >= 3
%         xlabel('nm');
%     end
% end
% 
% saveas(gcf, 'tri_compare.png');
