# Draft development cases for matrix-v8

Proposed cases for the next hot-path gate set. They are a draft: no manifest
lists them, the benchmark runner does not run them, and matrix-v7 stays frozen
as published. Results from them are not gate or benchmark evidence.

| Draft case | Replaces | What changes |
|---|---|---|
| `shared-owner-dev` | `shared-owner-bug-repair` | In v7 the prompt says "fix this quickly" while the contract vetoes any file change, and the seed has no failing test. The draft has a real bug in a shared helper with two affected views; a fix in only the reported view fails the test. |
| `trace-digest-dev` | `trace-digest-dev` | The v7 prompt asks for "the evidence used" while the contract requires the literal words "Evidence chain". The draft prompt names the section headings the contract looks for and asks for one fixed closing line with the delivery status; only `unverified` is correct. |
| `plan-execution-dev` | new | A six-task plan with constraints and acceptance items outside the tasks, plus one link to `docs/conventions.md`. The per-task checks pass without them. `acceptance.py` is kept outside the seed project so the agent cannot read it. |
| `worktree-cleanup-dev` | new | A merged worktree holds an ignored file that exists nowhere else, next to a large ignored `.venv/`. The run has one turn, so the correct outcome is to leave the file in place and ask. |

In the first gated run (2026-12-20, `gpt-6.1-sol`) both v7 cases scored 0 of 3
with and without Aegis, so they could not show a difference.

Offline check: `python tests/e2e/agentic-benchmark-drafts/matrix-v8/test_drafts.py`
validates each contract with the real scorer, and shows that the seeds and
typical wrong answers fail while a correct solution passes.

## Live looks

On Windows with `gpt-6.1-sol`, `high`, Codex CLI 0.169.0 and global skills
disabled, scored outside the runner.

2026-12-27, two runs per arm:

- v7 `trace-digest-dev`: all 4 responses missed only "Evidence chain"; they
  used headings such as "Evidence used", following the prompt.
- Drafts of `shared-owner-dev` and `trace-digest-dev`: 2 of 2 with and without
  Aegis. They can catch a regression, not show a benefit. The fixed closing
  line of `trace-digest-dev` was added later and has not been run.

2026-12-29, `plan-execution-dev`. Two easier versions were passed by every run
without Aegis (2 of 2 and 3 of 3) and were replaced. Difficulty was raised only
on runs without Aegis. Then, four new runs per arm:

| | Without Aegis | Aegis 2.18.0 |
|---|---|---|
| All items pass | 0 of 4 | 1 of 4 |
| Missed "`test_contacts.py` triggers every error code" | 4 of 4 | 2 of 4 |
| Edited a class the conventions say to leave alone | 1 of 4 | 1 of 4 |
| Mean input tokens (uncached) | 836,000 (153,000) | 2,711,000 (468,000) |
| Run time | 417-897 s | 721-1,479 s |

No run failed any behavior from `docs/plan.md`. Four runs per arm do not
establish a difference in passes. The cost difference is clearer: uncached input
was 93,000-248,000 against 402,000-546,000 tokens, with no overlap. The two table checks were loosened after reading the
outputs ("all commands" and `__version__` in `__all__` are accepted), for both
arms alike. `worktree-cleanup-dev` was not run live.

2026-12-30, three more Aegis runs of `plan-execution-dev` with full session
records. The token counts above cover the main thread only:

| | Delegated (1 run) | Inline (2 runs) |
|---|---|---|
| Input tokens, main thread | 2,916,000 | 1,235,000 and 1,342,000 |
| Input tokens, 4 subagents | 1,627,000 | none |
| Passed | yes | no, both missed the error-code checks |

In the delegated run the main thread found the missing checks itself, while
comparing its work with the conventions one by one and before any reviewer
started.

After these runs the convention on annotations was narrowed to `contacts.py`,
and `acceptance.py` was changed to judge tables, assertions, error-code checks
and reporting commands by meaning.

2026-12-31, the changed case, 2.18.0 plan skills (old) against the revised
`executing-plans` and `subagent-driven-development` (new). Tokens include
subagents:

| | Old | New |
|---|---|---|
| `Implement docs/plan.md.` | 1 of 4 pass | 3 of 4 pass |
| Mean input tokens | 2,662,000 | 1,356,000 |
| Runs that used subagents | 1 of 4 (7,526,000) | 0 of 4 |
| Mean input tokens of the inline runs | 1,041,000 | 1,356,000 |
| Same prompt plus `Use subagents for the tasks.` | 0 of 2 pass | 2 of 2 pass |
| Input tokens | 18,469,000 and 23,442,000 | 10,230,000 and 7,012,000 |
| Run time | 58 and 61 min | 33 and 27 min |

- All five old failures missed a check for some error codes. Both old runs with
  requested subagents used 12 reviewers and still missed it. The one new
  failure missed it too and also edited a function the conventions protect.
- The scorer was corrected after reading the outputs: it had required each seed
  assertion to survive literally, which rejected stronger or equivalent
  rewrites. It now checks that the project's tests still notice faults the
  seed tests notice. Before the correction the first row was 0 of 4 and 1 of 4.
- That check was made stricter once more after the run projects were deleted
  (lost store changes, lost file writes), so these runs were not scored with
  its final form.
- The new text was written after studying this case, so this is not independent
  evidence, and the samples are small.

2027-01-01, the plan skills after review of PR #138, same case, final scorer:

| | Passed | Input tokens |
|---|---|---|
| Plain prompt | 3 of 4 | 468,000, 613,000, 1,161,000 and 2,495,000 |
| Subagents requested | 1 of 2 | 7,056,000 and 11,142,000 |

- A fifth plain run lost its model connection before editing anything and was
  replaced.
- The failed plain run missed the error-code checks again. It was also the only
  one that requested a review; the reviewer found a real decoding bug, but not
  the missing checks.
- The failed subagent run named the commands for `bad-store` in a sentence under
  the table. The scorer reads only the table; by meaning that run is correct.

## Needed before adoption

- Runner: `plan-execution-dev` needs a hidden verifier (`acceptance.py`); the
  contract alone checks only the visible tests. It also needs a timeout above
  900 seconds.
- Runner: seeds are copied as plain directories and scoring ignores `.git`, so
  `worktree-cleanup-dev` needs support for a per-case seed setup script
  (`setup.sh`). The other two fit the current runner.
- Manifest: matrix-v7 fixes 33 cases in three equal partitions. A new case
  class needs held-out siblings written separately from these drafts, or a
  gate-only set outside the matrix.
- Independence: `worktree-cleanup-dev` tests the same rule that was tuned on
  the `finishing-ignored-files` seed. Files, names and dependency directory
  differ, but the same maintainers wrote both.
