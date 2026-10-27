#!/bin/sh
# Link every astack skill into ~/.agents/skills (Codex and other agents) and
# ~/.claude/skills (Claude Code). Safe to run again. Never replaces a real
# directory, only links.
set -eu
src="$(cd "$(dirname "$0")/skills" && pwd)"
mkdir -p "$HOME/.agents/skills" "$HOME/.claude/skills"
for dir in "$src"/*/; do
  name="$(basename "$dir")"
  for pair in "$HOME/.agents/skills/$name|$src/$name" "$HOME/.claude/skills/$name|../../.agents/skills/$name"; do
    link="${pair%%|*}"; target="${pair#*|}"
    if [ -L "$link" ]; then
      ln -sfn "$target" "$link"
    elif [ -e "$link" ]; then
      echo "skip $link: exists and is not a link" >&2
      continue
    else
      ln -s "$target" "$link"
    fi
    echo "linked $link"
  done
done
