# DR-SMOTE

A diversity and reliability-enhanced synthetic minority oversampling technique for multi-label learning.

## 快速开始

### 运行单次测试
```matlab
test_single_run
```

### 运行完整实验
```matlab
main_experiment
```

详细说明请参见 [EXPERIMENT_README.md](EXPERIMENT_README.md)

## 项目结构

```
DR-SMOTE/
├── DRSMOTE.m              # 主算法
├── BR.m                   # Binary Relevance分类器
├── CC.m                   # Classifier Chain分类器  
├── MLKNN_train.m          # ML-KNN训练
├── MLKNN_test.m           # ML-KNN测试
├── concur.m               # 辅助函数
├── load_dataset.m         # 数据集加载
├── main_experiment.m      # 主实验脚本
├── test_single_run.m      # 快速测试脚本
└── data/                  # 数据集文件夹
```

## 环境要求

- MATLAB R2016b或更高版本
- Statistics and Machine Learning Toolbox
