% 5月对跟踪代码的修改
clear all; close all;

% 读取参数
SNR = -10;
simSettings = init(SNR); % 设置参数
flag = 1; % 要不要重新生成
flag2 = 1; %是否加冗余码

[resourceGrid, rawSignal] = generateCrossOFDM(simSettings); % 资源网格，行是时间，列是频率




% % 创建一个新的figure
% figure;
% 
% % 设置要绘制的分块数
% num_rows = 1; % 你可以根据需要调整行数
% num_cols = 3; % 你可以根据需要调整列数
% 
% % 计算每一行与其它行的相关系数
% for i = 1:num_rows
%     for j = 1:num_cols
%         % 计算行i和行j的相关系数
%         [correlation,lags] = xcorr(rawSignal(i,:), rawSignal(j+1,:));
%         
%         % 选择绘图位置
%         subplot(num_rows, num_cols, (i-1)*num_cols + j);
%         
%         % 绘制相关系数的图形
%         plot(abs(correlation));
%         
%         % 设置图题和坐标轴标签
%         title(['Correlation between row ' num2str(i) ' and row ' num2str(j+1)]);
%         xlabel('Column Index');
%         ylabel('Correlation Coefficient');
%         
%         % 这里可以做进一步的格式化，例如调整图的范围、添加网格等
%     end
% end
% 
% % 使题注更加清晰
% sgtitle('Correlation between Rows in the Data Matrix');


yr0 = real(rawSignal); % 实部信号
%disp(size(yr0,2));%3328
%disp(size(yr0,1));%4
yi0 = imag(rawSignal); % 虚部信号

yr0=interpo(yr0,simSettings.famp); % 实部时域采样结果
%disp(size(yr0,2));%6656
%disp(size(yr0,1));%4
yi0=interpo(yi0,simSettings.famp); % 虚部时域采样结果


yr0 = [yr0(:,end-simSettings.extra*simSettings.famp+1:end) yr0 yr0(:,1:1+simSettings.extra*simSettings.famp)];
%disp(size(yr0,2));%6677
%disp(size(yr0,1));%4
yi0 = [yi0(:,end-simSettings.extra*simSettings.famp+1:end) yi0 yi0(:,1:1+simSettings.extra*simSettings.famp)];

%yr0 = [yr0(:,end-simSettings.add2*simSettings.famp+1:end) yr0 yr0(:,1:1+simSettings.add2*simSettings.famp-1)];
%disp(size(yr0,2));%10230
%disp(size(yr0,1));%4
%yi0 = [yi0(:,end-simSettings.add2*simSettings.famp+1:end) yi0 yi0(:,1:1+simSettings.add2*simSettings.famp-1)];
if flag==1
    for bandID=1:simSettings.numBand
        yr = yr0(bandID,:);%6677
        yi = yi0(bandID,:);%6677
        record_E(:,:,bandID) = generateSignal(simSettings, yr, yi,bandID);
        %record_E(:,:,bandID) = generateSignal(simSettings, yr, yi);
    end
    filenm1 = ['output/signal_SNR'  num2str(SNR) '.mat' ];
    save(filenm1,'record_E','-v7.3');
else
    load(['output/signal_SNR'  num2str(SNR) '.mat' ]);
end

output = track(simSettings, yr0, yi0);
savenm=['output/tracked_SNR'  num2str(SNR) '.mat'];
save(savenm,'output','-v7.3');

load("output/tracked_SNRinf.mat");
codePhase0 = output.OutCodePhase;
carrPhase0 = output.OutCarrPhase;
codeFreq0 = output.OutCodeFreq;

loadnm = ['output/tracked_SNR'  num2str(SNR) '.mat' ];
load(loadnm);
codePhase = output.OutCodePhase;
carrPhase = output.OutCarrPhase;
codeFreq = output.OutCodeFreq;
I_E = output.I_E;
Q_E = output.Q_E;
I_P = output.I_P;
Q_P = output.Q_P;
I_L = output.I_L;
Q_L = output.Q_L;



% 计算各通道的幅度：sqrt(I² + Q²)
Amp_E = sqrt(I_E.^2 + Q_E.^2); % 早（Early）通道幅度
Amp_P = sqrt(I_P.^2 + Q_P.^2); % 准时（Prompt）通道幅度
Amp_L = sqrt(I_L.^2 + Q_L.^2); % 晚（Late）通道幅度

% 创建时间轴（假设数据为时间序列，若无时间信息可用样本索引代替）
num_samples = length(Amp_E);% 获取数据长度
%disp(num_samples);%1785
t = 1:num_samples;             % 样本索引

% 创建一个新的图形窗口，背景颜色为白色
figure('Color', 'w');

plot(t,I_P);

% 设置横坐标标签
xlabel('t');

% 设置纵坐标标签
ylabel('I prompt');

% 设置图形标题
title('Bits of the navigation message');



% 若已知采样率，可生成实际时间轴，例如：
% fs = 1000;                   % 假设采样率1kHz
% t = (0:num_samples-1)/fs;    % 时间向量（单位：秒）
% 创建一个新的图形窗口，背景颜色为白色
figure('Color', 'w');

% 绘制 I_P 和 Q_P 的散点图
plot(I_P, Q_P, '.');  % 使用 '.' 来绘制点的散点图

% 设置横坐标标签
xlabel('I prompt');

% 设置纵坐标标签
ylabel('Q prompt');

% 设置图形标题
title('Discrete-Time Scatter Plot');

axis equal;


% 创建新图形窗口
figure('Color', 'w');            % 白色背景窗口
hold on;                         % 保持绘图状态

% 绘制三条通道幅度曲线
plot(t , Amp_E, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Early');
plot(t , Amp_P, 'g-', 'LineWidth', 1.5, 'DisplayName', 'Prompt');
plot(t , Amp_L, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Late');

% 添加图形标注
clear grid;                      % 清除grid变量定义
grid on;                         % 显示网格
xlabel('Sample Index');          % 横轴标签
ylabel('Amplitude');             % 纵轴标签
title('corelation');             % 图形标题（按需求保留拼写）
legend('show', 'Location', 'best'); % 显示图例（自动选择最佳位置）

hold off;                        % 释放绘图状态
figure();
c = simSettings.c;
Ts = simSettings.Ts;

diff = codePhase-codePhase0;
diff = diff(1:end);
plot(diff);
figure();
plot(codeFreq-simSettings.fp,'r-', 'LineWidth', 1.5, 'DisplayName', num2str(SNR)); 
hold on; 
plot(codeFreq0-simSettings.fp,'b-', 'LineWidth', 1.5, 'DisplayName', 'inf');
legend('show', 'Location', 'best'); % 显示图例（自动选择最佳位置）
rmse_codePhase = sqrt(sum(diff.^2)/size(diff,2))
rmse_codePhase_dis = Ts*c*sqrt(sum(diff.^2)/size(diff,2))