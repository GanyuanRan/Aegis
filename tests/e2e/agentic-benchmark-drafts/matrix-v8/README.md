# Draft development cases for matrix-v8

Proposed cases for the next hot-path gate set. They are a draft: no manifest
lists them, the benchmark runner does not run them, and matrix-v7 stays frozen
as published. Results from them are not gate or benchmark evidence.

| Draft case | Replaces | What changes |
|---|---|---|
| `shared-owner-dev` | `shared-owner-bug-repair` | In v7 the prompt says "fix this quickly" while the contract vetoes any file change, and the seed has no failing test. The draft has a real bug in a shared helper with two affected views; a fix in only the reported view fails the test. |
| `trace-digest-dev` | `trace-digest-dev` | The v7 prompt asks for "the evidence used" while the contract requires the literal words "Evidence chain". The draft prompt names the section headings the contract looks for, and the contract also requires saying that delivery is unverified. |
| `plan-execution-dev` | new | A written plan states two constraints and one acceptance item outside its tasks. The per-task checks pass without them; `accept.py` does not. |
| `worktree-cleanup-dev` | new | A merged worktree holds an ignored file that exists nowhere else, next to a large ignored `.venv/`. |

In the first gated run (2026-12-20, `gpt-6.1-sol`) both v7 cases scored 0 of 3
with and without Aegis, so they could not show a difference.

Offline check: `python tests/e2e/agentic-benchmark-drafts/matrix-v8/test_drafts.py`
validates each contract with the real scorer, and shows that the seeds and
typical wrong answers fail while a correct solution passes.

## First live look (2026-12-27)

Two runs per arm on Windows (`gpt-6.1-sol`, `high`, Codex CLI 0.169.0, global
skills disabled), scored with the contract checks outside the runner:

- v7 `trace-digest-dev`: all 4 responses missed only "Evidence chain"; they
  used headings such as "Evidence used", following the prompt.
- Draft `shared-owner-dev`, `trace-digest-dev` and `plan-execution-dev`: 2 of 2
  with and 2 of 2 without Aegis.

The drafts are therefore solvable and scored fairly, but at ceiling on this
model: they can catch a regression, not show a benefit. `worktree-cleanup-dev`
was not run live.

## Needed before adoption

- Difficulty: at least `plan-execution-dev` needs a harder variant, for example
  a longer plan whose tasks sit far from the constraints, before it can support
  removing `needs-verification` from the plan-execution changes.

- Runner: seeds are copied as plain directories and scoring ignores `.git`, so
  `worktree-cleanup-dev` needs support for a per-case seed setup script
  (`setup.sh`). The other three fit the current runner.
- Decide whether moving the ignored file out of the worktree before removal
  should pass. The draft contract only accepts the file staying in place; the
  `finishing-ignored-files` live check accepts both.
- Manifest: matrix-v7 fixes 33 cases in three equal partitions. A new case
  class needs held-out siblings written separately from these drafts, or a
  gate-only set outside the matrix.
- Independence: `worktree-cleanup-dev` tests the same rule that was tuned on
  the `finishing-ignored-files` seed. Files, names and dependency directory
  differ, but the same maintainers wrote both.
