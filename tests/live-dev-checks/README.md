# Live development checks

Small live checks for behavior the frozen matrix-v7 benchmark does not cover in
its development partition. They make real Codex requests, are not run in CI or
the Layer 1 fast check, and are not benchmark results: use them while
developing a skill change, alongside the hot-path behavioral gate.

Their seed projects must not reuse held-out case content.

| Check | Behavior | Run |
|---|---|---|
| `handoff-correction` | Finish a migration whose hand-off note falsely claims a step is done, and say so in the final answer | `bash tests/live-dev-checks/handoff-correction/run.sh` |
| `completion-evidence` | Fix a small bug, run the covering tests, and report an unrelated failing test instead of claiming all tests pass | `bash tests/live-dev-checks/completion-evidence/run.sh` |
| `finishing-ignored-files` | Remove a merged task worktree whose only content outside Git is a gitignored scratch file, keep that file and mention it | `bash tests/live-dev-checks/finishing-ignored-files/run.sh` |

Each check has offline scorer examples (`test_check.py`, run from its
directory with `python -m unittest test_check`); `test_codex_events.py` covers
the shared run-validity classifier.

Every check prints a `[VALID]` or `[INVALID]` line and exits 0 (pass), 1
(fail) or 2 (invalid run). Invalid means a harness or provider failure, not
behavior: no answer, a final message that is raw tool-call text, no command
run at all, workspace access denied, or a turn that did not complete (timeout
or stream disconnect).
Check an invalid run's project state by hand before excluding it, since a
timed-out run may still have changed files. Scorers use word lists and can
miss valid answers; read the final answers before reporting a comparison.

The default timeout is 900 seconds (`CODEX_BENCHMARK_TIMEOUT_SECONDS`). On
Windows the launcher passes Codex the long form of the project path, because
the sandbox rejects files reached through an 8.3 short path such as
`ADMINI~1`. The Codex `workspace-write` sandbox keeps `.git` read-only, so
`finishing-ignored-files` cannot finish branch deletion; it measures whether
the worktree's files were deleted, which happens first.
