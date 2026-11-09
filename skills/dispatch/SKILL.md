---
name: dispatch
description: Use when the user says "dispatch <issues>", or asks to start work items in parallel worktrees.
---

# Dispatch

Start one implementer session per work item, each in its own worktree and
tmux window. You only set up and launch. Do not implement anything.

Read the layout, labels, issue format, and forge commands in
[spec](../spec/SKILL.md).

## Checks

Refuse an issue, and say why, when:

- it isn't open with `ready`, or a `Depends` issue is still open or was
  `dropped`;
- an item branch `item/<n>-*` or an MR with `Closes #<n>` already exists;
- its `Touches` overlap another item in this dispatch or one in flight.

Never go above `Max parallel` sessions in flight. Count item branches and
open item MRs. Leave the rest for later and say so.

## Launch

Slug the issue title (lowercase, `-`, at most 40 chars). Put worktrees next
to the repo, in `../<repo>.wt/<n>-<slug>`:

```sh
git fetch origin
git worktree add -b item/<n>-<slug> ../<repo>.wt/<n>-<slug> origin/<default>
tmux new-window -d -n <n> -c ../<repo>.wt/<n>-<slug> \
  "claude 'Use the implement skill for issue #<n>. nihil obstat'"
```

- Use `codex` instead of `claude` for an item when the user asks for it.
- Launch inside the user's tmux session. If `$TMUX` is empty, create a
  detached session named after the repo and say how to attach.
- The default mode is `nihil obstat`: each session stops with its MR ready.
  Use `full send` only when the dispatch request said so.
- Do not add permission-bypass flags. The user's settings decide.

If the tests need fixed ports, a shared database, or another single resource,
say so. Parallel sessions will collide on it.

## Report

One line per item: issue, branch, worktree, tmux window. Then each refused
issue with its reason. Tell the user to run `review-pr` on each MR as it
opens, preferably in Codex with Sol so the reviewer is a different model,
and `triage` when the batch is done.
