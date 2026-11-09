---
name: handoff
description: Use when the user says "handoff", or is about to end, clear, or restart a long session and wants nothing lost.
---

# Handoff

Move everything this session knows that the repo and the forge don't into
them, so the session can be closed. The next session starts from issues and
files, not from this chat. Do not write code in a handoff.

Read the layout, labels, and issue format in [spec](../spec/SKILL.md).

## Extract

Go through the whole session, not just the recent part. Compacted history
loses detail. Where a summary is vague, check the code and `git log` instead
of guessing.

1. **Decisions** without an ADR. Record each with `adr`, including ones made
   implicitly by code that is already merged.
2. **Shortcuts and debt** taken on purpose: stubs, TODOs, hardcoded values,
   skipped tests, "fix later". Each becomes a `debt` issue with `spec`, or a
   comment on an existing issue. This is what gets lost most often. Be
   thorough.
3. **Open questions** raised and never answered. Comment each on the issue it
   blocks, or put it in the note if it blocks none.
4. **Remaining scope** that was discussed but has no issue. Write issues with
   `spec`. Half-formed scope becomes an `idea` issue, or an RFC with `rfc`.
5. **In-flight work:** branches, open MRs, worktrees, uncommitted changes.
   List each with its state. Do not commit or stash that work.
6. **Rejected approaches** someone might try again. Add each to the
   Alternatives of the relevant ADR or RFC, with the reason it lost.

## The note

Write `<handoffs>/<YYYY-MM-DD>-<topic>.md`. Make it a one-page index, not a
story: the phase this session covered, links to the ADRs, RFCs, and issues it
created, in-flight work, and open questions with no other home. The next
session reads it first.

## Ship

File one MR with `file-pr` holding the note and ADRs. If `Handoffs` points
outside the repo, commit the note there by that repo's rules instead. Then
tell the user what to run next, usually `triage`.
