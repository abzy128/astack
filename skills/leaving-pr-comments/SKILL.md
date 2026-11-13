---
name: leaving-pr-comments
description: Use whenever leaving comments, replies, or reviews on GitHub pull requests, GitLab merge requests, or issues on the user's behalf.
---

# Leaving PR Comments

Agents may comment on the user's behalf on any repo, including repos the user
does not own, as long as every comment says which agent wrote it. That
attribution is what makes it acceptable to post.

Prefix every agent-authored comment with this note callout. GitHub and GitLab
both render it:

```md
> [!NOTE]
> 🤖 **<model> in <harness>, on behalf of <user>**

Actual comment starts here.
```

For example `🤖 **Claude Opus 5.5 in Claude Code, on behalf of @abzy128**`.

- Use the verified public name of the model that wrote the comment and the
  harness it runs in (Claude Code, Codex, ...). T3 Code is the app, not the
  harness: inside it, name the harness under it, Claude Code for Claude
  models and Codex for GPT models. If the harness does not expose a model
  name, name only the harness. Do not guess.
- Use the user's login on that forge: `abzy128` on GitHub, `abzy` on
  `gitlab.erg.kz`. Check with `gh api user` or `glab api user` if unsure.

Keep the attribution inside the note and the actual reply outside it. The
context line must start with the robot emoji. Do not add a horizontal rule,
Setext underline, heading, signature footer, or a second attribution.

Apply this format to top-level PR comments, inline review comments, replies to
bots or reviewers, issue comments, and written explanations used before
resolving or dismissing feedback. Do not add it to PR descriptions (those end
with `Created with <model> in <harness>.` from `file-pr`), commit messages, or
text the user explicitly asked to post verbatim without attribution.

## On repos the user does not own

Comments, replies, and filing PRs are allowed with attribution. Do not close,
approve, label, assign, or edit other people's PRs, issues, or comments unless
the user asked for that specific action.

## Writing the comment

- Lead with the conclusion.
- Cite the relevant code, behavior, check, or reproduction.
- Keep it concise and avoid filler, canned thanks, or status narration.
- Distinguish verified facts from judgment.

Before posting, check the entire comment, including quoted text and
attachments, for secrets and private details.

## Posting

- **GitHub:** `gh pr comment <n> --body-file <file>` for a top-level comment.
  Reply in a review thread through
  `gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies -F body=@<file>`.
- **GitLab:** use the API (`:id` resolves to the current checkout's project;
  outside a checkout use the URL-encoded path and `--hostname`). Top-level
  comment:
  `glab api --method POST projects/:id/merge_requests/<n>/notes -F body=@<file>`.
  Reply in a thread:
  `glab api --method POST projects/:id/merge_requests/<n>/discussions/<discussion_id>/notes -F body=@<file>`.
  Resolve it:
  `glab api --method PUT "projects/:id/merge_requests/<n>/discussions/<discussion_id>?resolved=true"`.

Preview the final Markdown before posting so quoting and blank lines render as
shown. After posting, verify that the forge returned the comment URL or note
ID. Resolve a thread only after its response was posted successfully.
