#!/usr/bin/env bash
# install.sh — Copy claude-toolkit commands and skills to ~/.claude
# Usage:
#   ./scripts/install.sh           # install everything globally
#   ./scripts/install.sh --project # install into current project's .claude/

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="$HOME/.claude"

if [[ "$1" == "--project" ]]; then
  TARGET_DIR="$(pwd)/.claude"
  echo "Installing into project: $TARGET_DIR"
else
  echo "Installing globally into: $TARGET_DIR"
fi

# Install commands (flat .md files)
COMMANDS_TARGET="$TARGET_DIR/commands"
mkdir -p "$COMMANDS_TARGET"
for f in "$REPO_DIR/commands/"*.md; do
  [ -f "$f" ] && cp "$f" "$COMMANDS_TARGET/"
done
echo "✓ Commands installed to $COMMANDS_TARGET"

# Install namespaced commands (subdirectories become namespace prefixes)
for ns_dir in "$REPO_DIR/commands/"/*/; do
  [ -d "$ns_dir" ] || continue
  ns_name=$(basename "$ns_dir")
  ns_dest="$COMMANDS_TARGET/$ns_name"
  mkdir -p "$ns_dest"
  cp "$ns_dir"*.md "$ns_dest/"
  echo "✓ Namespace '$ns_name:' commands installed to $ns_dest"
done

# Install skills (each skill is a directory with SKILL.md)
SKILLS_SRC="$REPO_DIR/skills"
SKILLS_TARGET="$TARGET_DIR/skills"
if [ "$(ls -A "$SKILLS_SRC" 2>/dev/null)" ]; then
  mkdir -p "$SKILLS_TARGET"
  for skill_dir in "$SKILLS_SRC"/*/; do
    skill_name=$(basename "$skill_dir")
    mkdir -p "$SKILLS_TARGET/$skill_name"
    cp -r "$skill_dir"* "$SKILLS_TARGET/$skill_name/"
    echo "✓ Skill '$skill_name' installed"
  done
else
  echo "  (no skills to install yet)"
fi

echo ""
echo "Done! Restart Claude Code to pick up new commands and skills."
