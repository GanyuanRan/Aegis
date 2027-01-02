#!/usr/bin/env bash
# Every host in compatibility snapshot 3.2b needs a guide that says it is unverified.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"
source "$REPO_ROOT/tests/helpers/check-lib.sh"

"${PYTHON_CMD[@]}" - <<'PY'
import re
from pathlib import Path

snapshot = Path("docs/current/AEGIS_HOST_COMPATIBILITY_MATRIX_SNAPSHOT.md")
text = snapshot.read_text(encoding="utf-8")
section = text.split("### 3.2b Documentation-Only Hosts", 1)[1].split("\n### ", 1)[0]
rows = re.findall(r"^\| `([^`]+)` \|.*\]\(([^)]+)\) \|$", section, re.M)
problems = [] if rows else ["snapshot 3.2b lists no hosts"]
for host, link in rows:
    guide = (snapshot.parent / link).resolve()
    if not guide.is_file():
        problems.append(f"{host}: guide {link} is missing")
    elif "documentation-only since" not in guide.read_text(encoding="utf-8").lower():
        problems.append(f"{host}: {link} has no documentation-only notice")
if problems:
    raise SystemExit("\n".join(problems))
print(f"Documentation-only hosts check passed ({len(rows)} hosts).")
PY
