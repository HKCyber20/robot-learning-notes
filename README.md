# Robot Learning Notes

> Personal learning notes; not official documentation from Physical Intelligence.

## What this repository covers

This repository records a personal learning route through neural networks, VLMs, VLAs, and the π0/π0.5 learning track. It prioritizes evidence-backed explanations, small practice tasks, and clear links to primary sources.

## Recommended starting points

- Follow the [study workflow](STUDY-WORKFLOW.md) before beginning a learning unit.
- Start with the [neural networks and VLM foundations note](notes/foundations/neural-networks-and-vlm.md).
- Navigate the [π0.5 learning track](tracks/pi05/README.md).
- Consult the [primary-reference index](references/README.md) when recording evidence.
- Check the current [progress snapshot](PROGRESS.md).

## Learning tracks

- **Foundations:** neural-network, sequence-modeling, Transformer, and VLM concepts that support later robot-learning study.
- **π0.5:** a staged route from prerequisites through imitation, data, modeling, training, evaluation, and reproduction.

## Content status

Every learning item uses exactly one lifecycle value:

- `outline`: a question, structure, and learning goal exist, but systematic study has not begun.
- `learning`: reading, evidence capture, mappings, or practice are in progress.
- `reviewed`: the explanation has passed a self-test, source check, or minimum practice.
- `complete`: spaced review has stabilized the references, conclusions, and practice record.

Forty π0.5 articles are outlines under continuous development; they do not claim completed learning, validation, or fact-checking.

## Current snapshot

The repository contains 12 detailed learning articles currently marked `learning` (two foundations/standalone articles and ten stage-1 prerequisites) and 40 detailed `outline` articles across π0.5 stages 2–8. Stage overview pages are navigation and plan documents; they are intentionally excluded from these detailed-article counts. See [PROGRESS.md](PROGRESS.md) for the per-stage snapshot and next recommended article.

## Repository map

- `notes/` holds cross-track foundations.
- `tracks/pi05/` holds the π0.5 route, stages, and outlines.
- `articles/` holds standalone learning articles.
- [`references/`](references/README.md) holds primary-source reading guidance.
- `templates/` holds repeatable note, paper-reading, and experiment-log formats.
- `latex/` holds source-only printable snapshots.

## How to study on two computers

Before studying on either computer, run `git pull --rebase`. Work on one note at a time, commit only explicit paths, and push the completed learning unit. See [STUDY-WORKFLOW.md](STUDY-WORKFLOW.md) for the full conflict-safe routine.

## Attribution and license

Except where otherwise noted, original documentation and learning notes are licensed under [CC BY 4.0](LICENSE). Third-party papers and referenced materials remain under their respective rights holders' terms.
