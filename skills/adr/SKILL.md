---
name: adr
description: Use when the user says "adr", or asks to record, supersede, or look up an architecture decision.
---

# ADR

Record one architectural decision so a future agent with no chat history
follows it. ADRs stay Markdown in the repo, not issues: they are permanent,
reviewed in an MR, and readable offline in every worktree. Read the layout
in [spec](../spec/SKILL.md).

A decision needs an ADR when another item or agent could reasonably decide it
differently: data ownership, storage, protocols, service boundaries, auth, a
library everyone must use. Local implementation choices don't.

## Format

`<adrs>/<NNNN>-<slug>.md`, with the next free 4-digit number.

```markdown
---
id: 0007
title: fair-chat owns conversation history, not the gateway
status: accepted     # proposed | accepted | superseded by 0012
date: 2026-11-07
---

## Context
The forces, in a few sentences. Link the issue, MR, or RFC that raised it.

## Decision
A rule an agent can follow: "X must ..." or "X never ...".

## Consequences
What gets easier, harder, or forbidden. Which issues it affects.

## Alternatives
Each option considered, and one line on why it lost.

## Enforcement
The test or lint rule that checks this, or "review only".
```

Use `accepted` when the user made the decision, and `proposed` when you are
suggesting it. A proposed ADR needs the user's answer before anything relies
on it.

## Steps

1. **Check existing ADRs.** If one covers this, update or supersede it. Never
   add a second ADR that contradicts the first. To supersede, set the old
   one's status to `superseded by <new id>`.
2. **Write it.** The Decision must be checkable. If you can't state it as a
   rule, it isn't decided yet. Ask the user, or open an RFC with `rfc`.
3. **Enforce it.** If the rule fits an architecture test (ArchUnitNET or
   NetArchTest in .NET, dependency-cruiser in TypeScript) and the project has
   a test setup, add the test in the same MR, or create an issue for it with
   `spec`.
4. **Update affected issues.** Add the ADR link to their ADRs section and fix
   any spec text that now contradicts it. Comment on each issue you changed,
   following `leaving-pr-comments`.
5. **File it** with `file-pr`. If you are already inside an MR from
   `implement` or `handoff`, add it to that MR instead.
