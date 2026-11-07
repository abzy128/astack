---
name: handoff
description: Use when the user says "handoff", or is about to end, clear, or restart a long session and wants nothing lost.
---

# Handoff

Move everything this session knows that the repo doesn't into the repo, so
the session can be closed. The next session starts from files, not from this
chat. Do not write code in a handoff.

Read the project layout in [spec](../spec/SKILL.md).

## Extract

Go through the whole session, not just the recent part. Compacted history
loses detail. Where a summary is vague, check the code and `git log` instead
of guessing.

1. **Decisions** without an ADR. Record each with `adr`, including ones made
   implicitly by code that is already merged.
2. **Shortcuts and debt** taken on purpose: stubs, TODOs, hardcoded values,
   skipped tests, "fix later". Each becomes an item with `spec`, titled
   `Debt: ...`, or a line in an existing item. This is what gets lost most
   often. Be thorough.
3. **Open questions** raised and never answered. Put each in the item it
   blocks, or in the note if it blocks none.
4. **Remaining scope** that was discussed but has no item. Write items with
   `spec`, as `draft` when unclear.
5. **In-flight work:** branches, open PRs, worktrees, uncommitted changes.
   List each with its state. Do not commit or stash anything on your own.
6. **Rejected approaches** someone might try again. Add each to the
   Alternatives of the relevant ADR, with the reason it lost.

## The note

Write `<backlog>/handoffs/<YYYY-MM-DD>-<topic>.md`. Make it a one-page index,
not a story: the phase this session covered, links to the ADRs and items it
created, in-flight work, and open questions with no other home. The next
session reads it first.

## Ship

File one PR with `file-pr` holding the note, ADRs, and items. Then tell the
user what to run next, usually `triage`.
