# Claude Code usage, 2026-12-02 to 2026-12-11

A follow-up to `2026-11-27-claude-code.md`. It checks the changes made
since then: the agent shell (#20), the advisor rule (#19) and the no-polling
skill fixes. Run with `scripts/claude-usage --since 2026-12-02`; the weekly
tables also use `--since 2026-11-16` for the before numbers.

## Data and caveats

- 50 sessions: 33 human, 16 dispatched, 1 empty. No eval judges this time.
  164 typed prompts, median 159 characters, about 20 tool calls per prompt.
- Far less work than late November: 3,159 assistant turns in main threads
  over Dec 2 to 11, against 18,200 over Nov 16 to 30 (eval judges left out).
  Compare rates, not totals.
- Shell errors and advisor calls count subagent transcripts too. Polling and
  the advisor rate count main threads only.
- Still Claude Code only. Codex shell errors aren't counted.

## Agent shell (#20): fixed

| ISO week | Bash calls | `glob` errors | Other zsh errors |
|---|---|---|---|
| W47 (Nov 16) | 13,354 | 395 (3.0%) | 29 |
| W48 (Nov 23) | 4,099 | 140 (3.4%) | 8 |
| W49 (Nov 30) | 2,662 | 70 (2.6%) | 9 |
| W50 (Dec 7) | 1,328 | 0 | 0 |

All 70 W49 errors are from Nov 30 and Dec 1. Since the switch on Dec 2:
2,499 Bash calls, no `no matches found`, no unsplit variables, no `====`
errors. The 11 `bash: line N:` errors are ordinary command failures (a file
missing on a remote host, permission denied, a project tool not on `PATH`),
not shell parsing.

## Advisor rule (#19): calls halved per turn

| Window | Assistant turns | Advisor calls | Per 1k turns |
|---|---|---|---|
| Nov 16 to 30 | 18,200 | 370 | 20.3 |
| Dec 2 to 11 | 3,159 | 34 | 10.8 |

The rule works but doesn't stop routine calls entirely. The Dec 1 thread
planned to decide around Dec 15 whether to run `/advisor off`. At about
11 calls per 1k turns, keeping it is reasonable. `scripts/claude-usage` now
counts advisor calls per week, so the next check doesn't need a one-off
script.

## Polling: PR polling gone, remote-job polling up

`sleep`/`until` as the first word of a Bash call, main threads:

| ISO week | Bash calls | Polls | Rate |
|---|---|---|---|
| W47 | 12,455 | 55 | 0.4% |
| W48 | 3,586 | 43 | 1.2% |
| W49 | 2,588 | 37 | 1.4% |
| W50 | 1,269 | 27 | 2.1% |

- Since Dec 2, 51 of 63 polls are in fair-infra:
  `until ssh sparkN 'grep -q DONE ~/logs/...'; do sleep ...; done` loops
  waiting on long benchmark and build jobs on the Spark hosts. Only 4 poll a
  forge (`sleep N; glab api .../merge_requests/N`).
- 46 of the 63 ran in the foreground, holding the turn. Waiting on a remote
  job is fair, since T3 can't see it, but it belongs in a background command
  (or `Monitor`) followed by `t3_background_wait`.
- The `babysit-pr` and `full-send` fixes held: forge polling is down to a
  handful of calls.

## T3 wait tools

- `t3_background_wait`: 247 calls, 23 failed (9%, against 7% before). 15 of
  the failures are still "None of these IDs is running background work":
  agents waiting on a task that already finished instead of reading its
  output.
- `t3_thread_wait`: no calls since Nov 26, so the 0.1.12/0.1.13 recheck in
  `TODO.md` still can't be answered.

## Other changes

- Codex threads stop after Dec 4 (22 Sol `delegate_task` calls on Dec 2 and
  4, then none). Reviews moved to Gemini on the Antigravity provider with
  `review-loop` (#28, Dec 10): 7 Antigravity threads in W50.
- Dispatched sessions ran mostly on Fable (869 assistant messages, against
  582 on Opus). Human sessions stayed on Opus.
- `scripts/claude-usage`: the T3 threads table used SQLite's `%W` week, one
  off from the ISO weeks in the shell table, and lumped every provider other
  than Claude and Codex into "other". It now uses ISO weeks and names each
  provider.
