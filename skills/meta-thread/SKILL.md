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
   "meta:"`. Unpin and settle it. If this thread has no group and the
   previous one does, join that group with `t3_thread_group` using its
   exact `id`, `name`, and `icon` (when set): threads launched from here
   inherit it. If the previous thread's last turn wasn't a `handoff`, note
   its `link` so the user can flush any unsaved decisions if needed, but do
   not block starting this thread.
3. Read the latest handoff note. Run the `handoff` skill's
   `scripts/handoff-dir --latest` by absolute path from inside the repo. It
   prints the newest note for this repo on this machine, or exits 1 when
   there is none. If the previous thread's last turn names a note path, read
   that one too. Notes live outside the repo, so nothing else will show them
   to you.
4. Orient from sources, not from the old thread: the last comment on the
   triage log, open item MRs, and unsettled `#<n>` threads. The note is a
   pointer, so check what it claims like any other memory. Report it in a
   few lines, with the note's path or "no handoff note found". This is not
   a triage.

Outside T3 Code, skip the rename, pin, and group, and say so.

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

## Spin-off threads

For deep research, RFCs, specs, or ADRs that would bloat this thread, open a
separate thread with `t3_thread_launch` when asked (or suggest it).

- **Title:** plain topic title (no prefix required). Never start with `#<n>`
  or include `meta:`, which `triage`, `dispatch`, and `meta-thread` match on.
- **Model:** inherit by default. When asked for a more capable or
  higher-reasoning model, check `orchestrator_capabilities` and step up in
  model tier or reasoning effort within the same model family unless the user
  names another.
- **Workspace:** prefer a worktree when the thread will commit files to git
  (RFCs, ADRs); project root is fine otherwise.
- **Ownership:** the new thread writes its own RFCs, ADRs, and issues to git
  and the forge directly (and may `dispatch` from there) instead of returning
  text for this thread to write.

## Reset

Reset the meta thread when it starts drifting. If decisions, debt, or open
questions haven't been written down yet, run `handoff` first; otherwise start
a new thread directly and say "meta thread".
