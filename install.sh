#!/usr/bin/env bash
# lubeckstack installer (Linux / macOS / WSL / Git Bash). Usage: ./install.sh [target-dir]
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$here/claude"
target="${1:-$HOME/.claude}"
stamp="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$target/agents"

backup() { [ -f "$1" ] && cp "$1" "$1.bak-$stamp" || true; }

backup "$target/CLAUDE.md"
cp "$src/CLAUDE.md" "$target/CLAUDE.md"
for f in "$src"/agents/*.md; do
  backup "$target/agents/$(basename "$f")"
  cp "$f" "$target/agents/"
done

for d in "$src"/skills/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  mkdir -p "$target/skills"
  if [ -d "$target/skills/$name" ]; then
    mkdir -p "$target/backups/skills-$stamp"
    mv "$target/skills/$name" "$target/backups/skills-$stamp/$name"
  fi
  cp -r "$d" "$target/skills/$name"
done

# settings.json: merge managed keys over the existing file, keep machine-specific ones (hooks, statusLine, ...)
py="$(command -v python3 || command -v python || true)"
[ -n "$py" ] || { echo "python3 is required to merge settings.json" >&2; exit 1; }
backup "$target/settings.json"
"$py" - "$src/settings.json" "$target/settings.json" <<'PY'
import json, os, sys
managed = json.load(open(sys.argv[1], encoding="utf-8"))
dst = sys.argv[2]
cur = json.load(open(dst, encoding="utf-8")) if os.path.exists(dst) else {}
for k, v in managed.items():
    if isinstance(v, dict) and isinstance(cur.get(k), dict):
        cur[k].update(v)
    else:
        cur[k] = v
json.dump(cur, open(dst, "w", encoding="utf-8"), indent=2)
PY
echo "lubeckstack installed into $target (backups: *.bak-$stamp)"
echo "Next: start Claude Code and run '/advisor opus' once."
