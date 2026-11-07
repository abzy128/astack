---
name: spec
description: Use when the user says "spec <thing>", or asks to write, split, or update a work item or backlog item.
---

# Spec

Turn a goal into work items that a fresh agent can implement with no chat
history. The item is the contract between planning and implementation. A weak
spec makes everything after it weak.

You are the architect here. Do not write production code.

## Project layout

Read the project's `AGENTS.md` or `CLAUDE.md` for these lines:

```
Backlog: docs/backlog/
ADRs: docs/adr/
Legacy: <path or repo of the system being replaced>
Parity: docs/backlog/parity.md
Max parallel: 3
```

Missing lines use the defaults above. `Legacy` and `Parity` exist only in
projects that replace an older system. If the folders don't exist yet, create
them in the spec PR and add the lines to `AGENTS.md`.

`triage`, `dispatch`, `implement`, `review-pr`, `adr`, and `handoff` read the
same lines and the format below.

## Work item format

One file per item: `<backlog>/<id>-<slug>.md`. `id` is the next free 3-digit
number. Never reuse one.

```markdown
---
id: 031
title: Chat history persists across sessions
status: ready        # draft | ready | done | dropped
depends: [028]
touches:             # globs this item may change
  - src/Fair.Chat/**
  - tests/Fair.Chat.Tests/**
adrs: [0004, 0007]
legacy:              # what this replaces, if anything
  - fair-chat-api: ConversationController.GetHistory
---

## Goal
One paragraph. The problem and the outcome, not the implementation.

## Non-goals
What a reasonable implementer might add that this item must not.

## Contract
Interfaces, endpoints, schemas, and events this item consumes and produces.
Exact names and types for anything another item depends on.

## Acceptance
- [ ] Each check maps to a test or a command.

## Legacy behavior
What the old system actually does, edge cases and quirks included. Cite
file:line. Say which quirks to keep and which to drop.

## Open questions
Empty when status is ready.
```

Files hold only `draft`, `ready`, `done`, and `dropped`. In progress and in
review come from the forge: a branch named `item/<id>-<slug>` and its PR.
Nobody writes those states into files, so parallel sessions never conflict on
status.

## Steps

1. **Read before writing.** Read the ADRs, existing items, and the code the
   goal touches. For a replacement, read the legacy code and extract its
   behavior. The legacy system is the real spec; the item writes it down.
2. **Split.** One item is one PR a reviewer can read in one sitting. Split by
   contract: shared schemas, API shapes, and libraries are their own items,
   and feature items depend on them. Feature items under one contract get
   disjoint `touches`, so they can run in parallel.
3. **Write the items.** Fill every section. Non-goals and Acceptance keep
   implementers in scope; never skip them. Use `ready` only when Open
   questions is empty. Otherwise use `draft` and ask the user the questions.
4. **Record decisions.** If the spec needs an architectural decision that no
   ADR covers, record it with `adr` first and reference it.
5. **Update parity.** If the project has a parity matrix, add or update one
   row per legacy behavior: `feature | legacy ref | item | status`, with
   status `spec'd`.
6. **File one PR** with `file-pr` holding only backlog, ADR, and parity
   changes, plus the layout lines in `AGENTS.md` if you added them. The
   user merging it is the approval. Do not merge it yourself.

Report the items, their dependency order, and which can run in parallel.
