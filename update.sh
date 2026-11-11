#!/bin/sh
# Bring every installed skill up to date:
#   1. Pull astack and fair-skills when they sit clean on their default branch.
#   2. Run install.sh, which links new skills and drops removed ones.
#   3. Update third-party skills installed with `npx skills`.
# Prints what it skipped and why. Safe to run again.
set -eu
repo="$(cd "$(dirname "$0")" && pwd)"
fair="${FAIR_SKILLS:-$HOME/dev/bts/fair/fair-skills}"

# pull <checkout>
pull() {
  [ -d "$1/.git" ] || { echo "skip $1: not checked out" >&2; return; }
  if ! git -C "$1" fetch --quiet origin; then
    echo "skip $1: fetch failed (for gitlab.erg.kz, is the ERG VPN up?)" >&2
    return
  fi
  default="$(git -C "$1" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/dev)"
  branch="$(git -C "$1" branch --show-current)"
  behind="$(git -C "$1" rev-list --count "HEAD..$default")"
  if [ "origin/$branch" != "$default" ]; then
    echo "skip $1: on $branch, not ${default#origin/}; $default is $behind commits ahead of HEAD" >&2
  elif [ -n "$(git -C "$1" status --porcelain)" ]; then
    echo "skip $1: uncommitted changes; $behind commits to pull" >&2
  elif [ "$behind" -eq 0 ]; then
    echo "up to date $1"
  else
    git -C "$1" pull --quiet --ff-only
    echo "pulled $behind commits into $1"
  fi
}

pull "$repo"
pull "$fair"
"$repo/install.sh"
npx -y skills update --global --yes
