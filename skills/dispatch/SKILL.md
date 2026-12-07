---
name: dispatch
description: Use when the user says "dispatch <issues>", or asks to start work items in parallel worktrees.
---

# Dispatch

Start one implementer thread per work item in T3 Code, each in its own
worktree. You only set up and launch. Do not implement anything.

Read the layout, labels, issue format, and forge commands in
[spec](../spec/SKILL.md).

## Checks

Refuse an issue, and say why, when:

- it isn't open with `ready`, or a `Depends` issue is still open or was
  `dropped`;
- an item branch `item/<n>-*` or an MR with `Closes #<n>` already exists;
- its `Touches` overlap another item in this dispatch or one in flight.

Never go above `Max parallel` items in flight. Count item branches, open
item MRs, and dispatched threads not yet settled (`t3_thread_list` with
`settled: false`, titles `#<n> ...`): a thread that hasn't pushed yet has no
branch. Leave the rest for later and say so.

## Launch

Dispatch runs in T3 Code. If `t3_thread_launch` isn't available, load it
with ToolSearch. If it still isn't there, stop and say dispatch needs T3
Code. Never fall back to tmux or a bare `claude` in the shell: those
sessions don't show up in T3.

Slug the issue title (lowercase, `-`, at most 40 chars). `git fetch origin`,
then call `t3_thread_launch` once per item:

```json
{
  "title": "#<n> <issue title>",
  "message": "Use the implement skill for issue #<n>. nihil obstat",
  "workspaceStrategy": {
    "type": "worktree",
    "branch": "item/<n>-<slug>",
    "baseRef": "origin/<default>",
    "startFromOrigin": true
  },
  "clientRequestId": "dispatch-<repo>-<n>"
}
```

- T3 makes the worktree and branch. Don't run `git worktree add` yourself.
- Leave out `projectId`, `modelSelection`, and `runtimeMode` so each thread
  inherits yours. Do not raise the runtime mode. The user's settings decide.
- Use Codex for an item only when the user asks: call
  `orchestrator_capabilities` and pass that model in `modelSelection`.
- The default mode is `nihil obstat`: each thread stops with its MR ready.
  Use `full send` only when the dispatch request said so.
- After an error or a lost reply, retry with the same `clientRequestId`.
  Never launch an item twice.

If the tests or proof need fixed ports, a shared database, a browser tab
(`preview_*`), a simulator or emulator (`device_open`), or another single
resource, say so. Parallel threads will collide on it.

## Report

One line per item: issue, branch, and the thread's `link` from the launch
result, verbatim. Then each refused issue with its reason. Tell the user to
run `review-pr` on each MR as it opens, which starts an independent reviewer
thread, and `triage` when the batch is done.
