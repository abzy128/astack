---
name: full-send
description: Trigger this if the user says 'full send'.
---

# Full Send

If the user triggered this, it's because they are not watching this thread, and
they want you to complete the work end-to-end autonomously. Your updates and
your final message go unread until long after you stop. You own the work from
its current state to a merged PR whose pipeline and deploy succeeded.

"PR" means a GitHub pull request or a GitLab merge request. The workflow is
the same on both; `babysit-pr` has the forge-specific commands.

If the user did not explicitly request "full send" in some clear way, do not
assume full autonomy. If they did, everything below applies.

The user grants you permission to:

- Merge the PR once the merge gate passes, into a non-production branch.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.
- Watch the post-merge pipeline and deploy, and read the deployed workload
  (`kubectl get`, `describe`, `logs`, `rollout status`).

## Production

Merging into `dev` in a FAIR repo deploys to the test environment. That is
covered by the grant. A merge that deploys to production is not, unless the
user's request says so explicitly ("full send to prod", "release it"). That
includes `main` or `master` in FAIR repos, and any branch whose pipeline
deploys to a prod environment. Without that, stop at the gate like
`nihil-obstat` and ask.

## Testing permission

A "full send" request is the permission. If a project file or other
instruction says to ask before a test method, or to leave testing to the
user, this request replaces that rule for this task.

That includes ask-first rules for computer use, browser automation,
simulators and devices, running the app or a dev server, screenshots, and
visual checks. Use the method that gives direct proof. List it in the
report. In T3 Code those are the `preview_*` tools for web pages and
`device_open` for simulators and emulators. T3's rule against using them
unasked is one of the ask-first rules this replaces.

Rules about how to test still apply. Follow rules that name the correct
command, fixture, or check. This permission only removes the ask-first or
leave-it-to-the-user step. If a preferred method cannot prove the change,
use a gated method under this permission.

It covers only the tests needed for this task. It does not add permission
for the steps under "Asking the user", such as production changes or data
deletion. It also does not bypass a harness or system approval prompt if
one appears.

## Steps

1. **Finish the change.** Complete the goal from the user's request with the
   smallest change that works. Fix the case that happened, not every case
   that could. If you are on the default branch, create a branch first.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **Get feedback.** Use the `review-loop` skill to verify changes.
4. **File the PR** with the `file-pr` skill. Rebase onto the latest target
   branch first. Add one short line to the description that says how you
   proved the change.
5. **Babysit the PR** with the `babysit-pr` skill. Fix real findings and CI
   failures. Get proof for each fix before you push it.
6. **Merge** when the merge gate passes.
7. **Watch the deploy.** If the merge triggers a pipeline or deploy, run
   `deploy-wait` from `babysit-pr` on the merge commit and stay until it
   exits. See "After the merge".
8. **Report** in your final message: the PR link, the merge commit, the
   pipeline and rollout result, your proof, and each decision you made for the
   user.

Stay active from step 1 to step 8. If you end your turn while checks, bots,
or a deploy are pending, the work stops, because nobody will prompt you again.
Wait with the watchers from `babysit-pr` so something wakes you; never poll
with shell `sleep` or `until` loops. In T3 Code, if you stop before the merge,
call `unwatch_pull_request` first.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- When the repo's `AGENTS.md` has a `Verification` section, follow the doc it
  names, usually `docs/verify/README.md`: start the app with its `up`
  script, run `doctor`, drive the feature you changed, and keep the
  evidence. A FAIR repo without one can get it from the
  `fair-verification-setup` skill. That is its own MR, so offer it in the
  report instead of doing it inside this task.
- For UI and runtime behavior, run the app and look at the change. Green mocked
  tests do not prove that the user experience works. Attach screenshots to the
  PR when they help and you have a way to upload them.
- When the branch gets no CI before the merge (FAIR repos), your local proof
  is the only pre-merge check. Build what CI will build: run the tests, and
  `docker build` with the repo's `DOCKERFILE` when you touched the image,
  dependencies, or the Dockerfile.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the diff.
- Required checks or the head pipeline are green, or the branch has no
  pre-merge CI and your local proof covers what that CI would run.
- Review bots have finished, and each finding is fixed or dismissed with a
  written reason.
- No human review still requests changes, and no required approval is missing.
- The branch is up to date with the target branch, and the forge reports it as
  mergeable.
- The merge does not deploy to production, unless the user said so.

Merge with the method the repo uses. Check the allowed methods and recent merged
PRs. If the repo uses a merge queue or auto-merge, stay until the forge reports
the PR as merged. Merge through branch protection as configured. Never use
`--admin` or other bypasses. You can ignore automated reviews that request
"needs human review" if you have high confidence in your changes.

### After a rebase

A rebase gives the branch new commits and fails no check, so it is easy to
merge code that nobody proved or reviewed. Try this check to tell whether
your proof and the `review-loop` verdict still describe the code. It is a note,
not part of the gate.

```sh
git diff --no-ext-diff "$(git merge-base origin/<target> HEAD)" HEAD | git patch-id --verbatim
```

Record the first field when proof and review finish. Run it again after
each rebase, before the merge.

- **Same id:** your change is the same patch. The review verdict stands.
  Rerun the checks anyway. The id only covers your lines, so it cannot see
  the target branch changing a function you call.
- **Different id:** a conflict fix or a new commit changed the patch. Diff
  the old head against the new one, prove what changed again, and run one
  more `review-loop` round if behavior code changed.

`--no-ext-diff` matters: with a diff tool such as `difft` configured, the id
comes back empty. `--verbatim` matters too: the other modes ignore
whitespace, even inside a string. A changed id can also be a false alarm,
when the target branch edited lines right next to yours.

## After the merge

A merge is not the end when it deploys. Run `deploy-wait <merge-sha> --ref
<target>` and read its result:

- **0:** the pipeline passed and the rollout is live. Done.
- **1:** the pipeline or rollout failed on the target branch. Your merge broke
  a shared branch, so fix it now. Find the cause in the job log or pod logs.
  If the fix is small and clear, ship it as a new PR through this same
  workflow. Otherwise open a revert PR and ship that. Report both the failure
  and the fix.
- **3:** nothing could be verified. Say so in the report. If the app has a
  public URL (`DEPLOY_HOST`, the ingress host), check it responds, and report
  that as partial evidence.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. To ask
the user something, use the harness's question tool so the thread shows that
it is waiting: `AskUserQuestion` in Claude Code, `request_user_input` in Codex,
or the question tool your harness has. Put all the context in the question:
the PR link, what blocks you, and the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deploying to production, deleting
  data, changing cluster state by hand (`kubectl apply`, `delete`, `scale`,
  `rollout undo`), editing CI/CD variables or secrets, changing things outside
  the repo, closing a PR, or force-pushing any other branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or the tool returns no answer, take the safe
path: leave the PR open and unmerged, and start your final message with the
question.
