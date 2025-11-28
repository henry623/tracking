function simSettings = init(SNR)

simSettings.add=0;
simSettings.add2=41;
% 常规
simSettings.c = 3e8; % 光速
%simSettings.fi = 0; % 中频频率 0 3e9
simSettings.fi = 3e9;
simSettings.fc = 2e9; % 载波频率
%simSettings.bandcarr = ???; %频带频率间隔

% OFDM调制参数
simSettings.Nu = 50; % 每个频段可用的子载波数量
simSettings.NFFT = 64; % FFT数量
simSettings.fsub = 9.765625e3; % 子载波间隔
simSettings.bandcarr = 625e3;%65e4 625e3
simSettings.To = 1/simSettings.fsub; % 一个OFDM符号的时间
%disp(simSettings.To);%1.0240e-04
% 码参数
load('weil10230_signed.mat');
simSettings.code = weil10230_signed(1,:);
% simSettings.code = ones(size(weil10230_signed(1,:)));
% simSettings.code(simSettings.code==-1) = 0;
simSettings.Lc = length(simSettings.code); % 码的长度

% 仿真参数
simSettings.SNR = SNR; % 信噪比

simSettings.t_total = 20; % 仿真的时间长度

simSettings.p0 = [2500,2500,1000]; % 初始位置
simSettings.v0 = [100,0,0]*1000/3600; % 速度
simSettings.BS = simSettings.p0; % 基站位置
% simSettings.BS = [0,0,0]; % 基站位置

simSettings.famp = 4; % 采样率是码率的倍数（没有对非整数做处理）
%simSettings.famp = 4;
simSettings.numBand = 4; % 跨的频段数量
simSettings.extra = 5; % 前后额外取的量

% 量化参数
simSettings.enable_quantization = true;  % 是否启用量化
simSettings.quantization_bits = 2;       % 量化位数 (1, 2, 3, 4等)
simSettings.quantization_type = 'uniform'; % 量化类型: 'uniform' 或 'sign'

% 耦合参数
simSettings.nSymbol = ceil(simSettings.Lc/(simSettings.Nu*simSettings.numBand)); % 一个完整的码周期所需要的符号数
%disp(simSettings.nSymbol);%52
simSettings.Tp = simSettings.To*simSettings.nSymbol; % 在OFDM里传完一整个码周期所需的时间
%disp(simSettings.Tp);%0.0053
simSettings.Ts = simSettings.To/simSettings.NFFT/simSettings.numBand; % 一个数据的时间
%disp(simSettings.Ts);%4.0000e-07
simSettings.fp = 1/simSettings.Ts; % 码频率
%disp(simSettings.fp);%2500000;
simSettings.fs = simSettings.fp*simSettings.famp; % 采样频率
%simSettings.fs = simSettings.fp*2; % 采样频率
%disp(simSettings.fs);%5000000
%simSettings.dt = simSettings.nSymbol*simSettings.To*2; % 仿真的时间间隔
simSettings.dt = simSettings.nSymbol*simSettings.To;
% simSettings.dt = 0.1;
%disp(simSettings.dt);%0.0106