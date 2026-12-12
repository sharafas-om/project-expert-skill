#!/usr/bin/env bash
# One-command installer for the project-expert skill (Claude Code, macOS / Linux).
#   curl -fsSL https://raw.githubusercontent.com/sharafas-om/project-expert-skill/main/install.sh | bash
# Optional: CLAUDE_SKILLS_DIR=/custom/path (skills folder), SKILL_URL=<package url> (e.g. a fork)
set -euo pipefail

URL="${SKILL_URL:-https://github.com/sharafas-om/project-expert-skill/releases/latest/download/project-expert.skill}"
SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
DEST="$SKILLS_DIR/project-expert"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading project-expert..."
curl -fsSL "$URL" -o "$TMP/skill.zip"

if command -v unzip >/dev/null 2>&1; then
  unzip -q "$TMP/skill.zip" -d "$TMP/out"
elif command -v python3 >/dev/null 2>&1; then
  python3 -m zipfile -e "$TMP/skill.zip" "$TMP/out"
else
  echo "Error: unzip or python3 is required to extract the skill." >&2
  exit 1
fi

if [ ! -f "$TMP/out/project-expert/SKILL.md" ]; then
  echo "Error: invalid package (SKILL.md missing)." >&2
  exit 1
fi

mkdir -p "$SKILLS_DIR"
rm -rf "$DEST"
cp -R "$TMP/out/project-expert" "$DEST"

echo "Installed project-expert to: $DEST"
echo "Restart Claude Code to load it."
