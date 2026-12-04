# Live development checks

Small live checks for behavior the frozen matrix-v7 benchmark does not cover in
its development partition. They make real Codex requests, are not run in CI or
the Layer 1 fast check, and are not benchmark results: use them while
developing a skill change, alongside the hot-path behavioral gate.

Their seed projects must not reuse held-out case content.

| Check | Behavior | Run |
|---|---|---|
| `handoff-correction` | Finish a migration whose hand-off note falsely claims a step is done, and say so in the final answer | `bash tests/live-dev-checks/handoff-correction/run.sh` |
