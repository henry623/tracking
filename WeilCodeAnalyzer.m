function WeilCodeAnalyzer(weil_code, varargin)
% Weil码自相关分析器 - 专业的自相关特性分析和可视化
%
% 输入:
%   weil_code - Weil码序列 (向量) 或 .mat文件路径
%   varargin - 可选参数:
%     'Title' - 图标题 (默认: 'Weil码自相关函数')
%     'MaxLag' - 最大延迟 (默认: 码长-1，大码建议设置较小值)
%     'SaveFig' - 保存图像的文件名 (可选)
%     'ShowStats' - 是否显示详细统计 (默认: true)
%
% 输出:
%   显示自相关图形和详细统计信息
%
% 示例:
%   WeilCodeAnalyzer('weil1023_optimized.mat');                    % 分析文件
%   WeilCodeAnalyzer(weil_code);                                   % 分析变量
%   WeilCodeAnalyzer(weil_code, 'MaxLag', 200, 'SaveFig', 'result.png');

% 解析输入参数
p = inputParser;
addRequired(p, 'weil_code');
addParameter(p, 'Title', 'Weil码自相关函数', @ischar);
addParameter(p, 'MaxLag', [], @(x) isnumeric(x) && x > 0);
addParameter(p, 'SaveFig', '', @ischar);
addParameter(p, 'ShowStats', true, @islogical);

parse(p, weil_code, varargin{:});

% 加载或处理输入数据
if ischar(weil_code)
    % 输入是文件路径
    fprintf('加载文件: %s\n', weil_code);
    if ~exist(weil_code, 'file')
        error('文件不存在: %s', weil_code);
    end
    
    data = load(weil_code);
    if isfield(data, 'weil_code')
        code = data.weil_code;
    else
        % 尝试其他可能的变量名
        fields = fieldnames(data);
        if ~isempty(fields)
            code = data.(fields{1});
            fprintf('使用变量: %s\n', fields{1});
        else
            error('文件中未找到有效的Weil码数据');
        end
    end
else
    % 输入是变量
    code = weil_code;
end

% 确保是行向量
if iscolumn(code)
    code = code';
end

% 如果是矩阵，取第一行
if size(code, 1) > 1
    fprintf('检测到矩阵数据，使用第一行 (大小: %s)\n', mat2str(size(code)));
    code = code(1, :);
end

N = length(code);
fprintf('分析长度为 %d 的Weil码...\n', N);

% 设置最大延迟
if isempty(p.Results.MaxLag)
    if N > 2000
        max_lag = min(500, N-1);  % 大码限制延迟范围
        fprintf('大长度码，限制分析延迟到 %d\n', max_lag);
    else
        max_lag = N-1;
    end
else
    max_lag = min(p.Results.MaxLag, N-1);
end

% 计算自相关函数
fprintf('计算自相关函数 (延迟 0 到 %d)...\n', max_lag);
autocorr_values = calculateAutocorrelation(code, max_lag);

% 绘制结果
plotAutocorrelation(autocorr_values, max_lag, p.Results.Title, p.Results.SaveFig);

% 显示统计信息
if p.Results.ShowStats
    analyzeStatistics(code, autocorr_values, N);
end

fprintf('✅ 分析完成\n');

end

function autocorr_values = calculateAutocorrelation(code, max_lag)
% 计算自相关函数
N = length(code);
autocorr_values = zeros(1, max_lag + 1);

fprintf('计算进度: ');
progress_points = 10;
progress_step = max(1, floor(max_lag / progress_points));

for lag = 0:max_lag
    if mod(lag, progress_step) == 0
        fprintf('%d%% ', round(100*lag/max_lag));
    end
    
    if lag == 0
        % 零延迟：完全匹配
        autocorr_values(lag+1) = sum(code .* code);
    else
        % 非零延迟：循环移位
        shifted_code = circshift(code, lag);
        autocorr_values(lag+1) = sum(code .* shifted_code);
    end
end
fprintf('100%%\n');
end

function plotAutocorrelation(autocorr_values, max_lag, plot_title, save_filename)
% 绘制自相关函数
figure('Position', [100, 100, 1200, 700]);

% 主图
subplot(2, 1, 1);
lags = 0:max_lag;
stem(lags, autocorr_values, 'LineWidth', 1.2, 'MarkerSize', 3);
hold on;

% 突出显示零延迟峰值
stem(0, autocorr_values(1), 'r', 'LineWidth', 2, 'MarkerSize', 6);

xlabel('延迟 (样本)', 'FontSize', 12);
ylabel('自相关值', 'FontSize', 12);
title(plot_title, 'FontSize', 14, 'FontWeight', 'bold');
grid on;
grid minor;

% 设置坐标轴
xlim([-max_lag*0.02, max_lag*1.02]);
y_range = max(abs(autocorr_values)) * 1.1;
ylim([-y_range, y_range]);

% 添加零线
line([0, max_lag], [0, 0], 'Color', [0.5, 0.5, 0.5], 'LineStyle', '--');

% 添加图例
legend({'自相关值', '主峰 (零延迟)'}, 'Location', 'best');

% 子图：旁瓣分布直方图
subplot(2, 1, 2);
side_lobes = autocorr_values(2:end);  % 排除主峰
if ~isempty(side_lobes)
    histogram(side_lobes, min(50, length(unique(side_lobes))), 'FaceColor', [0.3, 0.6, 0.9]);
    xlabel('旁瓣值', 'FontSize', 12);
    ylabel('频次', 'FontSize', 12);
    title('旁瓣分布直方图', 'FontSize', 12);
    grid on;
end

% 保存图像
if ~isempty(save_filename)
    saveas(gcf, save_filename);
    fprintf('图像已保存到: %s\n', save_filename);
end
end

function analyzeStatistics(code, autocorr_values, N)
% 详细统计分析
fprintf('\n=== 详细统计分析 ===\n');

% 基本信息
fprintf('码长: %d\n', N);
fprintf('码值范围: [%d, %d]\n', min(code), max(code));

% 自相关统计
main_peak = autocorr_values(1);
side_lobes = autocorr_values(2:end);

if ~isempty(side_lobes)
    max_sidelobe = max(abs(side_lobes));
    min_sidelobe = min(side_lobes);
    max_positive_sidelobe = max(side_lobes);
    mean_sidelobe = mean(abs(side_lobes));
    std_sidelobe = std(side_lobes);
    
    fprintf('\n--- 自相关特性 ---\n');
    fprintf('主峰值: %d\n', main_peak);
    fprintf('最大旁瓣: %d\n', max_sidelobe);
    fprintf('最小旁瓣: %d\n', min_sidelobe);
    fprintf('最大正旁瓣: %d\n', max_positive_sidelobe);
    fprintf('平均旁瓣幅度: %.2f\n', mean_sidelobe);
    fprintf('旁瓣标准差: %.2f\n', std_sidelobe);
    
    % 性能指标
    fprintf('\n--- 性能指标 ---\n');
    sidelobe_ratio = max_sidelobe / main_peak;
    fprintf('旁瓣比例: %.2f%% \n', 100 * sidelobe_ratio);
    
    if max_sidelobe > 0
        pslr = 20 * log10(main_peak / max_sidelobe);
        fprintf('峰值旁瓣比: %.1f dB\n', pslr);
    end
    
    % 理想性评估
    fprintf('\n--- 质量评估 ---\n');
    ideal_bound = sqrt(N);
    fprintf('理想界限: √N = %.1f\n', ideal_bound);
    fprintf('实际最大旁瓣: %d\n', max_sidelobe);
    fprintf('超出倍数: %.2f\n', max_sidelobe / ideal_bound);
    
    if max_sidelobe <= ideal_bound
        rating = '优秀';
        symbol = '✅';
    elseif max_sidelobe <= 2 * ideal_bound
        rating = '良好';
        symbol = '✅';
    elseif max_sidelobe <= 3 * ideal_bound
        rating = '一般';
        symbol = '⚠️ ';
    else
        rating = '需要改善';
        symbol = '❌';
    end
    
    fprintf('%s 质量评级: %s\n', symbol, rating);
    
    % 旁瓣分布分析
    fprintf('\n--- 旁瓣分布 ---\n');
    unique_sidelobes = unique(side_lobes);
    fprintf('不同旁瓣值个数: %d\n', length(unique_sidelobes));
    
    % 显示主要旁瓣值
    fprintf('主要旁瓣值: ');
    [counts, values] = hist(side_lobes, unique_sidelobes);
    [~, idx] = sort(counts, 'descend');
    
    display_count = min(8, length(values));
    for i = 1:display_count
        val_idx = idx(i);
        fprintf('%d(%d次) ', values(val_idx), counts(val_idx));
    end
    fprintf('\n');
    
    % 对称性分析
    positive_count = sum(side_lobes > 0);
    negative_count = sum(side_lobes < 0);
    zero_count = sum(side_lobes == 0);
    
    fprintf('\n--- 对称性分析 ---\n');
    fprintf('正旁瓣: %d个 (%.1f%%)\n', positive_count, 100*positive_count/length(side_lobes));
    fprintf('负旁瓣: %d个 (%.1f%%)\n', negative_count, 100*negative_count/length(side_lobes));
    fprintf('零旁瓣: %d个 (%.1f%%)\n', zero_count, 100*zero_count/length(side_lobes));
    
else
    fprintf('⚠️  无旁瓣数据可分析\n');
end

% 码的基本特性
fprintf('\n--- 码特性 ---\n');
ones_count = sum(code == 1);
minus_ones_count = sum(code == -1);
zeros_count = sum(code == 0);

fprintf('+1的个数: %d (%.1f%%)\n', ones_count, 100*ones_count/N);
fprintf('-1的个数: %d (%.1f%%)\n', minus_ones_count, 100*minus_ones_count/N);
if zeros_count > 0
    fprintf(' 0的个数: %d (%.1f%%)\n', zeros_count, 100*zeros_count/N);
end

balance = abs(ones_count - minus_ones_count);
fprintf('平衡性: %d (差值，越小越好)\n', balance);

if balance <= 1
    fprintf('✅ 平衡性优秀\n');
elseif balance <= N/100
    fprintf('✅ 平衡性良好\n');
else
    fprintf('⚠️  平衡性一般\n');
end
end