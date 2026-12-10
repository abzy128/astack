---
name: implement
description: 'Use when asked to implement a work item by issue ("implement #31"), or when a dispatch prompt names one.'
---

# Implement

Take one work item to an MR or PR. The issue is your whole brief. There is
no chat history to rely on, and you should not need one.

Read the layout, labels, issue format, and forge commands in
[spec](../spec/SKILL.md).

## 1. Load

Read in this order: the project's `AGENTS.md` or `CLAUDE.md`, the issue and
its comments, every ADR it links, the Contract of each issue in `Depends`,
and the legacy code it cites. Read nothing else up front. Read more code as
the work needs it.

If the issue isn't open with `ready`, or a `Depends` issue is still open or
was `dropped`, stop and ask. See "Asking the user" in [full-send](../full-send/SKILL.md).

## 2. Branch

Work on `item/<n>-<slug>`. If `dispatch` launched you, you are on it
already. Otherwise make a worktree next to the repo:

```sh
git fetch origin
git worktree add -b item/<n>-<slug> ../<repo>.wt/<n>-<slug> origin/<default>
```

Never work on the default branch.

## 3. Build to the acceptance

- Write the Acceptance checks as tests first, where the repo has a test setup.
  Watch them fail.
- Implement until they pass. Keep the legacy behavior the issue says to keep.
- Stay inside `Touches`. Small mechanical spill is fine: DI registration, a
  project reference, a route table. List each one in the MR. Anything bigger
  means the spec is wrong. Stop and ask.
- Do nothing from Non-goals, even when it looks cheap.
- An architectural question the issue and ADRs don't answer is not yours to
  decide. Ask. Record the answer with `adr` in this MR if it is a real
  decision. Otherwise post it as a comment on the issue, following
  `leaving-pr-comments`, so the next reader sees it.

## 4. The MR description

Add these on top of what `file-pr` writes:

- `Closes #<n>` on its own line. Merging into the default branch closes the
  issue. On another target branch, `triage` closes it.
- A `Spec deviations` section: each place the code differs from the issue,
  and why. Write `Spec deviations: none` when there are none. `triage` and
  `review-pr` read it.
- The Acceptance checks, ticked where you proved them.

Do not edit the issue body. It stays the spec the MR is reviewed against.

## 5. Ship

Follow `nihil-obstat`, except skip `review-loop`: `review-pr` is the independent
review gate after the MR opens, so running both reviews the same change twice.
Follow `full-send` instead only when the request said "full send"; there, no
`review-pr` follows, so run `review-loop` and include the issue, linked ADRs, and
Contract in its round 1 brief. Their proof, PR, and babysit rules apply
unchanged.

Report what those skills report, plus the spec deviations.
