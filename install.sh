#!/bin/sh
# Link my skills and global agent instructions into place. Safe to run again.
#
# - Every astack skill, and every fair-skills skill if that repo is checked
#   out, into ~/.agents/skills (Codex and other agents) and ~/.claude/skills
#   (Claude Code).
# - global/AGENTS.md to ~/.claude/CLAUDE.md and ~/.codex/AGENTS.md.
# - shell/ to ~/.config/agent-shell. Agents use it only once their own config
#   points there; see README.
# - Removes skill links whose target is gone, such as after a rename.
#
# Never replaces a real file or directory, only links. A real instruction file
# is replaced only when its content already matches global/AGENTS.md.
set -eu
repo="$(cd "$(dirname "$0")" && pwd)"
fair="${FAIR_SKILLS:-$HOME/dev/bts/fair/fair-skills}"
agents="$HOME/.agents/skills"
claude="$HOME/.claude/skills"
mkdir -p "$agents" "$claude" "$HOME/.config"

# link <link> <target>
link() {
  if [ -L "$1" ]; then
    ln -sfn "$2" "$1"
  elif [ -e "$1" ]; then
    echo "skip $1: exists and is not a link" >&2
    return
  else
    ln -s "$2" "$1"
  fi
  echo "linked $1"
}

# link_skills <dir with one folder per skill>
link_skills() {
  for dir in "$1"/*/; do
    [ -d "$dir" ] || continue
    name="$(basename "$dir")"
    link "$agents/$name" "$1/$name"
    link "$claude/$name" "../../.agents/skills/$name"
  done
}

link_skills "$repo/skills"
if [ -d "$fair/skills" ]; then
  link_skills "$fair/skills"
else
  echo "skip fair-skills: no checkout at $fair" >&2
fi

link "$HOME/.config/agent-shell" "$repo/shell"

for l in "$agents"/* "$claude"/*; do
  if [ -L "$l" ] && [ ! -e "$l" ]; then
    rm "$l"
    echo "removed dangling $l"
  fi
done

for f in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md"; do
  mkdir -p "$(dirname "$f")"
  if [ -f "$f" ] && [ ! -L "$f" ] && ! cmp -s "$f" "$repo/global/AGENTS.md"; then
    echo "skip $f: differs from global/AGENTS.md; merge it there, then delete it" >&2
    continue
  fi
  ln -sfn "$repo/global/AGENTS.md" "$f"
  echo "linked $f"
done
