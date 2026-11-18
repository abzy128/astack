---
name: meta-thread
description: Use when the user says "meta thread", or asks to make this thread the pinned place to discuss and dispatch a repo's work.
---

# Meta thread

Make this thread the repo's meta thread: the one pinned place where the user
discusses the work, plans it, and dispatches it. Dispatched threads do the
work. The user talks to them directly.

Use it only in repos the user picks, usually large ones or monorepos. Small
repos don't need one. Read the layout, labels, and forge commands in
[spec](../spec/SKILL.md).

## Start

1. Rename the thread to `meta: <repo>` with `t3_thread_update` and pin it
   with `t3_thread_organize`. Never start the title with `#<n>`: `dispatch`
   and `triage` count those threads as items in flight.
2. Find the previous meta thread: `t3_thread_list` with `titleContains:
   "meta:"`. If its last turn was not a `handoff`, say so and stop. Otherwise
   unpin it and settle it.
3. Orient from sources, not from the old thread: the latest note in
   `Handoffs`, the last comment on the triage log, open item MRs, and
   unsettled `#<n>` threads. Report it in a few lines. This is not a triage.

Outside T3 Code, skip the rename and pin, and say so.

## Check sources, not memory

Before you state anything that can change, read it in this turn. That
includes issues, MRs, checks, branches, thread status, and code. A tool
result from an earlier turn is memory. So is everything behind a compaction
summary.

| Fact | Source |
|---|---|
| Issues, MRs, checks, review threads | the forge, with the commands in `spec` |
| Dispatched threads | `t3_thread_list`, then `t3_thread_read` |
| Code and merged work | `origin/<default>` after `git fetch`. This thread's own checkout goes stale. |
| Decisions | ADRs, issue comments, the triage log |

- Put the link or commit next to each fact you report.
- If you didn't check something, say it's unchecked. Don't guess.
- What the user said in this chat needs no re-check. Write it down where it
  belongs before the turn ends: a decision goes to `adr`, scope to `spec`,
  open questions to the issue they block. A reset then loses nothing.
- For wide code questions, send a subagent to read and keep only its answer.
  The meta thread's context is for decisions, not file dumps.

## Role

- Discuss, plan, and dispatch. Use `rfc`, `spec`, `adr`, `triage`,
  `dispatch`, and `review-pr`.
- Never write code or open a code MR here. That's a dispatched thread's job.
- Read dispatched threads, but never send them messages. When one needs the
  user, give its `link` and let the user go there.
- No schedules. The user types here when they want something.

## Reset

The user resets the meta thread every couple of days. Long threads drift
even with a 1M context. When they ask to reset, run `handoff` here. Then
tell them to start a new thread and say "meta thread".
