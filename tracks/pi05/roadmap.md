# π0.5 Roadmap

## How to use the roadmap

Follow the stages in order, but advance by evidence rather than elapsed time. Each learning item uses the repository lifecycle `outline → learning → reviewed → complete`: `outline` means that questions and structure exist; `learning` means reading, evidence capture, code mapping, or practice is in progress; `reviewed` requires a source check, self-test, or minimum practice; and `complete` means the stated acceptance criteria are satisfied. A status can move backward when new evidence exposes a gap.

Priorities describe depth, not lifecycle state:

- **A — required:** needed to explain π0/π0.5 or run the core practice path.
- **B — important:** needed for comparison, diagnosis, or a small fine-tune.
- **C — optional:** useful for extension after the core route is stable.

Full π0.5 training depends on large, heterogeneous datasets and substantial infrastructure. The practical target for this track is to run inference, trace interfaces and tensors, evaluate behavior, convert a small dataset, and make evidence-bounded claims.

## Knowledge map

```text
robot and control ───────┐
imitation and data ──────┼─> Transformer/VLM context ─> generative action
                        │                               │
                        └───────────────────────────────┤
                                                        v
                                              π0 and openpi
                                                        │
                                                        v
                                              π0.5 co-training
                                                        │
                                                        v
                                         practice, evaluation, evidence
```

| Area | Required understanding | Why it matters |
|---|---|---|
| Robot and control | observations, state, action spaces, coordinates, timing, action chunks, closed loop | model output must become safe, correctly framed robot commands |
| Learning and data | demonstrations, episodes, behavior cloning, distribution shift, data quality, embodiment metadata | apparent model failures can originate in sampling, labels, or incompatible embodiments |
| Transformer and VLM | tokens, attention, visual patches, language context, multimodal fusion, state embeddings | establishes where semantic context is formed and where VLM capability ends |
| Generative action | conditional action distributions, Diffusion Policy, Flow Matching, action-chunk execution | explains continuous trajectory generation beyond single-step regression |
| π0 | VLM backbone, action expert, training objective, inference loop, openpi interfaces | provides the structural baseline for π0.5 |
| π0.5 | heterogeneous co-training, hybrid examples, semantic subtasks, long-horizon and open-world evaluation | identifies the evidence-backed changes beyond π0 |
| Practice and evaluation | inference traces, simulation metrics, data conversion, fine-tuning, failure taxonomy | turns reading into reproducible observations and bounded conclusions |

## Eight stages

| Stage | Focus | Outcome |
|---|---|---|
| 1 | [Minimum prerequisites](prerequisites/README.md) | explain the core robot, control, learning, Transformer/VLM, and generative-policy vocabulary |
| 2 | [Imitation learning and robot data](stages/02-imitation-and-robot-data.md) | turn an episode into auditable training windows and diagnose data-induced failures |
| 3 | [Transformer, vision encoder, and VLM](stages/03-transformer-vision-vlm.md) | trace image, language, and state representations and state the VLM/action-expert boundary |
| 4 | [Generative action policy](stages/04-generative-action-policy.md) | relate Diffusion Policy and Flow Matching to action chunks and rolling execution |
| 5 | [π0 and openpi](stages/05-pi0-and-openpi.md) | reconstruct π0's data flow and find the corresponding openpi interfaces |
| 6 | [π0.5 and co-training](stages/06-pi05-and-cotraining.md) | support each claimed π0.5 difference with method or experiment evidence |
| 7 | [openpi practice](stages/07-openpi-practice.md) | run a controlled inference/evaluation path and prepare a small-data experiment |
| 8 | [Evaluation and reproduction](stages/08-evaluation-and-reproduction.md) | classify failures, document evidence, and separate checkpoint use from reproduction |

The [stage index](stages/README.md) provides one-sentence outcomes, while the [outline index](outlines/README.md) contains the forty continuously updated study units for stages 2–8.

## Paper reading order

Read each source to answer a specific question; use the canonical [primary-reference index](../../references/README.md) for stable source notes and evidence prompts.

1. [DAgger](https://arxiv.org/abs/1011.0686) — why behavior cloning accumulates errors after leaving the demonstration distribution.
2. [Attention Is All You Need](https://arxiv.org/abs/1706.03762) — how token representations exchange context through attention.
3. [Vision Transformer](https://arxiv.org/abs/2010.11929) — how images become token sequences.
4. [RT-1](https://arxiv.org/abs/2212.06817) — how a Transformer policy scales over robot demonstrations.
5. [RT-2](https://arxiv.org/abs/2307.15818) — how visual-language knowledge can transfer into robot control.
6. [Diffusion Policy](https://arxiv.org/abs/2303.04137) — why trajectories are modeled as conditional distributions.
7. [Flow Matching](https://arxiv.org/abs/2210.02747) — how a learned vector field transports noise toward action data.
8. π0 — connect the VLM backbone, flow-based action expert, action chunks, and openpi implementation through the primary-reference index.
9. [π0.5](https://arxiv.org/abs/2504.16054) — evaluate heterogeneous co-training, semantic subtask prediction, long-horizon behavior, and open-world claims relative to π0.

## Practice ladder

1. **Inference:** run an official example unchanged; record versions, input fields, output dimensions, chunk length, latency, and execution loop.
2. **Tensor tracing:** follow one sample through loading, image/text/state preprocessing, multimodal context, action-expert inputs, loss or vector-field output, denormalization, and robot command.
3. **Simulation evaluation:** define tasks and metrics before running; log successes, failure stage, latency, and trajectories rather than relying on one successful episode.
4. **Data conversion:** convert one small episode set while checking timestamps, coordinate conventions, units, normalization, embodiment metadata, and episode-level splits.
5. **Small fine-tune:** use a narrow, low-risk task; compare against the unchanged checkpoint and report both validation behavior and rollout results.
6. **Failure analysis:** classify visual, semantic, planning, action-generation, control, data, and evaluation failures; separate evidence from hypotheses and missing information.

## Expected outputs

The route is complete only when the learner can maintain four evidence-bearing artifacts:

1. **Architecture map:** one page showing image, language, state, VLM context, action expert, action chunk, semantic output, and closed-loop execution.
2. **Tensor table:** shapes, dtypes, temporal lengths, masks, normalization, coordinate meanings, and interfaces from observation to robot command.
3. **Evidence-backed π0/π0.5 comparison:** every claimed structural, data, output, or evaluation difference points to a primary-source method statement, table, figure, or experiment.
4. **Experiment report:** code/checkpoint/data/hardware versions, protocol and metrics, results, failure evidence, limitations, and a precise statement of what was and was not reproduced.
