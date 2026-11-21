---
name: mistake-proof
description: Use when the user says "mistake-proof", or asks to stop agents repeating the same mistake in a repo by enforcing the rule in code instead of in instructions. Also when reflect hands over a lesson a check could enforce.
---

# Mistake-proof

Agents keep making the same mistakes in this repo. Change the repo so the
next agent cannot make them. An instruction is the weakest fix: nothing fails
when an agent skips it.

Assume every contributor is an agent that sees only the files it opened,
copies the nearest example, and takes the shortest path that compiles. A
change that looks right from one file should be right for the whole repo.

## 1. Find the mistake classes

When `reflect` called you, the user approved specific lessons. Enforce only
those. Skip the search below, and list any other class you notice in the
report, for the user to approve separately.

Otherwise start from the user's correction, then read the record for more
of the same kind:

- Reverts and fix-up commits: `git log --oneline -200`, and
  `git log --grep='^Revert\|fix' -i`.
- Review comments on recent merged PRs or MRs, human and bot.
- `AGENTS.md`, `CLAUDE.md`, and the rules in them that keep growing.
- Code comments that explain a workaround.

Group the mistakes into classes. A class counts once it has happened twice,
or once when the user asked for it by name. Give each class its evidence: the
commits or comments where it happened.

## 2. Fix each class at the highest level that works

Try the levels in order. Take the first one that works.

1. **Architecture.** Make the mistake impossible to write. Give each piece of
   state one owner and each task one supported way. Hide internals so the
   wrong import fails. Replace hand-synced lists with one source of truth.
   Delete the old way and any dead code an agent would copy.
2. **Types.** Make the bad state fail to compile.
3. **A lint or check.** Its error must name the file, type, or function to
   use instead, so the agent that trips it knows the fix. If the bad pattern
   is already common, fail only when a change adds more.
4. **A test.** Assert the behavior. Fix or delete any test that still passes
   when the behavior it guards breaks.
5. **An instruction,** only for judgment calls nothing can check.

The check has to run where the mistake gets caught. FAIR feature branches
run no CI before the merge, so a CI-only check fires after the damage. There,
the check must be one command an agent runs locally, named in the repo's
`AGENTS.md`, and CI runs the same command after the merge.

## 3. Prove each check

For every new check, show it fails on a real past mistake. The old commit
does not contain your check, so do not check it out. Replay the mistake on
top of your branch in a scratch worktree, run the check, and watch it fail
with the message you wrote. Remove the mistake and watch it pass. A check
you never saw fail proves nothing.

Exceptions go on the offending line, with a reason. Never weaken the check
for the whole repo to let one case through.

## 4. Keep the rule table

Keep a table in the repo's `AGENTS.md` that pairs each rule with what
enforces it:

```md
| Rule | Enforced by |
|---|---|
| Skills must work on both forges | review only |
| Front matter parses as strict YAML | `scripts/lint-skills` |
```

When a rule gains a check, shorten its prose to one line. When its mistake
can no longer happen, drop the row. A rule marked `review only` that gets
broken again is a repeat: move it up a level in the same change.

## 5. Ship

One commit per class. When `reflect` called you, commit only the approved
lessons into its worktree and let it file the PR. Otherwise file the PR or MR with `file-pr` and
follow the repo's `AGENTS.md` for merging. Outside the user's own repos,
leave it open.

Report each class with its evidence, the level you picked, why a higher
level did not work, and the output of the check failing on the past mistake.
