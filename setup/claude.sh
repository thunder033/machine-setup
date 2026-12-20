#!/bin/zsh
source "${0:A:h}/lib.sh"

# Claude Code user-level instructions
mkdir -p "$HOME"/.claude
for f in "$REPO_DIR"/claude/*.md(N); do
  ln -sfn "$f" "$HOME"/.claude/"${f:t}"
done
ln -sfn "$REPO_DIR"/claude/settings.json "$HOME"/.claude/settings.json

# hooks
mkdir -p "$HOME"/.claude/hooks
for f in "$REPO_DIR"/claude/hooks/*(N); do
  ln -sfn "$f" "$HOME"/.claude/hooks/"${f:t}"
done
