---
name: file-pr
description: File a concise GitHub pull request or GitLab merge request. Use when the user asks to file, open, or create a PR or MR.
---

# File PR

"PR" here means a GitHub pull request or a GitLab merge request. Pick the
forge from `git remote get-url origin`: `github.com` uses `gh`, any other host
(for example `gitlab.erg.kz`) uses `glab`.

Before filing, check whether a PR for this branch already exists
(`gh pr list --head <branch>` or `glab mr list --source-branch <branch>`). Review
the diff locally against the target branch to make sure its contents match the
goal.

## Target branch

Use the branch the user names. Otherwise use the project's default branch. In
FAIR repos that is usually `dev`. There, merging into `dev` deploys to the test
environment, and merging into `main` or `master` deploys to production. Only
target a production branch when the user asked for a release.

## Title

PR titles usually become commit messages, so follow the repository's title
conventions. Look at recently merged PRs and Git history for examples. Prefer a
concise, human-readable title that explains why the change matters:

BAD

> ❌ perf(server): negotiate permessage-deflate on the websocket

GOOD

> ✅ perf(server): cut websocket frame size by 70%+ with gzipping

## Description

Open the description with a simple explanation of the problem based on the
user's original prompt, then briefly explain the solution. Do not lead with an
implementation inventory:

BAD

> ❌ Removed implicit workspace carry-over from every "new thread" entry point (cmd+n / cmd+shift+o, sidebar v1/v2 buttons, command palette). New threads inherit only the project from context; branch, worktree, and env mode always come from the configured defaults. Deleted buildContextualThreadOptions, startNewThreadInProjectFromContext, and the v1 sidebar's seed-context machinery.

GOOD

> ✅ My "new worktree" default was ignored when starting new threads on existing worktrees. Super unintuitive. Now your preferences always apply.

Write in the language the repository's recent PRs use.

End the description with one line naming the public model and the harness that
made the changes:

```markdown
Created with <model> in <harness>.
```

For example `Created with Claude Opus <version> in Claude Code.` or `Created
with GPT-<version> Sol in Codex.` Include subagent models that wrote part of
the change. Use the model name and version the harness reports. In T3 Code, the harness is the one
under it (Claude Code, Codex, Antigravity, ...). If the model is unknown,
name the harness without guessing a model. This line is the only attribution. Do not add
the harness's own trailer, such as "🤖 Generated with Claude Code", or any other
generated-by line.

Before submission, check the title, description, quotes, and attachments for
secrets and private details. Internal hostnames, IPs, and credentials from ERG
repos never go into a PR on a public forge.

## Filing

Open a real PR, not a draft, unless the user asks for a draft. Real PRs start
review bots and merge request pipelines.

- **GitHub:** `gh pr create --base <target> --title ... --body-file <file>`. If
  it fails because the GraphQL rate limit is used up, open it through REST with
  `gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@<file>`.
- **GitLab:** push the branch first, then
  `glab mr create --source-branch <branch> --target-branch <target> --title ... --description "$(cat <file>)" --yes`.
  Leave squash and source-branch removal to the project settings unless the
  user asks.

If the user also asked to babysit it, continue with the `babysit-pr` skill.

Do not post a follow-up comment unless it serves the user's request. When a
comment is needed, use the `leaving-pr-comments` skill.
