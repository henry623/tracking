function WeilCodeComparator(test_lengths, save_report)
% Weil码生成方法比较器 - 对比不同方法的效果
%
% 输入:
%   test_lengths - 要测试的长度数组 (可选，默认: [127, 1023, 10230])
%   save_report - 是否保存比较报告 (可选，默认: true)
%
% 输出:
%   显示详细的比较结果和推荐方案
%
% 示例:
%   WeilCodeComparator();                           % 使用默认长度
%   WeilCodeComparator([1023, 2047]);              % 自定义长度
%   WeilCodeComparator([1023], false);             % 不保存报告

if nargin < 1 || isempty(test_lengths)
    test_lengths = [127, 1023, 10230];
end

if nargin < 2
    save_report = true;
end

fprintf('=== Weil码生成方法比较器 ===\n\n');
fprintf('测试长度: ');
fprintf('%d ', test_lengths);
fprintf('\n\n');

% 存储比较结果
comparison_results = [];
method_names = {'基础优化', '最优多策略'};

for i = 1:length(test_lengths)
    N = test_lengths(i);
    fprintf('🔍 测试长度: %d\n', N);
    fprintf('%s\n', repmat('=', 1, 50));
    
    % 测试基础优化方法
    fprintf('\n--- 方法1: 基础优化 ---\n');
    try
        tic;
        WeilCodeGenerator(N, sprintf('temp_basic_%d.mat', N), 'basic');
        time_basic = toc;
        
        load(sprintf('temp_basic_%d.mat', N));
        sidelobe_basic = calculateQuickMaxSidelobe(weil_code);
        
        fprintf('✅ 基础优化完成 (%.3f秒, 旁瓣: %d)\n', time_basic, sidelobe_basic);
        
    catch ME
        fprintf('❌ 基础优化失败: %s\n', ME.message);
        time_basic = inf;
        sidelobe_basic = inf;
    end
    
    % 测试最优多策略方法
    fprintf('\n--- 方法2: 最优多策略 ---\n');
    try
        tic;
        WeilCodeGenerator(N, sprintf('temp_best_%d.mat', N), 'best');
        time_best = toc;
        
        load(sprintf('temp_best_%d.mat', N));
        sidelobe_best = calculateQuickMaxSidelobe(weil_code);
        
        fprintf('✅ 最优多策略完成 (%.3f秒, 旁瓣: %d)\n', time_best, sidelobe_best);
        
    catch ME
        fprintf('❌ 最优多策略失败: %s\n', ME.message);
        time_best = inf;
        sidelobe_best = inf;
    end
    
    % 记录结果
    result = struct();
    result.length = N;
    result.ideal_bound = sqrt(N);
    result.basic_time = time_basic;
    result.basic_sidelobe = sidelobe_basic;
    result.best_time = time_best;
    result.best_sidelobe = sidelobe_best;
    
    comparison_results = [comparison_results, result];
    
    fprintf('\n');
end

% 显示比较结果
displayComparisonResults(comparison_results);

% 生成推荐方案
generateRecommendations(comparison_results);

% 保存报告
if save_report
    saveComparisonReport(comparison_results);
end

% 清理临时文件
cleanupTempFiles(test_lengths);

fprintf('\n✅ 比较完成\n');

end

function max_sidelobe = calculateQuickMaxSidelobe(code)
% 快速计算最大旁瓣（用于比较）
N = length(code);
max_sidelobe = 0;

% 检查关键延迟点
check_points = min(50, N-1);
step = max(1, floor((N-1) / check_points));

for lag = 1:step:N-1
    shifted = circshift(code, lag);
    correlation = abs(sum(code .* shifted));
    max_sidelobe = max(max_sidelobe, correlation);
end
end

function displayComparisonResults(results)
% 显示比较结果表格
fprintf('\n=== 比较结果汇总 ===\n');
fprintf('%-8s | %-10s | %-15s | %-15s | %-10s | %-10s\n', ...
    '长度', '理想界限', '基础优化', '最优多策略', '改善率', '推荐');
fprintf('%s\n', repmat('-', 1, 85));

for i = 1:length(results)
    r = results(i);
    
    % 计算改善率
    if r.basic_sidelobe < inf && r.best_sidelobe < inf
        improvement = (r.basic_sidelobe - r.best_sidelobe) / r.basic_sidelobe * 100;
        improvement_str = sprintf('%.1f%%', improvement);
        
        % 推荐方法
        if r.best_sidelobe < r.basic_sidelobe
            recommended = '最优多策略';
        elseif r.basic_sidelobe < r.best_sidelobe
            recommended = '基础优化';
        else
            recommended = '相当';
        end
    else
        improvement_str = 'N/A';
        recommended = 'N/A';
    end
    
    % 格式化旁瓣结果
    if r.basic_sidelobe < inf
        basic_str = sprintf('%d(%.1fs)', r.basic_sidelobe, r.basic_time);
    else
        basic_str = '失败';
    end
    
    if r.best_sidelobe < inf
        best_str = sprintf('%d(%.1fs)', r.best_sidelobe, r.best_time);
    else
        best_str = '失败';
    end
    
    fprintf('%-8d | %-10.1f | %-15s | %-15s | %-10s | %-10s\n', ...
        r.length, r.ideal_bound, basic_str, best_str, improvement_str, recommended);
end
end

function generateRecommendations(results)
% 生成使用推荐
fprintf('\n=== 使用推荐 ===\n');

for i = 1:length(results)
    r = results(i);
    
    fprintf('\n📋 长度 %d:\n', r.length);
    
    if r.basic_sidelobe < inf && r.best_sidelobe < inf
        % 质量评估
        basic_quality = evaluateQuality(r.basic_sidelobe, r.ideal_bound);
        best_quality = evaluateQuality(r.best_sidelobe, r.ideal_bound);
        
        fprintf('  基础优化: 旁瓣 %d, %s\n', r.basic_sidelobe, basic_quality);
        fprintf('  最优多策略: 旁瓣 %d, %s\n', r.best_sidelobe, best_quality);
        
        % 推荐逻辑
        if r.best_sidelobe <= r.ideal_bound && r.basic_sidelobe > r.ideal_bound
            fprintf('  🎯 强烈推荐: 最优多策略 (达到理想标准)\n');
        elseif r.best_sidelobe < r.basic_sidelobe * 0.8
            fprintf('  ✅ 推荐: 最优多策略 (显著改善)\n');
        elseif r.best_time < r.basic_time * 2 && r.best_sidelobe <= r.basic_sidelobe
            fprintf('  ✅ 推荐: 最优多策略 (更好且时间可接受)\n');
        elseif r.basic_time < r.best_time * 0.5 && r.basic_sidelobe <= r.best_sidelobe * 1.2
            fprintf('  ⚡ 推荐: 基础优化 (速度优先)\n');
        else
            fprintf('  ⚖️  两种方法效果相近，可任选\n');
        end
        
    elseif r.basic_sidelobe < inf
        fprintf('  ✅ 推荐: 基础优化 (唯一可用方法)\n');
    elseif r.best_sidelobe < inf
        fprintf('  ✅ 推荐: 最优多策略 (唯一可用方法)\n');
    else
        fprintf('  ❌ 两种方法都失败，需要检查\n');
    end
end

% 总体推荐
fprintf('\n🎯 总体推荐:\n');
fprintf('  • 小长度码 (<500): 基础优化即可，速度快\n');
fprintf('  • 中长度码 (500-5000): 推荐最优多策略，效果更好\n');
fprintf('  • 大长度码 (>5000): 最优多策略，必要时可调整参数\n');
fprintf('  • 对质量要求极高: 始终使用最优多策略\n');
end

function quality_str = evaluateQuality(sidelobe, ideal_bound)
% 评估质量等级
if sidelobe <= ideal_bound
    quality_str = '优秀 ✅';
elseif sidelobe <= 2 * ideal_bound
    quality_str = '良好 ✅';
elseif sidelobe <= 3 * ideal_bound
    quality_str = '一般 ⚠️';
else
    quality_str = '较差 ❌';
end
end

function saveComparisonReport(results)
% 保存比较报告
filename = sprintf('weil_comparison_report_%s.txt', datestr(now, 'yyyymmdd_HHMMSS'));

try
    fid = fopen(filename, 'w');
    
    fprintf(fid, 'Weil码生成方法比较报告\n');
    fprintf(fid, '生成时间: %s\n\n', datestr(now));
    
    fprintf(fid, '测试结果:\n');
    fprintf(fid, '%-8s | %-10s | %-12s | %-12s | %-10s\n', ...
        '长度', '理想界限', '基础优化', '最优多策略', '改善率');
    fprintf(fid, '%s\n', repmat('-', 1, 60));
    
    for i = 1:length(results)
        r = results(i);
        
        if r.basic_sidelobe < inf && r.best_sidelobe < inf
            improvement = (r.basic_sidelobe - r.best_sidelobe) / r.basic_sidelobe * 100;
            fprintf(fid, '%-8d | %-10.1f | %-12d | %-12d | %-9.1f%%\n', ...
                r.length, r.ideal_bound, r.basic_sidelobe, r.best_sidelobe, improvement);
        else
            fprintf(fid, '%-8d | %-10.1f | %-12s | %-12s | %-10s\n', ...
                r.length, r.ideal_bound, 'N/A', 'N/A', 'N/A');
        end
    end
    
    fprintf(fid, '\n推荐使用:\n');
    fprintf(fid, '• 一般用途: 基础优化方法\n');
    fprintf(fid, '• 高质量要求: 最优多策略方法\n');
    fprintf(fid, '• 大长度码: 最优多策略方法\n');
    
    fclose(fid);
    fprintf('📄 比较报告已保存: %s\n', filename);
    
catch ME
    fprintf('⚠️  报告保存失败: %s\n', ME.message);
end
end

function cleanupTempFiles(test_lengths)
% 清理临时文件
fprintf('清理临时文件...\n');

for N = test_lengths
    temp_files = {
        sprintf('temp_basic_%d.mat', N),
        sprintf('temp_best_%d.mat', N)
    };
    
    for i = 1:length(temp_files)
        if exist(temp_files{i}, 'file')
            delete(temp_files{i});
        end
    end
end
end