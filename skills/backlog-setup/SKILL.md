---
name: backlog-setup
description: Use when the user asks to set up a repo for the issue workflow, create the workflow labels, or move Markdown backlog items, plans, or a parity matrix into issues.
---

# Backlog Setup

Prepare a repo for the workflow in [spec](../spec/SKILL.md): labels, layout
lines, the triage log, and issues made from whatever Markdown backlog the repo
has. Safe to run again. Each step skips what already exists.

Read the layout, labels, issue format, and forge commands in `spec` first.
Pick the forge from the remote host, as in `file-pr`. Check auth with
`glab auth status` or `gh auth status` before anything else.

## 1. Labels

| Label | Color | Description |
|---|---|---|
| `idea` | `#A2EEEF` | Inbox. Not a work item yet. |
| `draft` | `#CCCCCC` | Spec written, not approved. |
| `ready` | `#2DA44E` | Approved. Can be dispatched. |
| `dropped` | `#6E7781` | Closed without doing it. |
| `contract` | `#1D76DB` | Shared schema, API, or library other items build on. |
| `debt` | `#D93F0B` | Shortcut taken on purpose. Must be paid back. |
| `parity` | `#8250DF` | Replaces legacy behavior. |
| `meta` | `#FBCA04` | Workflow bookkeeping. Never dispatched. |

List the existing labels first. On GitLab that list includes group labels,
which count as existing:

- GitLab: `glab api --paginate "projects/:id/labels?per_page=100"`, then
  `glab api --method POST projects/:id/labels -f name=<name> -f "color=<color>" -f description=<text>`
  for each missing one.
- GitHub: `gh label list --limit 200 --json name`, then
  `gh label create <name> --color <color without #> --description <text>`.

Never rename, recolor, or delete an existing label. If a label exists with a
different meaning, report it and ask.

## 2. Layout lines

Add the layout lines from `spec` that are missing in `AGENTS.md`, with the
real paths for this project. Ask the user where RFCs live if the project
keeps docs outside the repo. Remove the old `Backlog:`, `Parity:`, and
`Handoffs:` lines; issues replace the first two, and handoff notes no longer
live in the repo (see `handoff`). These edits go in the MR from step 6.

## 3. Triage log

If no open `meta` issue titled `Triage log` exists, create one. Body: one
line saying `triage` posts a report here each run.

## 4. Plan the migration

Find the sources:

- `docs/backlog/*.md`, or the old `Backlog:` path: items with front matter
  (`id`, `status`, `depends`, `touches`, `adrs`, `legacy`).
- The parity matrix, the old `Parity:` path.
- Anything else the user names: plan docs, TODO lists, handoff notes,
  session dumps.

Map them:

| Source | Becomes |
|---|---|
| item `draft` | open issue, `draft` |
| item `ready` | open issue, `ready`. It was approved when its spec PR merged. |
| item `done` with `legacy` | closed issue, `parity`, so parity counts stay right |
| item `done` without `legacy` that an open item depends on | closed issue, so Depends can cite it |
| other `done` items, and `dropped` | nothing. The merged MR is the record. |
| parity row with no item | open issue, `idea` and `parity` |
| free-form docs | issues by `spec`'s splitting rules, as `draft`, or `idea` when too vague |

Front matter becomes sections: `touches` to Touches, `adrs` to ADRs links,
`legacy` merged into Legacy behavior, `depends` to Depends. Add `parity` when
`legacy` is set, and `contract` or `debt` when the item clearly is one. End
each body with `Migrated from <path>.`

Skip any source already migrated. Search issue bodies for its path:
`glab api "projects/:id/issues?search=<path>&in=description"` or
`gh issue list --state all --search "\"<path>\" in:body"`.

Also find in-flight work: `item/<old id>-*` branches, and open MRs from them.
Put both in the plan.

## 5. Confirm, then create

Show the plan as a table: source, title, labels, open or closed, depends.
Ask with the harness's question tool, as in `full-send`. Issues are hard to
delete, on GitLab only by an Owner, so never create a batch nobody approved.

Then:

1. Create issues with no dependencies first, then the ones whose
   dependencies now have numbers. Keep a map from old id to new number.
   Break a cycle by creating the issues first and editing Depends after.
2. Rewrite every Depends bullet to the new `#<n>`. In a closed issue, drop
   bullets for items that got no issue; nothing reads them there.
3. For each in-flight MR, add `Closes #<new n>` to its description. Leave
   the branch name alone.
4. For each item branch with no MR, report it with its new issue number.
   `dispatch` looks for `item/<new n>-*` and won't see it, so tell the user
   to open its MR or rename the branch before dispatching that issue.
5. Close the issues the plan marks closed.

## 6. Remove the old sources

On a `chore/issues-backlog` branch, `git rm` the migrated item files and the
parity matrix. Keep ADRs. Keep free-form docs unless the user says to remove
them. Commit the `AGENTS.md` changes from step 2 on the same branch. File it
with `file-pr`, with the old-id to new-number map in the description, and
stop with it ready like `nihil-obstat`. The user merges it, since it deletes the
old source of truth.

## 7. Verify

Count the issues you created by label and compare with the plan. Open every
issue that has Depends and check each `#<n>` resolves. Run `triage` once and
include its report.

Report: labels created, issues created (open and closed, by label), MRs
updated, the cleanup MR link, and anything skipped with the reason.
