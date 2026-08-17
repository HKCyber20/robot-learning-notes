---
title: 第四阶段：Diffusion Policy、Flow Matching 与 Action Chunking
status: learning
track: pi05
stage: 4
last_updated: 2026-08-17
---

# 第四阶段：Diffusion Policy、Flow Matching 与 Action Chunking

## 阶段目标

理解 π0/π0.5 为什么使用生成式动作策略，以及噪声、流场、动作块和推理循环之间的关系。

## 学习顺序

1. 先读 Diffusion Policy 的动作分布直觉。
2. 再读 Flow Matching 的插值和速度场目标。
3. 最后理解 action chunk 和滚动执行。

## 核心公式直觉

动作生成可以理解为：

```text
随机噪声 + 图像/语言/状态条件
                ↓
          多步生成过程
                ↓
             动作轨迹
```

Flow Matching 的训练目标通常是学习从噪声状态流向数据状态的向量场；推理时沿着这个向量场积分得到动作。

## 重点论文

- [Diffusion Policy](https://arxiv.org/abs/2303.04137)
- [Flow Matching](https://arxiv.org/abs/2210.02747)
- [ACT](https://arxiv.org/abs/2304.13705)

## 实践任务

1. 用二维 toy example 画出噪声到动作的生成过程。
2. 记录一个 action chunk 的 shape。
3. 比较不同推理步数和动作块长度的影响。
4. 观察一次性执行完整动作块和滚动执行的差异。

## 验收标准

能够说明：动作专家预测的不是普通分类标签；action chunk 为什么改善连续性；推理步数、延迟和动作质量之间有什么权衡。
