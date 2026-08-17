# Robot Learning Notes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and publish a clean public `robot-learning-notes` repository containing the current neural-network/VLM notes, the π0.5 learning track, nine prerequisite chapters, seven stage overviews, and forty explicitly unfinished outlines.

**Architecture:** Use one canonical Markdown entry point and one canonical π0.5 roadmap. Import only approved learning material from a read-only source workspace into focused repository directories, add honest lifecycle metadata, and enforce the public boundary with a PowerShell validator before publishing through a feature branch and Draft PR.

**Tech Stack:** Markdown, YAML front matter, Git, GitHub CLI, GitHub app connector, PowerShell 7/Windows PowerShell, LaTeX source files, SVG/PNG assets.

## Global Constraints

- The GitHub repository name is exactly `robot-learning-notes` and its visibility is Public.
- The default branch is `main`; the first content branch is `agent/organize-learning-repo`.
- Documentation is licensed under CC BY 4.0.
- Do not commit interview records, resumes, transcripts, contact information, local absolute paths, source-workspace files outside the approved learning set, downloaded paper PDFs, temporary backups, or LaTeX build artifacts.
- Preserve all forty outline filenames and number prefixes; each must use `status: outline` and visibly say `持续更新`.
- Existing expanded notes that the learner has not personally tested use `status: learning`, not `reviewed` or `complete`.
- Allowed lifecycle values are exactly `outline`, `learning`, `reviewed`, and `complete`.
- Use `last_updated: 2026-08-17` on files created or materially migrated in this implementation; add `last_reviewed` only after a real learner review.
- Use one canonical π0.5 roadmap at `tracks/pi05/roadmap.md`.
- Use primary sources for technical references: original papers, official project pages, official documentation, and official repositories.
- Daily learning may happen on `main`; structural migrations use a branch and PR.
- Use explicit Git paths when staging. Do not use `git add -A` in a mixed worktree.
- Do not merge the Draft PR as part of this plan.

---

## File Structure Map

### Repository governance

- `README.md`: public repository entry point, status legend, learning map, and navigation.
- `STUDY-WORKFLOW.md`: the question → evidence → explanation → practice → review → commit learning loop and two-computer synchronization rules.
- `PROGRESS.md`: source of truth for article counts and lifecycle status.
- `LICENSE`: concise CC BY 4.0 notice with the official legal-code link and SPDX identifier.
- `.gitignore`: prevents papers, LaTeX builds, temporary data, and editor files from being staged.
- `.gitattributes`: preserves UTF-8-friendly text behavior and stable line endings.

### Learning content

- `notes/foundations/neural-networks-and-vlm.md`: the current CNN/RNN/LSTM/Transformer/VLM learning note.
- `tracks/pi05/README.md`: π0.5 track entry point.
- `tracks/pi05/roadmap.md`: merged and deduplicated π0.5 roadmap.
- `tracks/pi05/prerequisites/README.md`: first-stage navigation.
- `tracks/pi05/prerequisites/01-robot-task-objects.md` through `09-generative-action-intuition.md`: nine expanded prerequisite chapters.
- `tracks/pi05/prerequisites/appendix-state-expansion.md`: detailed state appendix linked from chapter 01.
- `tracks/pi05/stages/README.md`: stages 2–8 navigation.
- `tracks/pi05/stages/02-imitation-and-robot-data.md` through `08-evaluation-and-reproduction.md`: seven stage overviews.
- `tracks/pi05/outlines/README.md`: forty-outline navigation and status disclaimer.
- `tracks/pi05/outlines/*.md`: forty numbered outlines copied from the approved source set.
- `articles/minimum-prerequisites-for-vla.md`: standalone long-form VLA prerequisite article.
- `assets/vla/*`: four assets referenced by the long-form article.
- `references/README.md`: paper links, reading order, evidence questions, and study status.
- `templates/study-note.md`, `templates/paper-reading.md`, `templates/experiment-log.md`: repeatable learning templates.
- `latex/README.md`: build and source notes.
- `latex/pi05-prerequisites.tex`, `latex/pi05-learning-order.tex`, `latex/pi05-stage-articles.tex`: source only.

### Validation

- `scripts/validate-learning-repo.ps1`: validates public boundaries, front matter, forty outlines, and local Markdown links.
- `tests/validate-learning-repo.ps1`: self-contained test runner that creates temporary valid and invalid repositories and checks validator exit codes.

---

### Task 1: Establish the GitHub baseline for the isolated content branch

**Files:**
- Existing: `docs/superpowers/specs/2026-08-16-robot-learning-notes-design.md`
- Existing: `docs/superpowers/plans/2026-08-17-robot-learning-notes.md`

**Interfaces:**
- Consumes: approved public-repository design, the existing isolated branch `agent/organize-learning-repo`, and an authenticated GitHub CLI session.
- Produces: public remote `origin` and remote `main`; the isolated content branch remains local until Task 8.

- [ ] **Step 1: Confirm the local baseline contains only intentional tracked files**

Run:

```powershell
git -c safe.directory=$($PWD.Path) status -sb
git -c safe.directory=$($PWD.Path) log --oneline --decorate -5
git -c safe.directory=$($PWD.Path) ls-files
```

Expected: the linked worktree is on `agent/organize-learning-repo`, based on local `main`. The original checkout may still contain the current learning note and `tmp/` as untracked files; neither may be included in the initial remote baseline.

- [ ] **Step 2: Verify GitHub CLI and authentication**

Run:

```powershell
gh --version
gh auth status
$taskLogin = gh api user --jq .login
$taskLogin
```

Expected: `gh` is installed, authentication succeeds, and `$taskLogin` is a non-empty GitHub login. If authentication fails, stop and ask the user to run `gh auth login`; do not create a repository under an assumed account.

- [ ] **Step 3: Confirm the target repository does not already exist**

Run:

```powershell
gh repo view "$taskLogin/robot-learning-notes" --json nameWithOwner,visibility,defaultBranchRef
```

Expected: command reports that the repository was not found. If it exists, stop and ask whether to use it or choose another name.

- [ ] **Step 4: Create the public remote from the approved baseline**

Run:

```powershell
gh repo create "$taskLogin/robot-learning-notes" `
  --public `
  --description "Personal notes on robot learning, VLM/VLA, π0, and π0.5"
git -c safe.directory=$($PWD.Path) remote add origin "https://github.com/$taskLogin/robot-learning-notes.git"
git -c safe.directory=$($PWD.Path) push -u origin main
```

Expected: GitHub creates a Public repository, `origin` points to it, and only committed local `main` is pushed; the isolated branch is not pushed yet.

- [ ] **Step 5: Verify the remote and isolated content branch**

Run:

```powershell
git -c safe.directory=$($PWD.Path) remote -v
git -c safe.directory=$($PWD.Path) ls-remote --heads origin main
git -c safe.directory=$($PWD.Path) branch --show-current
git -c safe.directory=$($PWD.Path) status -sb
```

Expected: `origin` points to the new repository, remote `main` exists, and the existing isolated branch remains `agent/organize-learning-repo`.

---

### Task 2: Add repository governance and learning workflow

**Files:**
- Create: `README.md`
- Create: `STUDY-WORKFLOW.md`
- Create: `PROGRESS.md`
- Create: `LICENSE`
- Create: `.gitignore`
- Create: `.gitattributes`
- Create: `templates/study-note.md`
- Create: `templates/paper-reading.md`
- Create: `templates/experiment-log.md`

**Interfaces:**
- Consumes: lifecycle names and repository structure from the approved design.
- Produces: public navigation, synchronization rules, metadata templates, and staging exclusions used by every later task.

- [ ] **Step 1: Create the staging and line-ending rules**

Create `.gitignore` with exactly these categories:

```gitignore
# Local working data
.worktrees/
tmp/
*.bak
*.tmp

# Papers and rendered documents
*.pdf

# LaTeX build artifacts
build/
*.aux
*.fdb_latexmk
*.fls
*.log
*.out
*.synctex.gz
*.toc
*.xdv

# Editor and OS files
.DS_Store
Thumbs.db
.idea/
.vscode/
```

Create `.gitattributes`:

```gitattributes
* text=auto
*.md text eol=lf
*.tex text eol=lf
*.svg text eol=lf
*.ps1 text eol=crlf
*.png binary
```

- [ ] **Step 2: Create the license notice**

Create `LICENSE` containing:

```text
Creative Commons Attribution 4.0 International

Except where otherwise noted, the original documentation and learning notes
in this repository are licensed under the Creative Commons Attribution 4.0
International License (CC BY 4.0).

SPDX-License-Identifier: CC-BY-4.0
Legal code: https://creativecommons.org/licenses/by/4.0/legalcode

Third-party papers, links, names, and referenced materials remain the property
of their respective authors and rights holders and are not relicensed here.
```

- [ ] **Step 3: Create the repository entry point**

Create `README.md` with these sections in this order:

```markdown
# Robot Learning Notes

> Personal learning notes; not official documentation from Physical Intelligence.

## What this repository covers
## Recommended starting points
## Learning tracks
## Content status
## Current snapshot
## Repository map
## How to study on two computers
## Attribution and license
```

The status section must define all four values and explicitly state that forty π0.5 articles are outlines under continuous development. The starting points must link to `STUDY-WORKFLOW.md`, `notes/foundations/neural-networks-and-vlm.md`, `tracks/pi05/README.md`, and `PROGRESS.md`.

- [ ] **Step 4: Document the learning loop and synchronization behavior**

Create `STUDY-WORKFLOW.md` with:

1. one-question learning scope;
2. expected output before reading;
3. primary-source evidence capture;
4. closed-book explanation;
5. π0/π0.5 formula, tensor, or code mapping;
6. self-test or minimum practice;
7. lifecycle update;
8. explicit-path commit;
9. `git pull --rebase` before starting on either computer;
10. conflict handling that preserves both versions and forbids destructive reset as a learning-sync strategy.

Include the exact daily command pattern:

```powershell
git pull --rebase
git add -- path/to/changed-note.md PROGRESS.md
git commit -m "study: explain self-attention routing"
git push
```

- [ ] **Step 5: Create honest initial progress and three templates**

Create `PROGRESS.md` with a table containing rows for Foundations and π0.5 stages 1–8. At this point use `pending migration` in the notes column rather than claiming imported files exist; later tasks replace it with exact counts.

Each template must include valid YAML front matter with `last_updated`, but must not include `last_reviewed`. Use these bodies:

- `study-note.md`: learning goal, prerequisites, core concept, formula, π0/π0.5 mapping, practice, misconceptions, acceptance questions, references, learning log.
- `paper-reading.md`: citation, why read it, section plan, claims with evidence location, architecture/data/training/experiments, unanswered questions, closed-book summary.
- `experiment-log.md`: objective, environment, hypothesis, configuration, data/checkpoint, metrics, observations, failure classification, conclusion, next controlled experiment.

- [ ] **Step 6: Validate and commit the governance unit**

Run:

```powershell
git -c safe.directory=$($PWD.Path) diff --check
git -c safe.directory=$($PWD.Path) status --short
git -c safe.directory=$($PWD.Path) add -- .gitignore .gitattributes LICENSE README.md STUDY-WORKFLOW.md PROGRESS.md templates
git -c safe.directory=$($PWD.Path) commit -m "establish learning repository workflow"
```

Expected: only the listed governance and template files are committed. The original checkout's learning note and `tmp/` remain outside this worktree and commit.

---

### Task 3: Migrate the foundation note and first-stage prerequisites

**Files:**
- Create: `notes/foundations/neural-networks-and-vlm.md`
- Create: `tracks/pi05/prerequisites/README.md`
- Create: `tracks/pi05/prerequisites/01-robot-task-objects.md`
- Create: `tracks/pi05/prerequisites/02-action-space.md`
- Create: `tracks/pi05/prerequisites/03-coordinate-and-camera.md`
- Create: `tracks/pi05/prerequisites/04-time-and-closed-loop.md`
- Create: `tracks/pi05/prerequisites/05-supervised-learning.md`
- Create: `tracks/pi05/prerequisites/06-behavior-cloning.md`
- Create: `tracks/pi05/prerequisites/07-transformer-basics.md`
- Create: `tracks/pi05/prerequisites/08-vlm-and-vla.md`
- Create: `tracks/pi05/prerequisites/09-generative-action-intuition.md`
- Create: `tracks/pi05/prerequisites/appendix-state-expansion.md`

**Interfaces:**
- Consumes: the approved foundation note at `$env:FOUNDATION_NOTE_SOURCE` and approved prerequisite Markdown files under `$env:PI05_SOURCE_DOCS`.
- Produces: lifecycle-tagged foundation and first-stage content linked only through repository-relative paths.

- [ ] **Step 1: Resolve and verify the approved read-only source**

Set `$env:PI05_SOURCE_DOCS` in the execution shell to the local directory that contains `pi05-learning-order.md`, `pi05-learning-roadmap.md`, and `pi05-prerequisites/`. Set `$env:FOUNDATION_NOTE_SOURCE` to the original checkout's Chinese-named learning-note file. Do not write either value into repository files.

Run:

```powershell
$taskSource = (Resolve-Path -LiteralPath $env:PI05_SOURCE_DOCS).Path
Test-Path -LiteralPath (Join-Path $taskSource 'pi05-learning-order.md')
Test-Path -LiteralPath (Join-Path $taskSource 'pi05-prerequisites\01-robot-task-objects.md')
Test-Path -LiteralPath $env:FOUNDATION_NOTE_SOURCE
```

Expected: all three checks return `True`. If any check returns `False`, stop before copying.

- [ ] **Step 2: Copy the foundation note into its final location**

Copy `$env:FOUNDATION_NOTE_SOURCE` to `notes/foundations/neural-networks-and-vlm.md`, preserving its full Chinese content. Do not modify or delete the original checkout's source file. Add this front matter:

```yaml
---
title: 深度学习架构与 VLM 学习笔记
status: learning
track: foundations
last_updated: 2026-08-17
---
```

Add immediately below it:

```markdown
> 这是一份个人学习笔记。当前内容已整理，但仍需要通过闭卷复述、自测和后续资料核对完成复习。
```

- [ ] **Step 3: Copy the approved prerequisite sources**

Copy only these source files:

```text
pi05-prerequisites/01-robot-task-objects.md
pi05-prerequisites/02-action-space.md
pi05-prerequisites/03-coordinate-and-camera.md
pi05-prerequisites/04-time-and-closed-loop.md
pi05-prerequisites/05-supervised-learning.md
pi05-prerequisites/06-behavior-cloning.md
pi05-prerequisites/07-transformer-basics.md
pi05-prerequisites/08-vlm-and-vla.md
pi05-prerequisites/09-generative-action-intuition.md
pi05-prerequisites/01-2-2-state-expansion.md
```

Rename `01-2-2-state-expansion.md` to `appendix-state-expansion.md`. Do not copy the source `README.md`, `00-structure.md`, `build/`, blog package, or paper directory in this step.

- [ ] **Step 4: Add lifecycle metadata and source boundaries**

For each chapter and the appendix, derive the YAML title from its first H1 by removing the leading `# `, then add the remaining fixed fields below it. For example, chapter 01 begins with:

```yaml
---
title: 01：机器人任务的基本对象
status: learning
track: pi05
stage: 1
last_updated: 2026-08-17
---
```

Do not add `last_reviewed`. Keep the existing article body and formulas. Add an explicit link from the state section in chapter 01 to `appendix-state-expansion.md`, and add a backlink from the appendix to chapter 01.

- [ ] **Step 5: Replace paper-file links and create first-stage navigation**

Replace every link matching the old local paper directory with an anchor in `../../../references/README.md`. Do not retain any `.pdf` relative link.

Create `tracks/pi05/prerequisites/README.md` with:

- a stage objective;
- ordered links to chapters 01–09;
- a separate appendix link;
- lifecycle disclaimer stating that all chapters start as `learning` until the learner completes their acceptance questions;
- a link back to `../README.md`.

- [ ] **Step 6: Verify migration boundaries**

Run:

```powershell
(Get-ChildItem -File 'tracks/pi05/prerequisites' -Filter '*.md').Count
rg -n '[A-Za-z]:\\|pi05-papers|\.pdf\)' notes tracks/pi05/prerequisites
rg -L '^status: learning$' notes/foundations/*.md tracks/pi05/prerequisites/*.md
git -c safe.directory=$($PWD.Path) diff --check
```

Expected: prerequisite directory contains 11 Markdown files including its README; sensitive/local-path scan returns no matches; every learning article except README contains `status: learning`.

- [ ] **Step 7: Commit the migrated learning unit**

Run:

```powershell
git -c safe.directory=$($PWD.Path) add -- notes/foundations tracks/pi05/prerequisites
git -c safe.directory=$($PWD.Path) commit -m "migrate foundations and pi0.5 prerequisites"
```

Expected: the isolated worktree contains only the final English-path note plus prerequisite content; the original checkout's source note remains untouched.

---

### Task 4: Build the canonical π0.5 roadmap, stage overviews, and forty outlines

**Files:**
- Create: `tracks/pi05/README.md`
- Create: `tracks/pi05/roadmap.md`
- Create: `tracks/pi05/stages/README.md`
- Create: seven files under `tracks/pi05/stages/`
- Create: `tracks/pi05/outlines/README.md`
- Create: forty numbered files under `tracks/pi05/outlines/`

**Interfaces:**
- Consumes: two roadmap sources, seven stage overview sources, and forty outline sources under `$env:PI05_SOURCE_DOCS`.
- Produces: one deduplicated learning route with stable stage and outline navigation.

- [ ] **Step 1: Write the π0.5 track entry point**

Create `tracks/pi05/README.md` with these sections:

```markdown
# π0.5 Learning Track
## Scope and disclaimer
## How to use this track
## Eight-stage map
## Current status
## Primary references
## Expected final outputs
```

Link to `roadmap.md`, `prerequisites/README.md`, `stages/README.md`, `outlines/README.md`, and `../../references/README.md`. State that π0.5 is learned through eight stages and that the forty detailed articles are outlines under continuous development.

- [ ] **Step 2: Merge both roadmap sources into one canonical document**

Create `tracks/pi05/roadmap.md` using unique content from both source roadmaps. Use exactly these top-level sections:

1. `How to use the roadmap` — lifecycle and priority meanings;
2. `Knowledge map` — robot/control, learning, Transformer/VLM, generative action, π0, π0.5, practice/evaluation;
3. `Eight stages` — prerequisites; imitation/data; Transformer/VLM; generative action; π0/openpi; π0.5/co-training; openpi practice; evaluation/reproduction;
4. `Paper reading order` — DAgger, Transformer, ViT, RT-1, RT-2, Diffusion Policy, Flow Matching, π0, π0.5;
5. `Practice ladder` — inference, tensor tracing, simulation evaluation, data conversion, small fine-tune, failure analysis;
6. `Expected outputs` — architecture map, tensor table, evidence-backed π0/π0.5 comparison, experiment report.

Remove duplicated explanations already present in prerequisite chapters. Fix malformed or incomplete external URLs by either replacing them with the canonical primary-source URL listed in Task 5 or omitting the non-core reference.

- [ ] **Step 3: Copy and tag the seven stage overviews**

Copy source files `02-imitation-and-robot-data.md` through `08-evaluation-and-reproduction.md` into `tracks/pi05/stages/`. Add `status: learning`, `track: pi05`, the numeric `stage`, and `last_updated: 2026-08-17`. For every old article link, keep its existing basename and replace its directory with `../outlines/`; for example, `articles/02-01-demonstration.md` becomes `../outlines/02-01-demonstration.md`.

Create `tracks/pi05/stages/README.md` with ordered stage links, one-sentence outcomes, and links back to `../README.md` and `../roadmap.md`.

- [ ] **Step 4: Copy exactly forty outline files**

Copy only files with prefixes `02-01` through `08-06` from the approved source article directory. Preserve filenames exactly. Derive the title from the file's first H1 and derive the integer stage from the first two filename digits. For example, `02-01-demonstration.md` receives:

```yaml
---
title: 02-01：专家示范
status: outline
track: pi05
stage: 2
last_updated: 2026-08-17
---
```

Add this blockquote below the front matter in every outline:

```markdown
> 状态：持续更新。本页目前是学习提纲，不代表已经完成学习、验证或事实核对。
```

Keep the existing learning goal, concepts, π0/π0.5 relationship, practice, misconceptions, and acceptance criteria. Do not expand the forty bodies in this migration.

- [ ] **Step 5: Create the outline index and verify the invariant**

Create `tracks/pi05/outlines/README.md` grouped into stages 2–8 with all forty links and the same continuous-update disclaimer.

Run:

```powershell
$taskOutlines = Get-ChildItem -File 'tracks/pi05/outlines' -Filter '*.md' | Where-Object Name -ne 'README.md'
$taskOutlineCount = $taskOutlines.Count
$taskOutlineStatusCount = (rg -l '^status: outline$' tracks/pi05/outlines/*.md | Measure-Object).Count
$taskOutlineNoticeCount = (rg -l '状态：持续更新' tracks/pi05/outlines/*.md | Measure-Object).Count
@($taskOutlineCount, $taskOutlineStatusCount, $taskOutlineNoticeCount)
```

Expected: output is `40`, `40`, `40`.

- [ ] **Step 6: Verify navigation and commit**

Run:

```powershell
rg -n '[A-Za-z]:\\|pi05-papers|\.pdf\)' tracks/pi05
git -c safe.directory=$($PWD.Path) diff --check
git -c safe.directory=$($PWD.Path) add -- tracks/pi05/README.md tracks/pi05/roadmap.md tracks/pi05/stages tracks/pi05/outlines
git -c safe.directory=$($PWD.Path) commit -m "add pi0.5 roadmap and learning outlines"
```

Expected: no local path or PDF-link matches; one track entry point, one roadmap, seven stage overviews, and forty outlines are committed.

---

### Task 5: Add the standalone article, assets, references, and LaTeX sources

**Files:**
- Create: `articles/minimum-prerequisites-for-vla.md`
- Create: `assets/vla/vla-prerequisites-hero.png`
- Create: `assets/vla/vla-dataflow.svg`
- Create: `assets/vla/closed-loop-control.svg`
- Create: `assets/vla/vlm-vla-boundary.svg`
- Create: `references/README.md`
- Create: `latex/README.md`
- Create: `latex/pi05-prerequisites.tex`
- Create: `latex/pi05-learning-order.tex`
- Create: `latex/pi05-stage-articles.tex`

**Interfaces:**
- Consumes: approved blog package, LaTeX source files, and primary-source URLs.
- Produces: one publishable article, referenced assets, a canonical paper index, and source-only printable documents.

- [ ] **Step 1: Copy the article and only its referenced assets**

Copy the long-form Markdown article and the four named assets from the approved blog package. Do not copy the blog-package README or its duplicate references file.

Add this front matter to the article:

```yaml
---
title: 读懂 VLA 与 π0.5 的最小前置知识
status: learning
track: pi05
stage: 1
last_updated: 2026-08-17
---
```

Rewrite the four image paths to `../assets/vla/vla-prerequisites-hero.png`, `../assets/vla/vla-dataflow.svg`, `../assets/vla/closed-loop-control.svg`, and `../assets/vla/vlm-vla-boundary.svg`. Replace local-paper links with anchors in `../references/README.md`.

- [ ] **Step 2: Create the canonical primary-reference index**

Create `references/README.md` with one section per source and a stable Markdown anchor. Include these canonical URLs:

```text
DAgger: https://arxiv.org/abs/1011.0686
Transformer: https://arxiv.org/abs/1706.03762
Vision Transformer: https://arxiv.org/abs/2010.11929
RT-1: https://arxiv.org/abs/2212.06817
RT-2: https://arxiv.org/abs/2307.15818
Diffusion Policy: https://arxiv.org/abs/2303.04137
Flow Matching: https://arxiv.org/abs/2210.02747
π0: https://www.physicalintelligence.company/download/pi0.pdf
π0.5: https://arxiv.org/abs/2504.16054
openpi: https://github.com/Physical-Intelligence/openpi
```

For every source include: why it is in the route, suggested sections, two or more evidence questions, π0/π0.5 relevance, and current lifecycle status. Linking to an official PDF is allowed; storing a PDF file is not.

- [ ] **Step 3: Copy LaTeX source only and document its role**

Copy the three approved `.tex` source files into `latex/`. Do not copy `build/` or any generated extension. Update source-relative links so they reference repository locations or the primary-reference index conceptually; no source-workspace path may remain.

Create `latex/README.md` explaining:

- Markdown is canonical for ongoing learning;
- LaTeX is a printable snapshot and may lag behind Markdown;
- build artifacts are ignored;
- a local TeX installation can compile each source into a user-chosen output directory.

- [ ] **Step 4: Verify article assets, references, and source-only LaTeX**

Run:

```powershell
Get-ChildItem -File assets/vla | Select-Object Name,Length
rg -n '[A-Za-z]:\\|pi05-papers|\.\./.*blog-package' articles references latex
Get-ChildItem -File -Recurse latex | Where-Object Extension -notin '.md','.tex'
git -c safe.directory=$($PWD.Path) diff --check
```

Expected: exactly four assets are present; no local/source-package matches; the LaTeX extension check returns nothing.

- [ ] **Step 5: Commit the publishing assets unit**

Run:

```powershell
git -c safe.directory=$($PWD.Path) add -- articles assets/vla references latex
git -c safe.directory=$($PWD.Path) commit -m "add VLA article references and print sources"
```

---

### Task 6: Implement the repository validator test-first

**Files:**
- Create: `tests/validate-learning-repo.ps1`
- Create: `scripts/validate-learning-repo.ps1`

**Interfaces:**
- Produces: `scripts/validate-learning-repo.ps1 -Root $Root`; exit `0` means all rules pass, exit `1` means one or more violations and every violation is printed to stderr.
- Consumes: repository-relative Markdown links, YAML lifecycle metadata, and the forty-outline invariant.

- [ ] **Step 1: Write a failing self-contained validator test runner**

Create `tests/validate-learning-repo.ps1`. It must create a unique directory under `[IO.Path]::GetTempPath()`, build a minimal valid repository with:

- one learning article with valid front matter;
- an outline directory containing forty generated `NN-title.md` files with `status: outline` and `状态：持续更新`;
- one valid relative Markdown link;
- no forbidden extensions.

Define this helper:

```powershell
function Invoke-ValidationCase {
    param(
        [Parameter(Mandatory)] [string] $Root,
        [Parameter(Mandatory)] [int] $ExpectedExitCode,
        [Parameter(Mandatory)] [string] $Name
    )

    & $taskPowerShell -NoProfile -File $taskValidator -Root $Root
    if ($LASTEXITCODE -ne $ExpectedExitCode) {
        throw "$Name expected exit $ExpectedExitCode but received $LASTEXITCODE"
    }
}
```

Run five cases, rebuilding the fixture between cases:

1. valid fixture expects `0`;
2. add `paper.pdf`, expect `1`;
3. add `[broken](missing.md)`, expect `1`;
4. change one outline to `status: learning`, expect `1`;
5. add a Windows absolute path to a Markdown file, expect `1`.

Always delete only the unique temporary fixture in a `finally` block after verifying its resolved path starts with `[IO.Path]::GetTempPath()`.

- [ ] **Step 2: Run the test and verify the expected failure**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/validate-learning-repo.ps1
```

Expected: FAIL because `scripts/validate-learning-repo.ps1` does not exist.

- [ ] **Step 3: Implement the validator interface**

Create `scripts/validate-learning-repo.ps1` with:

```powershell
param(
    [Parameter()]
    [string] $Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$taskErrors = [System.Collections.Generic.List[string]]::new()
```

Implement these exact checks:

1. resolve `$Root` and reject a missing directory;
2. enumerate files while excluding `.git` and `tmp`;
3. reject `.pdf`, `.aux`, `.fdb_latexmk`, `.fls`, `.log`, `.out`, `.synctex.gz`, `.toc`, and `.xdv`;
4. reject path segments named `interviews`, `profiles`, `inbox`, `growth`, `resume`, or `transcript`;
5. reject Windows absolute paths matching `[A-Za-z]:\\` inside Markdown and TeX files;
6. require valid `status` and `last_updated` front matter on Markdown learning content under `notes/`, `tracks/pi05/prerequisites/`, `tracks/pi05/outlines/`, and `articles/`, excluding any `README.md`;
7. require exactly forty non-README outline files;
8. require every outline to contain `status: outline` and `状态：持续更新`;
9. parse Markdown links, ignore `http:`, `https:`, `mailto:`, and fragment-only targets, remove anchors from local targets, and reject missing repository-relative targets;
10. print every accumulated error with prefix `ERROR:` and exit `1`, otherwise print a summary containing `40 outlines` and exit `0`.

- [ ] **Step 4: Run the test suite and repository validator**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/validate-learning-repo.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-learning-repo.ps1 -Root .
```

Expected: all five fixture cases pass and the real repository exits `0` with a summary mentioning forty outlines.

- [ ] **Step 5: Commit validator and tests**

Run:

```powershell
git -c safe.directory=$($PWD.Path) add -- scripts/validate-learning-repo.ps1 tests/validate-learning-repo.ps1
git -c safe.directory=$($PWD.Path) commit -m "validate learning repository boundaries"
```

---

### Task 7: Finalize progress, navigation, and public-content QA

**Files:**
- Modify: `README.md`
- Modify: `PROGRESS.md`
- Modify as validation requires: repository-relative links in imported Markdown/LaTeX files

**Interfaces:**
- Consumes: complete migrated file tree and validator.
- Produces: accurate status counts, complete three-click navigation, and a clean public diff against `main`.

- [ ] **Step 1: Calculate actual lifecycle counts**

Run:

```powershell
$taskMarkdown = Get-ChildItem -File -Recurse notes,tracks,articles -Filter '*.md' | Where-Object Name -ne 'README.md'
$taskStatusRows = foreach ($taskFile in $taskMarkdown) {
    $taskStatus = Select-String -LiteralPath $taskFile.FullName -Pattern '^status: (outline|learning|reviewed|complete)$' | Select-Object -First 1
    [pscustomobject]@{ File = $taskFile.FullName; Status = $taskStatus.Matches.Groups[1].Value }
}
$taskStatusRows | Group-Object Status | Select-Object Name,Count
```

Expected: exactly forty `outline`; imported expanded content is `learning`; no file is silently counted with an empty status.

- [ ] **Step 2: Replace provisional progress with exact counts**

Update `PROGRESS.md` so every row contains:

- stage name;
- total learning articles;
- outline count;
- learning count;
- reviewed count;
- complete count;
- next recommended article;
- last updated date.

Add a note that stage overview pages are navigation/plan documents and are not counted as completed detailed articles.

- [ ] **Step 3: Complete root navigation**

Update the root `README.md` current snapshot with the measured counts. Verify these paths exist from the root page:

1. foundations note in one click;
2. π0.5 track in one click;
3. any stage in at most two clicks;
4. any outline in at most three clicks;
5. reference index and workflow in one click.

- [ ] **Step 4: Run public-boundary and repository checks**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests/validate-learning-repo.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-learning-repo.ps1 -Root .
git -c safe.directory=$($PWD.Path) diff --check main...HEAD
git -c safe.directory=$($PWD.Path) diff --name-status main...HEAD
git -c safe.directory=$($PWD.Path) status --short
```

Expected: tests and repository validation pass; diff check prints nothing; diff contains only the approved repository structure; `tmp/` and `.worktrees/` are ignored; the isolated worktree has no duplicate root learning note.

- [ ] **Step 5: Review for accidental personal data and unapproved binaries**

Run:

```powershell
git -c safe.directory=$($PWD.Path) ls-files | rg -i 'interviews|profiles|inbox|growth|resume|transcript|\.pdf$'
git -c safe.directory=$($PWD.Path) grep -n -E '[A-Za-z]:\\|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|1[3-9][0-9]{9}' -- '*.md' '*.tex'
```

Expected: both scans return no matches. If a false positive is an intentional generic example, replace it with a non-personal placeholder rather than weakening the scan.

- [ ] **Step 6: Commit final navigation changes**

Run:

```powershell
git -c safe.directory=$($PWD.Path) add -- README.md PROGRESS.md
git -c safe.directory=$($PWD.Path) commit -m "finalize learning progress navigation"
```

If link fixes were needed, add only the exact repaired files to this commit and list them in the commit review.

---

### Task 8: Push the content branch and open a Draft PR

**Files:**
- No new repository files unless a final validation fix is required.

**Interfaces:**
- Consumes: validated branch `agent/organize-learning-repo` and GitHub remote `origin`.
- Produces: pushed branch and a Draft PR targeting `main`.

- [ ] **Step 1: Confirm publish scope and commit history**

Run:

```powershell
git -c safe.directory=$($PWD.Path) status -sb
git -c safe.directory=$($PWD.Path) log --oneline --decorate main..HEAD
git -c safe.directory=$($PWD.Path) diff --stat main...HEAD
git -c safe.directory=$($PWD.Path) diff --name-only main...HEAD
```

Expected: worktree is clean; commits correspond to governance, prerequisites, roadmap/outlines, article/references/LaTeX, validation, and final navigation; every changed path is approved.

- [ ] **Step 2: Re-run final checks immediately before push**

Run:

```powershell
gh auth status
powershell -NoProfile -ExecutionPolicy Bypass -File tests/validate-learning-repo.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-learning-repo.ps1 -Root .
git -c safe.directory=$($PWD.Path) diff --check main...HEAD
```

Expected: authentication and all validations succeed.

- [ ] **Step 3: Push with tracking**

Run:

```powershell
git -c safe.directory=$($PWD.Path) push -u origin agent/organize-learning-repo
```

Expected: the branch is visible on GitHub and tracks `origin/agent/organize-learning-repo`.

- [ ] **Step 4: Create the Draft PR through the GitHub app connector**

Use the GitHub connector's pull-request creation capability with:

```text
repository: the value of `$taskLogin` followed by `/robot-learning-notes`
base: main
head: agent/organize-learning-repo
draft: true
title: Organize robot learning notes
```

Use this PR body:

```markdown
## What changed

- established a standalone public learning repository and study workflow
- consolidated the neural-network/VLM notes and the π0.5 roadmap
- migrated nine prerequisite chapters and seven stage overviews
- published forty clearly labeled, continuously updated outlines
- added the VLA long-form article, primary references, templates, and LaTeX sources
- added validation for links, lifecycle metadata, sensitive paths, paper PDFs, and build artifacts

## Why

The material previously lived beside unrelated private records and had several overlapping entry points. This structure creates a safe single source of truth that can be synchronized across computers.

## Content status

Expanded notes start as `learning`. The forty later-stage articles start as `outline`; they are not presented as completed or reviewed work.

## Validation

- validator fixture tests pass
- repository validation passes with exactly forty outlines
- Markdown local-link and metadata checks pass
- sensitive-path, contact-pattern, PDF, and LaTeX build-artifact scans pass
- `git diff --check main...HEAD` passes
```

If the connector cannot infer repository or branch metadata, use this exact fallback:

```powershell
$taskBody = Join-Path ([IO.Path]::GetTempPath()) 'robot-learning-notes-pr.md'
$taskPrBody = @'
## What changed

- established a standalone public learning repository and study workflow
- consolidated the neural-network/VLM notes and the π0.5 roadmap
- migrated nine prerequisite chapters and seven stage overviews
- published forty clearly labeled, continuously updated outlines
- added the VLA long-form article, primary references, templates, and LaTeX sources
- added validation for links, lifecycle metadata, sensitive paths, paper PDFs, and build artifacts

## Why

The material previously lived beside unrelated private records and had several overlapping entry points. This structure creates a safe single source of truth that can be synchronized across computers.

## Content status

Expanded notes start as `learning`. The forty later-stage articles start as `outline`; they are not presented as completed or reviewed work.

## Validation

- validator fixture tests pass
- repository validation passes with exactly forty outlines
- Markdown local-link and metadata checks pass
- sensitive-path, contact-pattern, PDF, and LaTeX build-artifact scans pass
- `git diff --check main...HEAD` passes
'@
Set-Content -LiteralPath $taskBody -Value $taskPrBody -Encoding UTF8
gh pr create --draft --base main --head agent/organize-learning-repo --title "Organize robot learning notes" --body-file $taskBody
```

- [ ] **Step 5: Verify the published result without merging**

Run:

```powershell
gh repo view --json nameWithOwner,visibility,defaultBranchRef,url
gh pr view --json number,title,isDraft,baseRefName,headRefName,url,state
```

Expected: repository is Public, default branch is `main`, PR is open and Draft, base is `main`, and head is `agent/organize-learning-repo`. Report repository URL, branch, commits, validations, and Draft PR URL to the user. Do not merge.

---

## Plan Self-Review Checklist

- [ ] Every approved design section maps to at least one task.
- [ ] Exactly one canonical roadmap is produced.
- [ ] Exactly forty outline files are copied and validated.
- [ ] Existing expanded content is marked `learning`, not falsely reviewed.
- [ ] No task copies the source workspace wholesale.
- [ ] No paper PDF or LaTeX build artifact is staged.
- [ ] Local absolute paths are runtime-only and never written into repository content.
- [ ] The remote is public and created only after account authentication is known.
- [ ] Git staging uses explicit paths.
- [ ] The publish step creates a Draft PR and does not merge it.
