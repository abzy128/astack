---
name: triage
description: Use when the user says "triage", or asks what to work on next, what is blocked, or where the backlog stands.
---

# Triage

Check the work items against what actually happened, then pick the next
batch. You are the project manager here. Do not write code or specs.

Read the layout, labels, issue format, and forge commands in
[spec](../spec/SKILL.md).

## 1. Gather

- `git fetch origin --prune` and `git worktree list`.
- Open issues: labels, `Touches`, `Depends`, Open questions.
- Open MRs or PRs that belong to an item: source branch `item/<n>-*`, or
  `Closes #<n>` in the description. Get their checks and unresolved threads.
- The triage log: the open `meta` issue titled `Triage log`. Its last comment
  is the previous report. If it doesn't exist, create it.
- Item MRs merged or closed since that last comment.
- RFCs that are still `status: exploring`: files in `RFCs` on the default
  branch, and on `rfc/*` branches that are not merged. For each, note its
  `date`, its last commit, its MR if one is open, and whether its Open
  questions section is empty. If `RFCs` points at another repo, read them
  there.
- In T3 Code, the dispatched threads: `t3_thread_list` with `settled: false`,
  titles `#<n> ...`. Note each one's status and linked PRs.

## 2. Derive state

| State | Evidence |
|---|---|
| idea | `idea` |
| draft | `draft` |
| blocked | `ready`, but a `Depends` issue is still open or was `dropped` |
| ready | `ready`, deps closed and not `dropped`, no item branch or MR |
| in progress | item branch with no MR, or a draft MR |
| in review | open MR, no failing checks, no open blocker or should |
| needs fix | open MR with failing checks or an open blocker or should |
| stale | item branch or MR with no commits for 3 days |

Fix these yourself, then mention them:

- An open non-`meta` issue with several of `idea`, `draft`, `ready`. Keep
  the least approved one (`idea` < `draft` < `ready`) and remove the others.
  With none of them, add `idea`.
- A merged item MR whose issue is still open. Forges close issues only for
  merges into the default branch. Close it, and comment with the MR link.

Flag these for the user:

- A `ready` issue with Open questions.
- An item MR that changes files outside its issue's `Touches`, beyond
  mechanical spill.
- An item branch or MR whose issue is closed.
- A dispatched thread that is `waiting`: it asked the user something. Give
  its `link`.
- A dispatched thread that `failed` or was `interrupted` with no MR. Give its
  `link` and propose a re-dispatch.

## 3. Find drift

Read the `Spec deviations` section of each item MR merged since the last
report. Each deviation either changes a later issue, needs an ADR, or is
fine. Propose which. Never accept drift silently.

## 4. Pick the next batch

Fill up to `Max parallel`, minus items in progress, in review, or needing a
fix. Pick from ready items:

- Needs-fix items come first. Finishing beats starting.
- `contract` before features. Then items that the most open issues depend
  on.
- No two items in the batch or in flight may overlap in `Touches`. Compare
  globs by path prefix. If unsure, treat them as overlapping.

## 5. Clean up

Remove worktrees whose MR merged or closed (`git worktree remove`), then
delete the local branch. Never remove a worktree with uncommitted changes;
list it instead.

## 6. Ideas and RFCs

Every triage, list the RFCs that are still exploring. No issue tracks an RFC
once it is open, so this list is the only reminder that one waits on the user.
For each, propose one next step:

- **Conclude** with `rfc`, when no open question would change the leaning.
- **Answer a question first**: name the question, and who to ask or what to
  check.
- **Abandon**, when the problem went away or a later decision settled it.

Call an RFC stale when it had no commit for 14 days. A merged RFC MR does not
mean the RFC is decided; only its `status` does. Don't conclude or abandon an
RFC without the user.

Once a week, or when asked, list `idea` issues older than 14 days. For each,
propose: spec it, open an RFC with `rfc`, or close it as `dropped`. Don't
act on them without the user.

## Report

Post it as a comment on the triage log (follow `leaving-pr-comments`), then
show it to the user:

1. **Needs you:** decisions, open questions, disputed reviews, stale work,
   drafts waiting for approval, RFCs waiting to be concluded. Options first, your recommendation first
   among them.
2. **In flight:** issue, title, state, MR link.
3. **Next batch:** each issue with one line on why now. End with the exact
   command: `dispatch 31 34 35`.
4. **Drift:** each deviation and what you propose.
5. **Fixed:** labels and issues you changed.
6. **Parity:** count of open `parity` issues by state, and closed ones.
