function WeilCodeGenerator(N, filename, method)
% 统一的Weil码生成器 - 支持多种优化方法
%
% 输入:
%   N - 码长
%   filename - 保存文件名 (可选，默认为weilN_optimized.mat)
%   method - 生成方法 (可选，默认为'best')
%            'basic' - 基础优化方法
%            'best'  - 最优多策略方法
%
% 输出:
%   生成weilN_optimized.mat文件，包含变量weil_code
%
% 示例:
%   WeilCodeGenerator(1023);                    % 使用最优方法
%   WeilCodeGenerator(1023, [], 'basic');       % 使用基础方法
%   WeilCodeGenerator(10230, 'my_weil.mat');    % 自定义文件名

if nargin < 2 || isempty(filename)
    filename = sprintf('weil%d_optimized.mat', N);
end

if nargin < 3
    method = 'best';
end

fprintf('=== Weil码生成器 ===\n');
fprintf('码长: %d\n', N);
fprintf('方法: %s\n', method);
fprintf('文件: %s\n\n', filename);

switch lower(method)
    case 'basic'
        weil_code = generateBasicOptimized(N);
    case 'best'
        weil_code = generateBestOptimized(N);
    otherwise
        error('不支持的方法: %s。请使用 ''basic'' 或 ''best''', method);
end

% 转换为+1/-1格式
if max(weil_code) <= 1 && min(weil_code) >= 0
    weil_code = 2 * weil_code - 1;
end

% 保存文件
save(filename, 'weil_code');

% 分析结果
analyzeWeilCode(weil_code, N, method);

fprintf('\n✅ Weil码已保存到: %s\n', filename);

end

%% ========== 基础优化方法 ==========
function weil_code = generateBasicOptimized(N)
fprintf('使用基础优化方法...\n');

if isprime(N)
    fprintf('素数长度，使用经典Weil码\n');
    weil_code = generateClassicWeil(N);
else
    fprintf('合数长度，使用素数扩展优化\n');
    closest_prime = findClosestPrime(N);
    fprintf('基于素数: %d\n', closest_prime);
    
    base_code = generateClassicWeil(closest_prime);
    
    if closest_prime > N
        weil_code = base_code(1:N);
    else
        weil_code = extendCode(base_code, N);
    end
    
    % 局部优化
    weil_code = localOptimize(weil_code, 100);
end
end

%% ========== 最优多策略方法 ==========
function weil_code = generateBestOptimized(N)
fprintf('使用最优多策略方法...\n');

best_code = [];
best_sidelobe = inf;
best_method_name = '';

% 方法1: 素数优化
try
    fprintf('  尝试素数优化...\n');
    code1 = generateBasicOptimized(N);
    sidelobe1 = calculateMaxSidelobe(code1);
    fprintf('    最大旁瓣: %d\n', sidelobe1);
    
    if sidelobe1 < best_sidelobe
        best_code = code1;
        best_sidelobe = sidelobe1;
        best_method_name = '素数优化';
    end
catch
    fprintf('    素数优化失败\n');
end

% 方法2: m序列优化
try
    fprintf('  尝试m序列优化...\n');
    code2 = generateMSequenceOptimized(N);
    sidelobe2 = calculateMaxSidelobe(code2);
    fprintf('    最大旁瓣: %d\n', sidelobe2);
    
    if sidelobe2 < best_sidelobe
        best_code = code2;
        best_sidelobe = sidelobe2;
        best_method_name = 'm序列优化';
    end
catch
    fprintf('    m序列优化失败\n');
end

% 方法3: 随机优化
try
    fprintf('  尝试随机优化...\n');
    code3 = generateRandomOptimized(N);
    sidelobe3 = calculateMaxSidelobe(code3);
    fprintf('    最大旁瓣: %d\n', sidelobe3);
    
    if sidelobe3 < best_sidelobe
        best_code = code3;
        best_sidelobe = sidelobe3;
        best_method_name = '随机优化';
    end
catch
    fprintf('    随机优化失败\n');
end

if isempty(best_code)
    error('所有优化方法都失败了');
end

fprintf('  最佳子方法: %s (旁瓣: %d)\n', best_method_name, best_sidelobe);

% 最终强化优化
fprintf('  执行强化优化...\n');
weil_code = intensiveOptimize(best_code);
final_sidelobe = calculateMaxSidelobe(weil_code);
fprintf('  强化优化: %d -> %d\n', best_sidelobe, final_sidelobe);
end

%% ========== 辅助函数 ==========
function weil_code = generateClassicWeil(p)
% 经典Weil码（仅适用于素数）
weil_code = zeros(1, p);
for i = 1:p-1
    if isQuadraticResidue(i, p)
        weil_code(i+1) = 1;
    end
end
weil_code(1) = 0;
end

function weil_code = generateMSequenceOptimized(N)
% m序列优化方法
m = ceil(log2(N+1));
m_seq = generateMSequence(m);
seq_length = length(m_seq);

if N <= seq_length
    weil_code = m_seq(1:N);
else
    repeats = ceil(N / seq_length);
    extended = repmat(m_seq, 1, repeats);
    weil_code = extended(1:N);
    
    % 添加扰动
    for i = seq_length:seq_length:N-1
        if i+1 <= N
            weil_code(i+1) = 1 - weil_code(i+1);
        end
    end
end

weil_code = localOptimize(weil_code, 50);
end

function weil_code = generateRandomOptimized(N)
% 随机优化方法
rng(N); % 确保可重复
initial_code = randi([0, 1], 1, N);
weil_code = localOptimize(initial_code, 200);
end

function optimized_code = localOptimize(code, max_iter)
% 局部搜索优化
N = length(code);
current_code = code;
current_sidelobe = calculateMaxSidelobe(current_code);

for iter = 1:max_iter
    flip_pos = randi(N);
    test_code = current_code;
    test_code(flip_pos) = 1 - test_code(flip_pos);
    
    test_sidelobe = calculateMaxSidelobe(test_code);
    if test_sidelobe < current_sidelobe
        current_code = test_code;
        current_sidelobe = test_sidelobe;
    end
end

optimized_code = current_code;
end

function optimized_code = intensiveOptimize(code)
% 强化优化
current_code = code;
current_sidelobe = calculateMaxSidelobe(current_code);

for round = 1:3
    improved_code = localOptimize(current_code, 200);
    improved_sidelobe = calculateMaxSidelobe(improved_code);
    
    if improved_sidelobe < current_sidelobe
        current_code = improved_code;
        current_sidelobe = improved_sidelobe;
    end
    
    if current_sidelobe <= sqrt(length(code))
        break;
    end
end

optimized_code = current_code;
end

function extended_code = extendCode(base_code, target_length)
% 智能扩展
base_length = length(base_code);
extended_code = zeros(1, target_length);

for i = 1:target_length
    base_idx = mod(i-1, base_length) + 1;
    extended_code(i) = base_code(base_idx);
    
    if mod(i, base_length) == 0 && i < target_length
        if rand() < 0.3
            extended_code(i) = 1 - extended_code(i);
        end
    end
end
end

function max_sidelobe = calculateMaxSidelobe(code)
% 计算最大旁瓣
N = length(code);
max_sidelobe = 0;

check_points = min(100, N-1);
step = max(1, floor((N-1) / check_points));

for lag = 1:step:N-1
    shifted = circshift(code, lag);
    correlation = abs(sum(code .* shifted));
    max_sidelobe = max(max_sidelobe, correlation);
end
end

function prime = findClosestPrime(N)
% 寻找最接近的素数
for i = N-1:-1:max(2, N-50)
    if isprime(i)
        prime = i;
        return;
    end
end

for i = N+1:N+50
    if isprime(i)
        prime = i;
        return;
    end
end

prime = 1021; % 默认值
end

function m_seq = generateMSequence(m)
% 生成m序列
primitive_polys = [3, 7, 19, 37, 103, 211, 435, 1021, 2011, 4005];

if m <= length(primitive_polys)
    poly_oct = primitive_polys(m);
    poly_coeffs = de2bi(poly_oct, m+1, 'left-msb');
else
    poly_coeffs = zeros(1, m+1);
    poly_coeffs([1, 2, m+1]) = 1;
end

seq_length = 2^m - 1;
m_seq = zeros(1, seq_length);
state = ones(1, m);

for i = 1:seq_length
    m_seq(i) = state(end);
    feedback = mod(sum(state .* poly_coeffs(1:m)), 2);
    state = [feedback, state(1:end-1)];
end
end

function analyzeWeilCode(code, N, method)
% 分析Weil码特性
fprintf('\n=== 生成结果分析 ===\n');
fprintf('方法: %s\n', method);
fprintf('码长: %d\n', N);

main_peak = sum(code .* code);
max_sidelobe = calculateMaxSidelobe(code);

fprintf('主峰值: %d\n', main_peak);
fprintf('最大旁瓣: %d\n', max_sidelobe);
fprintf('旁瓣比例: %.2f%%\n', 100*max_sidelobe/main_peak);

if max_sidelobe > 0
    pslr = 20 * log10(main_peak / max_sidelobe);
    fprintf('峰值旁瓣比: %.1f dB\n', pslr);
end

ideal_bound = sqrt(N);
fprintf('理想界限: %.1f\n', ideal_bound);
fprintf('超出倍数: %.2f\n', max_sidelobe / ideal_bound);

if max_sidelobe <= ideal_bound
    fprintf('✅ 优秀! (旁瓣 ≤ √N)\n');
elseif max_sidelobe <= 2 * ideal_bound
    fprintf('✅ 良好 (旁瓣 ≤ 2√N)\n');
elseif max_sidelobe <= 3 * ideal_bound
    fprintf('⚠️  一般 (旁瓣 ≤ 3√N)\n');
else
    fprintf('❌ 需要改善 (旁瓣 > 3√N)\n');
end
end

function isQR = isQuadraticResidue(a, p)
% 二次剩余判断
if mod(a, p) == 0
    isQR = false;
    return;
end
legendre_symbol = powermod(a, (p-1)/2, p);
isQR = (legendre_symbol == 1);
end

function result = powermod(base, exp, modulus)
% 快速幂
result = 1;
base = mod(base, modulus);
while exp > 0
    if mod(exp, 2) == 1
        result = mod(result * base, modulus);
    end
    exp = floor(exp / 2);
    base = mod(base * base, modulus);
end
end