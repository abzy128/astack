# Claude Code usage, 2026-10-20 to 2026-11-26

A look at how the whole pipeline runs (T3 Code, Claude Code, skills,
delegation), not at prompting style. Rerun with `scripts/claude-usage`
(`--since YYYY-MM-DD` to compare a later window) and add a new file here.

## Data and caveats

- Source: `~/.claude/projects/*/*.jsonl`. Claude Code keeps about 30 days, so
  detail starts around Oct 20. T3 Code's `statev2.sqlite` goes back to August
  and gives the long trend.
- 1,493 sessions on disk, but only 348 are real work:

  | Kind | Sessions | Notes |
  |---|---|---|
  | eval-judge | 1,065 | fair-core memory eval (#167, #169), all on Nov 22. One full Opus session per judged item. |
  | t3 helpers | 66 | Thread titles and branch names. |
  | human | 218 | First prompt typed by me. 84% through T3 Code (`t3-code` entrypoint, plus `sdk-ts` for T3 Code builds before Nov 7). |
  | dispatched | 130 | First prompt written by another agent (`dispatch`, `implement`, delegated sub-agents). |

- "Active time" in the script sums gaps under 10 minutes between transcript
  lines. It is agent runtime and overlaps across parallel sessions, not my
  time.
- Output tokens are approximate (first usage record per message id).

## What the pipeline looks like

- **Claude implements, Codex reviews.** Aug to Sep, Codex was the main agent.
  From early October Claude carries the main threads and Codex threads are
  mostly sol-loop review children. About 280 `delegate_task` calls, nearly all
  to `gpt-6.x-sol` (6.2 since mid-November, a third at high effort), 6 to Opus.
  This has been a clear productivity win. Keep it.
- **Skills drive the work.** Most used, human and dispatched together:
  `implement` 123, `file-pr` 57, `nihil-obstat` 42, `full-send` 30,
  `sol-loop` 26, `babysit-pr` 21, `spec` 14, `dispatch` 9, `triage` 9.
- **Two kinds of prompts:** long descriptive ones that set up a task, and short
  steering ones ("dispatch 87 88 92", "nihil obstat MR", "merged 9. dispatch
  10"). Median 120 characters; about 15 tool calls per prompt.
- **Settings are fixed on purpose:** auto mode for 1,356 of 1,366 prompts,
  Opus 5.5 for about 95% of turns, Fable as advisor, medium effort.
- **Ops and infra through agents is a core use.** `ssh` (500+), `kubectl` and
  `glab` are top shell commands. Maintenance repos with agents (fair-infra,
  nix-abzy, dotfiles) work well.
- **Where prompts go** (human + dispatched): fair-core 520, fair-infra 205,
  nix-abzy 105, T3 scratch 94, master's coursework 84, fair-agent-core 82,
  fair-hyperion 61, the rest spread over about 25 repos.
- **T3 scratch** is the place for one-off questions and for starting new repos.
  22 sessions in the window.
- **Meta threads run long:** fair-core meta threads ran 5 to 7 hours with 27
  to 31 prompts. Compaction carries them fine; `handoff` was used once.
- **Timing (UTC+5):** peaks 10:00 to 13:00 and 16:00 to 17:00, a smaller one
  around 03:00. Tuesday and Wednesday heaviest.
- **Cost shape:** about 20M output tokens and 4.6B cache-read tokens across
  human and dispatched sessions. Cache reads dominate, so long warm sessions
  are cheap per turn.

## Problems found

- **Eval judges as full agent sessions.** 1,065 Opus sessions with tools and
  transcripts for one eval run. That clutters history and costs far more
  than a model call per item. See TODO.
- **Polling despite wait tools.** About 136 `sleep`/`until` shell calls in my
  sessions and 38 in dispatched ones, even though T3 Code has
  `t3_background_wait` and PR watches.
- **`t3_thread_wait` almost always times out.** 29 of 32 calls on Nov 21, 22
  and 26 returned `timedOut: true`, some with `status: completed` in the same
  result, so agents re-poll every ~47 s. The last ones (Nov 26, 18:05) came
  about 40 minutes after the desktop app downloaded 0.1.12, so it's not yet
  known whether 0.1.12 or 0.1.13 fixed it. See TODO.
- **`t3_background_wait` on finished tasks.** 37 of 500 calls failed with "None
  of these IDs is running background work", mostly Nov 21. Agents wait on a
  task that already ended instead of reading its output.

## My notes on the findings

- The Claude-implements, Sol-reviews split is deliberate and working.
- Auto mode and Opus everywhere are expected, not something to tune.
- I don't like the handoff flow. Compacting while the prompt cache is warm
  gives about the same continuity with better DevEx. Whether handoffs are
  needed at all is an open question (TODO).
