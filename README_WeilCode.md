# Weil码生成与分析工具包

这是一个用于生成和分析Weil码的MATLAB工具包，提供了完整的码序列生成、性能分析和方法比较功能。

## 主要功能

### 1. Weil码生成器 (WeilCodeGenerator.m)

生成优化的Weil码序列，支持两种方法：
- 基础优化：适用于小长度码，计算速度快
- 最优多策略：适用于大长度码，质量更高

```matlab
% 使用示例
WeilCodeGenerator(1023);                    % 使用最优方法
WeilCodeGenerator(1023, [], 'basic');       % 使用基础方法
WeilCodeGenerator(10230, 'my_weil.mat');    % 自定义文件名
```

### 2. Weil码分析器 (WeilCodeAnalyzer.m)

分析Weil码的自相关特性，提供详细的性能指标和可视化：
- 自相关函数图
- 旁瓣分布直方图
- 详细统计分析

```matlab
% 使用示例
WeilCodeAnalyzer('weil1023_optimized.mat');                    % 分析文件
WeilCodeAnalyzer(weil_code);                                   % 分析变量
WeilCodeAnalyzer(weil_code, 'MaxLag', 200, 'SaveFig', 'result.png');
```

### 3. 方法比较器 (WeilCodeComparator.m)

对比不同生成方法的效果，帮助选择最适合的方法：
- 性能对比
- 时间效率
- 推荐方案

```matlab
% 使用示例
WeilCodeComparator();                           % 使用默认长度
WeilCodeComparator([1023, 2047]);              % 自定义长度
WeilCodeComparator([1023], false);             % 不保存报告
```

## 使用建议

### 码长选择
- 小长度码 (<500): 使用基础优化方法
- 中长度码 (500-5000): 推荐最优多策略方法
- 大长度码 (>5000): 必须使用最优多策略方法

### 性能评估标准
- 优秀: 最大旁瓣 ≤ √N
- 良好: 最大旁瓣 ≤ 2√N
- 一般: 最大旁瓣 ≤ 3√N
- 需改善: 最大旁瓣 > 3√N

### 实用技巧
1. 生成新的码序列：
```matlab
% 生成1023长度的Weil码
WeilCodeGenerator(1023, 'weil1023.mat', 'best');
```

2. 分析码的性能：
```matlab
% 分析生成的码
WeilCodeAnalyzer('weil1023.mat', 'MaxLag', 200);
```

3. 比较不同方法：
```matlab
% 比较多个长度的效果
WeilCodeComparator([127, 1023, 10230]);
```

## 性能优化建议

1. **大长度码优化**
   - 限制最大延迟范围
   - 使用快速计算模式
   - 考虑并行计算

2. **内存管理**
   - 大码处理时注意内存使用
   - 及时清理临时文件
   - 使用稀疏存储格式

3. **计算效率**
   - 小长度码优先使用基础方法
   - 大长度码可以分段处理
   - 利用MATLAB的向量化运算

## 常见问题

1. **生成失败**
   - 检查输入参数是否合法
   - 确保有足够的内存空间
   - 尝试使用其他优化方法

2. **性能不理想**
   - 尝试增加优化迭代次数
   - 使用不同的初始化策略
   - 考虑更换生成方法

3. **计算时间过长**
   - 减小分析的延迟范围
   - 使用快速计算模式
   - 考虑使用基础优化方法


