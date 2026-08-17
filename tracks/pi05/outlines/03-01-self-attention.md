---
title: 03-01：Self-Attention
status: outline
track: pi05
stage: 3
last_updated: 2026-08-17
---

> 状态：持续更新。本页目前是学习提纲，不代表已经完成学习、验证或事实核对。

# 03-01：Self-Attention

## 学习目标

理解 Transformer 如何让图像、语言和状态表示相互读取信息。

## 核心概念

每个 token 根据其他 token 的内容计算关注程度。可以把它理解为：处理“抓住红色杯子”时，模型需要让“红色”“杯子”和图像中的对应区域建立联系。

公式层面只需先记住：

```text
Attention(Q,K,V) = softmax(QKᵀ / √d) V
```

Q 表示当前查询，K 表示可匹配的信息，V 表示被读取的内容。

## 与 π0.5 的关系

多模态模型需要把语言目标和视觉对象关联起来，但注意力只提供信息交互，不自动保证动作正确。

## 实践方法

用一个 toy sequence 计算 attention shape，确认序列长度和 hidden dimension 的变化。

## 常见误区

- 认为 attention 权重就是完整解释。
- 忽略位置编码。
- 把 self-attention 和控制策略混为一谈。

## 验收标准

能够解释 token 之间为什么需要交互，并能看懂 Transformer 层的输入输出 shape。
