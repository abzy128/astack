---
name: handoff
description: Use when the user says "handoff", or wants to flush unsaved decisions, debt, and open questions from a session into ADRs and issues before ending or resetting it.
---

# Handoff

Flush what this session knows that the repo and the forge don't into ADRs and
issues, so other threads and dispatched agents can see it. Do not write code
in a handoff.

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
   blocks.
4. **Remaining scope** that was discussed but has no issue. Write issues with
   `spec`. Half-formed scope becomes an `idea` issue, or an RFC with `rfc`.
5. **Rejected approaches** someone might try again. Add each to the
   Alternatives of the relevant ADR or RFC, with the reason it lost.

If everything is already persisted, say so and stop.

## Optional note

Write `<handoffs>/<YYYY-MM-DD>-<topic>.md` only when the user asks for a
handoff note, or when there is in-flight work or an open question with no
issue or ADR to hold it. Keep it a one-page index: links to what was created,
in-flight branches/MRs/worktrees (without committing or stashing them), and
homeless open questions.

## Ship

If you wrote ADRs or a note inside the repo, file one MR with `file-pr`. If
`Handoffs` points outside the repo, commit the note there by that repo's rules
instead. If you only created or updated forge issues, no MR is needed.

Report what you persisted (with links) and what to run next, usually `triage`.
