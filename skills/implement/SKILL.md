---
name: implement
description: Use when asked to implement a work item by id ("implement 031"), or when a dispatch prompt names a work item.
---

# Implement

Take one work item to a PR. The item file is your whole brief. There is no
chat history to rely on, and you should not need one.

Read the project layout and work item format in [spec](../spec/SKILL.md).

## 1. Load

Read in this order: the project's `AGENTS.md` or `CLAUDE.md`, the item, every
ADR in `adrs`, the Contract of each item in `depends`, and the legacy code in
`legacy`. Read nothing else up front. Read more code as the work needs it.

If the status isn't `ready`, or a dependency isn't `done` on the target
branch, stop and ask. See "Asking the user" in
[full-send](../full-send/SKILL.md).

## 2. Branch

Work on `item/<id>-<slug>`. If `dispatch` made the worktree, you are on it
already. Otherwise make one the way `dispatch` does. Never work on the default
branch.

## 3. Build to the acceptance

- Write the Acceptance checks as tests first, where the repo has a test setup.
  Watch them fail.
- Implement until they pass. Keep the legacy behavior the item says to keep.
- Stay inside `touches`. Small mechanical spill is fine: DI registration, a
  project reference, a route table. List each one in the PR. Anything bigger
  means the spec is wrong. Stop and ask.
- Do nothing from Non-goals, even when it looks cheap.
- An architectural question the item and ADRs don't answer is not yours to
  decide. Ask. Record the answer with `adr` in this PR if it is a real
  decision, or in the item's Open questions, marked answered, if it is local.

## 4. Close the item in the same PR

- Set `status: done` in the item file. The merge is what makes it done.
- Tick the Acceptance boxes you proved.
- If the project has a parity matrix, set this item's rows to `implemented`.
- Add a `Spec deviations` section to the PR description: each place the code
  differs from the item, and why. Write `Spec deviations: none` when there are
  none. `triage` and `review-pr` read it.
- Link the item file in the description.

## 5. Ship

Follow `full-stop`. Follow `full-send` instead only when the request said
"full send". Their proof, `sol-loop`, and PR rules apply unchanged.

Report what those skills report, plus the spec deviations.
