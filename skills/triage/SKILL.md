---
name: triage
description: Use when the user says "triage", or asks what to work on next, what is blocked, or where the backlog stands.
---

# Triage

Reconcile the backlog with what actually happened, then pick the next batch.
You are the project manager here. Do not write code or specs.

Read the project layout and work item format in [spec](../spec/SKILL.md).

## 1. Gather

- `git fetch origin --prune` and `git worktree list`.
- Every backlog item: frontmatter and Open questions.
- Open PRs whose source branch starts with `item/`, with their checks and
  unresolved threads. List open PRs with `gh pr list` or `glab mr list` and
  filter by branch.
- Item PRs merged or closed since the newest note in `<backlog>/handoffs/` or
  the last triage PR, whichever is later.

## 2. Derive state

| State | Evidence |
|---|---|
| draft | `status: draft` |
| blocked | `ready`, but a `depends` item is not `done` |
| ready | `ready`, deps done, no `item/<id>-*` branch |
| in progress | branch with no PR, or a draft PR |
| in review | open PR, no failing checks, no open blocker or should |
| needs fix | open PR with failing checks or an open blocker or should |
| stale | branch or PR with no commits for 3 days |
| done | `status: done` |

Flag mismatches: a merged PR whose item isn't `done`, a `done` item with no
merged PR, an `item/` branch with no item file, a PR that changes files
outside its item's `touches` beyond mechanical spill.

## 3. Find drift

Read the `Spec deviations` section of each item PR merged since last time.
Each deviation either changes a later item's spec, needs an ADR, or is fine.
Propose which. Never accept drift silently.

## 4. Pick the next batch

Fill up to `Max parallel`, minus items in progress, in review, or needing a
fix. Pick from ready items:

- Needs-fix items come first. Finishing beats starting.
- Contracts before features. Then items with the most dependents.
- No two items in the batch or in flight may have overlapping `touches`.
  Compare globs by path prefix. If unsure, treat them as overlapping.

## 5. Clean up

Remove worktrees whose PR merged or closed (`git worktree remove`), then
delete the local branch. Never remove a worktree with uncommitted changes;
list it instead.

## 6. Write back

Change files only where they are wrong: a mismatched status, or an item that
is now obsolete (`dropped`, with one line saying why). Put those changes in
one PR with `file-pr`. If nothing changed, file nothing.

## Report

1. **Needs you:** decisions, open questions, disputed reviews, stale work.
   Options first, your recommendation first among them.
2. **In flight:** id, title, state, PR link.
3. **Next batch:** each id with one line on why now. End with the exact
   command: `dispatch 031 034 035`.
4. **Drift:** each deviation and what you propose.
5. **Parity:** counts per status, if the project has a matrix.
