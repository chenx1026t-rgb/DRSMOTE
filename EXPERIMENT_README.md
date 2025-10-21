# DR-SMOTE 实验复现指南

## 概述
本项目复现论文 "A diversity and reliability-enhanced synthetic minority oversampling technique for multi-label learning" 中的实验。

## 文件说明

### 核心算法文件（已存在，请勿修改）
- `DRSMOTE.m` - DR-SMOTE主算法
- `BR.m` - Binary Relevance分类器
- `CC.m` - Classifier Chain分类器
- `MLKNN_train.m` - ML-KNN训练函数
- `MLKNN_test.m` - ML-KNN测试函数
- `MacroF1.m` - Macro-F1评估指标
- `MicroF1.m` - Micro-F1评估指标
- `calculateMeanIRandIRLbl.m` - 计算不平衡率
- `adHammingdistance.m` - 调整后的汉明距离
- `examplegenerate.m` - 生成合成样本

### 新创建的辅助文件
- `concur.m` - 矩阵复制函数（MLKNN所需）
- `load_dataset.m` - 数据集加载函数（支持.mat和.arff格式）
- `main_experiment.m` - 主实验脚本（完整实验）
- `test_single_run.m` - 单次测试脚本（用于快速验证）

## 数据集

项目使用以下9个多标签数据集（位于`data/`文件夹）：

1. **Image** (2000样本, 294特征, 5标签) - `data/Image.mat`
2. **CHD_49** (555样本, 49特征, 6标签) - `data/CHD_49/CHD_49.mat`
3. **Emotions** (593样本, 72特征, 6标签) - `data/Emotions/emotions.arff`
4. **Flags** (194样本, 19特征, 7标签) - `data/Flags/flags.arff`
5. **Foodtruck** (407样本, 21特征, 12标签) - `data/foodtruck/foodtruck.arff`
6. **Genbase** (662样本, 1186特征, 27标签) - `data/Genbase/genbase.arff`
7. **Yeast** (2417样本, 103特征, 14标签) - `data/Yeast/yeast.arff`
8. **Water-quality** (1060样本, 16特征, 14标签) - `data/water-quality-nom.arff`
9. **CAL500** (502样本, 68特征, 174标签) - `data/CAL500/CAL500.arff`

## 使用方法

### 方法1：快速测试（推荐先运行）

在MATLAB中运行单次测试，验证代码是否正常工作：

```matlab
% 在MATLAB命令行中运行
test_single_run
```

这将：
- 加载Flags数据集（较小的数据集）
- 执行70-30训练测试划分
- 使用3个分类器（BR, MLKNN, CC）测试DR-SMOTE
- 显示MacroF1和MicroF1结果

预计运行时间：约1-5分钟

### 方法2：完整实验

运行完整的5折交叉验证×20次重复实验：

```matlab
% 在MATLAB命令行中运行
main_experiment
```

这将：
- 在所有9个数据集上运行实验
- 对每个数据集使用3个分类器（BR, MLKNN, CC）
- 执行5折交叉验证，重复20次（共100次运行）
- 显示每个数据集和分类器的"平均值 ± 标准差"
- 保存结果到.mat文件和Excel文件

**注意：**完整实验可能需要数小时到数天，取决于计算机性能。

### 方法3：命令行运行（无界面）

```bash
# 单次测试
matlab -nodisplay -nosplash -r "test_single_run; exit"

# 完整实验
matlab -nodisplay -nosplash -r "main_experiment; exit"
```

## 实验参数

### DR-SMOTE参数（在DRSMOTE.m中定义）
- `k = 5` - 最近邻数量
- `parameter = 0.8` (ε) - 多样性-可靠性阈值
- `σ = 1/3` - 高斯分布标准差（在examplegenerate.m中）

### 实验设置（在main_experiment.m中定义）
- `num_folds = 5` - 交叉验证折数
- `num_repeats = 20` - 重复次数
- 总运行次数 = 5 × 20 = 100次每个数据集-分类器组合

### 分类器
1. **BR (Binary Relevance)** - 使用决策树作为基分类器
2. **MLKNN (Multi-Label K-Nearest Neighbor)** - k=10, smooth=1
3. **CC (Classifier Chain)** - 使用决策树作为基分类器

## 输出结果

### 控制台输出
脚本会实时显示：
- 当前处理的数据集和分类器
- 实验进度（每10次运行显示一次）
- 每个数据集-分类器组合的MacroF1和MicroF1统计

### 文件输出

#### .mat文件
`experiment_results_YYYYMMDD_HHMMSS.mat` 包含：
- `results_MacF1` - MacroF1结果矩阵
- `results_MicF1` - MicroF1结果矩阵
- `dataset_names` - 数据集名称
- `classifier_names` - 分类器名称
- 实验配置参数

#### Excel文件
`experiment_results_YYYYMMDD_HHMMSS.xlsx` 包含两个工作表：
- **MacroF1** - 每个数据集和分类器的MacroF1 "均值 ± 标准差"
- **MicroF1** - 每个数据集和分类器的MicroF1 "均值 ± 标准差"

格式类似论文Table 4。

## 常见问题

### 1. 内存不足错误
如果遇到内存问题，可以：
- 减少`num_repeats`（例如从20改为10）
- 一次只运行一个数据集（修改`datasets`列表）
- 使用更强大的计算机

### 2. ARFF文件加载问题
`load_dataset.m`使用启发式方法识别标签列。如果加载失败：
- 检查ARFF文件格式
- 手动指定标签列位置（需要修改load_arff_file函数）

### 3. 分类器错误
如果某个分类器失败：
- 检查数据集是否包含足够的样本
- 查看错误消息和堆栈跟踪
- 尝试先运行`test_single_run.m`进行调试

### 4. 没有MATLAB
本项目需要MATLAB环境（推荐R2016b或更高版本）。不支持Octave，因为：
- 使用了MATLAB Statistics and Machine Learning Toolbox
- 使用了`fitctree`等MATLAB特定函数

## 预期结果

根据论文，预期的MacroF1结果范围（大致）：
- Image: 0.60-0.75
- Emotions: 0.55-0.70
- Flags: 0.50-0.65
- Yeast: 0.45-0.60

具体结果会因随机种子和实现细节而略有不同。

## 代码验证

创建的文件已通过以下验证：
- ✅ 语法检查
- ✅ 函数签名匹配
- ✅ 数据流正确性
- ⚠️ 需要MATLAB环境进行运行时验证

## 如何引用

如果使用本代码，请引用原始论文：

```
[论文引用信息]
A diversity and reliability-enhanced synthetic minority oversampling 
technique for multi-label learning
```

## 联系方式

如有问题，请查看代码注释或检查论文原文。

---
最后更新：2025-10-21

