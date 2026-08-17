---
title: 第五阶段：π0 论文与 openpi 架构
status: learning
track: pi05
stage: 5
last_updated: 2026-08-17
---

# 第五阶段：π0 论文与 openpi 架构

## 阶段目标

在阅读 π0.5 之前，完整读懂 π0 的输入、模型模块、动作生成和推理流程。

## 论文阅读顺序

1. Abstract 和 Introduction：明确问题。
2. Architecture：画出 backbone 和 action expert。
3. Training：理解数据和损失。
4. Experiments：看泛化与消融。
5. Limitations：明确结论边界。

论文：[π0](../../../references/README.md)

## 需要回答的问题

- 图像、语言、状态如何进入模型？
- VLM backbone 和 action expert 的输入输出是什么？
- 连续动作如何被生成？
- 一个 action chunk 如何交给机器人执行？
- 训练时的监督信号是什么？

## openpi 代码阅读顺序

```text
配置文件 → 数据加载 → 输入预处理 → 模型 forward
                                      ↓
                              action expert/loss
                                      ↓
                                  推理循环
```

优先定位：policy、model、data、training config、normalization、inference loop。

## 实践任务

建立一张张量追踪表，记录每个阶段的 shape、dtype、时间长度和归一化方式。

## 验收标准

能够不看论文复述 π0 的完整数据流，并能在 openpi 中定位输入 schema、动作维度、loss 和推理循环。
