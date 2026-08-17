# Primary references

This index is the canonical, stable reading record for the π0/π0.5 route. Article links target the explicit anchors below.

<a id="dagger"></a>
## DAgger

Canonical source: [Dataset Aggregation](https://arxiv.org/abs/1011.0686)

**Why read:** Establishes why offline behavior cloning can fail after a policy visits states absent from expert demonstrations.

**Suggested sections:** Abstract, Sections 1–3, and the experimental discussion of compounding errors.

**Evidence questions:**

- What deployment-state distribution differs from the expert demonstration distribution?
- What supervision is collected after the learner, rather than the expert, visits a state?

**π0/π0.5 relevance:** Frames the closed-loop distribution-shift problem that broader data coverage, replanning, and semantic task structure seek to reduce.

**Lifecycle status:** Foundational imitation-learning paper; retain as historical and conceptual context.

<a id="transformer"></a>
## Transformer

Canonical source: [Attention Is All You Need](https://arxiv.org/abs/1706.03762)

**Why read:** Provides the attention vocabulary needed to follow a multimodal backbone.

**Suggested sections:** Sections 2–3 and the positional-encoding discussion.

**Evidence questions:**

- How do queries, keys, and values determine which tokens exchange information?
- Why must a Transformer add position information to a sequence representation?

**π0/π0.5 relevance:** Supplies the common token-interaction model behind visual, language, and state conditioning.

**Lifecycle status:** Foundational architecture paper; retain as historical and conceptual context.

<a id="vision-transformer"></a>
## Vision Transformer

Canonical source: [An Image is Worth 16x16 Words](https://arxiv.org/abs/2010.11929)

**Why read:** Explains how image patches become a sequence of visual tokens.

**Suggested sections:** Abstract, Sections 2–3, and the patch-embedding description.

**Evidence questions:**

- How is an image split and projected into patch embeddings?
- How do image resolution and patch size change token count and compute?

**π0/π0.5 relevance:** Grounds the visual-token intuition used when tracing VLM inputs into a VLA policy.

**Lifecycle status:** Foundational vision architecture paper; retain as historical and conceptual context.

<a id="rt-1"></a>
## RT-1

Canonical source: [RT-1: Robotics Transformer for Real-World Control at Scale](https://arxiv.org/abs/2212.06817)

**Why read:** Gives a robot-control-scale reference for mapping vision and language to actions across many tasks.

**Suggested sections:** Introduction, method, data collection, and generalization experiments.

**Evidence questions:**

- Which task and robot inputs condition RT-1's action prediction?
- Which evaluation splits distinguish seen-task performance from generalization?

**π0/π0.5 relevance:** A useful predecessor for comparing action-token/control design and multi-task robot-data scope.

**Lifecycle status:** Historical robot-learning baseline; retain for architectural and evaluation comparison.

<a id="rt-2"></a>
## RT-2

Canonical source: [RT-2: Vision-Language-Action Models Transfer Web Knowledge to Robotic Control](https://arxiv.org/abs/2307.15818)

**Why read:** Connects vision-language knowledge transfer with robot actions.

**Suggested sections:** Introduction, approach, web-knowledge transfer results, and limitations.

**Evidence questions:**

- What representation lets web-scale vision-language learning influence robot actions?
- What test cases support a claim of transferred semantic knowledge?

**π0/π0.5 relevance:** Helps separate high-level semantic transfer from the embodiment-specific action-control problem in π0.5.

**Lifecycle status:** Historical VLA baseline; retain for semantic-transfer and generalization comparison.

<a id="diffusion-policy"></a>
## Diffusion Policy

Canonical source: [Diffusion Policy: Visuomotor Policy Learning via Action Diffusion](https://arxiv.org/abs/2303.04137)

**Why read:** Introduces a generative treatment of multimodal continuous action trajectories.

**Suggested sections:** Introduction, method, action-horizon setup, and experimental ablations.

**Evidence questions:**

- What is diffused and denoised during policy training and inference?
- How do action horizon and receding-horizon execution affect behavior?

**π0/π0.5 relevance:** Provides a concrete comparator for why π0 uses a generative action expert instead of pointwise action regression.

**Lifecycle status:** Active methodological reference; retain while comparing generative action-policy choices.

<a id="flow-matching"></a>
## Flow Matching

Canonical source: [Flow Matching for Generative Modeling](https://arxiv.org/abs/2210.02747)

**Why read:** Builds the vector-field intuition needed for flow-based action generation.

**Suggested sections:** Abstract, method, conditional formulation, and sampling discussion.

**Evidence questions:**

- What vector field is learned between the base and data distributions?
- What role do the interpolation time and numerical integration play at inference?

**π0/π0.5 relevance:** Direct conceptual prerequisite for interpreting π0's flow-based action expert.

**Lifecycle status:** Active methodological reference; retain as the theory link for flow-based actions.

<a id="pi0"></a>
## π0

Canonical source: [π0: A Vision-Language-Action Flow Model for General Robot Control](https://www.physicalintelligence.company/download/pi0.pdf)

**Why read:** Primary architecture reference for the VLM backbone, flow-based action expert, data representation, and control loop.

**Suggested sections:** Introduction, architecture, training objective, action representation, experiments, and limitations.

**Evidence questions:**

- Where does the action expert receive task-conditioned information from the backbone?
- What is the training target and how is an action chunk produced at inference?

**π0/π0.5 relevance:** Baseline paper for understanding the components π0.5 extends; use it before attributing π0.5 behavior to co-training.

**Lifecycle status:** Primary historical baseline for this route; track against the π0.5 paper and openpi implementation.

<a id="pi05"></a>
## π0.5

Canonical source: [π0.5: A Vision-Language-Action Model with Open-World Generalization](https://arxiv.org/abs/2504.16054)

**Why read:** Primary source for the route's target model, especially heterogeneous co-training and semantic subtask prediction.

**Suggested sections:** Introduction, data and training setup, hybrid multimodal examples, semantic subtask prediction, experiments, ablations, and limitations.

**Evidence questions:**

- Which data modalities and supervision types are combined during co-training?
- Which experiment isolates the contribution of semantic subtask prediction to long-horizon behavior?

**π0/π0.5 relevance:** Central reading target; compare every claimed extension with π0's architecture, data, and evaluation evidence.

**Lifecycle status:** Current target paper for the learning route; revisit when code, checkpoints, or follow-up results change.

<a id="openpi"></a>
## openpi

Canonical source: [Physical Intelligence openpi](https://github.com/Physical-Intelligence/openpi)

**Why read:** Maps the paper-level concepts to a maintained implementation, configuration surface, and policy interface.

**Suggested sections:** Repository README, installation and inference instructions, policy/configuration code, and data-format documentation.

**Evidence questions:**

- Which implementation inputs correspond to observations, robot state, language, and action chunks?
- Which repository revision, checkpoint, and configuration are required to reproduce a specific result?

**π0/π0.5 relevance:** Practical bridge from π0 concepts to runnable code; do not assume every research capability is exposed by a public checkpoint.

**Lifecycle status:** Active implementation reference; review against its current revision before any execution or fine-tuning work.
