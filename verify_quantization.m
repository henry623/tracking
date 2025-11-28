% 验证量化函数的脚本
clear all; close all;

% 创建测试信号
test_signal = [-2, -1, -0.5, 0, 0.5, 1, 2];

% 创建测试设置
simSettings.enable_quantization = true;
simSettings.quantization_bits = 2;
simSettings.quantization_type = 'uniform';

% 执行量化
quantized_result = quantizeSignal(test_signal, simSettings);

% 显示结果
fprintf('=== 量化验证结果 ===\n');
fprintf('输入信号: ');
fprintf('%.1f ', test_signal);
fprintf('\n');

fprintf('量化结果: ');
fprintf('%.3f ', quantized_result);
fprintf('\n');

% 分析电平数量
unique_levels = unique(quantized_result);
fprintf('电平数量: %d\n', length(unique_levels));
fprintf('电平值: ');
fprintf('%.3f ', unique_levels);
fprintf('\n');

% 检查是否有零值
if any(abs(unique_levels) < 1e-10)
    fprintf('⚠️  警告: 包含零值电平!\n');
else
    fprintf('✅ 无零值电平\n');
end

% 检查电平数量是否正确
expected_levels = 2^simSettings.quantization_bits;
if length(unique_levels) == expected_levels
    fprintf('✅ 电平数量正确: %d个\n', expected_levels);
else
    fprintf('❌ 电平数量错误: 期望%d个，实际%d个\n', expected_levels, length(unique_levels));
end