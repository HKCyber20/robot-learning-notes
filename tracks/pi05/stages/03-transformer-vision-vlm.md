---
title: 第三阶段：Transformer、视觉编码器与 VLM
status: learning
track: pi05
stage: 3
last_updated: 2026-08-17
---

# 第三阶段：Transformer、视觉编码器与 VLM

## 阶段目标

能够从 token 流角度理解视觉、语言和机器人状态如何进入多模态模型，并清楚 VLM backbone 与动作专家的职责边界。

## 学习顺序

1. Self-attention 和位置编码。
2. 图像 patch 与视觉 token。
3. 文本 token 与语言上下文。
4. 图像-语言融合。
5. 机器人状态 embedding。
6. 多模态表示传给动作模块。

## 核心问题

- 图像被编码成多少 token？
- 文本和图像是在输入端拼接，还是通过交叉注意力交互？
- 机器人状态如何进入模型？
- 哪些输出仍是语言/语义，哪些输出是连续动作？

## 重点论文

- [Attention Is All You Need](https://arxiv.org/abs/1706.03762)
- [ViT](https://arxiv.org/abs/2010.11929)
- [RT-2](https://arxiv.org/abs/2307.15818)：理解视觉语言知识到机器人动作的迁移。

## 实践任务

画一张 token 流图：

```text
图像 → 视觉 token
语言 → 文本 token
状态 → 状态 embedding
                 ↓
          多模态上下文表示
```

## 验收标准

能够解释 VLM 为什么能提供语义能力，但不能单独替代连续动作专家；能够在代码中找到输入预处理和模型 forward 的边界。
