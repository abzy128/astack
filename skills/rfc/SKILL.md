---
name: rfc
description: Use for an idea that isn't a spec or a decision yet. Triggers on "idea:", "rfc", "let's think through", "conclude the rfc", or "drop the rfc".
---

# RFC

Hold an idea until it is ready to become decisions and work. Two sizes:

- **A one-liner** becomes an `idea` issue. It costs ten seconds and keeps the
  thought out of your head.
- **Anything that needs thinking** becomes an RFC note in `RFCs`. Long-form
  reasoning belongs in Markdown, not in an issue thread.

An RFC never becomes the spec or the decision itself. It ends by producing
ADRs and issues, then it stops changing.

Read the layout, labels, and forge commands in [spec](../spec/SKILL.md).

## Capture ("idea: ...")

Create an issue with the `idea` label. Title: the idea in a few words. Body:
the user's words, plus one line of context if the conversation gave one. Do
not expand it into a spec. Report the issue link and stop.

## Open or continue

`<rfcs>/<NNN>-<slug>.md`, next free 3-digit number:

```markdown
---
id: 004
title: Per-tenant model routing
status: exploring    # exploring | concluded | abandoned
date: 2026-11-09
from: #57            # the idea issue, if any
---

## Problem
What hurts, for whom, and how we know.

## Constraints
Hard limits: ADRs, infra, compliance, deadlines.

## Options
### A. <name>
How it works, what it costs, what it breaks. Same depth for each option.

## Leaning
The current best option and why. "None yet" is fine.

## Open questions
What would change the leaning, and how to find out.

## Outcome
Filled when concluded or abandoned.
```

- When opening from an `idea` issue, link the RFC on the issue and close it.
  The RFC is the idea's home now.
- When continuing, read the whole RFC first. Edit sections in place; don't
  append a running log. Git history keeps the old versions.
- Research what the options need: the code, the legacy system, ADRs, docs.
  Mark what you verified and what you assume.
- Lay out options before the leaning. Don't let the first option win by
  default.

## Conclude

When the user says the RFC is settled:

1. Each decision becomes an ADR with `adr`, linking the RFC in its Context.
   Options that lost go into its Alternatives.
2. Each unit of work becomes an issue with `spec`, linking the RFC.
3. Write Outcome: links to those ADRs and issues. Set `status: concluded`.

## Abandon

Set `status: abandoned` and write one paragraph in Outcome on why. Keep the
file. It stops the same idea from being explored again from scratch.

## Committing

If `RFCs` is inside the repo, file the RFC with `file-pr` when it is
concluded or abandoned. While exploring, commit to a `rfc/<NNN>-<slug>`
branch. If `RFCs` points at another repo, follow that repo's `AGENTS.md`. If
it has no rules, ask once.
