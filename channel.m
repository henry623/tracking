clear; clc; close all;

%% 1. 系统参数设置
fc = 1e9;               % 载波频率 1 GHz (L-band)
c = 3e8;                % 光速
lambda = c / fc;        % 波长
fs = 10e6;              % 采样率 10 MHz (模拟宽带信号)
Ts = 1/fs;

% 仿真时间设置 (足够长以观察多普勒变化)
total_time = 2.0;       % 模拟时长 2秒
dt = 1e-3;              % 轨迹更新的时间步长 (1ms)
t_axis = 0:dt:total_time;
n_steps = length(t_axis);

%% 2. 几何场景构建 (GBSM)
% 地面站 (GS) 位置 [x, y, z]
pos_gs = [0, 0, 0]; 

% 初始飞机 (AC) 状态
% 假设飞机在距离基站 5km 处，高度 3km
pos_ac_init = [-5000, 2000, 3000]; 
v_speed = 300;          % 速度 300 m/s
% 初始速度矢量 (沿X轴正向)
vel_ac_init = [v_speed, 0, 0]; 

% 稀疏多径设置 (Sparse Multipath)
% 设置2个地面强反射点 (模拟建筑或山体)
% 散射点位置设计为产生几百纳秒的时延
scatterers = [
    -2000, 1000, 0;   % 散射点 1
     1000, -1500, 0   % 散射点 2
];
n_paths = size(scatterers, 1) + 1; % +1 是 LoS 路径

%% 3. 运动轨迹生成 (模拟机动/非平稳性)
% 引入加速度模拟 "转弯" (Turning)，导致多普勒率变化
pos_ac = zeros(n_steps, 3);
vel_ac = zeros(n_steps, 3);
current_pos = pos_ac_init;
current_vel = vel_ac_init;

% 向心加速度 (模拟转弯)
acc_turn = [0, 20, 0]; % Y轴方向施加加速度

for k = 1:n_steps
    pos_ac(k, :) = current_pos;
    vel_ac(k, :) = current_vel;
    
    % 更新位置和速度
    current_pos = current_pos + current_vel * dt;
    current_vel = current_vel + acc_turn * dt; % 速度方向改变
    
    % 保持速率恒定为 300m/s (只改变方向，模拟理想转弯)
    current_speed = norm(current_vel);
    current_vel = current_vel / current_speed * v_speed; 
end

%% 4. 信道参数计算 (Core GBSM Logic)
% 预分配数组
delays = zeros(n_steps, n_paths);    % 时延
dopplers = zeros(n_steps, n_paths);  % 多普勒频移
gains = zeros(n_steps, n_paths);     % 路径增益 (包含大尺度衰落)

% 莱斯因子 (K-factor) - LoS能量远大于NLoS
K_factor_dB = 15; 
K = 10^(K_factor_dB/10);
P_total = 1; % 归一化总功率
P_los = P_total * K / (K + 1);
P_nlos = P_total / (K + 1) / size(scatterers,1); % 均分剩余功率给散射径

for k = 1:n_steps
    % --- Path 1: LoS ---
    vec_los = pos_ac(k,:) - pos_gs; % 指向飞机的矢量
    dist_los = norm(vec_los);
    
    % 延时 tau = d / c
    delays(k, 1) = dist_los / c;
    
    % 多普勒 fd = (v . k) / lambda
    % k_unit 是波传播方向单位矢量 (GS -> AC)
    k_unit = vec_los / dist_los;
    % 注意：如果飞机远离基站，多普勒为负；接近为正
    % 此处公式取决于定义，这里假设多普勒频移定义为接收频率增加量
    % fd = - (v_ac dot k_unit) / lambda (若AC是接收机)
    dopplers(k, 1) = -dot(vel_ac(k,:), k_unit) / lambda;
    
    gains(k, 1) = sqrt(P_los); % 简化的大尺度衰落，仅保留相对功率关系
    
    % --- Path 2...N: Reflection (NLoS) ---
    for p = 1:size(scatterers, 1)
        pos_scat = scatterers(p, :);
        
        % 路径: GS -> Scatterer -> AC
        dist_leg1 = norm(pos_scat - pos_gs);        % GS到散射点 (固定)
        vec_leg2 = pos_ac(k,:) - pos_scat;          % 散射点到飞机
        dist_leg2 = norm(vec_leg2);
        
        total_dist = dist_leg1 + dist_leg2;
        delays(k, p+1) = total_dist / c;
        
        % NLoS的多普勒主要由 Leg2 (散射点到飞机) 决定
        k_unit_nlos = vec_leg2 / dist_leg2;
        dopplers(k, p+1) = -dot(vel_ac(k,:), k_unit_nlos) / lambda;
        
        gains(k, p+1) = sqrt(P_nlos); 
    end
end

%% 5. 绘图与可视化

figure('Position', [100, 100, 1000, 700]);

% 图 1: 3D 动态场景
subplot(2, 2, 1);
plot3(pos_gs(1), pos_gs(2), pos_gs(3), 'k^', 'MarkerSize', 10, 'LineWidth', 2); hold on;
plot3(scatterers(:,1), scatterers(:,2), scatterers(:,3), 'bo', 'MarkerSize', 8, 'LineWidth', 2);
plot3(pos_ac(:,1), pos_ac(:,2), pos_ac(:,3), 'r-', 'LineWidth', 1.5);
grid on; axis equal;
title('A2G 几何场景 (En-Route Turn)');
legend('Ground Station', 'Scatterers', 'Aircraft Trajectory');
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
view(3);

% 图 2: 多普勒频移随时间变化 (证明非平稳性)
subplot(2, 2, 2);
plot(t_axis, dopplers(:,1), 'r', 'LineWidth', 1.5); hold on;
plot(t_axis, dopplers(:,2:end), 'b--', 'LineWidth', 1);
grid on;
title(['多普勒频移轨迹 (v=' num2str(v_speed) 'm/s, fc=' num2str(fc/1e9) 'GHz)']);
xlabel('Time (s)'); ylabel('Doppler Shift (Hz)');
legend('LoS Path', 'NLoS Paths');
% 标注多普勒变化率
d_doppler = diff(dopplers(:,1)) ./ dt;
text(0.5, mean(dopplers(:,1)), ['Max Doppler Rate \approx ' num2str(max(abs(d_doppler)), '%.1f') ' Hz/s']);

% 图 3: 相对时延 (相对于LoS)
subplot(2, 2, 3);
delay_excess = (delays(:,2:end) - delays(:,1)) * 1e9; % 转为 ns
plot(t_axis, delay_excess, 'LineWidth', 1.5);
grid on;
title('NLoS 相对过量时延 (Excess Delay)');
xlabel('Time (s)'); ylabel('Delay (ns)');
legend('Path 2 (Scat 1)', 'Path 3 (Scat 2)');

% 图 4: 信道时变冲激响应 (CIR) 幅度快照
subplot(2, 2, 4);
% 选取中间时刻的快照
idx_snap = round(n_steps/2);
stem([0, delay_excess(idx_snap,:)], [gains(idx_snap,1), gains(idx_snap,2:end)], ...
    'filled', 'LineWidth', 2);
grid on;
title(['CIR 快照 (t = ' num2str(t_axis(idx_snap)) 's)']);
xlabel('Excess Delay (ns)'); ylabel('Magnitude');
xlim([-100, max(max(delay_excess))+100]);
text(0, gains(idx_snap,1), ['  LoS (K=' num2str(K_factor_dB) 'dB)']);