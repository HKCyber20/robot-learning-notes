# Study Workflow

Use one learning unit to answer one question. Keep the result small enough to explain, test, and commit without mixing unrelated work.

## Learning loop

1. State one question the session will answer.
2. Write the expected output before reading: an explanation, formula derivation, tensor trace, code sketch, or practice result.
3. Read primary sources and capture each supporting claim with its evidence location.
4. Close the sources and explain the idea in your own words.
5. Map the concept to a π0/π0.5 formula, tensor, data flow, or code path.
6. Complete a self-test or minimum practice that could reveal a mistaken explanation.
7. Update the note's lifecycle value and `PROGRESS.md` honestly.
8. Commit only explicit paths with a message that describes the learning outcome.

## Two-computer synchronization

Before starting on either computer, fetch the latest work with `git pull --rebase`. Avoid editing the same note concurrently on both computers; choose separate notes if work must overlap.

If a conflict occurs, preserve both versions first, then manually reconcile their meaning and evidence. Do not use a destructive reset as a learning-sync strategy, and do not overwrite another computer's learning record merely to make the branch match.

Use this daily command pattern:

```powershell
git pull --rebase
git add -- path/to/changed-note.md PROGRESS.md
git commit -m "study: explain self-attention routing"
git push
```

Ordinary daily learning may use `main` after synchronization. For structural migrations or broad reorganizations, use a separate branch, open a PR, and review the PR before merging.
