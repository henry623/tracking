function x=interpo(x_in,amp)
x_in=[x_in, x_in(:,1)];
l0=size(x_in,2);
l1=(l0-1)*amp;
x=zeros(size(x_in,1),l1);
for j=1:size(x_in,1)
   x0=x_in(j,:);
   for i=1:l0-1
       x(j,1+(i-1)*amp:i*amp)=(x0(i+1)-x0(i))/amp*[0:amp-1]+x0(i);
   end
end

% function x=interpo(x_in,amp)
% % 参数说明：
% % x_in - 输入信号矩阵（4行3328列）
% % amp  - 插值倍数（当前为3）
% 
% x_in = [x_in, x_in(:,1)];      % 循环扩展首列
% l0 = size(x_in,2);             % 扩展后列数=3329
% l1 = (l0-1)*amp;               % 基础插值长度=3328*3=9984
% target_length = 10230;         % 目标总长度
% pad_length = target_length - l1; % 需要补零数=246
% 
% x = zeros(size(x_in,1), l1);   % 初始化插值矩阵（4×9984）
% 
% % 执行线性插值
% for j=1:size(x_in,1)
%     x0 = x_in(j,:);
%     for i=1:l0-1
%         start_idx = 1 + (i-1)*amp;
%         end_idx = i*amp;
%         x(j,start_idx:end_idx) = (x0(i+1)-x0(i))/amp*[0:amp-1] + x0(i);
%     end
% end
% 
% % 在行末补零到目标长度
% x = [x, zeros(size(x,1), pad_length)]; % 最终输出4×10230
% 
% end

% function x = interpo(x_in, amp)
% % 参数说明：
% % x_in - 输入信号矩阵（4行3328列）
% % amp  - 插值倍数（当前为3）

% x_in = [x_in, x_in(:,1)];      % 循环扩展首列保证连续性
% l0 = size(x_in,2);             % 扩展后列数=3329
% l1 = (l0-1)*amp;               % 基础插值长度=3328*3=9984
% target_length = 10230;         % 目标总长度
% pad_total = target_length - l1;% 需要插入的零总数=246

% % 生成插值后的基础数据
% x_interp = zeros(size(x_in,1), l1);
% for j = 1:size(x_in,1)
%     x0 = x_in(j,:);
%     for i = 1:l0-1
%         start_idx = 1 + (i-1)*amp;
%         end_idx = i*amp;
%         x_interp(j, start_idx:end_idx) = (x0(i+1)-x0(i))/amp*[0:amp-1]+x0(i);
%     end
% end

% % 计算均匀插入零的位置
% insert_interval = floor(l1 / (pad_total + 1)); % 插入间隔
% insert_pos = round(insert_interval/2 : insert_interval : l1); % 中心对齐插入
% insert_pos = insert_pos(1:pad_total);          % 截取所需插入点数

% % 初始化输出矩阵并插入零
% x = zeros(size(x_interp,1), target_length);
% for j = 1:size(x_interp,1)
%     % 创建插入掩码
%     mask = true(1, target_length);
%     mask(insert_pos) = false;

%     % 填充数据
%     x(j, mask) = x_interp(j, 1:sum(mask));
% end

% end
