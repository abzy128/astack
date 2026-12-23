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

Write a note only when the user asks for one, or when there is in-flight work
or an open question with no issue or ADR to hold it.

The note never goes in the repo. Other people work there, and the note
describes this machine's worktrees and unpushed branches. Run this skill's
`scripts/handoff-dir` by absolute path from inside the repo. It prints the
repo's folder under `~/.local/state/agent-handoffs/`, shared by every worktree.
`mkdir -p` it and write `<YYYY-MM-DD>-<topic>.md` there.

Keep it a one-page index: links to what was created, in-flight
branches/MRs/worktrees (without committing or stashing them), and homeless
open questions. Anything another person or their agent needs belongs in an
issue or ADR, not here: they can't see this folder.

If the sandbox blocks the write, don't fall back to the repo. Put the note's
text in your report and name the folder it belongs in. In Codex, the fix
is the writable root in astack's `docs/codex.md`; tell the user.

To continue on another machine, copy the note to the same folder there with
`scp` when the machine is reachable over SSH. Otherwise give the user the path
and ask them to pass the file.

## Ship

If you wrote ADRs, file one MR with `file-pr`. Never commit the note. If you
only created or updated forge issues, no MR is needed.

Report what you persisted (with links) and what to run next, usually `triage`.
If you wrote a note, end the report with its absolute path: the next meta
thread reads this turn.
