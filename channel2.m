clear; clc; close all;

%% 1. 物理参数设置
fc = 2e9;             % 载波频率 2GHz (L波段)
c = 3e8;              % 光速
fs = 10000;           % 仿真采样率 (Hz)，仅用于生成信道观测
T_total = 5;          % 仿真时长 (秒)
t = 0:1/fs:T_total-1/fs;

%% 2. 高动态运动学建模 (Kinematics)
% 场景：飞机从远处飞向基站，并伴随横向机动（加速度）

% 初始位置 [x, y, z] (米)
p0 = [0, 1000, 3000]; 
% 初始速度 [vx, vy, vz] (米/秒) - 300m/s (约0.9马赫)
v0 = [300, 0, 0];     
% 加速度 [ax, ay, az] (米/秒平方) - 50m/s^2 (约5g机动，高动态核心！)
acc = [50, 20, 0];    

% 基站位置
BS_pos = [5000, 0, 0];

% 计算每一时刻的飞机状态
% P(t) = P0 + V0*t + 0.5*a*t^2
Pos_t = p0 + v0 .* t' + 0.5 * acc .* (t'.^2);
% V(t) = V0 + a*t
Vel_t = v0 + acc .* t';

%% 3. 信道物理特性计算 (Channel Physics)

% --- A. 直射径 (LoS) 计算 ---
% 相对位置矢量 R(t)
Rel_Pos = Pos_t - BS_pos;
% 距离 (Path Length)
Dist_LoS = sqrt(sum(Rel_Pos.^2, 2));
% 视距方向单位矢量
Unit_Dir = Rel_Pos ./ Dist_LoS;
% 径向速度 (Radial Velocity) - 投影到连线方向的速度
Vel_Radial = sum(Vel_t .* Unit_Dir, 2);

% *** 核心 1: 多普勒频移 ***
% fd(t) = v_r(t) / c * fc
Doppler_Freq = (Vel_Radial / c) * fc;

% *** 核心 2: 多普勒变化率 (Doppler Rate) ***
% 这是导致普通 PLL 失锁的元凶
Doppler_Rate = diff(Doppler_Freq) * fs; 

% --- B. 信道复内涵 (Complex Envelope) ---
% 模拟接收到的单音信号 (无调制)，纯看信道相位变化
% 相位 = -2*pi * 距离 / 波长
lambda = c / fc;
Phase_LoS = -2 * pi * Dist_LoS / lambda;

% 添加一条反射径 (Multipath) 模拟快衰落
% 假设反射径比直射径多走 50米，且相对速度略有不同
Dist_Reflect = Dist_LoS + 50; 
Phase_Reflect = -2 * pi * Dist_Reflect / lambda;
Amp_LoS = 1;
Amp_Reflect = 0.5; % 反射径能量较弱

% 合成信道系数 h(t)
% h(t) = LoS分量 + 反射分量
h_t = Amp_LoS * exp(1j * Phase_LoS) + Amp_Reflect * exp(1j * Phase_Reflect);

%% 4. 可视化结果

figure('Position', [100, 100, 1000, 800], 'Color', 'w');

% 图1: 多普勒频移随时间的变化
%subplot(3,1,1);
plot(t, Doppler_Freq, 'LineWidth', 2, 'Color', 'b');
grid on;
title(['\bf高动态多普勒频移曲线 (Time-Varying Doppler)']);
ylabel('频率偏移 (Hz)');
xlabel('时间 (s)');
% 标注：体现非平稳性
legend('Doppler Shift');
text(t(end/2), mean(Doppler_Freq), '', 'FontSize', 10, 'BackgroundColor', 'y');

% 图2: 多普勒变化率 (加速度的直接体现)
%subplot(3,1,2);
figure('Position', [100, 100, 1000, 800], 'Color', 'w');
plot(t(1:end-1), Doppler_Rate, 'LineWidth', 2, 'Color', 'r');
grid on;
title(['\bf多普勒变化率 (Doppler Rate)']);
ylabel('变化率 (Hz/s)');
xlabel('时间 (s)');
% 解释：普通PLL只能跟踪常数频率，这种高达几百Hz/s的变化会导致失锁

% 图3: 信道幅度衰落 (快衰落)
%subplot(3,1,3);
figure('Position', [100, 100, 1000, 800], 'Color', 'w');
plot(t(1:1000), 20*log10(abs(h_t(1:1000))), 'k'); % 只画前0.1秒，否则太密
grid on;
title(['\bf信道幅度快衰落 (前0.1秒)']);
ylabel('幅度 (dB)');
xlabel('时间 (s)');
subtitle('由高多普勒引起的密集干涉条纹 (相干时间极短)');

%% 5. 打印关键指标
fprintf('=== 高动态信道特性统计 ===\n');
fprintf('最大多普勒频移: %.2f Hz\n', max(abs(Doppler_Freq)));
fprintf('最大多普勒变化率: %.2f Hz/s (普通PLL通常在 >50Hz/s 时失效)\n', max(abs(Doppler_Rate)));
fprintf('==========================\n');