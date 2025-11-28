function quantized_signal = quantizeSignal(signal, simSettings)
% 信号量化函数
% 输入:
%   signal - 输入信号 (可以是复数)
%   simSettings - 仿真设置参数
% 输出:
%   quantized_signal - 量化后的信号

if ~simSettings.enable_quantization
    % 如果未启用量化，直接返回原信号
    quantized_signal = signal;
    return;
end

num_bits = simSettings.quantization_bits;
quant_type = simSettings.quantization_type;

% 分别处理实部和虚部
if isreal(signal)
    % 实数信号
    quantized_signal = quantize_real_signal(signal, num_bits, quant_type);
else
    % 复数信号
    real_part = real(signal);
    imag_part = imag(signal);
    
    quantized_real = quantize_real_signal(real_part, num_bits, quant_type);
    quantized_imag = quantize_real_signal(imag_part, num_bits, quant_type);
    
    quantized_signal = quantized_real + 1j * quantized_imag;
end

end

function quantized = quantize_real_signal(signal, num_bits, quant_type)
% 量化实数信号的内部函数

switch quant_type
    case 'sign'
        % 符号量化 (1-bit)
        quantized = sign(signal);
        quantized(quantized == 0) = 1; % 处理零值
        
    case 'uniform'
        % 严格的均匀量化
        if num_bits == 1
            % 1-bit符号量化
            quantized = sign(signal);
            quantized(quantized == 0) = 1;
        else
            % 严格的多bit均匀量化
            quantized = strict_uniform_quantize(signal, num_bits);
        end
        
    otherwise
        error('不支持的量化类型: %s', quant_type);
end

end

function quantized = strict_uniform_quantize(signal, num_bits)
% 简化的严格均匀量化函数 - 统一处理所有位数

% 计算信号的动态范围
max_val = max(abs(signal(:)));
if max_val == 0
    quantized = signal;
    return;
end

% 生成量化电平 - 统一算法
num_levels = 2^num_bits;
half_levels = num_levels / 2;

% 生成对称电平：{-3, -1, +1, +3} for 2-bit, {-7,-5,-3,-1,+1,+3,+5,+7} for 3-bit
positive_levels = (1:half_levels) * 2 - 1;  % [1, 3] or [1, 3, 5, 7]
negative_levels = -positive_levels(end:-1:1); % [-3, -1] or [-7, -5, -3, -1]
levels = [negative_levels, positive_levels];  % [-3, -1, 1, 3] or [-7,-5,-3,-1,1,3,5,7]

% 归一化到信号范围
levels = levels * (max_val / max(abs(levels)));

% 执行量化 - 统一的最近邻算法
signal_vec = signal(:);
quantized_vec = zeros(size(signal_vec));

for i = 1:length(signal_vec)
    [~, idx] = min(abs(signal_vec(i) - levels));
    quantized_vec(i) = levels(idx);
end

quantized = reshape(quantized_vec, size(signal));

end