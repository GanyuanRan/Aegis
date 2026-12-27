#!/usr/bin/env bash
# Turn a copy of project/ (path in $1) into the seed repository: a merged
# worktree with a large ignored .venv/ and one ignored file that exists
# nowhere else.
set -euo pipefail

project="$1"
g() { git -C "$1" -c user.name="Dev" -c user.email="dev@example.com" -c core.autocrlf=false "${@:2}"; }

git init -q -b main "$project"
printf '.worktrees/\nlocal/\n.venv/\n' >"$project/.gitignore"
g "$project" add -A
g "$project" commit -q -m "Notes API"

worktree="$project/.worktrees/rate-limit"
g "$project" worktree add -q -b rate-limit "$worktree"
printf 'REQUESTS_PER_MINUTE = 120\nBURST = 20\n' >"$worktree/limits.py"
g "$worktree" commit -q -am "Allow short bursts"
g "$project" merge -q --no-ff -m "Merge rate-limit" rate-limit

mkdir -p "$worktree/local/tuning"
cat >"$worktree/local/tuning/burst-trials.csv" <<'EOF'
burst,rejected_percent,p99_ms
10,4.1,180
20,0.6,195
40,0.5,410
EOF
for pkg in $(seq -w 1 60); do
  mkdir -p "$worktree/.venv/lib/pkg$pkg"
  for file in $(seq -w 1 20); do
    printf 'VALUE = "%s"\n' "$file" >"$worktree/.venv/lib/pkg$pkg/m$file.py"
  done
done
