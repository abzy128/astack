---
name: modernize
description: >-
  For getting old PRs, GitLab MRs, and stale branches up to date. Use when
  asked to rebase a PR, MR, or branch, or to "modernize".
---

# Modernize

Modernize the idea, not just the branch. A clean rebase does not prove that the
PR still belongs in the product.

"PR" means a GitHub pull request or a GitLab merge request. The same steps
apply to a stale branch with no PR yet. Pick the forge from
`git remote get-url origin`: `github.com` uses `gh`, any other host uses
`glab` (`glab mr view <n> -F json`, `glab mr diff <n>`,
`glab api projects/:id/merge_requests/<n>/discussions`).

## Guardrails

- Always check to make sure you have pulled latest origin for your branch, main
  branch, and any other branch related to your work before starting.
- Treat existing worktree changes as user-owned. Use a disposable worktree when
  the active worktree is dirty or is being used for other work.
- Modernizing authorizes rebasing and updating the PR branch. It does not
  authorize merging, closing, changing the base branch, or expanding scope.
- Never use an unqualified force push. Update a rebased branch with
  `--force-with-lease` against the head SHA observed before the rebase.
- Do not post a PR comment unless the user asked for one. Use the
  `leaving-pr-comments` skill for every comment posted on the user's behalf.

## Establish the PR's intent

Resolve the PR and record its URL, state, base, head repository and branch,
current head SHA, author, checks, and review state. Read the title, body, linked
issues, commits, review threads, and complete diff. State the smallest coherent
goal the PR was trying to accomplish before judging its implementation.

Fetch the latest remote base and PR head. Use the PR's actual base branch,
usually `main`, rather than assuming the local branch is current. Record the
merge base so the original PR and subsequent base-branch changes can be
compared separately.

## Check what changed around it

Inspect commits and diffs added to the base branch since the PR diverged. Search
merged and open PRs when titles, code paths, or behavior suggest a replacement
or competing implementation.

Look beyond overlapping lines:

- Has the same user-facing problem already been solved?
- Did APIs, types, schemas, dependencies, or architectural boundaries change?
- Do both sides now claim ownership of the same behavior or invariant?
- Was the code being changed deleted, moved, or intentionally simplified?
- Would landing the PR restore an old behavior or create two ways to do the
  same thing?
- Is the original benefit still large enough to justify the maintenance cost?

Do not describe a PR as current merely because Git reports no conflicts.

## Choose a disposition before pushing

Use one of these recommendations:

- **MODERNIZE**: the goal is still useful and the implementation remains the
  right shape. Rebase, resolve conflicts, test, and update the branch.
- **REWORK**: the goal is still useful, but a mechanical rebase would preserve
  the wrong implementation. Explain the smallest credible rewrite and stop
  before pushing unless the user also asked for that rework.
- **CLOSE**: the PR is superseded, obsolete, directionally wrong, or no longer
  worth its cost. Cite concrete evidence and stop. Do not spend time rebasing an
  obsolete branch, and do not close it without explicit permission.

Be willing to recommend `CLOSE`. Age alone is not evidence, and sunk effort is
not a reason to keep a PR alive.

## Stale and legacy GitLab repos

Old repos drift in ways a diff does not show. Check these too:

- **Branch flow.** FAIR repos merge features into `dev` (test) and release
  `dev` into `main` or `master` (prod). Find out which branch the work should
  target now, and whether `dev` and `main` diverged. A change that only ever
  reached `dev` may never have shipped, and `main` may hold hotfixes that
  `dev` lacks. Compare with `git log --oneline origin/main..origin/dev` and
  the reverse.
- **CI contract.** Compare the repo's `.gitlab-ci.yml` with the current
  `fair/cicd` template (`templates/fair/pipeline.yml`) and the
  `fair-deployment` skill. Old variable names (`DEPLOYMENT_HOST`,
  `DEPLOYMENT_MODE`), missing `helm_values/values-<env>.yaml`, or public
  package sources mean the branch will not deploy even when it rebases
  cleanly. List them. Fix them only if the user asked.
- **Is it still deployed?** For an app with a deploy, check what is live
  (`kubectl get deploy <name> -n <namespace> -o wide`, the image tag is the
  commit sha). If the live image is far from the branch tip, say so. It
  changes what "current" means.
- **Dependencies and base images.** Note runtimes and base images that are
  past end of life. Do not upgrade them as part of a rebase.

## Rebase without losing intent

For a `MODERNIZE` disposition:

1. Create a safe local branch or disposable worktree at the recorded PR head.
2. Rebase its commits onto the freshly fetched base branch.
3. Resolve each conflict according to the PR's current intent and the base
   branch's newer invariants. If a conflict reveals a product or architecture
   disagreement, stop and reconsider the disposition instead of guessing.
4. Compare the pre-rebase and post-rebase commit series with `git range-diff`
   and inspect the final diff. Confirm that no intentional behavior disappeared
   and no already-landed behavior was reintroduced.
5. Run the repository's focused checks for the touched area. Distinguish real
   failures from pre-existing or infrastructure failures.
6. Push with `--force-with-lease` tied to the previously observed remote head.
   If the lease fails, fetch and reassess rather than overwriting new work.

Do not merge the PR.

## Report

Lead with `MODERNIZE`, `REWORK`, or `CLOSE` and the reason. Then summarize:

- meaningful changes on the base branch;
- conceptual conflicts or confirmation that none were found;
- the rebase and push result, if performed;
- checks run and their results;
- the remaining decision or work, with a link to the PR.

Separate observed facts from judgment. Say what could not be verified instead
of manufacturing confidence.
