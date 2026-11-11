---
name: nihil-obstat
description: Trigger this if the user says 'nihil obstat', Latin for "nothing stands in the way". Do all of full-send's work, but leave the merge to the user.
---

# Nihil Obstat

Do the same work as `full-send`, but stop with the PR (GitHub pull request or
GitLab merge request) ready for the user to merge. Never merge it.

Read [full-send](../full-send/SKILL.md) and follow its workflow, proof rules,
review, and babysitting steps. An explicit "nihil obstat" request authorizes that
work without a separate "full send" request. That includes full-send's
testing permission. A "nihil obstat" request is the permission for the test
methods Proof needs, even when a project file says to ask first, for
example before computer use. Use those methods directly. Its merge
permission does not apply, and neither does its "After the merge" step. The
overrides below take precedence.

## No merging

You may commit, push, rebase, fix conflicts, and use `--force-with-lease` on
this task's branch. Never merge, enable auto-merge or "merge when pipeline
succeeds", enter a merge queue, push to the target branch, bypass branch
protection, or delegate those actions.

Disable existing auto-merge and remove the PR from any merge queue before
work begins; check again before each push. On GitLab, cancel auto-merge with
`glab api --method POST projects/:id/merge_requests/<n>/cancel_merge_when_pipeline_succeeds`.
Report these changes. If you cannot prevent automatic merging, report the
blocker before proceeding.

## Stop at the gate

Use full-send's merge gate as the readiness check. Replace its merge, deploy,
and final report steps with a handoff. Proof and review must cover the final
diff; recheck behavior changes and meaningful conflict fixes before handoff.

Fetch the target branch and check the live PR's head, target, checks or
pipeline, reviews, approvals, and mergeability. Confirm it is open, not a
draft, and not set to merge without the user. If someone else merged it,
report that instead.

- **Ready to merge:** the merge gate passes. Leave the PR open and unmerged.
- **Waiting for required approval:** only human approval remains. Confirm
  that this is the actual blocker.
- **Blocked:** explain what prevents readiness, what you tried, and what is
  needed. Follow full-send's rules for asking the user.

When the merge will deploy, say where (for example "merging into `dev` deploys
`fair-show` to `fair-test`"), and tell the user they can say "babysit the
deploy" after merging.

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, final head, verdict, proof, reviewer outcome, and remaining
risks. State whether the PR is still open and unmerged.
