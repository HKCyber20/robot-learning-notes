# π0.5 Learning Track

## Scope and disclaimer

This track is a personal learning route for understanding π0, π0.5, Vision-Language-Action models, and the openpi implementation. It is not official Physical Intelligence documentation and does not claim a full reproduction of the published systems.

π0.5 is learned through eight stages, from minimum prerequisites to evaluation and reproduction boundaries. The forty detailed articles are outlines under continuous development; they do not represent completed learning, validation, or fact-checking.

## How to use this track

1. Read the canonical [roadmap](roadmap.md) to understand the lifecycle, priorities, paper order, and practice ladder.
2. Complete the [minimum prerequisites](prerequisites/README.md) before entering the later stages.
3. Use the [stage overviews](stages/README.md) to identify each stage's outcome and acceptance target.
4. Work through the [detailed outlines](outlines/README.md) in number order, promoting an item from `outline` only after systematic study begins.
5. Record source evidence through the canonical [primary-reference index](../../references/README.md).

## Eight-stage map

1. [Minimum prerequisites](prerequisites/README.md): establish the vocabulary and intuition needed to read robot-learning and VLA material.
2. [Imitation learning and robot data](stages/02-imitation-and-robot-data.md): turn demonstrations into auditable training samples.
3. [Transformer, vision encoder, and VLM](stages/03-transformer-vision-vlm.md): trace visual, language, and state representations through a multimodal model.
4. [Generative action policy](stages/04-generative-action-policy.md): connect Diffusion Policy, Flow Matching, action chunks, and closed-loop inference.
5. [π0 and openpi](stages/05-pi0-and-openpi.md): understand the π0 data flow and locate it in code.
6. [π0.5 and co-training](stages/06-pi05-and-cotraining.md): explain heterogeneous co-training, semantic subtasks, and open-world claims with evidence.
7. [openpi practice](stages/07-openpi-practice.md): run inference, inspect data, evaluate in simulation, and attempt a small fine-tune.
8. [Evaluation and reproduction](stages/08-evaluation-and-reproduction.md): classify failures and state reproduction boundaries precisely.

## Current status

- Stage 1 chapters and stages 2–8 overviews are `learning` material.
- All forty stage 2–8 detailed articles are `outline` material and visibly marked as continuously updated.
- No item should be treated as `reviewed` until its evidence questions, acceptance checks, or minimum practice have been completed.

## Primary references

Use the [canonical paper and project index](../../references/README.md) for primary-source URLs, suggested reading sections, and evidence questions. The reading sequence and the relationship among those sources are maintained in the [roadmap](roadmap.md).

## Expected final outputs

Completing the track should produce:

1. a one-page π0.5 architecture map;
2. a tensor table from observations and instructions to action chunks;
3. an evidence-backed π0/π0.5 comparison;
4. a reproducible experiment and failure-analysis report.
