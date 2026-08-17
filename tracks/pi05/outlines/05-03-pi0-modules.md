---
title: 05-03：VLM Backbone 与 Action Expert
status: outline
track: pi05
stage: 5
last_updated: 2026-08-17
---

> 状态：持续更新。本页目前是学习提纲，不代表已经完成学习、验证或事实核对。

# 05-03：VLM Backbone 与 Action Expert

## 学习目标

明确 π0 两个核心模块的职责和接口。

## VLM Backbone

处理视觉、语言和上下文，产生富含任务语义的条件表示。它的优势在于继承视觉语言预训练知识。

## Action Expert

接收条件表示和动作生成所需的时间/噪声信息，输出连续动作生成目标。它需要关注时间维度、动作维度和 embodiment。

## 与 π0.5 的关系

π0.5 复用这一核心思想，但通过更多输出类型和语义监督增强高层任务能力。

## 实践方法

分别画两个模块的输入输出，不要只画一个“黑盒模型”。记录条件表示在哪里传递。

## 常见误区

- 认为 backbone 直接输出关节动作。
- 忽略 action expert 的噪声输入。
- 认为模块边界就是物理控制器边界。

## 验收标准

能够用一句话分别解释 backbone 和 action expert 的训练职责。
