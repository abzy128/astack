---
name: dispatch
description: Use when the user says "dispatch <ids>", or asks to start work items in parallel worktrees.
---

# Dispatch

Start one implementer session per work item, each in its own worktree and
tmux window. You only set up and launch. Do not implement anything.

Read the project layout and work item format in [spec](../spec/SKILL.md).

## Checks

Refuse an id, and say why, when:

- its status isn't `ready`, or a `depends` item isn't `done` on
  `origin/<default branch>`;
- an `item/<id>-*` branch already exists, locally or on the remote;
- its `touches` overlap another item in this dispatch or one in flight.

Never go above `Max parallel` sessions in flight. Count open `item/` PRs and
branches. Leave the rest of the batch for later and say so.

## Launch

Put worktrees next to the repo, in `../<repo>.wt/<id>-<slug>`:

```sh
git fetch origin
wt="$(cd .. && pwd)/<repo>.wt/<id>-<slug>"
git worktree add -b item/<id>-<slug> "$wt" origin/<default>
tmux new-window -d -n <id> -c "$wt" \
  "claude 'Use the implement skill for work item <id>. full stop'"
```

- Use `codex` instead of `claude` for an item when the user asks for it.
- Launch inside the user's tmux session. If `$TMUX` is empty, create a
  detached session named after the repo and say how to attach.
- If `tmux` isn't installed, still create the worktrees, then print one
  `cd <worktree> && claude '...'` line per item for the user to run.
- The default mode is `full stop`: each session stops with its PR ready.
  Use `full send` only when the dispatch request said so.
- Do not add permission-bypass flags. The user's settings decide.

If the tests need fixed ports, a shared database, or another single resource,
say so. Parallel sessions will collide on it.

## Report

One line per item: id, branch, worktree, tmux window. Then each refused id
with its reason. Tell the user to run `review-pr` on each PR as it opens,
preferably in Codex with Sol so the reviewer is a different model, and
`triage` when the batch is done.
