---
title: 07：Transformer 的最小概念
status: learning
track: pi05
stage: 1
last_updated: 2026-08-17
---

# 07：Transformer 的最小概念

> Transformer 不是一个“知道如何操控机器人”的单独模块。它首先是一种把许多 token 放在同一上下文中、让它们彼此读取相关信息的表示与预测架构。对 VLA 而言，它负责把图像、语言、本体状态和任务历史联系起来；连续动作如何被最终生成，还需要结合具体的输出头与控制接口。

## 1. 先建立主线：原始数据如何变成模型输出

以“把红色杯子放进水槽”为例，策略的输入不是天然存在的一串 token，而是来自多个不同接口的原始数据：

$$
o_t=
\left[
I_t^{(1)},\ldots,I_t^{(n)},q_t
\right],
\qquad
\ell=\text{任务指令}.
$$

一条典型的 VLA 计算链可以概括为：

原始图像、文字、状态
→ 各自编码为向量 token
→ 加入位置、时间、相机/模态身份信息
→ 拼成一个上下文序列
→ 多层 Transformer 进行信息交互
→ 产生用于文本、子任务或动作生成的隐藏表示
→ 输出头得到具体预测

用符号表示，先构造 token 序列：

$$
X_t^{(0)}
=
\left[
x_1,x_2,\ldots,x_N
\right]
\in\mathbb{R}^{N\times d}.
$$

其中 \(N\) 是总 token 数，\(d\) 是每个 token 的隐藏维度。经过 \(L\) 层 Transformer：

$$
X_t^{(L)}
=
\operatorname{Transformer}_\theta
\left(
X_t^{(0)}
\right).
$$

最后根据任务选择输出头。例如文本或子任务头可预测 token 分布，连续动作头则可将相关隐藏表示作为条件，生成动作块：

$$
\hat\ell_t
=
\operatorname{Head}_{\mathrm{text}}
\left(X_t^{(L)}\right),
$$

$$
A_t
=
\operatorname{Head}_{\mathrm{action}}
\left(X_t^{(L)},\hat\ell_t\right).
$$

本文要理解的核心不是某个模型的精确层数，而是上面的数据流：**Transformer 操作的是向量 token 序列，而不是直接操作像素、汉字或电机。**

## 2. 六个必须区分的词

| 术语 | 它是什么 | 不应误解为 |
|---|---|---|
| 原始输入 | 图像像素、文本字符、关节角等 | 已能直接被 Transformer 处理的同类数据 |
| token | 模型上下文中的一个基本单位 | 只等于一个汉字或英文单词 |
| embedding | token 对应的 \(d\) 维向量 | 最终的任务答案 |
| hidden state | token 经多层交互后得到的上下文化向量 | 可直接发送给电机的命令 |
| context | 当前这一次推理中模型可访问的全部 token 与掩码规则 | 永久不受长度限制的记忆 |
| output head | 将隐藏表示映射为具体预测的模块 | Transformer 主干本身 |

“token”最容易被语言模型语境误导。文本子词、图像 patch、一个本体状态向量、一个相机标识、历史动作，甚至离散化后的动作，都可以作为 token 或被编码成 token。

## 3. 三种输入怎样变成 token

### 3.1 文本：离散符号到文本 embedding

任务文本首先通过 tokenizer 变成整数序列：

$$
\ell
\longrightarrow
\left[
z_1,z_2,\ldots,z_{N_{\mathrm{text}}}
\right],
\qquad
z_i\in\{1,\ldots,V\}.
$$

\(V\) 是词表大小。再通过查表得到 embedding：

$$
e_i^{\mathrm{text}}
=
E_{\mathrm{text}}[z_i]
\in\mathbb{R}^{d}.
$$

模型不会天然知道某个整数的语义；语义来自 embedding 参数和后续训练共同学到的关系。

### 3.2 图像：像素块到视觉 token

设一张 RGB 图像大小为 \(H\times W\times C\)，将其切成边长为 \(P\) 的 patch。若 \(H,W\) 能被 \(P\) 整除，视觉 token 数约为：

$$
N_{\mathrm{vision}}
=
\frac{H}{P}\cdot\frac{W}{P}.
$$

每个 patch 展平后经线性投影或视觉编码器转为向量：

$$
e_j^{\mathrm{vision}}
=
W_{\mathrm{vision}}
\operatorname{flatten}
\left(
\operatorname{patch}_j(I)
\right)
+b_{\mathrm{vision}}
\in\mathbb{R}^{d}.
$$

这里的 patch token 不是在识别“第 \(j\) 个物体”，而是图像局部区域的表示。多层注意力会逐步把多个局部区域关联为“红色杯子”“水槽边缘”“夹爪”等更高层语义。

### 3.3 本体状态：连续数值到状态 token

机器人本体状态是连续向量：

$$
q_t\in\mathbb{R}^{d_q}.
$$

一个最简单的做法是先归一化，再投影到隐藏维度：

$$
e_t^{\mathrm{state}}
=
W_q\operatorname{Norm}(q_t)+b_q
\in\mathbb{R}^{d}.
$$

也可以把状态拆成多个 token，例如左臂、右臂、夹爪、底座与升降机构分别编码。另一类做法是先量化连续数值，再用离散 token 表示。哪一种更好取决于架构与训练目标；重要的是不要把原始 \(q_t\) 和 state embedding 当作同一个对象。

## 4. 位置、时间与模态身份：不加就会丢失结构

注意力本身对输入 token 的排列没有天然顺序感。若把同一组 token 随意打乱，纯注意力公式不会知道原先谁在前、谁在后。因此每个 token 的输入通常还会包含附加信息：

$$
x_i
=
e_i^{\mathrm{content}}
+
e_i^{\mathrm{position}}
+
e_i^{\mathrm{modality}}
+
e_i^{\mathrm{time}}
+
e_i^{\mathrm{camera}},
$$

其中并非所有系统都会同时使用五项，但每项都回答一个不同问题：

| 信息 | 回答的问题 |
|---|---|
| 位置编码 | 这个图像 patch 在画面的哪里？这个文本 token 在句子第几位？ |
| 时间编码 | 这帧图像或状态属于当前、过去还是未来哪个时刻？ |
| 模态编码 | 它来自文本、图像、状态还是动作？ |
| 相机标识 | 多个视觉 token 分别来自前视、后视还是腕部相机？ |

对于多相机、多帧 VLA，这些信息尤为关键。仅把所有视觉 token 拼起来，却没有相机或时间身份，模型就必须从内容本身猜测“这张图来自哪里、是什么时候拍的”，这会增加学习负担。

## 5. Self-Attention：每个 token 如何读取上下文

设某一层输入隐藏状态为：

$$
H\in\mathbb{R}^{N\times d}.
$$

这一层为每个 token 生成 Query、Key 与 Value：

$$
Q=HW_Q,
\qquad
K=HW_K,
\qquad
V=HW_V.
$$

对第 \(i\) 个 token 而言，Query 可以理解为“我现在需要从上下文找什么”；所有 Key 表示“我提供什么线索”；Value 则是实际要被聚合的信息。缩放点积注意力为：

$$
\operatorname{Attention}(Q,K,V)
=
\operatorname{softmax}
\left(
\frac{QK^\top}{\sqrt{d_k}}
+
M
\right)V.
$$

其中：

- \(QK^\top\) 计算每个 token 对其他 token 的相关性分数；
- \(\sqrt{d_k}\) 用于让数值尺度更稳定；
- \(M\) 是掩码，用于禁止某些不应读取的关系；
- softmax 将每一行分数变成权重；
- 最终输出是多个 Value 的加权和。

从“红色杯子”的视角理解：与任务词“红色杯子”相关的文本 token，可能更关注图像中的红色区域；与夹爪状态相关的 token，可能更关注末端附近的视觉 token。注意力权重随输入与层数变化，不是事先写死的规则。

### 5.1 Attention 不是因果解释

某个 token 对另一个 token 的权重较高，只能说明该层在当前计算中进行了较强的信息混合。它不自动证明两者在现实世界存在因果关系，也不保证它是人类可读的“模型理由”。注意力是计算机制，不应被直接等同于因果推理或可靠解释。

### 5.2 多头注意力

实际 Transformer 通常并行计算多个注意力头：

$$
\operatorname{MHA}(H)
=
\operatorname{Concat}
\left(
\operatorname{head}_1,\ldots,\operatorname{head}_h
\right)W_O.
$$

不同头拥有不同的 \(W_Q,W_K,W_V\)，因此可以学习不同类型的关联。例如某些头可能更关注局部视觉结构，某些头更关注任务词与目标物体，另一些头可能连接当前状态与历史动作。头的功能不会被人工保证，以上只是帮助理解的可能现象。

## 6. 一层 Transformer 不只有 Attention

一个常见的 pre-norm Transformer block 可写为：

$$
\widetilde H^{(l)}
=
H^{(l)}
+
\operatorname{MHA}
\left(
\operatorname{LN}
\left(H^{(l)}\right)
\right),
$$

$$
H^{(l+1)}
=
\widetilde H^{(l)}
+
\operatorname{MLP}
\left(
\operatorname{LN}
\left(\widetilde H^{(l)}\right)
\right).
$$

其中：

- LayerNorm 用于稳定各层数值分布；
- 残差连接使信息和梯度可跨层传递；
- MLP 对每个 token 独立进行非线性变换；
- Attention 负责 token 之间的信息路由，MLP 负责对路由后的表示进行逐 token 的特征变换。

不要把 MLP 忽略成“只是附属层”。Transformer 的表达能力来自注意力、MLP、残差、归一化和多层堆叠的共同作用。

## 7. 掩码决定“谁可以看谁”

注意力公式中的 \(M\) 不是细节，而是在定义模型的信息边界。

### 7.1 Padding mask

不同样本的文本长度、相机数或动作块长度可能不同。为了组成 batch，较短样本会填充到同样长度。padding mask 让真实 token 不读取这些填充值，也让损失不在填充标签上计算。

### 7.2 Causal mask

若模型以自回归方式从左到右生成文本或离散动作 token，在生成第 \(i\) 个 token 时不应直接看到未来 token。因果掩码会屏蔽未来位置：

$$
M_{ij}=
\begin{cases}
0,&j\le i,\\
-\infty,&j>i.
\end{cases}
$$

softmax 后，未来位置的权重为零。若不使用这种限制，训练时模型可能偷看正确答案，部署时却无法复现同样条件。

### 7.3 非因果视觉与状态上下文

对已完整提供的图像 patch、当前本体状态或固定任务文本，通常允许它们双向交互；这与“输出 token 是否应因果生成”是两回事。阅读具体架构时，要分开问：哪些 token 是条件输入，哪些 token 是需要预测的目标，目标在训练时能否看到未来。

## 8. 多模态融合不止一种方式

不同模态进入 Transformer 后，常见融合方式有：

| 方式 | 核心做法 | 优点 | 代价或限制 |
|---|---|---|---|
| 早期拼接 | 将文本、视觉、状态 token 串成一个序列，统一 self-attention | 概念直接，模态可深度交互 | token 很长时计算昂贵 |
| Cross-attention | 一类 token 作为 Query 读取另一类 token | 可控制谁读取谁，便于复用预训练模块 | 设计更复杂，交互路径受架构限制 |
| 晚期融合 | 各模态先独立编码，较后层再组合 | 前端计算可分离 | 早期细粒度跨模态关系较弱 |
| 门控或条件调制 | 用一类模态动态改变另一类特征 | 可控制信息注入强度 | 仍需设计合适的条件路径 |

没有一种方式在所有任务上必然最好。选择取决于已有预训练模块、序列长度、实时预算、训练数据量以及需要多早发生细粒度跨模态推理。

## 9. token 数量为什么直接影响实时性

注意力矩阵 \(QK^\top\) 的大小约为 \(N\times N\)。在标准全注意力中，主要计算与显存开销会随 token 数近似二次增长：

$$
\operatorname{cost}
\propto
O(N^2).
$$

对多模态策略，令：

$$
N
=
N_{\mathrm{text}}
+
\sum_{i=1}^{n}N_{\mathrm{vision}}^{(i)}
+
N_{\mathrm{state}}
+
N_{\mathrm{history}}
+
N_{\mathrm{output}}.
$$

增加一台相机、提高图像分辨率、加入更多历史帧，都会增加 \(N\)。这不是说“token 越少越好”，而是每增加一种观察，都必须同时考虑它带来的信息增益、显存成本、推理延迟与控制频率。

视觉 token 压缩、较大的 patch、选择性相机视角或不同的融合架构，都是在这个权衡下出现的工程选择。

## 10. 将多模态 Transformer 放回 VLA 闭环

设条件 token 序列由语言、当前多相机图像和本体状态组成：

$$
X_t^{(0)}
=
\left[
E_{\mathrm{text}}(\ell),
E_{\mathrm{vision}}(I_t^{(1:n)}),
E_{\mathrm{state}}(q_t)
\right].
$$

经过 Transformer 得到上下文化表示：

$$
H_t
=
\operatorname{Transformer}_\theta
\left(X_t^{(0)}\right).
$$

在“把红色杯子放进水槽”的任务中，模型不必把图像中所有物体都同样重视。任务文本、杯子附近的视觉 token、夹爪状态和水槽区域可以通过多层信息交互形成与当前决策相关的隐藏表示。之后输出头再使用该表示：

$$
\hat\ell_t
=
\operatorname{Head}_{\mathrm{high}}(H_t),
$$

$$
A_t
=
\operatorname{Head}_{\mathrm{low}}(H_t,\hat\ell_t).
$$

最重要的边界是：隐藏表示不是动作本身。即使 Transformer 已经把视觉、语言和状态关联得很好，系统仍需明确动作表示、连续生成方式、反归一化、限幅和底层控制器，才能在机器人上执行。

## 11. π0.5 中的对应关系

π0.5 可以用本章的语言理解为一个共享多模态 Transformer 表征加上不同输出能力的体系：

| 本章概念 | 在 π0.5 中的作用 |
|---|---|
| 图像 token | 来自一个或多个相机视角，为模型提供场景与操作细节 |
| 文本 token | 表示总任务指令与模型生成的语义子任务 |
| 本体状态表示 | 反映机器人当前配置；预训练阶段以离散 token 形式进入统一序列建模 |
| 共享上下文表示 | 让视觉、语言与机器人状态在同一任务条件下相互关联 |
| 高层文本输出 | 预测当前语义子任务 \(\hat\ell_t\)，例如“拿起盘子” |
| action expert | 在后训练阶段以 Flow Matching 生成连续低层动作块 |

其层级策略写作：

$$
\pi_\theta
\left(
A_t,\hat\ell_t
\mid o_t,\ell
\right)
=
\pi_\theta^{\mathrm{low}}
\left(
A_t\mid o_t,\hat\ell_t
\right)
\pi_\theta^{\mathrm{high}}
\left(
\hat\ell_t\mid o_t,\ell
\right).
$$

因此，Transformer 的作用不是绕过控制问题，而是为“现在看到什么、总任务要求什么、当前应该做哪个子任务、低层动作应受什么条件约束”提供可共享的上下文表示；连续 action expert 才负责将这种条件转成连续动作块。

## 12. 读 VLA 架构图时的检查清单

1. 原始图像、语言、本体状态分别如何编码？它们各有多少 token？
2. token 是否加入位置、时间、相机与模态身份信息？
3. 模态是在早期拼接、cross-attention，还是晚期融合？
4. 哪些 token 是条件输入，哪些 token 是模型要预测的目标？
5. 是否使用因果 mask、padding mask 或动作维度/时间步 mask？
6. Transformer 输出由哪个 head 使用：文本 head、离散动作 head，还是连续 action expert？
7. 总 token 长度是多少？相机数、分辨率或历史窗口变化会怎样影响实时性？
8. 隐藏表示如何最终变成有单位、有坐标系、有安全边界的机器人命令？

## 13. 常见误区

- **token 只等于文字。** 图像 patch、状态向量和动作都可以被编码成 token。
- **embedding 就是语义的最终答案。** embedding 是输入表示；语义关系主要在多层上下文化过程中形成。
- **attention 等于因果解释。** 高 attention 权重不自动证明真实世界中的因果关系。
- **有了 Transformer 就不需要动作模型。** 仍需明确动作表示、生成 head、反归一化和控制器。
- **所有频率与相机都可以无代价堆进输入。** token 数增长会显著影响显存与推理延迟。
- **只要把 token 拼接起来就完成融合。** 没有位置、时间和模态身份，模型可能无法可靠区分它们的结构角色。
- **训练时能看见未来动作 token 与部署时无关。** 对自回归目标，训练和推理必须使用一致的因果信息边界。

## 14. 学习验收

完成本章后，你应能：

1. 从原始图像、文本与 \(q_t\) 写出一个多模态 token 序列 \(X_t^{(0)}\)；
2. 清楚区分 token、embedding、hidden state 与 output head；
3. 写出缩放点积 attention，并说明 \(Q,K,V\) 与 mask 分别做什么；
4. 解释为何位置、时间、相机和模态身份对多相机 VLA 不可省略；
5. 说明标准全注意力为何会随总 token 数 \(N\) 近似二次增长；
6. 在 π0.5 架构中指出共享上下文表示、高层子任务输出与连续 action expert 的分工。

## 下一步

继续阅读 [08：VLM 与 VLA](08-vlm-and-vla.md)。现在你已理解多模态 token 如何被 Transformer 融合，下一章将进一步比较视觉语言模型与视觉语言动作模型的输入、输出和训练目标差异。

## 参考资料

- [π0.5 论文（本地 PDF）](../../../references/README.md#pi05)：重点关注多模态观察、高层文本子任务与连续 action expert 的关系。
- [π0 论文（本地 PDF）](../../../references/README.md#pi0)：用于理解共享视觉—语言表征与连续动作专家如何协同。
- [Attention Is All You Need（arXiv）](https://arxiv.org/abs/1706.03762)：Transformer、缩放点积注意力与多头注意力的原始论文。



