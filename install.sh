#!/usr/bin/env bash
# Copy every skill in this repo into ~/.claude/skills/.
# A skill is any directory containing a SKILL.md.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$SCRIPT_DIR/skills"
TARGET="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

mkdir -p "$TARGET"

find "$SOURCE" -name "SKILL.md" -print0 | while IFS= read -r -d '' skill_file; do
  skill_dir="$(dirname "$skill_file")"
  name="$(basename "$skill_dir")"
  rsync -a --delete "$skill_dir/" "$TARGET/$name/"
  echo "  installed: $name"
done

echo ""
echo "Done — skills installed to $TARGET"
