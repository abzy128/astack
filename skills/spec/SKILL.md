---
name: spec
description: Use when the user says "spec <thing>", or asks to write, split, approve, or update a work item. Also the reference for the project layout, labels, and issue format every workflow skill uses.
---

# Spec

Turn a goal into work items that a fresh agent can implement with no chat
history. Work items are forge issues: GitLab issues or GitHub issues, picked
from the remote host as in `file-pr`. The issue is the contract between
planning and implementation. A weak spec makes everything after it weak.

You are the architect here. Do not write production code.

## Project layout

Read the project's `AGENTS.md` or `CLAUDE.md` for these lines:

```
ADRs: docs/adr/
RFCs: docs/rfcs/
Legacy: <path or repo of the system being replaced>
Max parallel: 5
```

Missing lines use the defaults above. `Legacy` exists only in projects that
replace an older system. `RFCs` may point outside the repo, for example at a
team docs repo. Handoff notes have no line: they never live in the repo, and
`handoff` says where they go. If the labels below don't exist, run
`backlog-setup` first.

`triage`, `dispatch`, `implement`, `review-pr`, `adr`, `rfc`, `handoff`, and
`backlog-setup` read the same lines, labels, and format.

## Labels

Plain labels only. GitLab Free has no scoped labels or blocking links, so
`triage` keeps the state labels exclusive.

| Label | Meaning |
|---|---|
| `idea` | Inbox. Not a work item yet. |
| `draft` | Spec written, not approved, or has open questions. |
| `ready` | Approved. Can be dispatched. |
| `dropped` | Closed without doing it. |
| `contract` | Defines a shared schema, API, or library other items build on. |
| `debt` | A shortcut taken on purpose that must be paid back. |
| `parity` | Replaces legacy behavior. Needs a Legacy behavior section. |
| `meta` | Workflow bookkeeping, such as the triage log. Never dispatched. |

An open issue has exactly one of `idea`, `draft`, or `ready`, except `meta`
issues, which have none. Closed means
done, unless it carries `dropped`. In progress and in review are never
labels. They come from the forge: a branch named `item/<n>-<slug>`, or an
open MR or PR whose description says `Closes #<n>`.

## Issue format

Title: the outcome, in the repo's language. Body:

```markdown
## Goal
One paragraph. The problem and the outcome, not the implementation.

## Non-goals
What a reasonable implementer might add that this item must not.

## Touches
- `src/Fair.Chat/**`
- `tests/Fair.Chat.Tests/**`

## Depends
- #28

## ADRs
- [0007 fair-chat owns conversation history](docs/adr/0007-chat-history-owner.md)

## Contract
Interfaces, endpoints, schemas, and events this item consumes and produces.
Exact names and types for anything another item depends on. Once the code
exists, point at the file instead of repeating it.

## Acceptance
- [ ] Each check maps to a test or a command.

## Legacy behavior
What the old system actually does, edge cases and quirks included. Cite
repo and file:line. Say which quirks to keep and which to drop.

## Open questions
Empty when the label is `ready`.
```

Write `none` under a heading that doesn't apply. Never delete a heading.
`Touches` and `Depends` are parsed by `triage` and `dispatch`: one glob or one
`#<n>` per bullet.

## Forge commands

`<n>` is the GitLab issue iid or the GitHub issue number. Write bodies to a
file first, then pass the file. With `glab api`, use `-f` for plain strings
and `-F` only for `@<file>`, so values starting with `@` are never read as
files.

| Do | GitLab | GitHub |
|---|---|---|
| List open | `glab api --paginate "projects/:id/issues?state=opened&per_page=100"` | `gh issue list --state open --limit 500 --json number,title,labels,body` |
| Read | `glab api projects/:id/issues/<n>`, comments at `.../issues/<n>/notes` | `gh issue view <n> --json title,body,labels,state,comments` |
| Create | `glab api --method POST projects/:id/issues -f title=<t> -F description=@<file> -f labels=draft,parity` | `gh issue create --title <t> --body-file <file> --label draft --label parity` |
| Edit body | `glab api --method PUT projects/:id/issues/<n> -F description=@<file>` | `gh issue edit <n> --body-file <file>` |
| Swap labels | `glab api --method PUT projects/:id/issues/<n> -f add_labels=ready -f remove_labels=draft` | `gh issue edit <n> --add-label ready --remove-label draft` |
| Comment | `glab api --method POST projects/:id/issues/<n>/notes -F body=@<file>` | `gh issue comment <n> --body-file <file>` |
| Close | `glab api --method PUT projects/:id/issues/<n> -f state_event=close` | `gh issue close <n>`; add `--reason "not planned"` for dropped |
| Open MRs/PRs | `glab api --paginate "projects/:id/merge_requests?state=opened&per_page=100"` | `gh pr list --state open --limit 200 --json number,headRefName,body,isDraft,statusCheckRollup` |

Agent comments on issues follow `leaving-pr-comments`.

## Steps

1. **Read before writing.** Read the ADRs, open issues, and the code the goal
   touches. For a replacement, read the legacy code and extract its behavior.
   The legacy system is the real spec; the issue writes it down. If the goal
   came from an RFC, read it.
2. **Split.** One item is one MR a reviewer can read in one sitting. Split by
   contract: shared schemas, API shapes, and libraries are `contract` items,
   and feature items depend on them. Feature items under one contract get
   disjoint `Touches`, so they can run in parallel.
3. **Record decisions.** If the spec needs an architectural decision no ADR
   covers, record it with `adr` first and link it.
4. **Create the issues** as `draft`, plus `contract`, `parity`, or `debt`
   where they apply. Create dependencies first, so `Depends` can cite real
   numbers. Fill every section. Non-goals and Acceptance keep implementers in
   scope; never skip them. If an `idea` issue started this, turn that issue
   into the item instead of creating a new one.
5. **Get approval.** List the new issues and ask the user to review them.
   When they approve ("ready 31 34") and an issue has no open questions, swap
   `draft` for `ready`. They may also swap labels on the board themselves.
   Never mark your own spec `ready` without that.

Report the issues, their dependency order, and which can run in parallel.
