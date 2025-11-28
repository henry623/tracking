function plotWeilAutocorrelation(weil_code, varargin)
% 绘制Weil码的自相关函数
% 输入:
%   weil_code - Weil码序列 (向量)
%   varargin - 可选参数:
%     'Title' - 图标题 (默认: 'Weil码自相关函数')
%     'ShowStats' - 是否显示统计信息 (默认: true)
%     'SaveFig' - 保存图像的文件名 (可选)
%     'MaxLag' - 最大延迟 (默认: 码长-1)
%
% 示例:
%   load('weil1023_signed.mat');
%   plotWeilAutocorrelation(weil_code);
%   plotWeilAutocorrelation(weil_code, 'Title', '1023长度Weil码', 'SaveFig', 'weil_autocorr.png');

% 解析输入参数
p = inputParser;
addRequired(p, 'weil_code', @(x) isnumeric(x) && isvector(x));
addParameter(p, 'Title', 'Weil码自相关函数', @ischar);
addParameter(p, 'ShowStats', true, @islogical);
addParameter(p, 'SaveFig', '', @ischar);
addParameter(p, 'MaxLag', length(weil_code)-1, @(x) isnumeric(x) && x > 0);

parse(p, weil_code, varargin{:});

weil_code = p.Results.weil_code;
plot_title = p.Results.Title;
show_stats = p.Results.ShowStats;
save_filename = p.Results.SaveFig;
max_lag = min(p.Results.MaxLag, length(weil_code)-1);

% 确保是行向量
if iscolumn(weil_code)
    weil_code = weil_code';
end

N = length(weil_code);
fprintf('计算长度为 %d 的Weil码自相关函数...\n', N);

% 计算自相关函数 (只计算0到N-1的延迟)
autocorr_values = zeros(1, N);

fprintf('计算进度: ');
for lag = 0:max_lag
    if mod(lag, max(1, floor(max_lag/10))) == 0
        fprintf('%d%% ', round(100*lag/max_lag));
    end
    
    % 计算延迟为lag的自相关
    if lag == 0
        % 零延迟：完全匹配
        autocorr_values(lag+1) = sum(weil_code .* weil_code);
    else
        % 非零延迟：循环移位
        shifted_code = circshift(weil_code, lag);
        autocorr_values(lag+1) = sum(weil_code .* shifted_code);
    end
end
fprintf('100%%\n');

% 如果max_lag < N-1，填充剩余部分
if max_lag < N-1
    for lag = max_lag+1:N-1
        shifted_code = circshift(weil_code, lag);
        autocorr_values(lag+1) = sum(weil_code .* shifted_code);
    end
end

% 创建图形
figure('Position', [100, 100, 1000, 600]);

% 绘制自相关函数
lags = 0:N-1;
stem(lags, autocorr_values, 'LineWidth', 1.5, 'MarkerSize', 4);
hold on;

% 突出显示零延迟峰值
stem(0, autocorr_values(1), 'r', 'LineWidth', 2, 'MarkerSize', 8);

% 设置图形属性
xlabel('延迟 (样本)', 'FontSize', 12);
ylabel('自相关值', 'FontSize', 12);
title(plot_title, 'FontSize', 14, 'FontWeight', 'bold');
grid on;
grid minor;

% 设置坐标轴
xlim([-N*0.02, N*1.02]);
y_range = max(abs(autocorr_values)) * 1.1;
ylim([-y_range, y_range]);

% 添加零线
line([0, N-1], [0, 0], 'Color', [0.5, 0.5, 0.5], 'LineStyle', '--');

% 计算并显示统计信息
if show_stats
    main_peak = autocorr_values(1);
    side_lobes = autocorr_values(2:end);
    max_sidelobe = max(abs(side_lobes));
    min_sidelobe = min(side_lobes);
    max_positive_sidelobe = max(side_lobes);
    
    % 计算理想自相关特性
    ideal_peak = N;  % 对于+1/-1码
    ideal_sidelobe = 0;  % 理想情况下旁瓣为0
    
    % 在图上添加统计信息
    stats_text = {
        sprintf('码长: %d', N),
        sprintf('主峰值: %d (理想: %d)', main_peak, ideal_peak),
        sprintf('最大旁瓣: %d', max_sidelobe),
        sprintf('最小旁瓣: %d', min_sidelobe),
        sprintf('最大正旁瓣: %d', max_positive_sidelobe)
    };
    
    if max_sidelobe > 0
        pslr = 20 * log10(main_peak / max_sidelobe);
        stats_text{end+1} = sprintf('峰值旁瓣比: %.1f dB', pslr);
    end
    
    % 添加文本框
    text(0.02, 0.98, stats_text, 'Units', 'normalized', ...
         'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', ...
         'BackgroundColor', 'white', 'EdgeColor', 'black', ...
         'FontSize', 10, 'FontName', 'FixedWidth');
    
    % 在命令行输出统计信息
    fprintf('\n=== Weil码自相关统计 ===\n');
    for i = 1:length(stats_text)
        fprintf('%s\n', stats_text{i});
    end
    
    % 分析旁瓣分布
    fprintf('\n=== 旁瓣分析 ===\n');
    unique_sidelobes = unique(side_lobes);
    fprintf('不同旁瓣值: ');
    for val = unique_sidelobes
        count = sum(side_lobes == val);
        fprintf('%d(%d次) ', val, count);
    end
    fprintf('\n');
    
    % 理想性评估
    if max_sidelobe <= 1
        fprintf('✅ 优秀的自相关特性 (最大旁瓣 ≤ 1)\n');
    elseif max_sidelobe <= sqrt(N)
        fprintf('✅ 良好的自相关特性 (最大旁瓣 ≤ √N = %.1f)\n', sqrt(N));
    else
        fprintf('⚠️  自相关特性需要改善 (最大旁瓣 > √N)\n');
    end
end

% 保存图像
if ~isempty(save_filename)
    saveas(gcf, save_filename);
    fprintf('图像已保存到: %s\n', save_filename);
end

% 添加图例
legend({'自相关值', '主峰 (零延迟)'}, 'Location', 'best');

hold off;

end