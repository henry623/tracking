% 测试量化功能的脚本
clear all; close all;

% 创建测试信号
t = 0:0.001:1;
test_signal = sin(2*pi*10*t) + 0.5*sin(2*pi*30*t);
complex_test = test_signal + 1j*cos(2*pi*15*t);

% 测试不同的量化设置
quantization_configs = {
    struct('enable_quantization', false, 'quantization_bits', 2, 'quantization_type', 'uniform'),
    struct('enable_quantization', true, 'quantization_bits', 1, 'quantization_type', 'sign'),
    struct('enable_quantization', true, 'quantization_bits', 2, 'quantization_type', 'uniform'),
    struct('enable_quantization', true, 'quantization_bits', 3, 'quantization_type', 'uniform'),
    struct('enable_quantization', true, 'quantization_bits', 4, 'quantization_type', 'uniform')
};

config_names = {'无量化', '1-bit符号', '2-bit均匀', '3-bit均匀', '4-bit均匀'};

% 创建图形
figure('Position', [100, 100, 1200, 800]);

% 测试实数信号
subplot(2,3,1);
plot(t(1:100), test_signal(1:100), 'b-', 'LineWidth', 2);
title('原始实数信号');
xlabel('时间 (s)');
ylabel('幅度');
grid on;

% 测试不同量化方式
for i = 2:length(quantization_configs)
    config = quantization_configs{i};
    quantized = quantizeSignal(test_signal, config);
    
    subplot(2,3,i);
    plot(t(1:100), test_signal(1:100), 'b--', 'LineWidth', 1, 'DisplayName', '原始');
    hold on;
    plot(t(1:100), quantized(1:100), 'r-', 'LineWidth', 2, 'DisplayName', '量化后');
    title(sprintf('%s量化', config_names{i}));
    xlabel('时间 (s)');
    ylabel('幅度');
    legend('show');
    grid on;
    hold off;
end

% 测试复数信号量化
subplot(2,3,6);
config = quantization_configs{3}; % 2-bit均匀量化
quantized_complex = quantizeSignal(complex_test, config);

plot(real(complex_test(1:100)), imag(complex_test(1:100)), 'bo', 'MarkerSize', 4, 'DisplayName', '原始');
hold on;
plot(real(quantized_complex(1:100)), imag(quantized_complex(1:100)), 'rx', 'MarkerSize', 6, 'DisplayName', '量化后');
title('复数信号量化 (I/Q图)');
xlabel('I (实部)');
ylabel('Q (虚部)');
legend('show');
grid on;
axis equal;
hold off;

sgtitle('信号量化测试结果');

% 计算量化误差
fprintf('=== 量化性能分析 ===\n');
for i = 2:length(quantization_configs)
    config = quantization_configs{i};
    quantized = quantizeSignal(test_signal, config);
    
    % 计算均方误差
    mse = mean((test_signal - quantized).^2);
    snr_loss = 10*log10(var(test_signal)/mse);
    
    fprintf('%s: MSE = %.6f, SNR损失 = %.2f dB\n', ...
        config_names{i}, mse, -snr_loss);
end