---
name: review-pr
description: Use when the user says "review <PR or MR>", or asks for an independent review of a PR or MR that another agent or person wrote.
---

# Review PR

Review a PR you did not write, from a fresh context. You see the artifacts,
not the author's reasoning. That independence is the point. Do not ask the
author's session what it meant.

This is not `sol-loop`. `sol-loop` is the author checking its own diff before
filing. This is the reviewer gate after filing, against the spec.

"PR" means a GitHub pull request or a GitLab merge request. Pick the forge
from the remote host, as in `file-pr`.

## Rules

- Do not edit, commit, or push. You review; the author fixes.
- Do not approve or merge on the forge. The verdict goes in a comment.
- To run anything, use a separate worktree:
  `git worktree add --detach ../<repo>.wt/review-<n> <head sha>`. Remove it
  when done.

## 1. Load

- The PR: description, diff from `git merge-base` with the target, checks,
  existing threads.
- The work item, from the `item/<id>-*` branch name or the link in the
  description. Read the layout in [spec](../spec/SKILL.md). With no item,
  review against the description and say so.
- Every ADR the item lists, and any ADR whose subject the diff touches.
- The legacy code the item cites.

## 2. Check

In this order. Once you have blockers, stop hunting for nits.

1. **Acceptance.** Each check is proved by a test or command. Run the tests
   in the worktree. A ticked box with no test behind it is a finding.
2. **Contract.** Names, types, and shapes match the Contract exactly. Other
   items depend on them.
3. **ADRs.** Nothing violates a recorded decision.
4. **Legacy parity.** Each edge case in Legacy behavior is handled the way
   the item says.
5. **Scope.** Files outside `touches` beyond mechanical spill, anything from
   Non-goals, and code the item doesn't need.
6. **Spec deviations.** Each listed deviation is justified, and none is
   missing from the list.
7. **Bugs.** Broken callers, error paths, concurrency, data loss, security.

Severities match `sol-loop`. blocker = the intended behavior is wrong, or a
contract or ADR is broken. should = a real bug callers will hit. nit = the
rest.

## 3. Post

Follow `leaving-pr-comments`. Post inline comments for findings tied to a
line, then one top-level summary:

```
VERDICT: APPROVE | CHANGES
Acceptance: <proved>/<total>
Findings: <b> blocker, <s> should, <n> nit
Spec deviations: ok | disputed: <which>
```

If an open thread already covers a finding, reply there instead of posting it
again.

## 4. Re-review

When asked again, check only open findings and the commits since your last
summary. Resolve threads whose fix you verified. Post a new summary.

Report the verdict, the PR link, and anything only the user can settle, such
as a disputed ADR or a gap in the spec.
